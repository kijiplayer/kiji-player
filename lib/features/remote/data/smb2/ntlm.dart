// l10n-ignore-file: protocolo (no se muestra nada).
//
// Entrar a una carpeta en red con usuario y contraseña: NTLMv2 dentro de SPNEGO, como en [MS-NLMP] y RFC 4178.
// La contraseña nunca viaja: solo una respuesta calculada con ella.
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

Uint8List utf16le(String text) {
  final out = ByteData(text.length * 2);
  for (var i = 0; i < text.length; i++) {
    out.setUint16(i * 2, text.codeUnitAt(i), Endian.little);
  }
  return out.buffer.asUint8List();
}

/// MD4 (RFC 1320): solo lo usa NTLM para la clave de Windows; `package:crypto` ya no lo trae.
Uint8List md4(List<int> message) {
  final length = message.length;
  final padded = Uint8List(((length + 8) ~/ 64 + 1) * 64)..setAll(0, message);
  padded[length] = 0x80;
  final data = ByteData.sublistView(padded)..setUint32(padded.length - 8, length * 8, Endian.little);
  var a = 0x67452301, b = 0xefcdab89, c = 0x98badcfe, d = 0x10325476;
  int rotate(int x, int n) {
    x &= 0xffffffff;
    return ((x << n) | (x >> (32 - n))) & 0xffffffff;
  }

  for (var block = 0; block < padded.length; block += 64) {
    final x = [for (var i = 0; i < 16; i++) data.getUint32(block + i * 4, Endian.little)];
    final (aa, bb, cc, dd) = (a, b, c, d);
    void round(int Function(int, int, int) f, int add, List<int> order, List<int> shifts) {
      for (var i = 0; i < 16; i++) {
        final t = rotate(a + f(b, c, d) + x[order[i]] + add, shifts[i % 4]);
        (a, b, c, d) = (d, t, b, c);
      }
    }

    round((x, y, z) => (x & y) | (~x & z), 0, List.generate(16, (i) => i), const [3, 7, 11, 19]);
    round((x, y, z) => (x & y) | (x & z) | (y & z), 0x5a827999, const [0, 4, 8, 12, 1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15],
        const [3, 5, 9, 13]);
    round((x, y, z) => x ^ y ^ z, 0x6ed9eba1, const [0, 8, 4, 12, 2, 10, 6, 14, 1, 9, 5, 13, 3, 11, 7, 15], const [3, 9, 11, 15]);
    a = (a + aa) & 0xffffffff;
    b = (b + bb) & 0xffffffff;
    c = (c + cc) & 0xffffffff;
    d = (d + dd) & 0xffffffff;
  }
  final out = ByteData(16);
  for (final (i, v) in [a, b, c, d].indexed) {
    out.setUint32(i * 4, v, Endian.little);
  }
  return out.buffer.asUint8List();
}

Uint8List _hmacMd5(List<int> key, List<int> data) => Uint8List.fromList(Hmac(md5, key).convert(data).bytes);

/// La clave de la persona en NTLMv2 (NTOWFv2).
Uint8List ntlmV2Key(String user, String domain, String password) =>
    _hmacMd5(md4(utf16le(password)), utf16le(user.toUpperCase() + domain));

const _signature = [0x4e, 0x54, 0x4c, 0x4d, 0x53, 0x53, 0x50, 0]; // «NTLMSSP» y un cero

// Unicode, pedir destino, firmar, NTLM, firmar siempre, sesión extendida, datos del destino, 128 y 56 bits.
const _flags = 0x1 | 0x4 | 0x10 | 0x200 | 0x8000 | 0x80000 | 0x800000 | 0x20000000 | 0x80000000;

/// El primer mensaje: «quiero entrar con NTLM».
Uint8List ntlmNegotiate() {
  final out = ByteData(32);
  out.buffer.asUint8List().setAll(0, _signature);
  out
    ..setUint32(8, 1, Endian.little)
    ..setUint32(12, _flags, Endian.little);
  return out.buffer.asUint8List();
}

/// La respuesta al desafío del servidor ([challenge], el mensaje NTLM tipo 2) y la clave de la sesión (para firmar).
({Uint8List message, Uint8List sessionKey}) ntlmAuthenticate(
  Uint8List challenge, {
  required String user,
  required String domain,
  required String password,
  Uint8List? clientChallenge,
  int? fileTime,
}) {
  final data = ByteData.sublistView(challenge);
  if (challenge.length < 32 || data.getUint32(8, Endian.little) != 2) throw const FormatException('NTLM');
  final serverChallenge = Uint8List.sublistView(challenge, 24, 32);
  var targetInfo = Uint8List(0);
  if (challenge.length >= 48) {
    final length = data.getUint16(40, Endian.little), offset = data.getUint32(44, Endian.little);
    if (offset + length <= challenge.length) targetInfo = Uint8List.sublistView(challenge, offset, offset + length);
  }
  // La hora del servidor, si la manda (AvId 7): con el reloj del equipo corrido, la propia sería rechazada.
  Uint8List? serverTime;
  final info = ByteData.sublistView(targetInfo);
  for (var i = 0; i + 4 <= targetInfo.length;) {
    final id = info.getUint16(i, Endian.little), length = info.getUint16(i + 2, Endian.little);
    if (id == 0 || i + 4 + length > targetInfo.length) break;
    if (id == 7 && length == 8) serverTime = Uint8List.sublistView(targetInfo, i + 4, i + 12);
    i += 4 + length;
  }
  final random = Random.secure();
  final nonce = clientChallenge ?? Uint8List.fromList([for (var i = 0; i < 8; i++) random.nextInt(256)]);
  final time = serverTime ??
      (ByteData(8)..setInt64(
              0, fileTime ?? DateTime.now().microsecondsSinceEpoch * 10 + 116444736000000000, Endian.little))
          .buffer
          .asUint8List();
  final key = ntlmV2Key(user, domain, password);
  final temp = (BytesBuilder()
        ..add([1, 1, 0, 0, 0, 0, 0, 0])
        ..add(time)
        ..add(nonce)
        ..add([0, 0, 0, 0])
        ..add(targetInfo)
        ..add([0, 0, 0, 0]))
      .takeBytes();
  final proof = _hmacMd5(key, [...serverChallenge, ...temp]);
  final nt = [...proof, ...temp];
  final lm = serverTime != null ? Uint8List(24) : [..._hmacMd5(key, [...serverChallenge, ...nonce]), ...nonce];

  const header = 64;
  final fields = [lm, nt, utf16le(domain), utf16le(user), utf16le('KIJI'), const <int>[]];
  final body = BytesBuilder();
  final head = ByteData(header);
  head.buffer.asUint8List().setAll(0, _signature);
  head.setUint32(8, 3, Endian.little);
  for (final (i, field) in fields.indexed) {
    head
      ..setUint16(12 + i * 8, field.length, Endian.little)
      ..setUint16(14 + i * 8, field.length, Endian.little)
      ..setUint32(16 + i * 8, header + body.length, Endian.little);
    body.add(field);
  }
  head.setUint32(60, _flags & (data.getUint32(20, Endian.little) | 0x80000000), Endian.little);
  return (
    message: Uint8List.fromList([...head.buffer.asUint8List(), ...body.takeBytes()]),
    sessionKey: _hmacMd5(key, proof),
  );
}

/// El mensaje NTLM que viene adentro de la respuesta SPNEGO del servidor.
Uint8List findNtlm(Uint8List blob) {
  for (var i = 0; i + _signature.length <= blob.length; i++) {
    var same = true;
    for (var j = 0; j < _signature.length && same; j++) {
      same = blob[i + j] == _signature[j];
    }
    if (same) return Uint8List.sublistView(blob, i);
  }
  throw const FormatException('NTLM');
}

List<int> _der(int tag, List<int> content) {
  final n = content.length;
  return [
    tag,
    if (n < 0x80) n else if (n < 0x100) ...[0x81, n] else ...[0x82, n >> 8, n & 0xff],
    ...content,
  ];
}

const _spnegoOid = [0x06, 0x06, 0x2b, 0x06, 0x01, 0x05, 0x05, 0x02];
const _ntlmOid = [0x06, 0x0a, 0x2b, 0x06, 0x01, 0x04, 0x01, 0x82, 0x37, 0x02, 0x02, 0x0a];

/// SPNEGO: el primer pedido (NegTokenInit) con NTLM como única opción.
Uint8List spnegoInit(List<int> token) => Uint8List.fromList(
  _der(0x60, [
    ..._spnegoOid,
    ..._der(0xa0, _der(0x30, [..._der(0xa0, _der(0x30, _ntlmOid)), ..._der(0xa2, _der(0x04, token))])),
  ]),
);

/// SPNEGO: la respuesta (NegTokenResp).
Uint8List spnegoResponse(List<int> token) =>
    Uint8List.fromList(_der(0xa1, _der(0x30, _der(0xa2, _der(0x04, token)))));

