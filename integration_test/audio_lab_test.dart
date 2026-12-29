// Audio Lab (1.0) en la app real de Windows (solo en la PC):
//   flutter test integration_test/audio_lab_test.dart -d windows
// Con una carpeta de datos temporal (nunca la de Kiji de la PC) y el volumen bajo:
// 1. Sin silencios: dos tonos inventados pasan de uno a otro sin recargar (la app nunca queda «sin cargar»).
// 2. YouTube: «Volumen parejo» usa el dato de volumen que manda YouTube, y dos canciones por streaming también
//    pasan sin silencios.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:just_audio_media_kit/mediakit_player.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/audio_quality/data/yt_audio_info_store.dart';
import 'package:kiji_player/features/loudness/domain/loudness.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/yt_music/data/ytm_client.dart';
import 'package:kiji_player/features/yt_music/domain/yt_track_mapper.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/version.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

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

/// [seconds] s de un tono inventado de [hz].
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
    data.setInt16(44 + i * 2, (math.sin(2 * math.pi * hz * i / rate) * 6000).round(), Endian.little);
  }
  return File('${dir.path}/$name.wav')..writeAsBytesSync(data.buffer.asUint8List());
}

Track _local(String id, File file, int seconds) => Track(
  id: 'local-$id',
  title: 'Tono $id',
  artist: 'Kiji (prueba)',
  coverColor: const Color(0xFF7C5CFF),
  audioUrl: file.path,
  source: TrackSource.local,
  durationMs: seconds * 1000,
);

Future<double> _mpvVolume() async {
  for (final player in MediaKitPlayer.live.toList().reversed) {
    final value = double.tryParse(await player.debugProperty('volume') ?? '');
    if (value != null) return value;
  }
  return -1;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.prefetchPlaylist = true;
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  testWidgets('Audio Lab: sin silencios y Volumen parejo con YouTube', (tester) async {
    final root = Directory('${Directory.systemTemp.path}/kiji_audio_lab')..createSync(recursive: true);
    for (final old in ['support', 'cache', 'tonos']) {
      if (Directory('${root.path}/$old').existsSync()) Directory('${root.path}/$old').deleteSync(recursive: true);
    }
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
    final tones = Directory('${root.path}/tonos')..createSync(recursive: true);

    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const KijiApp()));
    await tester.pump(const Duration(seconds: 2));
    expect(container.read(settingsProvider).gapless, isTrue);
    final playback = container.read(playbackProvider.notifier);
    await tester.runAsync(() async {
      await playback.changeVolume(0.2 - container.read(playbackProvider).volume);
    });

    Future<void> wait(Duration time) async {
      final end = DateTime.now().add(time);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      }
    }

    /// Espera el paso de [from] a [to] y revisa que no haya recargado: la app nunca queda «sin cargar»
    /// y la siguiente avanza enseguida.
    Future<void> expectGapless(Track from, Track to, {Duration limit = const Duration(seconds: 40)}) async {
      var queued = false;
      var unloaded = false;
      final end = DateTime.now().add(limit);
      while (DateTime.now().isBefore(end)) {
        await wait(const Duration(milliseconds: 200));
        final s = container.read(playbackProvider);
        queued |= playback.debugGaplessQueued;
        if (!s.isInitialized) unloaded = true;
        if (s.track?.id == to.id) break;
      }
      final s = container.read(playbackProvider);
      expect(s.track?.id, to.id, reason: '«${to.title}» entró');
      expect(queued, isTrue, reason: 'la siguiente se agregó a la lista del reproductor antes del final');
      expect(unloaded, isFalse, reason: 'no se volvió a cargar nada');
      final start = s.position;
      await wait(const Duration(seconds: 2));
      final advanced = container.read(playbackProvider).position - start;
      debugPrint(
        '=== PRUEBA: «${from.title}» → «${to.title}» sin corte; avanzó ${advanced.inMilliseconds} ms en 2 s ===',
      );
      expect(advanced.inMilliseconds, greaterThan(1200));
      expect(container.read(playbackProvider).isPlaying, isTrue);
    }

    // 1. Tonos locales: 15 s cada uno, se salta a 10 s del primero.
    final a = _local('A', _tone(tones, 'a', 440, 15), 15);
    final b = _local('B', _tone(tones, 'b', 660, 15), 15);
    await tester.runAsync(() => playback.playQueue([a, b], startIndex: 0, from: 'Prueba'));
    await wait(const Duration(seconds: 2));
    await tester.runAsync(() => playback.seekTo(const Duration(seconds: 10)));
    await expectGapless(a, b);

    // 2. YouTube por streaming: Volumen parejo con el dato de YouTube, y sin silencios entre dos.
    final client = YtMusicClient();
    final yt = <Track>[];
    await tester.runAsync(() async {
      for (final q in ['daft punk one more time', 'queen dont stop me now']) {
        final results = await client.search(q, songsOnly: true);
        yt.add(ytTrackFromResult(results.first, audioUrl: ''));
      }
    });
    await tester.runAsync(() => playback.playQueue(yt, startIndex: 0, from: 'Prueba YouTube'));
    var info = await tester.runAsync<AudioFormatInfo?>(() => YtAudioInfoStore.instance.get(yt[0].youtubeVideoId!));
    for (var i = 0; i < 60 && (info?.loudnessDb == null || !container.read(playbackProvider).isPlaying); i++) {
      await wait(const Duration(milliseconds: 500));
      info = await tester.runAsync<AudioFormatInfo?>(() => YtAudioInfoStore.instance.get(yt[0].youtubeVideoId!));
    }
    final db = info?.loudnessDb;
    debugPrint(
      '=== PRUEBA: «${yt[0].title}»: ${info?.mime}, ${info?.kbps} kbps, ${info?.sampleRate} Hz, loudnessDb $db ===',
    );
    expect(db, isNotNull, reason: 'YouTube manda el volumen de la canción');
    await wait(const Duration(seconds: 1));
    final expected = 0.2 * youTubeNormalizationGain(db!) * 100;
    final volume = await tester.runAsync(_mpvVolume) ?? -1;
    debugPrint('=== PRUEBA: mpv en $volume (esperado ${expected.toStringAsFixed(2)}) ===');
    expect(volume, closeTo(expected, 0.6));

    final duration = container.read(playbackProvider).duration;
    await tester.runAsync(() => playback.seekTo(duration - const Duration(seconds: 14)));
    await expectGapless(yt[0], yt[1], limit: const Duration(seconds: 60));
    await tester.runAsync(playback.togglePlayPause);
  }, timeout: const Timeout(Duration(minutes: 6)));
}
