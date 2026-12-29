// Casos difíciles de la 1.0 en la app real de Windows (solo en la PC), con datos inventados:
//   dart run tool/qa_windows.dart integracion --solo casos_dificiles
// Sin biblioteca, biblioteca de 5.000 canciones, títulos larguísimos y con caracteres raros, cambiar de canción muy
// rápido, cerrar y abrir a mitad de una canción, archivos dañados o borrados, y el teclado.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/features/local_library/presentation/local_library_screen.dart';
import 'package:kiji_player/features/queue/presentation/queue_screen.dart';
import 'package:kiji_player/features/settings/presentation/settings_screen.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/shell_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';

import 'support/demo_app.dart';
import 'support/qa_app.dart';

const _odd = [
  'Una canción con un título tan, pero tan largo que no entra en ninguna pantalla por más grande que sea (Versión '
      'extendida del aniversario, grabada en vivo en el Teatro de las Mareas) [Remasterizada 2026] feat. Todo el Mundo',
  'Supercalifragilísticoespialidosoymuchomáslargotodavíasinningúnespacioparacortarlaenalgúnlugarrazonable',
  '🎧🔥 夜のガラス — ليل الزجاج — Ночь ⚡️',
  'e\u0301\u0302\u0303 \u200B\u200E\u202Ertl\u202C <b>"&\'\\/|?*%20\${x}',
  '   ',
  '-',
];

/// En la nube, Linux dibuja sin tarjeta de video: las mismas pantallas tardan más.
final _slow = Platform.isLinux ? 3 : 1;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.prefetchPlaylist = true;
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);
  demoRoot = Directory('${Directory.systemTemp.path}/kiji_dificiles');

  Future<void> wait(QaApp app, Duration time) async {
    final end = DateTime.now().add(time);
    while (DateTime.now().isBefore(end)) {
      await app.tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> until(QaApp app, bool Function() ready, String what, {int seconds = 15}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (!ready()) {
      if (DateTime.now().isAfter(end)) fail('no pasó: $what');
      await app.tester.pump(const Duration(milliseconds: 50));
    }
  }

  PlaybackState now(QaApp app) => app.container.read(playbackProvider);

  testWidgets('Biblioteca vacía: todas las pantallas abren sin errores', (tester) async {
    final app = await QaApp.start(tester, 'vacia', size: const Size(1280, 720), seed: false);
    for (final screen in qaScreens) {
      // Las hojas de una canción o de una playlist no existen sin canciones.
      if (RegExp('^(cancion-|playlist|reproductor-menu|agregar-a-playlist)').hasMatch(screen.name)) continue;
      app.where = screen.name;
      await app.home(screen.tab);
      await app.open(screen);
      await app.settle(8);
    }
    expect(await app.close(), isEmpty);
  }, timeout: Timeout(Duration(minutes: 5 * _slow)));

  testWidgets('5.000 canciones y títulos imposibles: se desplaza, se busca y nada se sale', (tester) async {
    late List<Track> many;
    final app = await QaApp.start(
      tester,
      'grande',
      size: const Size(1280, 720),
      settings: (s) => s.copyWith(phoneMusic: 'on'),
      library: many = [
        for (var i = 0; i < 5000; i++)
          Track(
            id: 'local-${20000 + i}',
            title: i < _odd.length ? _odd[i] : 'Canción número $i',
            artist: i < _odd.length ? _odd[(i + 1) % _odd.length] : 'Artista ${i % 300}',
            album: i < _odd.length ? _odd[i] : 'Disco ${i % 700}',
            coverColor: const Color(0xFF7C5CFF),
            audioUrl: '${demoRoot.path}/tonos/tono_${i % 6}.wav',
            source: TrackSource.local,
            durationMs: 24000,
          ),
      ],
    );
    unawaited(LocalLibraryScreen.openSection(qaContext, LibraryTab.songs));
    await app.settle(12);
    // Desplazar rápido de punta a punta: se mide el cuadro más lento de armar.
    final slow = <int>[];
    void timings(List<FrameTiming> frames) => slow.addAll(frames.map((f) => f.buildDuration.inMilliseconds));
    WidgetsBinding.instance.addTimingsCallback(timings);
    final list = find.byType(Scrollable).last;
    for (var i = 0; i < 25; i++) {
      await tester.fling(list, const Offset(0, -600), 8000, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 40));
    }
    await app.settle(6);
    WidgetsBinding.instance.removeTimingsCallback(timings);
    slow.sort();
    debugPrint('=== PRUEBA: 5.000 canciones: ${slow.length} cuadros, p90 ${slow[slow.length * 9 ~/ 10]} ms, máx ${slow.last} ms ===');
    // En debug todo es más lento; aun así, nada de trabarse medio segundo.
    expect(slow.last, lessThan(500));
    tester.state<ScrollableState>(list).position.jumpTo(0);
    await app.settle(4);
    final field = find.byType(TextField);
    await tester.enterText(field.first, 'número 4999');
    await app.settle(12);
    expect(find.text('Canción número 4999'), findsWidgets);
    // Los títulos imposibles, en cada reproductor y en la cola, en ventana grande y mínima.
    await app.home();
    await tester.runAsync(() => app.player.playQueue(many.take(_odd.length).toList()));
    for (final size in const [Size(1280, 720), Size(360, 560)]) {
      tester.view.physicalSize = size;
      await app.settle(4);
      for (var i = 0; i < _odd.length; i++) {
        await tester.runAsync(() => app.player.playFromQueue(i));
        for (final mode in ['normal', 'compact', 'immersive']) {
          app.where = 'título $i, $mode, ${size.width}';
          await app.setSettings((s) => s.copyWith(playerMode: mode));
          unawaited(PlayerScreen.open(qaContext));
          await app.settle(8);
          expect(visualProblems(tester, {}).where((p) => p.startsWith('fuera')), isEmpty, reason: app.where);
          await app.home();
        }
      }
      unawaited(QueueScreen.open(qaContext));
      await app.settle(8);
      expect(visualProblems(tester, {}).where((p) => p.startsWith('fuera')), isEmpty, reason: 'cola');
      await app.home();
    }
    expect(await app.close(), isEmpty);
  }, timeout: Timeout(Duration(minutes: 6 * _slow)));

  testWidgets('Cambiar de canción muy rápido: suena la última elegida', (tester) async {
    final app = await QaApp.start(tester, 'rapido', size: const Size(1280, 720));
    // La duración nunca pasa por 0:00 al cambiar de canción.
    final zero = <String>[];
    app.container.listen(playbackProvider, (_, s) {
      if (s.track != null && s.duration == Duration.zero) zero.add(s.track!.title);
    });
    await tester.runAsync(() => app.player.playQueue(app.tracks));
    await until(app, () => now(app).isPlaying, 'suena la primera');
    for (var i = 0; i < 25; i++) {
      unawaited(i % 5 == 4 ? app.player.previousTrack() : app.player.nextTrack());
      await tester.pump(const Duration(milliseconds: 30));
    }
    unawaited(app.player.playFromQueue(3));
    await until(app, () => now(app).currentIndex == 3 && now(app).isPlaying, 'quedó la cuarta');
    // Tras 26 cambios seguidos, la salida de audio de una máquina virtual tarda en arrancar: se espera a que la canción
    // avance de verdad, y desde ahí tiene que seguir de corrido. Si quedara trabada, no llegaría nunca.
    final since = Stopwatch()..start();
    await wait(app, const Duration(milliseconds: 600));
    await until(app, () => now(app).position > const Duration(milliseconds: 800), 'avanza');
    debugPrint('=== PRUEBA: después de los cambios rápidos avanza a los ${since.elapsedMilliseconds} ms ===');
    final from = now(app).position;
    await wait(app, const Duration(milliseconds: 1500));
    expect(now(app).track!.id, app.tracks[3].id);
    expect(now(app).position - from, greaterThan(const Duration(milliseconds: 700)), reason: 'sigue de corrido');
    expect(now(app).duration.inSeconds, inInclusiveRange(23, 25), reason: 'la duración es la de esa canción');

    expect(zero, isEmpty, reason: 'duración 0:00 a la vista');

    // Aleatorio: las mismas canciones, y al apagarlo vuelve el orden. Repetir: todo → una → no.
    final ids = [for (final t in now(app).queue) t.id];
    app.player.toggleShuffle();
    await app.settle(3);
    expect({for (final t in now(app).queue) t.id}, ids.toSet());
    app.player.toggleShuffle();
    await app.settle(3);
    expect([for (final t in now(app).queue) t.id], ids);
    while (now(app).repeatMode != PlaybackRepeatMode.one) {
      app.player.toggleRepeatMode();
      await app.settle(2);
    }
    await tester.runAsync(() => app.player.seekTo(const Duration(milliseconds: 22500)));
    await until(app, () => now(app).position < const Duration(seconds: 5) && now(app).isPlaying, 'repetir una vuelve a empezar');
    expect(now(app).track!.id, app.tracks[3].id);
    while (now(app).repeatMode != PlaybackRepeatMode.off) {
      app.player.toggleRepeatMode();
      await app.settle(2);
    }
    await tester.runAsync(() => app.player.playFromQueue(app.tracks.length - 1));
    await tester.runAsync(() => app.player.seekTo(const Duration(milliseconds: 22500)));
    await until(app, () => !now(app).isPlaying, 'sin repetir, se detiene al final');

    // Vaciar la cola no cambia el volumen que se ve (antes saltaba al 100 %).
    final volume = now(app).volume;
    for (var i = app.tracks.length - 1; i >= 0; i--) {
      await tester.runAsync(() => app.player.removeFromQueue(i));
    }
    expect(now(app).queue, isEmpty);
    expect(now(app).volume, volume);
    expect(await app.close(), isEmpty);
  }, timeout: Timeout(Duration(minutes: 3 * _slow)));

  testWidgets('Cerrar y abrir a mitad de una canción: vuelve al mismo segundo, en pausa', (tester) async {
    var app = await QaApp.start(tester, 'reabrir', size: const Size(1280, 720));
    final tracks = app.tracks;
    await tester.runAsync(() => app.player.playQueue(tracks, startIndex: 2));
    await until(app, () => now(app).isPlaying, 'suena');
    await tester.runAsync(() => app.player.seekTo(const Duration(seconds: 11)));
    await wait(app, const Duration(seconds: 1));
    await tester.runAsync(() => app.player.saveNow());
    final at = now(app).position;
    expect(await app.close(), isEmpty);
    app = await QaApp.start(tester, 'reabrir', size: const Size(1280, 720), keepData: true, library: tracks);
    await until(app, () => now(app).track != null, 'se restaura');
    expect(now(app).track!.id, tracks[2].id);
    expect(now(app).queue.length, tracks.length);
    expect(now(app).isPlaying, isFalse);
    expect((now(app).position - at).abs(), lessThan(const Duration(seconds: 3)));
    await tester.runAsync(() => app.player.togglePlayPause());
    await until(app, () => now(app).isPlaying && now(app).position > at, 'sigue desde ahí');
    expect(await app.close(), isEmpty);
  }, timeout: Timeout(Duration(minutes: 2 * _slow)));

  testWidgets('Tocar play apenas abre Kiji, en cualquier momento: siempre suena, y la siguiente también', (tester) async {
    // Kiji prepara sola la canción restaurada a los 2 s: tocar play justo ahí la dejaba en pausa, o el reproductor
    // trabado hasta reiniciar la app (24/12/2026).
    var app = await QaApp.start(tester, 'apenas', size: const Size(1280, 720));
    final tracks = app.tracks;
    await tester.runAsync(() => app.player.playQueue(tracks, startIndex: 1));
    await until(app, () => now(app).isPlaying, 'suena');
    await tester.runAsync(() => app.player.seekTo(const Duration(seconds: 5)));
    await wait(app, const Duration(milliseconds: 500));
    await tester.runAsync(() => app.player.saveNow());
    expect(await app.close(), isEmpty);
    for (final ms in [0, 900, 1700, 1900, 1960, 2000, 2030, 2060, 2100, 2150, 2250, 2600]) {
      app = await QaApp.start(tester, 'apenas', size: const Size(1280, 720), keepData: true, library: tracks);
      await until(app, () => now(app).track != null, 'se restaura');
      final clock = Stopwatch()..start();
      while (clock.elapsedMilliseconds < ms) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      app.where = 'play a los $ms ms';
      unawaited(app.player.togglePlayPause());
      // Un segundo toque, impaciente, no molesta.
      if (ms.isEven && ms > 1950) {
        await tester.pump(const Duration(milliseconds: 40));
        if (!now(app).isPlaying) unawaited(app.player.togglePlayPause());
      }
      await until(app, () => now(app).isPlaying && now(app).isInitialized, 'play a los $ms ms: suena', seconds: 8);
      final from = now(app).position;
      await until(app, () => now(app).position > from + const Duration(milliseconds: 500), 'play a los $ms ms: avanza', seconds: 8);
      expect(now(app).track!.id, tracks[1].id);
      expect(now(app).position, greaterThan(const Duration(seconds: 4)), reason: 'desde donde estaba');
      unawaited(app.player.nextTrack());
      await until(app, () => now(app).track!.id == tracks[2].id && now(app).isPlaying && now(app).position > const Duration(milliseconds: 300), 'play a los $ms ms: la siguiente', seconds: 8);
      // La próxima vuelta empieza igual: la segunda canción, por el segundo 5.
      await tester.runAsync(() => app.player.playQueue(tracks, startIndex: 1));
      await until(app, () => now(app).track!.id == tracks[1].id && now(app).isPlaying && now(app).isInitialized, 'otra vez la segunda');
      await tester.runAsync(() => app.player.seekTo(const Duration(seconds: 5)));
      await wait(app, const Duration(milliseconds: 500));
      await tester.runAsync(() => app.player.saveNow());
      expect(await app.close(), isEmpty, reason: 'play a los $ms ms');
    }
  }, timeout: Timeout(Duration(minutes: 5 * _slow)));

  testWidgets('En pausa, llevar la barra hasta el final no arranca la siguiente', (tester) async {
    final app = await QaApp.start(tester, 'final', size: const Size(1280, 720));
    await tester.runAsync(() => app.player.playQueue(app.tracks, startIndex: 0));
    await until(app, () => now(app).isPlaying, 'suena');
    await tester.runAsync(() => app.player.pause());
    await until(app, () => !now(app).isPlaying, 'en pausa');
    await tester.runAsync(() => app.player.seekToProgress(1));
    await wait(app, const Duration(seconds: 3));
    expect(now(app).isPlaying, isFalse);
    expect(now(app).track!.id, app.tracks[0].id);
    unawaited(app.player.togglePlayPause());
    await until(app, () => now(app).track!.id == app.tracks[1].id && now(app).isPlaying, 'al tocar play, sigue');
    expect(await app.close(), isEmpty);
  }, timeout: Timeout(Duration(minutes: 2 * _slow)));

  testWidgets('Archivos dañados, vacíos o borrados: avisa y sigue; y el teclado desde cualquier pantalla', (tester) async {
    final app = await QaApp.start(tester, 'danado', size: const Size(1280, 720));
    final bad = File('${demoRoot.path}/tonos/roto.mp3')..writeAsBytesSync(List.generate(4000, (i) => (i * 7919) % 256));
    Track fake(String id, String url, TrackSource source) => Track(
      id: id,
      title: id,
      artist: 'Mira Solenne',
      coverColor: const Color(0xFF7C5CFF),
      audioUrl: url,
      source: source,
      durationMs: 20000,
    );
    final broken = fake('rota', bad.path, TrackSource.local);
    final empty = fake('vacía', (File('${demoRoot.path}/tonos/vacio.mp3')..writeAsBytesSync([])).path, TrackSource.local);
    final text = fake(
      'texto',
      (File('${demoRoot.path}/tonos/texto.flac')..writeAsStringSync('esto no es música\n' * 400)).path,
      TrackSource.local,
    );
    final gone = fake('borrada', '${demoRoot.path}/tonos/no-existe.mp3', TrackSource.local);
    for (final track in [broken, empty, text, gone]) {
      await tester.runAsync(() => app.player.playQueue([track, app.tracks[1]]));
      await until(app, () => now(app).track?.id == app.tracks[1].id && now(app).isPlaying, '${track.id}: pasa a la siguiente', seconds: 45);
    }
    // Una dañada en medio: al terminar la primera, sigue con la tercera (también sin silencios).
    await tester.runAsync(() => app.player.playQueue([app.tracks[0], broken, app.tracks[2]]));
    await until(app, () => now(app).isPlaying, 'suena la primera');
    await wait(app, const Duration(seconds: 1));
    await tester.runAsync(() => app.player.seekTo(const Duration(seconds: 9)));
    await until(app, () => now(app).track?.id == app.tracks[2].id && now(app).isPlaying, 'saltó la dañada', seconds: 40);
    // El teclado, con la app de verdad.
    await app.home();
    await chord(tester, LogicalKeyboardKey.space);
    await until(app, () => !now(app).isPlaying, 'Espacio pausa');
    await chord(tester, LogicalKeyboardKey.space);
    await until(app, () => now(app).isPlaying, 'Espacio reproduce');
    await tester.runAsync(() => app.player.seekTo(const Duration(seconds: 5)));
    await chord(tester, LogicalKeyboardKey.arrowRight);
    await until(app, () => now(app).position > const Duration(seconds: 9), 'flecha derecha adelanta 5 s');
    await chord(tester, LogicalKeyboardKey.arrowUp);
    // En el teléfono las flechas no tocan el volumen (es el del sistema): playback_shortcuts.dart.
    expect(now(app).volume, closeTo(Platform.isAndroid ? 0 : 0.1, 0.01));
    await chord(tester, LogicalKeyboardKey.arrowDown);
    expect(now(app).volume, closeTo(0, 0.01));
    // Ctrl+K lleva al buscador desde cualquier lado: Inicio, Biblioteca, el reproductor y Configuración.
    for (final (name, tab, open) in <(String, ShellTab, Future<void> Function()?)>[
      ('Inicio', ShellTab.home, null),
      ('Biblioteca', ShellTab.library, null),
      ('el reproductor', ShellTab.home, () => PlayerScreen.open(qaContext)),
      ('Configuración', ShellTab.home, () => SettingsScreen.open(qaContext)),
    ]) {
      await app.home(tab);
      FocusManager.instance.primaryFocus?.unfocus();
      if (open != null) unawaited(open());
      await app.settle(8);
      await chord(tester, LogicalKeyboardKey.keyK, control: true);
      await app.settle(10);
      expect(app.container.read(shellTabProvider), ShellTab.search, reason: 'Ctrl+K desde $name');
      expect(app.topRoute.isFirst, isTrue, reason: 'Ctrl+K desde $name');
      expect(app.container.read(searchFocusProvider).hasFocus, isTrue, reason: 'Ctrl+K desde $name');
    }
    // Escribiendo, el espacio no pausa.
    final playing = now(app).isPlaying;
    await chord(tester, LogicalKeyboardKey.space);
    expect(now(app).isPlaying, playing);
    expect(await app.close(), isEmpty);
  }, timeout: Timeout(Duration(minutes: 4 * _slow)));
}
