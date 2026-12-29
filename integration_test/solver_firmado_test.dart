// Solver firmado en la app real, en Windows y en un emulador:
//   flutter test integration_test/solver_firmado_test.dart -d windows
//   dart run tool/qa_android.dart integracion --solo solver_firmado
// Un servidor local hace de GitHub con `solver/solver.json` y su firma. Kiji tiene que bajarlo, comprobar la
// firma con la llave pública incluida, usarlo para descifrar (WEB_REMIX, TVHTML5_SIMPLY) y rechazar uno
// manipulado (sigue con el incluido). Sin cuenta, sin cookies.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kiji_player/features/yt_music/data/player_script.dart';
import 'package:kiji_player/features/yt_music/data/solver_keys.dart';
import 'package:kiji_player/features/yt_music/data/solver_updates.dart';
import 'package:kiji_player/features/yt_music/data/webview_ejs_solver.dart';
import 'package:kiji_player/features/yt_music/data/yt_clients.dart';
import 'package:kiji_player/features/yt_music/data/ytm_client.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'support/qa_env.dart';

/// Sirve [files] (nombre → bytes) en 127.0.0.1 y cuenta los pedidos.
Future<(HttpServer, List<String>)> _serve(Map<String, List<int>> files) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final asked = <String>[];
  server.listen((request) {
    final name = request.uri.pathSegments.last;
    asked.add(name);
    final body = files[name];
    request.response.statusCode = body == null ? 404 : 200;
    if (body != null) request.response.add(body);
    request.response.close();
  });
  return (server, asked);
}

/// Dio de Kiji, con los pedidos a GitHub desviados al servidor local.
Dio _dio(HttpServer server) => Dio()
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final url = options.uri.toString();
        expect(url, startsWith(SolverUpdates.baseUrl), reason: 'solo pide al repo oficial');
        expect(options.headers.keys.map((k) => k.toLowerCase()), isNot(contains('cookie')));
        handler.next(
          options.copyWith(path: url.replaceFirst(SolverUpdates.baseUrl, 'http://127.0.0.1:${server.port}/solver/')),
        );
      },
    ),
  );

/// Carpetas temporales: ninguna prueba toca los datos de la Kiji instalada en esta PC.
class _TempPaths extends PathProviderPlatform {
  final Directory dir = Directory.systemTemp.createTempSync('kiji_prueba_');
  String _sub(String name) => (Directory('${dir.path}/$name')..createSync(recursive: true)).path;
  @override
  Future<String?> getApplicationSupportPath() async => _sub('support');
  @override
  Future<String?> getApplicationDocumentsPath() async => _sub('documents');
  @override
  Future<String?> getApplicationCachePath() async => _sub('cache');
  @override
  Future<String?> getTemporaryPath() async => _sub('tmp');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _TempPaths();

  testWidgets('Kiji baja el solver firmado, lo usa y rechaza uno manipulado', (tester) async {
    expect(solverPublicKeys, isNotEmpty, reason: 'la llave pública tiene que estar en la app');
    final repo = qaEnv['QA_REPO'] ?? Directory.current.path;
    final json = File(p.join(repo, 'solver', 'solver.json')).readAsBytesSync();
    final sig = File(p.join(repo, 'solver', 'solver.json.sig')).readAsBytesSync();

    await tester.runAsync(() async {
      final temp = await getTemporaryDirectory();
      final base = Directory(p.join(temp.path, 'kiji_solver_firmado_${DateTime.now().millisecondsSinceEpoch}'))
        ..createSync(recursive: true);

      // 1. El firmado: se baja, se acepta y se usa.
      final (server, asked) = await _serve({'solver.json': json, 'solver.json.sig': sig});
      final updates = SolverUpdates(dio: _dio(server), directory: () async => base);
      expect(await updates.refresh(force: true), isTrue, reason: 'firma válida: se guarda');
      final used = await updates.current();
      debugPrint('=== PRUEBA: solver en uso: ${used.tag} (pedidos: $asked) ===');
      expect(used.remote, isTrue);
      expect(used.serial, 2);

      final client = YtMusicClient(
        solver: WebViewEjsSolver(directory: () async => base, updates: updates),
        playerScripts: PlayerScriptSource(directory: () async => base),
      );
      final forms = {for (final c in ytPlayerClients) c.label: c};
      var solved = 0;
      for (final label in ['WEB_REMIX', 'TVHTML5_SIMPLY']) {
        final attempt = await client.tryClient('BSTsnWoslP4', forms[label]!);
        debugPrint('=== PRUEBA: $label con el solver bajado: ${attempt.url != null ? 'audio OK' : attempt.reason} ===');
        if (attempt.url != null) solved++;
      }
      expect(solved, greaterThan(0), reason: 'el solver bajado descifra');
      final cache = base.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('-r2.ejs.js'));
      debugPrint('=== PRUEBA: preprocesado con el solver bajado: ${cache.length} archivo(s) ===');
      expect(cache, isNotEmpty, reason: 'el reproductor se preparó con el solver de serie 2');
      await server.close(force: true);

      // 2. Manipulado (un byte cambiado en el código): se descarta y sigue el incluido.
      final other = Directory(p.join(base.path, 'otro'))..createSync();
      final tampered = List<int>.of(json);
      final at = tampered.length ~/ 2;
      tampered[at] = tampered[at] == 0x61 ? 0x62 : 0x61;
      final (bad, _) = await _serve({'solver.json': tampered, 'solver.json.sig': sig});
      final rejecting = SolverUpdates(dio: _dio(bad), directory: () async => other);
      expect(await rejecting.refresh(force: true), isFalse, reason: 'firma que no cuadra: no se guarda');
      final fallback = await rejecting.current();
      debugPrint('=== PRUEBA: con el manipulado se usa: ${fallback.tag} ===');
      expect(fallback.remote, isFalse);
      expect(Directory(p.join(other.path, 'solver_remote')).existsSync() &&
          File(p.join(other.path, 'solver_remote', 'solver.json')).existsSync(), isFalse);
      await bad.close(force: true);

      // 3. Con el interruptor apagado no se pide nada ni se usa el bajado.
      final (quiet, quietAsked) = await _serve({'solver.json': json, 'solver.json.sig': sig});
      final off = SolverUpdates(dio: _dio(quiet), directory: () async => base)..enabled = false;
      expect(await off.refresh(force: true), isFalse);
      expect((await off.current()).remote, isFalse);
      expect(quietAsked, isEmpty, reason: 'apagado: ningún pedido');
      await quiet.close(force: true);
    });
  }, timeout: const Timeout(Duration(minutes: 10)));
}
