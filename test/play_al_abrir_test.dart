import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/downloads/domain/downloaded_track.dart';
import 'package:kiji_player/features/playback_memory/data/playback_memory_store.dart';
import 'package:kiji_player/features/playback_memory/domain/playback_snapshot.dart';
import 'package:kiji_player/features/system_media/data/system_media_controls_factory.dart';
import 'package:kiji_player/features/system_media/domain/system_media_controls.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/system_media_provider.dart';
import 'package:kiji_player/utils/app_visible.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'support/fake_audio.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getApplicationSupportPath() async => path;
  @override
  Future<String?> getApplicationDocumentsPath() async => path;
  @override
  Future<String?> getApplicationCachePath() async => p.join(path, 'cache');
  @override
  Future<String?> getTemporaryPath() async => p.join(path, 'tmp');
}

/// Una red que no contesta nunca.
class _NoAnswer extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _NoAnswerClient();
}

class _NoAnswerClient implements HttpClient {
  @override
  dynamic noSuchMethod(Invocation call) => call.isMethod && call.memberName != #close ? Completer<HttpClientRequest>().future : null;
}

/// Lo que Kiji le va diciendo a la notificación.
class _Controls extends NoSystemMediaControls {
  final sent = <(bool, MediaProcessing, Duration)>[];
  @override
  void updatePlayback({
    required bool playing,
    required MediaProcessing processing,
    required Duration position,
    required Duration bufferedPosition,
    double speed = 1,
  }) => sent.add((playing, processing, position));
}

/// El reproductor de Kiji de punta a punta, con un motor simulado: abrir con una canción restaurada y tocar play en
/// cualquier momento. Antes, según el instante, quedaba en pausa sin decir nada o trabado (24/12/2026).
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late FakeJustAudio engine;
  late ProviderContainer kiji;
  Timer? frames;
  const connectivity = MethodChannel('dev.fluttercommunity.plus/connectivity');

  setUp(() {
    dir = Directory.systemTemp.createTempSync('kiji_play_');
    PathProviderPlatform.instance = _Paths(dir.path);
    // La pantalla «se dibuja» 60 veces por segundo (el arranque espera al primer cuadro).
    frames = Timer.periodic(const Duration(milliseconds: 16), (_) {
      binding.handleBeginFrame(null);
      binding.handleDrawFrame();
    });
    debugAppVisible = () async {};
    // Todo lo de estas pruebas está en el dispositivo: sin conexión, Kiji no busca nada afuera.
    binding.defaultBinaryMessenger.setMockMethodCallHandler(connectivity, (call) async => ['none']);
  });
  tearDown(() async {
    kiji.dispose();
    frames?.cancel();
    debugAppVisible = null;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(connectivity, null);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows a veces tarda en soltar un archivo: la carpeta temporal se borra sola después.
    }
  });

  Track song(String name) {
    final file = File(p.join(dir.path, '$name.mp3'))..writeAsBytesSync([1]);
    return Track(
      id: name,
      title: 'Marea $name',
      artist: 'The Velvet Tides',
      coverColor: const Color(0xFF445566),
      durationMs: 180000,
      source: TrackSource.local,
      audioUrl: file.path,
    );
  }

  PlaybackState now() => kiji.read(playbackProvider);
  PlaybackNotifier player() => kiji.read(playbackProvider.notifier);
  Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));
  Future<void> until(bool Function() ready, String what, {int ms = 5000}) async {
    for (var i = 0; i < ms / 10; i++) {
      if (ready()) return;
      await wait(10);
    }
    fail('no pasó: $what (cargas: ${engine.loads})');
  }

  /// Abre Kiji con [names] en la cola, la primera a los 65 s, y espera a que la restaure.
  Future<void> open(
    List<String> names, {
    Duration? create,
    Duration? slowLoad,
    String repeat = 'off',
    SystemMediaControls? controls,
  }) async {
    engine = FakeJustAudio.install(create: create, slowLoad: slowLoad);
    await PlaybackMemoryStore(directory: () async => dir).save(
      PlaybackSnapshot(
        queue: [for (final name in names) song(name)],
        currentIndex: 0,
        positionMs: 65000,
        repeatMode: repeat,
        shuffleEnabled: false,
      ),
    );
    kiji = ProviderContainer(
      overrides: [if (controls != null) systemMediaControlsProvider.overrideWithValue(controls)],
    )..listen(playbackProvider, (_, _) {});
    await until(() => now().track != null, 'la cola restaurada');
    expect(now().position, const Duration(seconds: 65));
    expect(now().isPlaying, isFalse);
  }

  for (final ms in [0, 300, 1900, 1980, 2050, 2150, 2400]) {
    test('Play $ms ms después de abrir: suena la restaurada, y después la siguiente', () async {
      await open(['a', 'b', 'c'], create: const Duration(milliseconds: 250));
      await wait(ms);
      unawaited(player().play());
      await until(() => engine.sounding == 'a.mp3', 'que suene la restaurada');
      expect(now().position.inSeconds, greaterThanOrEqualTo(65));
      // Lo que preparaba la restaurada a los 2 s ya no molesta.
      await wait(ms < 2100 ? 2300 - ms : 0);
      expect(engine.sounding, 'a.mp3');
      expect(engine.loads, ['a.mp3'], reason: 'una sola carga');
      await player().nextTrack();
      await until(() => engine.sounding == 'b.mp3', 'que suene la siguiente');
    });
  }

  test('Una lenta: tocar play varias veces no la empieza de nuevo, y se ve que está cargando', () async {
    await open(['lenta', 'b'], slowLoad: const Duration(milliseconds: 1200));
    unawaited(player().play());
    await wait(100);
    expect(now().isLoading, isFalse, reason: 'todavía no: una del dispositivo está al instante');
    await wait(500);
    expect(now().isLoading, isTrue);
    unawaited(player().togglePlayPause());
    await wait(200);
    unawaited(player().togglePlayPause());
    await until(() => engine.sounding == 'lenta.mp3', 'que suene');
    expect(engine.loads, ['lenta.mp3']);
    await wait(50);
    expect(now().isLoading, isFalse);
  });

  test('Play mientras se prepara sola la restaurada: suena apenas está lista', () async {
    await open(['lenta', 'b'], slowLoad: const Duration(milliseconds: 1500));
    await until(() => engine.loads.isNotEmpty, 'que se prepare sola');
    expect(now().isLoading, isFalse, reason: 'nadie tocó play');
    await wait(200);
    unawaited(player().play());
    await until(() => engine.sounding == 'lenta.mp3', 'que suene');
    expect(engine.loads, ['lenta.mp3']);
  });

  test('Pausa mientras carga: queda lista y en silencio; al tocar play suena', () async {
    await open(['lenta', 'b'], slowLoad: const Duration(milliseconds: 800));
    unawaited(player().play());
    await wait(500);
    expect(now().isLoading, isTrue);
    await player().pause();
    expect(now().isLoading, isFalse);
    await until(() => now().isInitialized, 'que quede lista');
    await wait(200);
    expect(engine.sounding, isNull);
    expect(now().isPlaying, isFalse);
    await player().play();
    await until(() => engine.sounding == 'lenta.mp3', 'que suene al tocar play');
  });

  test('Mover la barra antes de que esté lista: empieza desde ahí', () async {
    await open(['a', 'b']);
    await player().seekTo(const Duration(seconds: 90));
    expect(now().position, const Duration(seconds: 90));
    unawaited(player().play());
    await until(() => engine.sounding == 'a.mp3', 'que suene');
    expect(now().position.inSeconds, inInclusiveRange(90, 92));
    await player().playQueue([song('lenta'), song('b')]).timeout(
      const Duration(milliseconds: 200),
      onTimeout: () => player().seekToProgress(0.5),
    );
    await until(() => engine.sounding == 'lenta.mp3', 'que suene la lenta', ms: 8000);
    await wait(50);
    expect(now().position.inSeconds, inInclusiveRange(90, 92));
  });

  test('Un corte en pausa no hace sonar nada; al tocar play sigue desde ahí', () async {
    await open(['a', 'b']);
    unawaited(player().play());
    await until(() => engine.sounding == 'a.mp3', 'que suene');
    await player().pause();
    await wait(50);
    engine.players.values.single.fail();
    await wait(500);
    expect(engine.sounding, isNull);
    expect(now().track?.id, 'a');
    expect(now().isPlaying, isFalse);
    expect(kiji.read(playbackNoticeProvider), isNull);
    unawaited(player().play());
    await until(() => engine.sounding == 'a.mp3', 'que vuelva a sonar');
    expect(now().position.inSeconds, inInclusiveRange(64, 68));
  });

  test('Una canción corta avisa su avance 5 veces por segundo, no 40 (cada aviso vuelve a dibujar la pantalla)', () async {
    await open(['a']);
    unawaited(player().playQueue([song('corta')]));
    await until(() => engine.sounding == 'corta.mp3', 'que suene');
    await wait(300);
    var steps = 0;
    final sub = kiji.listen(playbackProvider.select((p) => p.position), (_, _) => steps++);
    await wait(2000);
    sub.close();
    expect(steps, inInclusiveRange(6, 12));
  });

  test('En la PC el motor avisa la posición 40 veces por segundo: en pantalla avanza igual, unas 5', () async {
    await open(['a']);
    unawaited(player().play());
    await until(() => engine.sounding == 'a.mp3', 'que suene');
    await wait(300);
    var steps = 0;
    final sub = kiji.listen(playbackProvider.select((p) => p.position), (_, _) => steps++);
    final start = now().position;
    final clock = Stopwatch()..start();
    while (clock.elapsedMilliseconds < 2000) {
      engine.players.values.single.tick(start + clock.elapsed);
      await wait(20);
    }
    sub.close();
    expect(steps, inInclusiveRange(6, 14));
    expect((now().position - start).inMilliseconds, inInclusiveRange(1700, 2300));
    // Mover la barra se ve al instante.
    await player().seekTo(const Duration(seconds: 120));
    await wait(30);
    expect(now().position.inSeconds, 120);
  });

  test('En pausa, con la barra llevada hasta el final (en la PC mpv no avisa que terminó): play pasa a la siguiente', () async {
    await open(['a', 'b', 'c']);
    unawaited(player().play());
    await until(() => engine.sounding == 'a.mp3', 'que suene');
    await player().pause();
    await player().seekTo(const Duration(minutes: 3));
    await wait(300);
    expect(engine.loads, ['a.mp3'], reason: 'en pausa no arranca nada solo');
    await player().play();
    await until(() => engine.sounding == 'b.mp3', 'que siga con la siguiente');
    await wait(300);
    expect(engine.loads, ['a.mp3', 'b.mp3'], reason: 'pasa una sola');
  });

  test('Una descarga a medias: al acabarse lo guardado sigue por internet, y no salta a la siguiente en silencio', () async {
    final log = <String>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add('$message');
    addTearDown(() => debugPrint = print);
    final file = File(p.join(dir.path, 'downloads', 'marea000001.webm'))
      ..createSync(recursive: true)
      ..writeAsBytesSync([1]);
    File(p.join(dir.path, 'downloads', 'index.json')).writeAsStringSync(
      jsonEncode({
        'version': 1,
        'tracks': [
          DownloadedTrack(
            videoId: 'marea000001',
            title: 'Marea',
            artist: 'The Velvet Tides',
            coverColor: const Color(0xFF445566),
            fileName: 'marea000001.webm',
            sizeBytes: 9,
            downloadedAt: DateTime(2026),
            durationMs: 180000,
          ),
        ],
      }),
    );
    await open(['a']);
    const download = Track(
      id: 'yt-marea000001',
      title: 'Marea',
      artist: 'The Velvet Tides',
      coverColor: Color(0xFF445566),
      durationMs: 180000,
      source: TrackSource.youtube,
      audioUrl: '',
    );
    binding.defaultBinaryMessenger.setMockMethodCallHandler(connectivity, (call) async => ['wifi']);
    unawaited(player().playQueue([download, song('b')]));
    await until(() => engine.sounding == 'marea000001.webm', 'que suene la descarga');
    await wait(400);
    engine.players.values.first.fail();
    await until(() => log.any((l) => l.contains('está a medias; sigue por internet')), 'que siga por internet');
    // En esta prueba no hay YouTube: lo intentó antes de pasar a la siguiente.
    await until(() => engine.sounding == 'b.mp3', 'la siguiente', ms: 30000);
    expect(log.where((l) => l.contains('sin audio para marea000001')), isNotEmpty);
    expect(engine.loads.where((l) => l == 'marea000001.webm'), hasLength(1), reason: 'el archivo a medias no se vuelve a abrir');
    expect(file.existsSync(), isTrue, reason: 'no se borra nada');
  }, timeout: const Timeout(Duration(minutes: 1)));

  test('En la notificación, la que está cargando dice «cargando» desde el principio, no el avance de la anterior', () async {
    final before = HttpOverrides.current;
    HttpOverrides.global = _NoAnswer();
    addTearDown(() => HttpOverrides.global = before);
    final controls = _Controls();
    await open(['a'], controls: controls);
    unawaited(player().play());
    await until(() => engine.sounding == 'a.mp3', 'que suene');
    await player().pause();
    await wait(100);
    controls.sent.clear();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(connectivity, (call) async => ['wifi']);
    const online = Track(
      id: 'yt-marea000002',
      title: 'Otra marea',
      artist: 'The Velvet Tides',
      coverColor: Color(0xFF445566),
      durationMs: 180000,
      source: TrackSource.youtube,
      audioUrl: '',
    );
    unawaited(player().playQueue([online]));
    await until(() => now().isLoading, 'que se vea cargando');
    await wait(50);
    final (playing, processing, position) = controls.sent.last;
    expect(playing, isTrue, reason: 'el botón responde al toque');
    expect(processing, MediaProcessing.loading);
    expect(position, lessThan(const Duration(seconds: 1)), reason: 'la anterior iba por 1:05');
  });

  test('Una cola entera que no abre, con «repetir»: se detiene en vez de dar vueltas', () async {
    await open(['danada1', 'danada2', 'danada3'], repeat: 'all');
    unawaited(player().play());
    await wait(1500);
    expect(engine.loads.length, lessThanOrEqualTo(4));
    expect(engine.sounding, isNull);
    expect(now().isPlaying, isFalse);
    expect(now().isLoading, isFalse);
  });

  test('Sin conexión, una cola de un servidor propio: avisa y queda en pausa, sin dar vueltas', () async {
    engine = FakeJustAudio.install();
    kiji = ProviderContainer()..listen(playbackProvider, (_, _) {});
    var notices = 0;
    kiji.listen(playbackNoticeProvider, (_, notice) => notices += notice == null ? 0 : 1);
    await wait(200);
    unawaited(
      player().playQueue([
        for (var i = 0; i < 6; i++)
          Track(
            id: 'ia-marea/$i.flac',
            title: 'Marea $i',
            artist: 'The Velvet Tides',
            coverColor: const Color(0xFF445566),
            durationMs: 180000,
            source: TrackSource.remote,
            audioUrl: 'https://example.invalid/$i.flac',
          ),
      ]),
    );
    await wait(1500);
    expect(engine.sounding, isNull);
    expect(now().isPlaying, isFalse);
    expect(notices, 1);
  });
}
