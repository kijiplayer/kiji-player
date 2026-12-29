// Un motor trabado no deja la música cargando para siempre (26/12/2026: InnerTubeX tardó más de 3 minutos en contestar, el
// play quedó girando y las descargas no bajaban, con el motor propio de Kiji funcionando).
import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/extractor/data/engines.dart';
import 'package:kiji_player/features/extractor/data/path_health.dart';
import 'package:kiji_player/features/extractor/data/stream_resolver.dart';
import 'package:kiji_player/features/extractor/domain/extraction_failure.dart';
import 'package:kiji_player/features/extractor/domain/resolved_stream.dart';

/// El motor de Android de verdad, con un canal que contesta lo que se le diga (o nunca).
class _AndroidEngine extends InnerTubeXEngine {
  _AndroidEngine(MethodChannel channel) : super(channel: channel);

  @override
  bool get isSupported => true;
}

class _Engine extends ExtractionEngine {
  _Engine(this.id, this.answer);

  @override
  final EngineId id;
  final Future<EngineResult> Function(String videoId) answer;
  int asked = 0;

  @override
  bool get isSupported => true;

  @override
  Future<EngineResult> resolve(String videoId, {bool lowQuality = false, Set<String> skip = const {}, List<String>? order}) {
    asked++;
    return answer(videoId);
  }
}

EngineResult _found(EngineId id, String videoId) =>
    EngineResult.ok(ResolvedStream(videoId: videoId, url: 'https://ejemplo.invalid/a', engine: id, form: 'VISIONOS', headers: const {}));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('prueba/innertubex');
  var asked = 0;
  late Future<Object?>? Function(MethodCall) native;
  late PathHealth health;

  setUp(() {
    asked = 0;
    native = (_) => Completer<Object?>().future; // nunca contesta
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) {
      asked++;
      return native(call);
    });
    final dir = Directory.systemTemp.createTempSync('kiji_trabado');
    addTearDown(() => dir.deleteSync(recursive: true));
    health = PathHealth(directory: () async => dir.path);
  });

  /// Lo que contesta en [within]; falla si sigue esperando.
  ResolveOutcome answered(FakeAsync clock, Future<ResolveOutcome> asking, Duration within) {
    ResolveOutcome? outcome;
    unawaited(asking.then((o) => outcome = o));
    clock.elapse(within);
    expect(outcome, isNotNull, reason: 'sigue esperando después de ${within.inSeconds} s: el play queda girando');
    return outcome!;
  }

  test('el motor de Android no contesta nunca: a los 5 s suena por el motor propio', () {
    fakeAsync((clock) {
      final own = _Engine(EngineId.b, (id) async => _found(EngineId.b, id));
      final resolver = StreamResolver(engines: [_AndroidEngine(channel), own], health: health, signedIn: () => false, now: () => DateTime(2026).add(clock.elapsed));
      final outcome = answered(clock, resolver.resolve('aaaaaaaaaaa'), const Duration(seconds: 6));
      expect(outcome.stream?.engine, EngineId.b);

      // La siguiente no vuelve a esperar los 5 s: el que se trabó queda para el final.
      expect(answered(clock, resolver.resolve('bbbbbbbbbbb'), const Duration(milliseconds: 100)).stream?.engine, EngineId.b);
      expect(asked, 1);
      expect(own.asked, 2);

      // Pasado un rato se le da otra oportunidad.
      clock.elapse(StreamResolver.slowFor + const Duration(seconds: 30));
      native = (_) async => {'url': 'https://ejemplo.invalid/b', 'profileId': 'VISIONOS_0_1__nopo'};
      expect(answered(clock, resolver.resolve('ccccccccccc'), const Duration(milliseconds: 100)).stream?.engine, EngineId.a);
    });
  });

  test('si contesta tarde pero antes que el otro, sirve igual', () {
    fakeAsync((clock) {
      native = (_) => Future.delayed(const Duration(seconds: 7), () => {'url': 'https://ejemplo.invalid/b', 'profileId': 'VISIONOS_0_1__nopo'});
      final own = _Engine(EngineId.b, (_) => Completer<EngineResult>().future);
      final resolver = StreamResolver(engines: [_AndroidEngine(channel), own], health: health, signedIn: () => false, now: () => DateTime(2026).add(clock.elapsed));
      expect(answered(clock, resolver.resolve('aaaaaaaaaaa'), const Duration(seconds: 8)).stream?.engine, EngineId.a);
    });
  });

  test('ninguno contesta: termina y queda como sin conexión, no cargando', () {
    fakeAsync((clock) {
      final own = _Engine(EngineId.b, (_) => Completer<EngineResult>().future);
      final resolver = StreamResolver(engines: [_AndroidEngine(channel), own], health: health, signedIn: () => false, now: () => DateTime(2026).add(clock.elapsed));
      final outcome = answered(clock, resolver.resolve('aaaaaaaaaaa'), const Duration(seconds: 100));
      expect(outcome.stream, isNull);
      expect(outcome.offline, isTrue);
    });
  });

  test('sano y rápido: el segundo motor ni se entera', () {
    fakeAsync((clock) {
      native = (_) async => {'url': 'https://ejemplo.invalid/b', 'profileId': 'VISIONOS_0_1__nopo'};
      final own = _Engine(EngineId.b, (id) async => _found(EngineId.b, id));
      final resolver = StreamResolver(engines: [_AndroidEngine(channel), own], health: health, signedIn: () => false, now: () => DateTime(2026).add(clock.elapsed));
      expect(answered(clock, resolver.resolve('aaaaaaaaaaa'), const Duration(seconds: 1)).stream?.engine, EngineId.a);
      expect(own.asked, 0);
    });
  });

  test('falla de verdad: pasa al siguiente en el acto', () {
    fakeAsync((clock) {
      native = (_) async => {'error': 'form', 'reason': 'no_stream', 'message': 'nada'};
      final own = _Engine(EngineId.b, (id) async => _found(EngineId.b, id));
      final resolver = StreamResolver(engines: [_AndroidEngine(channel), own], health: health, signedIn: () => false, now: () => DateTime(2026).add(clock.elapsed));
      final outcome = answered(clock, resolver.resolve('aaaaaaaaaaa'), const Duration(milliseconds: 100));
      expect(outcome.stream?.engine, EngineId.b);
      expect(outcome.failures.single.$2.scope, FailureScope.form);
    });
  });
}
