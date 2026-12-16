// «Volumen parejo» (1.0) en la app real de Windows (solo en la PC):
//   flutter test integration_test/volumen_parejo_test.dart -d windows
// Con una carpeta de datos temporal (nunca la de Kiji de la PC) y el volumen muy bajo: hace sonar dos tonos
// inventados (uno fuerte y uno suave) y revisa en mpv que el fuerte baja y el suave queda igual.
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
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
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

/// 40 s de un tono inventado de amplitud [amplitude] (de 32767).
File _tone(Directory dir, String name, int amplitude) {
  const rate = 22050, seconds = 40;
  const samples = rate * seconds;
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
    data.setInt16(44 + i * 2, (math.sin(2 * math.pi * 330 * i / rate) * amplitude).round(), Endian.little);
  }
  return File('${dir.path}/$name.wav')..writeAsBytesSync(data.buffer.asUint8List());
}

Track _track(String id, File file) => Track(
  id: 'local-$id',
  title: 'Tono $id',
  artist: 'Kiji (prueba)',
  coverColor: const Color(0xFF7C5CFF),
  audioUrl: file.path,
  source: TrackSource.local,
  durationMs: 40000,
);

/// El volumen que tiene mpv ahora (0–100), del reproductor que suena.
Future<double> _mpvVolume() async {
  for (final player in MediaKitPlayer.live.toList().reversed) {
    final value = double.tryParse(await player.debugProperty('volume') ?? '');
    if (value != null) return value;
  }
  return -1;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  testWidgets('Volumen parejo baja el tono fuerte y deja el suave', (tester) async {
    final root = Directory('${Directory.systemTemp.path}/kiji_volumen_parejo')..createSync(recursive: true);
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
            )
            .toJson(),
      ),
    );
    File('${support.path}/welcome.json').writeAsStringSync(jsonEncode({'seen': true}));
    final tones = Directory('${root.path}/tonos')..createSync(recursive: true);
    final loud = _track('fuerte', _tone(tones, 'fuerte', 26000));
    final soft = _track('suave', _tone(tones, 'suave', 2000));

    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const KijiApp()));
    await tester.pump(const Duration(seconds: 2));
    expect(container.read(settingsProvider).normalizeVolume, isTrue);

    final playback = container.read(playbackProvider.notifier);
    // Volumen de la app al 20 %: se oye poco y la cuenta se lee fácil en mpv.
    await tester.runAsync(() async {
      await playback.changeVolume(0.2 - container.read(playbackProvider).volume);
    });

    Future<double> settledVolume(Track track) async {
      var volume = -1.0;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
        if (container.read(playbackProvider).track?.id != track.id) continue;
        final now = await tester.runAsync(_mpvVolume) ?? -1;
        // Quieto dos lecturas seguidas y la canción ya analizada: es el volumen final.
        if (now >= 0 && now == volume && i > 6) break;
        volume = now;
      }
      return volume;
    }

    await tester.runAsync(() => playback.playQueue([loud, soft], startIndex: 0, from: 'Prueba'));
    final loudVolume = await settledVolume(loud);
    debugPrint('=== PRUEBA: tono fuerte, mpv en $loudVolume ===');
    await tester.runAsync(playback.nextTrack);
    final softVolume = await settledVolume(soft);
    debugPrint('=== PRUEBA: tono suave, mpv en $softVolume ===');

    expect(softVolume, greaterThan(0));
    // Fuerte (−5 dBFS): baja el tope, 12 dB (×0,25). Suave (−27 dBFS): igual.
    expect(loudVolume / softVolume, inInclusiveRange(0.18, 0.33));

    // Apagado: el fuerte vuelve a sonar como antes.
    await tester.runAsync(() async {
      await container.read(settingsProvider.notifier).update((s) => s.copyWith(normalizeVolume: false));
      await playback.playQueue([loud], startIndex: 0, from: 'Prueba');
    });
    final offVolume = await settledVolume(loud);
    debugPrint('=== PRUEBA: tono fuerte sin Volumen parejo, mpv en $offVolume ===');
    expect(offVolume, closeTo(softVolume, softVolume * 0.05));
    await tester.runAsync(playback.togglePlayPause);
  }, timeout: const Timeout(Duration(minutes: 4)));
}
