// l10n-ignore-file: protocolo (nombres de campos y mensajes internos, no se muestran).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Sincronización teléfono–PC (1.0) por Wi-Fi local: sin servidores ni nube.
///
/// - La PC escucha en un puerto TCP de la red local y muestra un QR (o un código) con su dirección,
///   el puerto y un secreto de 128 bits que nunca pasa por la red.
/// - Cada mensaje va cifrado y autenticado con AES-256-GCM (clave derivada del secreto con HKDF),
///   con la hora y un número único: uno viejo o repetido se descarta.
/// - Solo se habla con direcciones de la red local (10/8, 172.16/12, 192.168/16, 169.254/16, fc00::/7,
///   fe80::/10 y el propio equipo). Nunca con un nombre de dominio ni con internet.
const syncProtocolVersion = 1;

/// Puerto de la PC (si está ocupado, otro: va en el QR).
const defaultSyncPort = 47821;

/// Tope de un mensaje (playlists y estadísticas de años caben de sobra).
const maxSyncFrame = 24 * 1024 * 1024;

/// Cuánto puede diferir la hora de un mensaje de la del equipo que lo recibe.
const syncClockSkew = Duration(minutes: 5);

/// true si [address] es de la red local (o el propio equipo).
bool isLanAddress(InternetAddress address) {
  final b = address.rawAddress;
  if (address.type == InternetAddressType.IPv4) {
    return b[0] == 10 ||
        b[0] == 127 ||
        (b[0] == 172 && b[1] >= 16 && b[1] <= 31) ||
        (b[0] == 192 && b[1] == 168) ||
        (b[0] == 169 && b[1] == 254);
  }
  if (address.type == InternetAddressType.IPv6) {
    if (address.isLoopback) return true;
    // IPv4 dentro de IPv6 (::ffff:a.b.c.d).
    if (b.sublist(0, 10).every((x) => x == 0) && b[10] == 0xFF && b[11] == 0xFF) {
      return isLanAddress(InternetAddress.fromRawAddress(Uint8List.fromList(b.sublist(12))));
    }
    return (b[0] & 0xFE) == 0xFC || (b[0] == 0xFE && (b[1] & 0xC0) == 0x80);
  }
  return false;
}

/// Lo que el teléfono necesita para conectarse con la PC (lo que va en el QR o en el código).
class SyncPairing {
  const SyncPairing({required this.host, required this.port, required this.secret, this.name});

  /// Dirección IP de la PC en la red local (nunca un nombre de dominio).
  final String host;
  final int port;

  /// 16 bytes al azar. Es lo único que protege la conexión: no sale del QR.
  final List<int> secret;

  /// Nombre de la PC que se muestra en el teléfono (lo elige la persona; no es el del equipo).
  final String? name;

  static const scheme = 'kiji';

  static SyncPairing create({required String host, required int port, String? name, Random? random}) {
    final r = random ?? Random.secure();
    return SyncPairing(host: host, port: port, secret: List<int>.generate(16, (_) => r.nextInt(256)), name: name);
  }

  /// `kiji://sync?v=1&h=…&p=…&s=…&n=…` (lo que lleva el QR).
  String toUri() => Uri(
    scheme: scheme,
    host: 'sync',
    queryParameters: {
      'v': '$syncProtocolVersion',
      'h': host,
      'p': '$port',
      's': base64Url.encode(secret).replaceAll('=', ''),
      if (name != null && name!.isNotEmpty) 'n': name!,
    },
  ).toString();

  /// Lee un enlace del QR. null si no es de Kiji, la dirección no es de la red local o falta algo.
  static SyncPairing? fromUri(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null || uri.scheme != scheme || uri.host != 'sync') return null;
    final q = uri.queryParameters;
    if (q['v'] != '$syncProtocolVersion') return null;
    final host = q['h'], port = int.tryParse(q['p'] ?? ''), raw = q['s'];
    if (host == null || port == null || port <= 0 || port > 65535 || raw == null) return null;
    final address = InternetAddress.tryParse(host);
    if (address == null || !isLanAddress(address)) return null;
    try {
      final secret = base64Url.decode(base64Url.normalize(raw));
      if (secret.length != 16) return null;
      final name = q['n']?.trim();
      return SyncPairing(
        host: address.address,
        port: port,
        secret: secret,
        name: name == null || name.isEmpty ? null : name.substring(0, min(name.length, 40)),
      );
    } on FormatException {
      return null;
    }
  }

  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  /// Código para escribir a mano (si no se puede leer el QR): la IPv4, el puerto y el secreto en
  /// 36 letras y números (sin 0/O ni 1/I), en grupos de 4. Solo con IPv4.
  String? toCode() {
    final address = InternetAddress.tryParse(host);
    if (address == null || address.type != InternetAddressType.IPv4) return null;
    final bytes = [...address.rawAddress, port >> 8, port & 0xFF, ...secret];
    var bits = 0, value = 0;
    final out = StringBuffer();
    for (final b in bytes) {
      value = (value << 8) | b;
      bits += 8;
      while (bits >= 5) {
        out.write(_alphabet[(value >> (bits - 5)) & 31]);
        bits -= 5;
      }
    }
    if (bits > 0) out.write(_alphabet[(value << (5 - bits)) & 31]);
    final code = out.toString();
    return [for (var i = 0; i < code.length; i += 4) code.substring(i, min(i + 4, code.length))].join('-');
  }

  static SyncPairing? fromCode(String text) {
    final clean = text.toUpperCase().replaceAll(RegExp(r'[\s-]'), '').replaceAll('0', 'O').replaceAll('1', 'I');
    if (clean.length != 36) return null;
    var bits = 0, value = 0;
    final bytes = <int>[];
    for (final ch in clean.split('')) {
      final v = _alphabet.indexOf(ch);
      if (v < 0) return null;
      value = ((value << 5) | v) & 0xFFFFF;
      bits += 5;
      if (bits >= 8) {
        bytes.add((value >> (bits - 8)) & 0xFF);
        bits -= 8;
      }
    }
    if (bytes.length < 22) return null;
    final address = InternetAddress.fromRawAddress(Uint8List.fromList(bytes.sublist(0, 4)));
    if (!isLanAddress(address)) return null;
    final port = (bytes[4] << 8) | bytes[5];
    if (port <= 0) return null;
    return SyncPairing(host: address.address, port: port, secret: bytes.sublist(6, 22));
  }
}

/// Lo que va dentro de cada mensaje cifrado.
class SyncMessage {
  const SyncMessage({required this.kind, required this.from, required this.body, required this.time, required this.id});

  /// 'hello' (emparejar), 'sync' (los datos) o 'bye' (desemparejar).
  final String kind;

  /// Id del dispositivo que lo manda (al azar, de Kiji; no es del equipo).
  final String from;
  final Map<String, Object?> body;
  final DateTime time;

  /// Único por mensaje: uno repetido se descarta.
  final String id;
}

class SyncRejected implements Exception {
  const SyncRejected(this.reason);
  final String reason;
  @override
  String toString() => 'SyncRejected($reason)';
}

/// Cifra y descifra los mensajes con la clave del emparejamiento.
class SyncCipher {
  SyncCipher._(this._key);

  final SecretKey _key;
  static final _aes = AesGcm.with256bits();
  static const _aad = 'kiji-sync-v1';

  /// Mensajes ya vistos (id → hora), para descartar uno repetido.
  final _seen = <String, DateTime>{};

  static Future<SyncCipher> fromSecret(List<int> secret) async {
    final key = await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: SecretKey(secret),
      nonce: utf8.encode('kiji-sync-salt-v1'),
      info: utf8.encode('aes-256-gcm'),
    );
    return SyncCipher._(key);
  }

  Future<Uint8List> seal(String kind, String from, Map<String, Object?> body, {DateTime? now, Random? random}) async {
    final r = random ?? Random.secure();
    final id = base64Url.encode(List<int>.generate(12, (_) => r.nextInt(256)));
    final plain = utf8.encode(
      jsonEncode({'k': kind, 'f': from, 't': (now ?? DateTime.now()).millisecondsSinceEpoch, 'i': id, 'b': body}),
    );
    final box = await _aes.encrypt(plain, secretKey: _key, aad: utf8.encode(_aad));
    return Uint8List.fromList(box.concatenation());
  }

  /// Abre un mensaje. [SyncRejected] si no es de esta clave, es viejo o repetido.
  Future<SyncMessage> open(List<int> data, {DateTime? now}) async {
    final List<int> plain;
    try {
      final box = SecretBox.fromConcatenation(data, nonceLength: _aes.nonceLength, macLength: _aes.macAlgorithm.macLength);
      plain = await _aes.decrypt(box, secretKey: _key, aad: utf8.encode(_aad));
    } catch (_) {
      throw const SyncRejected('clave');
    }
    final json = jsonDecode(utf8.decode(plain));
    if (json is! Map || json['k'] is! String || json['f'] is! String || json['t'] is! int || json['i'] is! String) {
      throw const SyncRejected('formato');
    }
    final time = DateTime.fromMillisecondsSinceEpoch(json['t'] as int);
    final clock = now ?? DateTime.now();
    if (time.difference(clock).abs() > syncClockSkew) throw const SyncRejected('hora');
    _seen.removeWhere((_, at) => clock.difference(at) > syncClockSkew * 2);
    if (_seen.containsKey(json['i'])) throw const SyncRejected('repetido');
    _seen[json['i'] as String] = clock;
    final body = json['b'];
    return SyncMessage(
      kind: json['k'] as String,
      from: json['f'] as String,
      body: body is Map ? Map<String, Object?>.from(body) : const {},
      time: time,
      id: json['i'] as String,
    );
  }
}

/// Escribe un marco: 4 bytes con el largo y los datos.
void writeSyncFrame(Socket socket, List<int> data) {
  final header = ByteData(4)..setUint32(0, data.length);
  socket
    ..add(header.buffer.asUint8List())
    ..add(data);
}

/// Lee un marco de [input] (nada más grande que [maxSyncFrame]).
Future<Uint8List> readSyncFrame(Stream<Uint8List> input, {Duration timeout = const Duration(seconds: 20)}) async {
  final buffer = BytesBuilder(copy: false);
  int? length;
  final done = Completer<Uint8List>();
  late final StreamSubscription<Uint8List> sub;
  sub = input.listen(
    (chunk) {
      buffer.add(chunk);
      if (length == null && buffer.length >= 4) {
        length = ByteData.sublistView(buffer.toBytes(), 0, 4).getUint32(0);
        if (length! > maxSyncFrame) {
          done.completeError(const SyncRejected('grande'));
          unawaited(sub.cancel());
          return;
        }
      }
      if (length != null && buffer.length >= 4 + length!) {
        done.complete(Uint8List.sublistView(buffer.toBytes(), 4, 4 + length!));
        unawaited(sub.cancel());
      }
    },
    onError: (Object e) {
      if (!done.isCompleted) done.completeError(e);
    },
    onDone: () {
      if (!done.isCompleted) done.completeError(const SyncRejected('cortado'));
    },
  );
  return done.future.timeout(timeout, onTimeout: () {
    unawaited(sub.cancel());
    throw const SyncRejected('tiempo');
  });
}
