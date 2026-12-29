// Calidad y Rayos X (1.0) en la app real de Windows (solo en la PC, con ffmpeg en el PATH para armar los
// archivos de prueba):
//   flutter test integration_test/rayos_x_test.dart -d windows [--dart-define=KIJI_CAPTURAS=<carpeta>]
// Con datos temporales (nunca los de Kiji de la PC). Los archivos son ruido rosa inventado: uno FLAC de verdad
// (24 bits) y otro FLAC hecho desde un MP3 de 128 kbps. La ficha tiene que decir la calidad y Rayos X tiene que
// darse cuenta de cuál es falso.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/audio_quality/presentation/track_info_screen.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';
import 'package:kiji_player/version.dart';
import 'package:kiji_player/widgets/global_mini_player.dart' show kijiNavigatorKey;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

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

Future<void> _ffmpeg(List<String> args) async {
  final result = await Process.run('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y', ...args]);
  if (result.exitCode != 0) throw StateError('ffmpeg: ${result.stderr}');
}

Track _track(String id, String title, File file) => Track(
  id: 'local-$id',
  title: title,
  artist: 'Kiji (prueba)',
  album: 'Ruido rosa inventado',
  coverColor: const Color(0xFF7C5CFF),
  audioUrl: file.path,
  source: TrackSource.local,
  durationMs: 40000,
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  testWidgets('Ficha y Rayos X: FLAC real y FLAC hecho desde un MP3', (tester) async {
    final root = Directory('${Directory.systemTemp.path}/kiji_rayos_x')..createSync(recursive: true);
    for (final old in ['support', 'cache', 'audio']) {
      if (Directory('${root.path}/$old').existsSync()) Directory('${root.path}/$old').deleteSync(recursive: true);
    }
    PathProviderPlatform.instance = _TempPaths(root);
    final support = Directory('${root.path}/support')..createSync(recursive: true);
    File('${support.path}/settings.json').writeAsStringSync(
      jsonEncode(
        const AppSettings(
          checkUpdates: false,
          autoExtractorTests: false,
        ).copyWith(language: 'es', styleChosen: true, personalized: true, lastSeenVersion: kijiVersion).toJson(),
      ),
    );
    File('${support.path}/welcome.json').writeAsStringSync(jsonEncode({'seen': true}));

    final audio = Directory('${root.path}/audio')..createSync(recursive: true);
    final real = File('${audio.path}/real.flac');
    final fake = File('${audio.path}/desde_mp3.flac');
    await tester.runAsync(() async {
      await _ffmpeg([
        '-f', 'lavfi', '-i', 'anoisesrc=d=40:c=pink:r=44100:a=0.3', '-ac', '2', //
        '-c:a', 'flac', '-sample_fmt', 's32', '-bits_per_raw_sample', '24', real.path,
      ]);
      final mp3 = '${audio.path}/paso.mp3';
      await _ffmpeg(['-i', real.path, '-c:a', 'libmp3lame', '-b:a', '128k', mp3]);
      await _ffmpeg(['-i', mp3, '-c:a', 'flac', '-sample_fmt', 's16', fake.path]);
    });
    final realTrack = _track('real', 'Aurora inventada (FLAC real)', real);
    final fakeTrack = _track('falso', 'Aurora inventada (FLAC desde MP3)', fake);

    tester.view.physicalSize = const Size(1100, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final shotKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: UncontrolledProviderScope(container: container, child: const KijiApp()),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    Future<void> settle([int frames = 10]) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      }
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

    Future<String> xray(Track track, String capture) async {
      TrackInfoScreen.open(kijiNavigatorKey.currentContext!, track).ignore();
      await settle();
      for (var i = 0; i < 40 && find.byKey(const Key('xray-run')).evaluate().isEmpty; i++) {
        await settle(3);
      }
      await tester.tap(find.byKey(const Key('xray-run')));
      for (var i = 0; i < 120 && find.byKey(const Key('xray-result')).evaluate().isEmpty; i++) {
        await settle(3);
      }
      expect(find.byKey(const Key('xray-result')), findsOneWidget, reason: 'Rayos X terminó');
      await settle();
      final verdict = find.byWidgetPredicate(
        (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('xray-verdict-'),
      );
      final name = (tester.widget(verdict).key! as ValueKey<String>).value;
      final cutoff = find.textContaining('Llega hasta');
      debugPrint('=== PRUEBA: «${track.title}»: $name, ${(tester.widget(cutoff) as Text).data} ===');
      await shot(capture);
      Navigator.of(kijiNavigatorKey.currentContext!).pop();
      await settle();
      return name;
    }

    // La ficha del FLAC real: calidad desde la cabecera.
    final realVerdict = await xray(realTrack, 'rayos-x-flac-real');
    expect(realVerdict, 'xray-verdict-genuine');
    final fakeVerdict = await xray(fakeTrack, 'rayos-x-flac-desde-mp3');
    expect(fakeVerdict, 'xray-verdict-likelyLossySource');

    // El reproductor muestra la etiqueta de calidad del FLAC de 24 bits.
    final playback = container.read(playbackProvider.notifier);
    await tester.runAsync(() async {
      await playback.changeVolume(-container.read(playbackProvider).volume);
      await playback.playQueue([realTrack], startIndex: 0, from: 'Prueba');
    });
    await settle();
    PlayerScreen.open(kijiNavigatorKey.currentContext!).ignore();
    for (var i = 0; i < 30 && find.byKey(const Key('quality-badge')).evaluate().isEmpty; i++) {
      await settle(3);
    }
    expect(find.text('24-bit / 44,1 kHz'), findsOneWidget);
    await settle(20);
    await shot('reproductor-calidad');
    await tester.runAsync(playback.togglePlayPause);
  }, timeout: const Timeout(Duration(minutes: 6)));
}
