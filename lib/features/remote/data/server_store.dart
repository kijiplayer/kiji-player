// l10n-ignore-file: nombres de archivos y de secretos (no se muestran).
//
// Los servidores y carpetas en red que agrega el usuario. La lista (sin contraseñas) va en
// `<appSupport>/remote/servers.json`; cada contraseña, cifrada aparte con el Keystore de Android o la
// DPAPI de Windows (`SecretStore`, secreto `server_<id>`). Nunca se escriben en logs.
import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../utils/json_file.dart';
import '../../../utils/secret_store.dart';
import '../domain/media_server.dart';

final remoteSecretsProvider = Provider<SecretStore>((ref) => createSecretStore());

/// Dónde se guarda la lista (se cambia en las pruebas).
final remoteFolderProvider = Provider<Future<String> Function()>(
  (ref) => () async => p.join((await getApplicationSupportDirectory()).path, 'remote'),
);

/// Un id corto, solo minúsculas y números (sirve como nombre de secreto y de archivo).
String newServerId([Random? random]) {
  final r = random ?? Random.secure();
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  return List.generate(10, (_) => chars[r.nextInt(chars.length)]).join();
}

class ServersNotifier extends Notifier<List<MediaServer>> {
  JsonFile? _file;
  final Map<String, String> _passwords = {};
  Completer<void>? _loaded;

  @override
  List<MediaServer> build() {
    unawaited(Future.microtask(ready));
    return const [];
  }

  /// Termina cuando la lista guardada ya se leyó.
  Future<void> ready() {
    final loaded = _loaded;
    if (loaded != null) return loaded.future;
    final completer = _loaded = Completer<void>();
    () async {
      try {
        final file = await _jsonFile();
        final data = await file.read();
        if (data is List) {
          state = [
            for (final item in data.whereType<Map>())
              ?_tryParse(item),
          ];
        }
      } catch (error) {
        debugPrint('=== SERVIDORES: no se pudo leer la lista (${error.runtimeType}) ===');
      } finally {
        completer.complete();
      }
    }();
    return completer.future;
  }

  MediaServer? _tryParse(Map item) {
    try {
      return MediaServer.fromJson(item.cast<String, dynamic>());
    } catch (error) {
      debugPrint('=== SERVIDORES: un servidor guardado no se pudo leer (${error.runtimeType}) ===');
      return null;
    }
  }

  Future<JsonFile> _jsonFile() async =>
      _file ??= JsonFile(p.join(await ref.read(remoteFolderProvider)(), 'servers.json'), logTag: 'SERVIDORES');

  Future<void> _save() async => (await _jsonFile()).write([for (final s in state) s.toJson()]);

  MediaServer? byId(String id) => state.where((s) => s.id == id).firstOrNull;

  /// La contraseña de [server] (o '' si no tiene). Se lee una vez del almacén cifrado.
  Future<String> password(MediaServer server) async {
    final known = _passwords[server.id];
    if (known != null) return known;
    final saved = await ref.read(remoteSecretsProvider).read(server.secretName) ?? '';
    return _passwords[server.id] = saved;
  }

  /// Agrega o reemplaza [server]. [password] null: se deja la que tenía.
  /// Devuelve false si la contraseña no se pudo guardar cifrada (vale solo mientras Kiji esté abierta).
  Future<bool> save(MediaServer server, {String? password}) async {
    await ready();
    final index = state.indexWhere((s) => s.id == server.id);
    state = [
      for (final s in state) s.id == server.id ? server : s,
      if (index < 0) server,
    ];
    await _save();
    if (password == null) return true;
    _passwords[server.id] = password;
    final secrets = ref.read(remoteSecretsProvider);
    if (password.isEmpty) {
      await secrets.delete(server.secretName);
      return true;
    }
    final saved = await secrets.write(server.secretName, password);
    if (!saved) debugPrint('=== SERVIDORES: la contraseña no se pudo guardar cifrada ===');
    return saved;
  }

  /// Quita [id] y borra su contraseña del dispositivo.
  Future<void> remove(String id) async {
    await ready();
    final server = byId(id);
    state = [for (final s in state) if (s.id != id) s];
    _passwords.remove(id);
    await _save();
    if (server != null) await ref.read(remoteSecretsProvider).delete(server.secretName);
  }
}

final serversProvider = NotifierProvider<ServersNotifier, List<MediaServer>>(ServersNotifier.new);
