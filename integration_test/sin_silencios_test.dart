// Sin silencios de verdad: cuatro canciones que no traen su duración (como las de una carpeta WebDAV) pasan de una a
// otra sin volver a cargar nada. Antes, tras una transición sin corte la duración quedaba en 0 y la siguiente cortaba.
//   dart run tool/qa_android.dart integracion --solo sin_silencios     (en la PC: flutter test … -d windows)
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/system_media/data/system_media_controls_factory.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/system_media_provider.dart';

import 'support/demo_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.prefetchPlaylist = true;
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  testWidgets('todas las transiciones entran sin corte, aunque la canción no traiga su duración', (tester) async {
    final dir = Directory.systemTemp.createTempSync('kiji_sin_silencios');
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(() => SettingsNotifier(directory: () async => dir)),
        systemMediaControlsProvider.overrideWithValue(const NoSystemMediaControls()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(settingsProvider.notifier).loaded;
    await container
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(gapless: true, crossfadeSeconds: 0, rememberQueue: false));
    final player = container.read(playbackProvider.notifier);
    final tracks = [
      for (var i = 0; i < 4; i++)
        Track(
          id: 'local-tono-$i',
          title: 'Tono $i',
          artist: 'Prueba',
          coverColor: const Color(0xFF7C5CFF),
          audioUrl: (File('${dir.path}/tono_$i.wav')..writeAsBytesSync(demoTone(16, 220.0 + 60 * i))).path,
          source: TrackSource.local,
        ),
    ];
    await tester.runAsync(() async {
      await player.playQueue(tracks);
      await player.changeVolume(-1); // en silencio
      for (var i = 1; i < tracks.length; i++) {
        var queued = false;
        var unloaded = false;
        final end = DateTime.now().add(const Duration(seconds: 30));
        while (container.read(playbackProvider).track?.id != tracks[i].id && DateTime.now().isBefore(end)) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          queued |= player.debugGaplessQueued;
          unloaded |= !container.read(playbackProvider).isInitialized;
        }
        await Future<void>.delayed(const Duration(seconds: 1));
        final s = container.read(playbackProvider);
        expect(s.track?.id, tracks[i].id);
        expect(queued, isTrue, reason: 'la $i se agregó antes del final');
        expect(unloaded, isFalse, reason: 'la $i no se volvió a cargar');
        expect(s.duration.inSeconds, 16, reason: 'la $i, con su duración');
      }
      await player.pause();
    });
  }, timeout: const Timeout(Duration(minutes: 3)));
}
