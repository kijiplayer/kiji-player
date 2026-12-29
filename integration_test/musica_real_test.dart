// Música del usuario en la app real de Windows (solo en la PC, a mano):
//   flutter test integration_test/musica_real_test.dart -d windows --dart-define=KIJI_MUSICA=<carpeta temporal>
// [KIJI_MUSICA] es una carpeta con COPIAS temporales (nunca la original, nunca en el repo ni en el CI). La prueba
// no escribe títulos ni artistas en el registro: solo cantidades, formatos y tiempos. Con datos temporales.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/audio_quality/data/audio_quality_source.dart';
import 'package:kiji_player/features/local_library/data/local_scan_store.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/version.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

const _music = String.fromEnvironment('KIJI_MUSICA');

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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.prefetchPlaylist = true;
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  testWidgets('Música real: escaneo, reproducir, saltar, sin silencios, mezcla y Rayos X', (tester) async {
    final root = Directory.systemTemp.createTempSync('kiji_musica_real_');
    PathProviderPlatform.instance = _TempPaths(root);
    final support = Directory('${root.path}/support')..createSync(recursive: true);
    File('${support.path}/settings.json').writeAsStringSync(
      jsonEncode(
        const AppSettings(checkUpdates: false, autoExtractorTests: false)
            .copyWith(
              language: 'es',
              styleChosen: true,
              personalized: true,
              lastSeenVersion: kijiVersion,
              normalizeVolume: true,
              gapless: true,
              crossfadeSeconds: 0,
            )
            .toJson(),
      ),
    );
    File('${support.path}/welcome.json').writeAsStringSync(jsonEncode({'seen': true}));

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const KijiApp()));
    await tester.pump(const Duration(seconds: 2));
    final playback = container.read(playbackProvider.notifier);

    Future<void> wait(Duration time) async {
      final end = DateTime.now().add(time);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      }
    }

    // 1. Escaneo: todas con duración.
    final watch = Stopwatch()..start();
    final tracks = (await tester.runAsync(() => LocalScanStore().scan(roots: [_music], force: true)))!;
    debugPrint(
      '=== PRUEBA: ${tracks.length} canciones en ${watch.elapsedMilliseconds} ms; '
      'con artista ${tracks.where((t) => t.artist.isNotEmpty).length}, '
      'con duración ${tracks.where((t) => t.durationMs > 0).length} ===',
    );
    expect(tracks.length, greaterThanOrEqualTo(3));
    expect(tracks.every((t) => t.durationMs > 0), isTrue);

    // 2. Suena cada una y salta a la mitad.
    await tester.runAsync(() => playback.changeVolume(0.1 - container.read(playbackProvider).volume));
    for (final (i, track) in tracks.indexed) {
      await tester.runAsync(() => playback.playQueue([track], startIndex: 0, from: 'Prueba'));
      await wait(const Duration(seconds: 2));
      final half = Duration(milliseconds: track.durationMs ~/ 2);
      await tester.runAsync(() => playback.seekTo(half));
      await wait(const Duration(seconds: 2));
      final s = container.read(playbackProvider);
      final extension = track.audioUrl.split('.').last.toLowerCase();
      debugPrint('=== PRUEBA: canción ${i + 1} ($extension): suena ${s.isPlaying}, tras saltar +${(s.position - half).inMilliseconds} ms ===');
      expect(s.isPlaying, isTrue);
      expect((s.position - half).inMilliseconds, inInclusiveRange(500, 6000));
    }

    // 3. Paso a la siguiente: sin silencios y con mezcla de 4 s.
    for (final crossfade in [0, 4]) {
      await container.read(settingsProvider.notifier).update((s) => s.copyWith(crossfadeSeconds: crossfade));
      await wait(const Duration(milliseconds: 500));
      await tester.runAsync(() => playback.playQueue(tracks.take(2).toList(), startIndex: 0, from: 'Prueba'));
      await wait(const Duration(seconds: 2));
      await tester.runAsync(
        () => playback.seekTo(container.read(playbackProvider).duration - const Duration(seconds: 14)),
      );
      final end = DateTime.now().add(const Duration(seconds: 30));
      while (DateTime.now().isBefore(end) && container.read(playbackProvider).track?.id != tracks[1].id) {
        await wait(const Duration(milliseconds: 200));
      }
      expect(container.read(playbackProvider).track?.id, tracks[1].id, reason: 'mezcla $crossfade: entró la siguiente');
      final start = container.read(playbackProvider).position;
      await wait(const Duration(seconds: 2));
      final s = container.read(playbackProvider);
      debugPrint('=== PRUEBA: mezcla $crossfade s: entró la siguiente y avanzó ${(s.position - start).inMilliseconds} ms en 2 s ===');
      expect(s.isPlaying, isTrue);
      expect((s.position - start).inMilliseconds, greaterThan(1000));
    }
    await tester.runAsync(playback.togglePlayPause);

    // 4. Rayos X de cada una.
    for (final (i, track) in tracks.indexed) {
      final ray = await tester.runAsync(() => xrayOf(track.audioUrl));
      debugPrint('=== PRUEBA: Rayos X ${i + 1}: ${ray?.sampleRate} Hz, llega hasta ${ray?.cutoffHz.round()} Hz ===');
      expect(ray, isNotNull);
      expect(ray!.cutoffHz, greaterThan(5000));
    }
  }, timeout: const Timeout(Duration(minutes: 6)));
}
