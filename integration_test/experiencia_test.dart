// Etapa 4 de la 1.0 (Experiencia) en la app real: en Windows y, sin el modo mini, en un emulador (tool/qa_android.dart):
//   flutter test integration_test/experiencia_test.dart -d windows [--dart-define=KIJI_CAPTURAS=<carpeta>]
// Con datos temporales (nunca los de Kiji de la PC), tonos y nombres inventados: isla de música, «Tu resumen»,
// DJ Kiji, modo auto y modo mini (la ventana de verdad se achica, queda encima y vuelve).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/desktop/mini_mode.dart';
import 'package:kiji_player/features/dj/dj_kiji.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/features/listening_stats/wrapped_screen.dart';
import 'package:kiji_player/features/playback_extras/car_mode.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/version.dart';
import 'package:kiji_player/widgets/global_mini_player.dart' show kijiNavigatorKey;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:window_manager/window_manager.dart';

const _captures = String.fromEnvironment('KIJI_CAPTURAS');

class _TempPaths extends PathProviderPlatform {
  _TempPaths(this.dir);
  final Directory dir;
  String _sub(String name) => (Directory('${dir.path}/$name')..createSync(recursive: true)).path;
  @override
  Future<String?> getApplicationSupportPath() async => _sub('support');
  @override
  Future<String?> getApplicationDocumentsPath() async => _sub('documents');
  @override
  Future<String?> getApplicationCachePath() async => _sub('cache');
  @override
  Future<String?> getTemporaryPath() async => _sub('tmp');
  @override
  Future<String?> getDownloadsPath() async => _sub('downloads');
}

File _tone(Directory dir, String name, double hz, int seconds) {
  const rate = 44100;
  final samples = rate * seconds;
  final data = ByteData(44 + samples * 2);
  void str(int o, String s) => s.codeUnits.asMap().forEach((i, c) => data.setUint8(o + i, c));
  str(0, 'RIFF');
  data.setUint32(4, 36 + samples * 2, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  str(36, 'data');
  data.setUint32(40, samples * 2, Endian.little);
  for (var i = 0; i < samples; i++) {
    data.setInt16(44 + i * 2, (math.sin(2 * math.pi * hz * i / rate) * 4000).round(), Endian.little);
  }
  return File('${dir.path}/$name.wav')..writeAsBytesSync(data.buffer.asUint8List());
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  testWidgets('Experiencia: isla, Tu resumen, DJ Kiji, modo auto y modo mini', (tester) async {
    final root = Directory('${Directory.systemTemp.path}/kiji_experiencia')..createSync(recursive: true);
    for (final old in ['support', 'cache', 'tonos']) {
      if (Directory('${root.path}/$old').existsSync()) Directory('${root.path}/$old').deleteSync(recursive: true);
    }
    PathProviderPlatform.instance = _TempPaths(root);
    final support = Directory('${root.path}/support')..createSync(recursive: true);
    File('${support.path}/settings.json').writeAsStringSync(
      jsonEncode(
        const AppSettings(
          checkUpdates: false,
          autoExtractorTests: false,
        ).copyWith(language: 'es', styleChosen: true, personalized: true, batteryAsked: true, lastSeenVersion: kijiVersion).toJson(),
      ),
    );
    File('${support.path}/welcome.json').writeAsStringSync(jsonEncode({'seen': true}));

    // Canciones inventadas (tonos) y un registro de escucha inventado.
    final tones = Directory('${root.path}/tonos')..createSync(recursive: true);
    final names = [
      ('Glass Harbor', 'Faro de vidrio'),
      ('Glass Harbor', 'Marea baja'),
      ('Paper Lanterns', 'Linternas'),
      ('The Velvet Tides', 'Terciopelo'),
      ('Paper Lanterns', 'Papel y luz'),
      ('Nubes Lentas', 'Despacio'),
    ];
    final tracks = [
      for (final (i, (artist, title)) in names.indexed)
        Track(
          id: 'local-tono-$i',
          title: title,
          artist: artist,
          album: 'Inventado',
          coverColor: Color([0xFF7C5CFF, 0xFF22D3EE, 0xFFE8335F, 0xFFE8C26A, 0xFF2E9B3A, 0xFF8E1B2B][i]),
          audioUrl: _tone(tones, 'tono$i', 330.0 + 55 * i, 20).path,
          source: TrackSource.local,
          durationMs: 20000,
        ),
    ];
    final now = DateTime.now();
    var log = const ListeningLog();
    for (var d = 40; d >= 0; d--) {
      final day = now.subtract(Duration(days: d));
      final t = tracks[(d * 7) % tracks.length];
      log = log.add(t.artist, 600 + (d % 5) * 300, DateTime(day.year, day.month, day.day, 18 + d % 5), track: t);
    }
    File('${support.path}/listening_stats.json').writeAsStringSync(jsonEncode(log.toJson()));

    tester.view.physicalSize = Platform.isAndroid ? const Size(412, 915) : const Size(1100, 1300);
    tester.view.devicePixelRatio = 1;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final shotKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: UncontrolledProviderScope(container: container, child: const KijiApp()),
      ),
    );

    Future<void> wait(Duration time) async {
      final end = DateTime.now().add(time);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      }
    }

    /// Espera a que [key] esté en pantalla (un emulador cargado tarda más que la PC).
    Future<void> appears(String key) async {
      for (var i = 0; i < 60 && find.byKey(Key(key)).evaluate().isEmpty; i++) {
        await wait(const Duration(milliseconds: 100));
      }
      expect(find.byKey(Key(key)), findsOneWidget);
    }

    Future<void> shot(String name) async {
      if (_captures.isEmpty) return;
      await tester.runAsync(() async {
        final boundary = shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory(_captures).createSync(recursive: true);
        File('$_captures/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    await wait(const Duration(seconds: 2));
    final playback = container.read(playbackProvider.notifier);
    await tester.runAsync(() async {
      await playback.changeVolume(0.05 - container.read(playbackProvider).volume);
      await playback.playQueue(tracks.take(2).toList(), from: 'Prueba');
    });
    await wait(const Duration(seconds: 2));

    // 1. Isla: al pasar a la siguiente aparece; tocarla la abre con los controles.
    await tester.runAsync(playback.nextTrack);
    await wait(const Duration(milliseconds: 900));
    await appears('music-island');
    expect(find.text('Marea baja'), findsWidgets);
    await shot('exp-isla');
    // La isla llega deslizándose y se va a los 4 s: en un emulador lento, el toque se hace cuando
    // ya está quieta y, si se fue antes, se la vuelve a llamar cambiando de canción.
    final open = find.byKey(const Key('music-island-play'));
    for (var i = 0; i < 40 && open.evaluate().isEmpty; i++) {
      final island = find.byKey(const Key('music-island')).hitTestable();
      if (island.evaluate().isNotEmpty) {
        await tester.tap(island.first, warnIfMissed: false);
      } else if (i % 10 == 9) {
        await tester.runAsync(i % 20 == 9 ? playback.previousTrack : playback.nextTrack);
      }
      await wait(const Duration(milliseconds: 300));
    }
    await appears('music-island-play');
    await shot('exp-isla-abierta');
    // Y se va sola.
    await wait(const Duration(seconds: 9));
    expect(find.byKey(const Key('music-island-play')), findsNothing);

    // 2. Tu resumen: el mes, con canciones y póster.
    WrappedScreen.open(kijiNavigatorKey.currentContext!).ignore();
    await wait(const Duration(seconds: 1));
    await appears('wrapped-month');
    await tester.tap(find.byKey(const Key('wrapped-month')));
    await wait(const Duration(milliseconds: 500));
    await appears('wrapped-minutes');
    await shot('exp-resumen-minutos');
    for (final name in ['artistas', 'canciones', 'momento', 'poster']) {
      await tester.tap(find.byKey(const Key('wrapped-next')).hitTestable().first, warnIfMissed: false);
      await wait(const Duration(milliseconds: 600));
      await shot('exp-resumen-$name');
    }
    await appears('wrapped-poster');
    Navigator.of(kijiNavigatorKey.currentContext!).pop();
    await wait(const Duration(milliseconds: 500));

    // 3. DJ Kiji: arma la mezcla con el registro y la pone.
    final ok = await tester.runAsync(() => container.read(djSessionProvider.notifier).start());
    await wait(const Duration(seconds: 2));
    expect(ok, isTrue);
    expect(container.read(playingFromProvider), 'DJ Kiji');
    debugPrint('=== PRUEBA: DJ Kiji: ${container.read(playbackProvider).queue.length} canciones ===');
    await shot('exp-dj-kiji');

    // 4. Modo auto: botones gigantes; reproducir/pausar funciona.
    CarModeScreen.open(kijiNavigatorKey.currentContext!).ignore();
    await wait(const Duration(seconds: 1));
    await appears('car-mode');
    await shot('exp-modo-auto');
    final wasPlaying = container.read(playbackProvider).isPlaying;
    await tester.tap(find.byKey(const Key('car-play')));
    await wait(const Duration(milliseconds: 800));
    expect(container.read(playbackProvider).isPlaying, !wasPlaying);
    await tester.tap(find.byKey(const Key('car-exit')));
    await wait(const Duration(milliseconds: 600));

    // El modo mini es de la PC.
    if (Platform.isAndroid) {
      await tester.runAsync(() async {
        if (container.read(playbackProvider).isPlaying) await playback.togglePlayPause();
      });
      tester.view.reset();
      return;
    }

    // 5. Modo mini: la ventana de verdad se achica y queda encima; al ampliar, vuelve.
    tester.view.reset();
    await tester.runAsync(windowManager.ensureInitialized);
    await wait(const Duration(seconds: 1));
    final before = await tester.runAsync(windowManager.getBounds);
    await tester.runAsync(() => container.read(miniModeProvider.notifier).enter());
    await wait(const Duration(seconds: 1));
    final mini = await tester.runAsync(windowManager.getSize);
    final onTop = await tester.runAsync(windowManager.isAlwaysOnTop);
    debugPrint('=== PRUEBA: modo mini ${mini!.width.round()}x${mini.height.round()}, encima: $onTop ===');
    await appears('mini-mode');
    expect(onTop, isTrue);
    expect(mini.width, lessThan(500));
    await shot('exp-modo-mini');
    await tester.tap(find.byKey(const Key('mini-mode-exit')));
    await wait(const Duration(seconds: 1));
    final after = await tester.runAsync(windowManager.getBounds);
    debugPrint('=== PRUEBA: antes $before, después $after ===');
    expect(after!.size.width, closeTo(before!.size.width, 2));
    expect(await tester.runAsync(windowManager.isAlwaysOnTop), isFalse);
    await tester.runAsync(() async {
      if (container.read(playbackProvider).isPlaying) await playback.togglePlayPause();
    });
  }, timeout: const Timeout(Duration(minutes: 6)));
}
