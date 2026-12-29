// Solver actualizable y firmado (0.9.1): solo se usa uno bajado si su firma Ed25519 cuadra con una
// llave de la app y si es más nuevo que el incluido; si no, el incluido.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/yt_music/data/solver_updates.dart';

/// GitHub de mentira: sirve `solver.json` y su firma, y anota qué se pidió y con qué encabezados.
class _FakeGitHub implements HttpClientAdapter {
  _FakeGitHub(this.body, this.signature);

  List<int> body;
  String signature;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    if (options.path.endsWith('.sig')) return ResponseBody.fromString(signature, 200);
    return ResponseBody.fromBytes(Uint8List.fromList(body), 200, headers: {
      'etag': ['"v1"'],
    });
  }

  @override
  void close({bool force = false}) {}
}

final _filler = 'x' * 2000;

List<int> _bundle({int serial = 2, int format = 1}) =>
    utf8.encode(jsonEncode({'format': format, 'serial': serial, 'source': 'prueba', 'lib': 'L$_filler', 'core': 'C$_filler'}));

Future<String> _sign(SimpleKeyPair pair, List<int> bytes) async =>
    base64.encode((await Ed25519().sign(bytes, keyPair: pair)).bytes);

void main() {
  late SimpleKeyPair pair;
  late String publicKey;
  late Directory dir;
  var now = DateTime(2026, 12, 16, 10);

  setUp(() async {
    pair = await Ed25519().newKeyPair();
    publicKey = base64.encode((await pair.extractPublicKey()).bytes);
    dir = await Directory.systemTemp.createTemp('kiji_solver_');
    now = DateTime(2026, 12, 16, 10);
  });

  tearDown(() => dir.delete(recursive: true));

  SolverUpdates updates(_FakeGitHub github, {List<String>? keys}) => SolverUpdates(
    dio: Dio()..httpClientAdapter = github,
    directory: () async => dir,
    now: () => now,
    publicKeys: keys ?? [publicKey],
    asset: (name) async => name.endsWith('lib.js') ? 'incluido-lib' : 'incluido-core',
  );

  group('verifiedSolverBundle', () {
    test('acepta un paquete firmado con la llave de la app', () async {
      final bytes = _bundle();
      final scripts = await verifiedSolverBundle(bytes, await _sign(pair, bytes), [publicKey]);
      expect(scripts, isNotNull);
      expect(scripts!.serial, 2);
      expect(scripts.remote, isTrue);
      expect(scripts.tag, 'r2');
    });

    test('rechaza un paquete cambiado después de firmarlo', () async {
      final bytes = _bundle();
      final signature = await _sign(pair, bytes);
      final changed = List<int>.of(bytes)..[20] ^= 1;
      expect(await verifiedSolverBundle(changed, signature, [publicKey]), isNull);
    });

    test('rechaza la firma de otra llave, una firma rota y un formato desconocido', () async {
      final bytes = _bundle();
      final other = await Ed25519().newKeyPair();
      expect(await verifiedSolverBundle(bytes, await _sign(other, bytes), [publicKey]), isNull);
      expect(await verifiedSolverBundle(bytes, 'no-es-una-firma', [publicKey]), isNull);
      final future = _bundle(format: 99);
      expect(await verifiedSolverBundle(future, await _sign(pair, future), [publicKey]), isNull);
    });
  });

  group('SolverUpdates', () {
    test('sin llaves en la app nunca pregunta y usa el incluido', () async {
      final github = _FakeGitHub(_bundle(), '');
      final u = updates(github, keys: const []);
      expect(await u.refresh(), isFalse);
      expect(github.requests, isEmpty);
      expect((await u.current()).remote, isFalse);
    });

    test('baja, comprueba y usa uno nuevo firmado; el pedido no lleva nada del usuario', () async {
      final bytes = _bundle();
      final github = _FakeGitHub(bytes, await _sign(pair, bytes));
      final u = updates(github);
      expect(await u.refresh(), isTrue);
      final current = await u.current();
      expect(current.remote, isTrue);
      expect(current.lib, startsWith('L'));
      // Solo GET simples a GitHub: sin cookies, sin identificadores, sin cuerpo.
      for (final r in github.requests) {
        expect(r.method, 'GET');
        expect(r.uri.host, 'raw.githubusercontent.com');
        expect(r.uri.query, isEmpty);
        expect(r.data, isNull);
        expect(r.headers.keys.map((k) => k.toLowerCase()), isNot(contains('cookie')));
      }
    });

    test('con la firma mala lo descarta y sigue el incluido', () async {
      final bytes = _bundle();
      final github = _FakeGitHub(bytes, await _sign(await Ed25519().newKeyPair(), bytes));
      final u = updates(github);
      expect(await u.refresh(), isFalse);
      expect((await u.current()).remote, isFalse);
      expect(File('${dir.path}/solver_remote/solver.json').existsSync(), isFalse);
    });

    test('no usa uno con la misma serie que el incluido', () async {
      final bytes = _bundle(serial: bundledSolverSerial);
      final github = _FakeGitHub(bytes, await _sign(pair, bytes));
      final u = updates(github);
      expect(await u.refresh(), isFalse);
      expect((await u.current()).remote, isFalse);
    });

    test('pregunta como mucho cada 12 h; si el solver falla, antes (cada 10 min)', () async {
      final bytes = _bundle();
      final github = _FakeGitHub(bytes, await _sign(pair, bytes));
      final u = updates(github);
      await u.refresh();
      final first = github.requests.length;
      now = now.add(const Duration(hours: 1));
      await u.refresh();
      expect(github.requests.length, first, reason: 'no pasaron 12 h');
      await u.refresh(force: true);
      expect(github.requests.length, greaterThan(first), reason: 'el solver falló: se pregunta enseguida');
      final second = github.requests.length;
      await u.refresh(force: true);
      expect(github.requests.length, second, reason: 'forzado, como mucho cada 10 min');
    });

    test('apagado en Ajustes: ni pregunta ni usa el guardado', () async {
      final bytes = _bundle();
      final github = _FakeGitHub(bytes, await _sign(pair, bytes));
      final u = updates(github);
      await u.refresh();
      u.enabled = false;
      expect((await u.current()).remote, isFalse);
      now = now.add(const Duration(days: 1));
      final before = github.requests.length;
      expect(await u.refresh(force: true), isFalse);
      expect(github.requests.length, before);
    });

    test('si el bajado falla, hasta reiniciar se usa el incluido', () async {
      final bytes = _bundle();
      final github = _FakeGitHub(bytes, await _sign(pair, bytes));
      final u = updates(github);
      await u.refresh();
      final remote = await u.current();
      u.distrust(remote);
      expect((await u.current()).remote, isFalse);
    });

    test('un archivo guardado que alguien cambió no se usa', () async {
      final bytes = _bundle();
      final github = _FakeGitHub(bytes, await _sign(pair, bytes));
      final u = updates(github);
      await u.refresh();
      final stored = File('${dir.path}/solver_remote/solver.json');
      final changed = stored.readAsBytesSync()..[30] ^= 1;
      stored.writeAsBytesSync(changed);
      expect((await u.current()).remote, isFalse);
    });
  });
}
