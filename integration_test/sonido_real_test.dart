// Sonido con música de verdad en Android: ecualizador, bajos, 8D, Volumen parejo y mezcla, con canciones que tienen
// grandes cambios de volumen, mucho bajo o están grabadas muy fuerte.
//   dart run tool/qa_android.dart integracion --solo sonido_real
// Las canciones NO están en el repo ni en el CI: son copias temporales de música libre que se ponen a mano en
// `files/musica` de Kiji Dev, solo en un emulador (run-as). Sin ellas, la prueba no hace nada.
// Con el emulador grabando su salida (QEMU_AUDIO_DRV=wav), cada tramo queda separado por un silencio y se mide
// aparte: recortes, saltos y cortes. El registro dice el orden de los tramos (nombres de archivo, sin títulos).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kiji_player/features/equalizer/data/equalizer_notifier.dart';
import 'package:kiji_player/features/equalizer/domain/equalizer_model.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/system_media/data/system_media_controls_factory.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/system_media_provider.dart';

/// Desde qué segundo suena cada una (su parte más fuerte), si el archivo está.
const _from = {'orquesta_crece': 100, 'dubstep': 17, 'rock_fuerte': 67, 'piano_suave': 95, 'cancion_voz': 134};
const _seconds = 12;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('música real con cada efecto', (tester) async {
    final music = Directory('${Directory.systemTemp.parent.path}/files/musica');
    if (!Platform.isAndroid || !music.existsSync()) return;
    final files = music.listSync().whereType<File>().toList()..sort((a, b) => a.path.compareTo(b.path));
    String nameOf(File f) => f.uri.pathSegments.last.split('.').first;
    Track track(File f, [String suffix = '']) => Track(
      id: 'local-prueba-${nameOf(f)}$suffix',
      title: nameOf(f),
      artist: 'Prueba',
      coverColor: const Color(0xFF7C5CFF),
      audioUrl: f.path,
      source: TrackSource.local,
    );
    final dir = Directory.systemTemp.createTempSync('kiji_sonido');
    final container = ProviderContainer(overrides: [
      settingsProvider.overrideWith(() => SettingsNotifier(directory: () async => dir)),
      equalizerProvider.overrideWith(() => EqualizerNotifier(directory: () async => dir)),
      systemMediaControlsProvider.overrideWithValue(const NoSystemMediaControls()),
    ]);
    addTearDown(container.dispose);
    final settings = container.read(settingsProvider.notifier);
    await settings.loaded;
    await settings.update((s) => s.copyWith(crossfadeSeconds: 0, rememberQueue: false, normalizeVolume: false));
    final playback = container.read(playbackProvider.notifier);
    final sound = container.read(equalizerProvider.notifier);
    container.listen(equalizerProvider, (_, _) {});
    await tester.runAsync(() async {
      Future<void> wait(num seconds) => Future<void>.delayed(Duration(milliseconds: (seconds * 1000).round()));

      Future<void> stretch(String name, File file) async {
        final from = _from[nameOf(file)] ?? 30;
        await playback.seekTo(Duration(seconds: from));
        await wait(0.3);
        if (!container.read(playbackProvider).isPlaying) await playback.togglePlayPause();
        await wait(_seconds);
        final s = container.read(playbackProvider);
        debugPrint('=== TRAMO: $name | ${nameOf(file)} | desde $from | en ${s.position.inMilliseconds} ms | '
            'margen ${container.read(equalizerProvider).headroom.toStringAsFixed(3)} ===');
        expect(s.isPlaying, isTrue, reason: '$name con ${nameOf(file)}');
        expect(s.position.inSeconds, greaterThan(from + _seconds - 4), reason: '$name: no se trabó');
        await playback.pause();
        await wait(1.5);
      }

      final effects = <(String, Future<void> Function())>[
        ('sin efectos', () => sound.setEnabled(false)),
        ('bajos al maximo', () => sound.setBass(1)),
        ('preset bajos + bajos', () => sound.selectPreset(AudioOutputKind.speaker, 'bass')),
        ('electronica', () async {
          await sound.setBass(0);
          await sound.selectPreset(AudioOutputKind.speaker, 'electronic');
        }),
        ('8D', () async {
          await sound.selectPreset(AudioOutputKind.speaker, 'flat');
          await sound.setSpatial(true);
        }),
        ('8D + electronica + bajos', () async {
          await sound.selectPreset(AudioOutputKind.speaker, 'electronic');
          await sound.setBass(1);
        }),
      ];
      for (final file in files) {
        await sound.setSpatial(false);
        await sound.setBass(0);
        await sound.selectPreset(AudioOutputKind.speaker, 'flat');
        await playback.playQueue([track(file)], from: 'Prueba');
        await playback.pause();
        await wait(1.5);
        for (final (name, set) in effects) {
          await set();
          await wait(0.3);
          await stretch(name, file);
        }
      }

      // Volumen parejo: la primera vez espera el análisis (fuera de lo que se mide).
      await sound.setEnabled(false);
      await settings.update((s) => s.copyWith(normalizeVolume: true));
      for (final file in files) {
        await playback.playQueue([track(file)], from: 'Prueba');
        await playback.pause();
        await wait(8);
        await stretch('volumen parejo', file);
      }

      // Mezcla de 5 s entre una muy fuerte y una suave (y al revés), con Volumen parejo.
      await settings.update((s) => s.copyWith(crossfadeSeconds: 5));
      for (var i = 0; i + 1 < files.length; i++) {
        await playback.playQueue([track(files[i]), track(files[i + 1])], from: 'Prueba');
        await wait(2);
        final length = container.read(playbackProvider).duration;
        await playback.pause();
        await wait(6);
        await playback.seekTo(length - const Duration(seconds: 14));
        await playback.togglePlayPause();
        await wait(20);
        final s = container.read(playbackProvider);
        debugPrint('=== TRAMO: mezcla | ${nameOf(files[i])} > ${nameOf(files[i + 1])} | en ${s.position.inMilliseconds} ms ===');
        expect(s.track?.id, track(files[i + 1]).id);
        expect(s.isPlaying, isTrue);
        await playback.pause();
        await wait(1.5);
      }
    });
  }, timeout: const Timeout(Duration(minutes: 20)));
}
