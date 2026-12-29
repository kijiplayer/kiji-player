// l10n-ignore-file: mensajes internos y del registro (no se muestran).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../providers/local_library_provider.dart';
import '../../../utils/json_file.dart';
import '../../../utils/secret_store.dart';
import '../../favorites/favorites.dart';
import '../../listening_stats/listening_stats.dart';
import '../../playlists/playlists_provider.dart';
import '../../settings/data/settings_store.dart';
import '../../streaks/streaks.dart';
import '../domain/sync_merge.dart';
import '../domain/sync_protocol.dart';

/// El otro equipo emparejado.
@immutable
class SyncPeer {
  const SyncPeer({required this.id, required this.name, this.host, this.port});

  final String id;
  final String name;

  /// Solo en el teléfono: dónde está la PC.
  final String? host;
  final int? port;

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'host': ?host, 'port': ?port};

  static SyncPeer? fromJson(Object? json) {
    if (json is! Map || json['id'] is! String || json['name'] is! String) return null;
    final host = json['host'];
    if (host is String && !isLanAddress(InternetAddress.tryParse(host) ?? InternetAddress.anyIPv4)) return null;
    return SyncPeer(
      id: json['id'] as String,
      name: json['name'] as String,
      host: host is String ? host : null,
      port: json['port'] is int ? json['port'] as int : null,
    );
  }
}

enum SyncRole {
  /// La PC: escucha y muestra el QR.
  host,

  /// El teléfono: lee el QR y se conecta.
  phone,
}

enum SyncStatus { idle, working, done, failed }

@immutable
class PhoneSyncState {
  const PhoneSyncState({
    this.loaded = false,
    this.enabled = false,
    this.deviceId = '',
    this.deviceName = '',
    this.peer,
    this.groups = const {},
    this.stamps = const {},
    this.lastSync,
    this.lastChanges = 0,
    this.offer,
    this.status = SyncStatus.idle,
    this.noNetwork = false,
  });

  final bool loaded;

  /// PC: escuchando en la red local. Teléfono: sincroniza solo al abrir Kiji.
  final bool enabled;
  final String deviceId;
  final String deviceName;
  final SyncPeer? peer;

  /// Grupos de ajustes elegidos para sincronizar (ver [syncSettingGroups]). Ninguno de fábrica.
  final Set<String> groups;

  /// Grupo → cuándo se cambió en este equipo (o el que llegó, si vino del otro).
  final Map<String, int> stamps;
  final DateTime? lastSync;

  /// Cuántas cosas cambiaron acá en la última sincronización.
  final int lastChanges;

  /// PC encendida: lo que va en el QR.
  final SyncPairing? offer;
  final SyncStatus status;

  /// PC encendida pero sin una dirección de la red local (sin Wi-Fi ni cable).
  final bool noNetwork;

  bool get paired => peer != null;

  PhoneSyncState copyWith({
    bool? loaded,
    bool? enabled,
    String? deviceId,
    String? deviceName,
    SyncPeer? Function()? peer,
    Set<String>? groups,
    Map<String, int>? stamps,
    DateTime? Function()? lastSync,
    int? lastChanges,
    SyncPairing? Function()? offer,
    SyncStatus? status,
    bool? noNetwork,
  }) => PhoneSyncState(
    loaded: loaded ?? this.loaded,
    enabled: enabled ?? this.enabled,
    deviceId: deviceId ?? this.deviceId,
    deviceName: deviceName ?? this.deviceName,
    peer: peer == null ? this.peer : peer(),
    groups: groups ?? this.groups,
    stamps: stamps ?? this.stamps,
    lastSync: lastSync == null ? this.lastSync : lastSync(),
    lastChanges: lastChanges ?? this.lastChanges,
    offer: offer == null ? this.offer : offer(),
    status: status ?? this.status,
    noNetwork: noNetwork ?? this.noNetwork,
  );

  Map<String, Object?> toJson() => {
    'version': 1,
    'enabled': enabled,
    'deviceId': deviceId,
    'deviceName': deviceName,
    'peer': peer?.toJson(),
    'groups': groups.toList()..sort(),
    'stamps': stamps,
    'lastSync': lastSync?.millisecondsSinceEpoch,
    'lastChanges': lastChanges,
  };
}

/// Dónde se guarda y con qué secretos: lo cambian las pruebas.
class PhoneSyncConfig {
  const PhoneSyncConfig({required this.role, this.directory, this.secrets, this.port = defaultSyncPort, this.bindLoopback = false});

  final SyncRole role;
  final Future<Directory> Function()? directory;
  final SecretStore? secrets;
  final int port;

  /// Pruebas: escuchar solo en el propio equipo.
  final bool bindLoopback;
}

final phoneSyncConfigProvider = Provider<PhoneSyncConfig>(
  (ref) => PhoneSyncConfig(role: Platform.isAndroid || Platform.isIOS ? SyncRole.phone : SyncRole.host),
);

final phoneSyncProvider = NotifierProvider<PhoneSyncNotifier, PhoneSyncState>(PhoneSyncNotifier.new);

/// Con la PC apagada, sincronizar solo cada vez que se vuelve a Kiji es insistir en vano: 1, 5, 15 y 60 minutos entre
/// intentos. «Sincronizar ahora» no espera nunca.
class SyncBackoff {
  SyncBackoff({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const waits = [Duration(minutes: 1), Duration(minutes: 5), Duration(minutes: 15), Duration(hours: 1)];
  final DateTime Function() _now;
  int _failures = 0;
  DateTime? _until;

  bool get ready => _until == null || !_now().isBefore(_until!);

  /// No se pudo: cuánto falta para el próximo intento.
  Duration failed() {
    final wait = waits[_failures < waits.length ? _failures : waits.length - 1];
    _failures++;
    _until = _now().add(wait);
    return wait;
  }

  void reset() {
    _failures = 0;
    _until = null;
  }
}

/// La sincronización teléfono–PC (1.0). Ver `sync_protocol.dart` y `sync_merge.dart`.
class PhoneSyncNotifier extends Notifier<PhoneSyncState> {
  static const _secretName = 'phone_sync_secret';

  final _backoff = SyncBackoff();
  late PhoneSyncConfig _config;
  late SecretStore _secrets;
  JsonFile? _file;
  ServerSocket? _server;
  SyncCipher? _cipher;
  bool _applying = false;
  final _ready = Completer<void>();

  /// Termina cuando se leyó lo guardado.
  Future<void> get ready => _ready.future;

  @override
  PhoneSyncState build() {
    _config = ref.watch(phoneSyncConfigProvider);
    _secrets = _config.secrets ?? createSecretStore();
    ref.onDispose(() {
      unawaited(_server?.close());
      _server = null;
    });
    // Los ajustes elegidos: cuándo cambió cada grupo en este equipo.
    for (final group in syncSettingGroups.keys) {
      ref.listen(settingsProvider.select((s) => jsonEncode(settingsGroup(s, group))), (before, after) {
        if (_applying || before == after || !state.loaded) return;
        state = state.copyWith(stamps: {...state.stamps, group: DateTime.now().millisecondsSinceEpoch});
        unawaited(_save());
      });
    }
    unawaited(Future.microtask(_load));
    return const PhoneSyncState();
  }

  bool get isHost => _config.role == SyncRole.host;

  Future<JsonFile> _jsonFile() async => _file ??= JsonFile(
    p.join((await (_config.directory ?? getApplicationSupportDirectory)()).path, 'phone_sync.json'),
    logTag: 'SINCRONIZAR',
  );

  Future<void> _load() async {
    try {
      final json = await (await _jsonFile()).read();
      // Los ajustes primero: que al leerse no parezcan cambiados ahora.
      await ref.read(settingsProvider.notifier).loaded;
      await Future<void>.delayed(Duration.zero);
      final map = json is Map ? json : const {};
      final r = Random.secure();
      final id = map['deviceId'] is String && (map['deviceId'] as String).length >= 8
          ? map['deviceId'] as String
          : base64Url.encode(List<int>.generate(12, (_) => r.nextInt(256))).replaceAll('=', '');
      state = state.copyWith(
        loaded: true,
        enabled: map['enabled'] == true,
        deviceId: id,
        deviceName: map['deviceName'] is String ? map['deviceName'] as String : '',
        peer: () => SyncPeer.fromJson(map['peer']),
        groups: {
          for (final g in map['groups'] as List? ?? const [])
            if (syncSettingGroups.containsKey(g)) g as String,
        },
        stamps: {
          for (final e in (map['stamps'] as Map? ?? const {}).entries)
            if (e.value is int) '${e.key}': e.value as int,
        },
        lastSync: () => map['lastSync'] is int ? DateTime.fromMillisecondsSinceEpoch(map['lastSync'] as int) : null,
        lastChanges: map['lastChanges'] is int ? map['lastChanges'] as int : 0,
      );
      final secret = await _secrets.read(_secretName);
      if (secret != null) _cipher = await SyncCipher.fromSecret(base64Url.decode(base64Url.normalize(secret)));
      if (map['deviceId'] != id) await _save();
      if (isHost && state.enabled) await _startServer();
    } catch (error) {
      debugPrint('=== SINCRONIZAR: no se pudo leer lo guardado: $error ===');
      state = state.copyWith(loaded: true);
    } finally {
      if (!_ready.isCompleted) _ready.complete();
    }
  }

  Future<void> _save() async {
    try {
      await (await _jsonFile()).write(state.toJson());
    } catch (error) {
      debugPrint('=== SINCRONIZAR: no se pudo guardar: $error ===');
    }
  }

  Future<void> rename(String name) async {
    state = state.copyWith(deviceName: name.trim().substring(0, min(name.trim().length, 40)));
    await _save();
    if (_server != null) await _restartOffer();
  }

  Future<void> setGroup(String group, bool on) async {
    if (!syncSettingGroups.containsKey(group)) return;
    state = state.copyWith(groups: on ? {...state.groups, group} : ({...state.groups}..remove(group)));
    await _save();
  }

  // ---------- PC ----------

  /// Prende o apaga la PC en la red local.
  Future<void> setEnabled(bool on) async {
    await ready;
    state = state.copyWith(enabled: on);
    await _save();
    if (!isHost) {
      if (on && state.paired) unawaited(syncNow());
      return;
    }
    if (on) {
      await _startServer();
    } else {
      await _server?.close();
      _server = null;
      state = state.copyWith(offer: () => null, status: SyncStatus.idle);
      debugPrint('=== SINCRONIZAR: la PC dejó de escuchar ===');
    }
  }

  /// La primera dirección IPv4 de la red local de este equipo (null sin Wi-Fi ni cable).
  static Future<String?> lanAddress() async {
    try {
      final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
      return pickLanAddress([
        for (final i in interfaces)
          for (final a in i.addresses) (i.name, a),
      ]);
    } catch (error) {
      debugPrint('=== SINCRONIZAR: no se pudo ver la red: ${error.runtimeType} ===');
    }
    return null;
  }

  /// La PC pudo cambiar de red desde que se prendió: el QR, con la dirección de ahora.
  Future<void> refreshOffer() async {
    await ready;
    if (!isHost || !state.enabled) return;
    if (_server == null) return _startServer();
    final host = _config.bindLoopback ? '127.0.0.1' : await lanAddress();
    if (host == null) {
      state = state.copyWith(noNetwork: true, offer: () => null);
    } else {
      await _restartOffer(host: host);
    }
  }

  Future<List<int>> _secret({bool fresh = false}) async {
    final saved = fresh ? null : await _secrets.read(_secretName);
    if (saved != null) return base64Url.decode(base64Url.normalize(saved));
    final secret = SyncPairing.create(host: '127.0.0.1', port: 1).secret;
    await _secrets.write(_secretName, base64Url.encode(secret));
    _cipher = await SyncCipher.fromSecret(secret);
    return secret;
  }

  Future<void> _startServer() async {
    if (_server != null) return _restartOffer();
    final host = _config.bindLoopback ? '127.0.0.1' : await lanAddress();
    if (host == null) {
      state = state.copyWith(noNetwork: true, offer: () => null);
      debugPrint('=== SINCRONIZAR: sin red local ===');
      return;
    }
    try {
      final address = _config.bindLoopback ? InternetAddress.loopbackIPv4 : InternetAddress.anyIPv4;
      try {
        _server = await ServerSocket.bind(address, _config.port);
      } on SocketException {
        _server = await ServerSocket.bind(address, 0);
      }
      _server!.listen(_serve, onError: (Object e) => debugPrint('=== SINCRONIZAR: error al escuchar: $e ==='));
      debugPrint('=== SINCRONIZAR: la PC escucha en la red local (puerto ${_server!.port}) ===');
      await _restartOffer(host: host);
    } catch (error) {
      debugPrint('=== SINCRONIZAR: no se pudo escuchar: $error ===');
      state = state.copyWith(status: SyncStatus.failed);
    }
  }

  Future<void> _restartOffer({String? host}) async {
    final server = _server;
    if (server == null) return;
    final ip = host ?? state.offer?.host ?? (_config.bindLoopback ? '127.0.0.1' : await lanAddress());
    if (ip == null) return;
    final secret = await _secret();
    _cipher ??= await SyncCipher.fromSecret(secret);
    state = state.copyWith(
      noNetwork: false,
      offer: () => SyncPairing(host: ip, port: server.port, secret: secret, name: _nameOrDefault),
    );
  }

  String get _nameOrDefault => state.deviceName.isNotEmpty ? state.deviceName : (isHost ? 'Kiji (PC)' : 'Kiji (teléfono)');

  Future<void> _serve(Socket socket) async {
    // Solo la red local: cualquier otra dirección se corta sin responder.
    if (!isLanAddress(socket.remoteAddress)) {
      debugPrint('=== SINCRONIZAR: conexión de fuera de la red local, cortada ===');
      socket.destroy();
      return;
    }
    try {
      final cipher = _cipher;
      if (cipher == null) throw const SyncRejected('sin clave');
      final message = await cipher.open(await readSyncFrame(socket));
      final reply = await _handle(message);
      writeSyncFrame(socket, await cipher.seal(reply.$1, state.deviceId, reply.$2));
      await socket.flush();
    } on SyncRejected catch (e) {
      debugPrint('=== SINCRONIZAR: mensaje rechazado (${e.reason}) ===');
    } catch (error) {
      debugPrint('=== SINCRONIZAR: error con el teléfono: $error ===');
    } finally {
      await socket.close();
    }
  }

  Future<(String, Map<String, Object?>)> _handle(SyncMessage message) async {
    final name = message.body['name'];
    switch (message.kind) {
      case 'hello':
        state = state.copyWith(peer: () => SyncPeer(id: message.from, name: name is String && name.isNotEmpty ? name : 'Kiji'));
        await _save();
        debugPrint('=== SINCRONIZAR: emparejada con un teléfono ===');
        return ('hello', {'name': _nameOrDefault});
      case 'sync':
        if (state.peer?.id != message.from) {
          state = state.copyWith(peer: () => SyncPeer(id: message.from, name: name is String && name.isNotEmpty ? name : 'Kiji'));
        }
        state = state.copyWith(status: SyncStatus.working);
        await _dataLoaded();
        final changes = await _apply(SyncSnapshot.fromJson(Map<String, Object?>.from(message.body['data'] as Map? ?? const {})));
        state = state.copyWith(status: SyncStatus.done, lastSync: DateTime.now, lastChanges: changes);
        await _save();
        return ('sync', {'name': _nameOrDefault, 'data': _snapshot().toJson()});
      case 'bye':
        await _forget(rotate: true);
        return ('bye', const <String, Object?>{});
      default:
        throw const SyncRejected('tipo');
    }
  }

  // ---------- Teléfono ----------

  /// Lee el QR o el código de la PC y se empareja (y sincroniza enseguida). false si no se pudo.
  Future<bool> pairWith(SyncPairing pairing) async {
    await ready;
    final cipher = await SyncCipher.fromSecret(pairing.secret);
    try {
      final reply = await _exchange(pairing.host, pairing.port, cipher, 'hello', {'name': _nameOrDefault});
      if (reply.kind != 'hello') return false;
      await _secrets.write(_secretName, base64Url.encode(pairing.secret));
      _cipher = cipher;
      final pcName = reply.body['name'];
      state = state.copyWith(
        enabled: true,
        peer: () => SyncPeer(
          id: reply.from,
          name: pcName is String && pcName.isNotEmpty ? pcName : (pairing.name ?? 'Kiji'),
          host: pairing.host,
          port: pairing.port,
        ),
      );
      await _save();
      debugPrint('=== SINCRONIZAR: emparejado con la PC ===');
      await syncNow();
      return true;
    } catch (error) {
      debugPrint('=== SINCRONIZAR: no se pudo emparejar: $error ===');
      return false;
    }
  }

  /// Sincroniza ahora con la PC. Devuelve cuántas cosas cambiaron acá (null si no se pudo). Con [search] (lo pidió la
  /// persona), si la PC no está donde estaba se la busca en la red de la casa.
  Future<int?> syncNow({bool search = false, bool auto = false}) async {
    await ready;
    if (auto && !_backoff.ready) return null;
    final peer = state.peer, cipher = _cipher;
    if (isHost || peer?.host == null || peer?.port == null || cipher == null) return null;
    state = state.copyWith(status: SyncStatus.working);
    try {
      await _dataLoaded();
      final body = {'name': _nameOrDefault, 'data': _snapshot().toJson()};
      SyncMessage reply;
      try {
        reply = await _exchange(peer!.host!, peer.port!, cipher, 'sync', body, attempts: search ? 1 : 3, quiet: auto);
      } on SocketException {
        if (!search) rethrow;
        final host = await _findPeer(peer!, cipher);
        if (host != null && host != peer.host) {
          state = state.copyWith(peer: () => SyncPeer(id: peer.id, name: peer.name, host: host, port: peer.port));
          await _save();
        }
        reply = await _exchange(host ?? peer.host!, peer.port!, cipher, 'sync', body, attempts: 2);
      }
      if (reply.kind != 'sync' || reply.from != peer.id) throw const SyncRejected('otra PC');
      final changes = await _apply(SyncSnapshot.fromJson(Map<String, Object?>.from(reply.body['data'] as Map? ?? const {})));
      state = state.copyWith(status: SyncStatus.done, lastSync: DateTime.now, lastChanges: changes);
      await _save();
      _backoff.reset();
      debugPrint('=== SINCRONIZAR: listo, $changes cambios ===');
      return changes;
    } catch (error) {
      // La PC apagada es lo normal, no un error: un solo aviso, y cada vez se intenta menos seguido.
      final wait = _backoff.failed();
      debugPrint(
        error is SocketException
            ? '=== SINCRONIZAR: la PC no está a la vista; sola se intenta otra vez en ${wait.inMinutes} min ==='
            : '=== SINCRONIZAR: no se pudo sincronizar: $error ===',
      );
      state = state.copyWith(status: SyncStatus.failed);
      return null;
    }
  }

  Future<SyncMessage> _exchange(
    String host,
    int port,
    SyncCipher cipher,
    String kind,
    Map<String, Object?> body, {
    int attempts = 3,
    bool quiet = false,
    Duration timeout = const Duration(seconds: 60),
    Duration connectTimeout = const Duration(seconds: 4),
  }) async {
    final address = InternetAddress.tryParse(host);
    // Nunca fuera de la red local (ni un nombre de dominio).
    if (address == null || !isLanAddress(address)) throw const SyncRejected('fuera de la red local');
    final socket = await _connect(address, port, attempts: attempts, timeout: connectTimeout, quiet: quiet);
    try {
      writeSyncFrame(socket, await cipher.seal(kind, state.deviceId, body));
      await socket.flush();
      return await cipher.open(await readSyncFrame(socket, timeout: timeout));
    } finally {
      socket.destroy();
    }
  }

  /// El router puede darle otra dirección a la PC: se la busca en la misma red Wi‑Fi y el mismo puerto. Va un saludo
  /// cifrado, que solo puede leer y contestar la PC emparejada. Devuelve su dirección, o null.
  Future<String?> _findPeer(SyncPeer peer, SyncCipher cipher) async {
    final own = _config.bindLoopback ? const ['127.0.0.200'] : await _wifiAddresses();
    final hosts = neighbourAddresses(own).iterator;
    String? found;
    var tried = 0;
    final misses = <String, int>{};
    Future<void> look() async {
      while (found == null && hosts.moveNext()) {
        final host = hosts.current;
        tried++;
        try {
          final reply = await _exchange(
            host,
            peer.port!,
            cipher,
            'hello',
            {'name': _nameOrDefault},
            attempts: 1,
            timeout: const Duration(seconds: 5),
            connectTimeout: const Duration(milliseconds: 900),
          );
          if (reply.kind == 'hello' && reply.from == peer.id) found ??= host;
        } catch (e) {
          // Lo normal: en esa dirección no hay nadie, o no es la PC emparejada. Se cuenta por tipo y se anota abajo.
          misses.update('${e.runtimeType}', (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }

    await Future.wait([for (var i = 0; i < 48; i++) look()]);
    debugPrint('=== SINCRONIZAR: la PC no estaba en su dirección; ${found == null ? 'no apareció' : 'encontrada'} ($tried probadas; $misses) ===');
    return found;
  }

  /// Direcciones de este teléfono en redes Wi‑Fi o por cable. Nunca las de datos móviles.
  Future<List<String>> _wifiAddresses() async => [
    for (final interface in await NetworkInterface.list(type: InternetAddressType.IPv4))
      if (RegExp(r'^(wlan|swlan|ap|eth|en)\d*', caseSensitive: false).hasMatch(interface.name))
        for (final address in interface.addresses)
          if (isLanAddress(address)) address.address,
  ];

  /// Después de un rato sin hablarse, el Wi‑Fi del teléfono o de la PC puede estar dormido y perder los primeros
  /// intentos: a los pocos segundos ya responde. Se insiste antes de decir que no se pudo.
  Future<Socket> _connect(InternetAddress address, int port, {required int attempts, required Duration timeout, bool quiet = false}) async {
    for (var attempt = 1; ; attempt++) {
      try {
        return await Socket.connect(address, port, timeout: timeout);
      } on SocketException catch (error) {
        if (attempt >= attempts) rethrow;
        if (!quiet) debugPrint('=== SINCRONIZAR: la PC no respondió (intento $attempt): ${error.osError?.message ?? error.message} ===');
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
  }

  // ---------- Los dos ----------

  /// Deja de estar emparejado: se borra la clave (y la PC hace una nueva: el QR viejo ya no sirve).
  Future<void> unpair() async {
    await ready;
    final peer = state.peer, cipher = _cipher;
    if (!isHost && peer?.host != null && peer?.port != null && cipher != null) {
      try {
        await _exchange(peer!.host!, peer.port!, cipher, 'bye', const {}, attempts: 1);
      } catch (error) {
        debugPrint('=== SINCRONIZAR: la PC no se enteró del desemparejar: ${error.runtimeType} ===');
      }
    }
    await _forget(rotate: isHost);
  }

  Future<void> _forget({required bool rotate}) async {
    await _secrets.delete(_secretName);
    _cipher = null;
    state = state.copyWith(peer: () => null, lastSync: () => null, lastChanges: 0, status: SyncStatus.idle, offer: () => null);
    if (!isHost) state = state.copyWith(enabled: false);
    await _save();
    if (rotate && _server != null) {
      await _secret(fresh: true);
      await _restartOffer();
    }
    debugPrint('=== SINCRONIZAR: desemparejado ===');
  }

  /// Todo leído del disco antes de juntar: con algo a medio leer, guardar lo juntado borraría lo demás.
  Future<void> _dataLoaded() => Future.wait([
    ref.read(playlistsProvider.notifier).loaded,
    ref.read(favoritesProvider.notifier).loaded,
    ref.read(streaksProvider.notifier).loaded,
    ref.read(listeningStatsProvider.notifier).loaded,
  ]);

  SyncSnapshot _snapshot() {
    final settings = ref.read(settingsProvider);
    return SyncSnapshot(
      playlists: ref.read(playlistsProvider).where((pl) => pl.yt == null).toList(),
      favorites: ref.read(favoritesProvider).values.toList(),
      streaks: ref.read(streaksProvider),
      stats: ref.read(listeningStatsProvider),
      settings: {
        for (final group in state.groups)
          group: (DateTime.fromMillisecondsSinceEpoch(state.stamps[group] ?? 0), settingsGroup(settings, group)),
      },
    );
  }

  /// Junta lo que llegó con lo de acá. Devuelve cuántas cosas cambiaron.
  Future<int> _apply(SyncSnapshot received) async {
    var changes = 0;
    final incoming = received.hasDeviceFiles
        ? received.adaptedTo(await ref.read(localTracksProvider.future))
        : received;
    final (playlists, changedPlaylists) = mergePlaylists(ref.read(playlistsProvider), incoming.playlists);
    if (changedPlaylists > 0) {
      ref.read(playlistsProvider.notifier).replaceFromSync(playlists);
      changes += changedPlaylists;
    }
    final missing = missingFavorites(ref.read(favoritesProvider), incoming.favorites);
    if (missing.isNotEmpty) changes += ref.read(favoritesProvider.notifier).addAll(missing).length;
    final streaks = ref.read(streaksProvider);
    final mergedStreaks = mergeStreaks(streaks, incoming.streaks);
    if (mergedStreaks.days.length != streaks.days.length || mergedStreaks.best != streaks.best) {
      ref.read(streaksProvider.notifier).replaceFromSync(mergedStreaks);
      changes++;
    }
    final stats = ref.read(listeningStatsProvider);
    final mergedStats = mergeStats(stats, incoming.stats);
    if (jsonEncode(mergedStats.toJson()) != jsonEncode(stats.toJson())) {
      ref.read(listeningStatsProvider.notifier).replaceFromSync(mergedStats);
      changes++;
    }
    // Ajustes: solo los grupos elegidos acá, y solo si los del otro son más nuevos.
    for (final group in state.groups) {
      final remote = incoming.settings[group];
      if (remote == null || remote.$1.millisecondsSinceEpoch <= (state.stamps[group] ?? 0)) continue;
      _applying = true;
      try {
        await ref.read(settingsProvider.notifier).update((s) => applySettingsGroup(s, group, remote.$2));
        state = state.copyWith(stamps: {...state.stamps, group: remote.$1.millisecondsSinceEpoch});
        changes++;
      } finally {
        // Después de que el listener vea el cambio.
        await Future<void>.delayed(Duration.zero);
        _applying = false;
      }
    }
    return changes;
  }
}

/// De las direcciones de este equipo, la de la red de la casa: las redes virtuales (WSL, Hyper-V,
/// VirtualBox, VPN) también son privadas, pero el teléfono no llega a ellas.
String? pickLanAddress(List<(String, InternetAddress)> addresses) {
  final virtual = RegExp(r'vethernet|virtual|vmware|vbox|wsl|docker|hyper-v|tailscale|zerotier|tun|tap|vpn', caseSensitive: false);
  int rank((String, InternetAddress) e) {
    final ip = e.$2.address;
    return (virtual.hasMatch(e.$1) ? 10 : 0) +
        (ip.startsWith('192.168.') ? 0 : ip.startsWith('10.') ? 1 : ip.startsWith('172.') ? 2 : 5);
  }

  final lan = [
    for (final e in addresses)
      if (!e.$2.isLoopback && e.$2.type == InternetAddressType.IPv4 && isLanAddress(e.$2)) e,
  ]..sort((a, b) => rank(a).compareTo(rank(b)));
  return lan.firstOrNull?.$2.address;
}

/// Las otras direcciones de la misma red (254 por cada una de [own]), sin las propias.
Iterable<String> neighbourAddresses(List<String> own) sync* {
  for (final prefix in {for (final ip in own) ip.substring(0, ip.lastIndexOf('.') + 1)}) {
    for (var i = 1; i < 255; i++) {
      if (!own.contains('$prefix$i')) yield '$prefix$i';
    }
  }
}

/// PC: escucha al abrir Kiji si estaba prendida. Teléfono: sincroniza solo al abrir Kiji y al volver a ella (si está emparejado y prendido).
final phoneAutoSyncProvider = Provider<void>((ref) {
  final config = ref.watch(phoneSyncConfigProvider);
  if (config.role != SyncRole.phone) {
    ref.read(phoneSyncProvider);
    return;
  }
  Future<void> run() async {
    final notifier = ref.read(phoneSyncProvider.notifier);
    await notifier.ready;
    final s = ref.read(phoneSyncProvider);
    if (s.enabled && s.paired && s.status != SyncStatus.working) await notifier.syncNow(auto: true);
  }

  // Un momento después de abrir: que no compita con el arranque.
  final first = Timer(const Duration(seconds: 3), () => unawaited(run()));
  ref.onDispose(first.cancel);
  final listener = AppLifecycleListener(onResume: () => unawaited(run()));
  ref.onDispose(listener.dispose);
});
