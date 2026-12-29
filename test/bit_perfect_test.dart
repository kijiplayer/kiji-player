import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/audio_quality/data/audio_quality_source.dart';
import 'package:kiji_player/features/audio_quality/domain/audio_quality.dart';
import 'package:kiji_player/features/bit_perfect/bit_perfect.dart';
import 'package:kiji_player/features/equalizer/data/equalizer_engine.dart';
import 'package:kiji_player/features/equalizer/data/equalizer_notifier.dart';
import 'package:kiji_player/features/equalizer/domain/equalizer_model.dart';
import 'package:kiji_player/features/equalizer/presentation/sound_screen.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';

/// Un DAC inventado, que anota lo que se le pide.
class _Dac implements DacOutput {
  _Dac({this.device = 'DAC de prueba', this.rates = const [44100, 48000], this.old = false});
  String? device;
  List<int> rates;
  bool old;
  int? rate;
  int clears = 0;

  @override
  Future<DacStatus?> status() async => old ? null : (device: device, rates: rates);
  @override
  Future<bool> apply(int hz) async {
    rate = hz;
    return true;
  }

  @override
  Future<void> clear() async {
    rate = null;
    clears++;
  }
}

class _Engine extends SoundEngine {
  SoundMix? last;
  @override
  bool get isSupported => true;
  @override
  Future<EqBands?> bands() async => const EqBands(centers: tenBands, minDb: -12, maxDb: 12);
  @override
  Future<SoundCapabilities> capabilities() async => const SoundCapabilities(bass: true);
  @override
  Future<void> apply(SoundMix mix) async => last = mix;
}

class _Settings extends SettingsNotifier {
  _Settings(this.initial);
  final AppSettings initial;
  @override
  AppSettings build() => initial;
  @override
  Future<void> update(AppSettings Function(AppSettings) change) async => state = change(state);
}

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => _with(null);
  void show(Track track) => state = _with(track);
  static PlaybackState _with(Track? track) => PlaybackState(
    track: track,
    queue: [?track],
    currentIndex: 0,
    isPlaying: track != null,
    isInitialized: true,
    position: Duration.zero,
    duration: const Duration(minutes: 3),
    repeatMode: PlaybackRepeatMode.off,
    shuffleEnabled: false,
  );
}

Track _song(String id) => Track(id: id, title: id, artist: 'Mira Solenne', coverColor: Colors.teal, audioUrl: id, source: TrackSource.local);

Future<Directory> _noDisk() async => throw const FileSystemException('sin disco en el test');

void main() {
  late _Dac dac;
  late _Engine engine;

  ProviderContainer make({bool on = true, DacOutput? output}) {
    engine = _Engine();
    final c = ProviderContainer(overrides: [
      dacOutputProvider.overrideWithValue(output),
      equalizerEngineProvider.overrideWithValue(engine),
      audioOutputMonitorProvider.overrideWithValue(const FixedOutputMonitor()),
      equalizerProvider.overrideWith(() => EqualizerNotifier(directory: _noDisk)),
      settingsProvider.overrideWith(() => _Settings(AppSettings(bitPerfect: on))),
      playbackProvider.overrideWith(_Playback.new),
      // La frecuencia va en el nombre: «cancion-96000».
      trackAudioFactsProvider.overrideWith(
        (ref, key) async => TrackAudioFacts(
          quality: AudioQuality(codec: 'FLAC', lossless: true, sampleRate: int.tryParse(key.id.split('-').last)),
          origin: TrackAudioOrigin.local,
        ),
      ),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 30));

  test('Apagada de fábrica, y se guarda', () {
    expect(const AppSettings().bitPerfect, isFalse);
    expect(AppSettings.fromJson(const AppSettings(bitPerfect: true).toJson()).bitPerfect, isTrue);
  });

  test('Sigue la frecuencia de cada canción; si el DAC no la acepta, suena como siempre', () async {
    dac = _Dac();
    final c = make(output: dac);
    c.listen(bitPerfectProvider, (_, _) {});
    final playback = c.read(playbackProvider.notifier) as _Playback;
    await c.read(equalizerProvider.notifier).setBass(0.5);
    await settle();
    expect(c.read(bitPerfectProvider).available, isTrue);
    expect(c.read(bitPerfectProvider).active, isFalse, reason: 'sin canción');
    expect(engine.last!.enabled, isTrue);

    playback.show(_song('cancion-44100'));
    await settle();
    expect(dac.rate, 44100);
    expect(c.read(bitPerfectProvider).active, isTrue);
    // Kiji no toca el sonido: sin efectos ni margen, pero lo elegido sigue guardado.
    expect(engine.last!.enabled, isFalse);
    expect(c.read(equalizerProvider).headroom, 1);
    expect(c.read(equalizerProvider).settings.bass, 0.5);

    playback.show(_song('cancion-48000'));
    await settle();
    expect(dac.rate, 48000);

    playback.show(_song('cancion-96000'));
    await settle();
    expect(dac.rate, isNull);
    expect(c.read(bitPerfectProvider).active, isFalse);
    expect(engine.last!.enabled, isTrue, reason: 'los efectos vuelven solos');
  });

  test('Al apagarla o desenchufar el DAC, vuelve la salida de siempre', () async {
    dac = _Dac();
    final c = make(output: dac);
    c.listen(bitPerfectProvider, (_, _) {});
    (c.read(playbackProvider.notifier) as _Playback).show(_song('cancion-44100'));
    await settle();
    expect(c.read(bitPerfectProvider).active, isTrue);
    dac
      ..device = null
      ..rates = const [];
    await c.read(bitPerfectProvider.notifier).refresh();
    expect(c.read(bitPerfectProvider).active, isFalse);
    expect(dac.clears, 1);
    expect(c.read(equalizerProvider).bypassed, isFalse);
    dac
      ..device = 'DAC de prueba'
      ..rates = const [44100];
    await c.read(bitPerfectProvider.notifier).refresh();
    expect(c.read(bitPerfectProvider).active, isTrue);
    await c.read(settingsProvider.notifier).update((s) => s.copyWith(bitPerfect: false));
    await settle();
    expect(c.read(bitPerfectProvider).active, isFalse);
    expect(dac.rate, isNull);
  });

  test('Apagada, o en un Android de antes: no se pide nada', () async {
    dac = _Dac();
    final c = make(on: false, output: dac);
    c.listen(bitPerfectProvider, (_, _) {});
    (c.read(playbackProvider.notifier) as _Playback).show(_song('cancion-44100'));
    await settle();
    expect(dac.rate, isNull);
    final old = _Dac(old: true);
    final d = make(output: old);
    d.listen(bitPerfectProvider, (_, _) {});
    (d.read(playbackProvider.notifier) as _Playback).show(_song('cancion-44100'));
    await settle();
    expect(d.read(bitPerfectProvider).available, isFalse);
    expect(old.rate, isNull);
  });

  testWidgets('En Sonido: el aviso y cómo está; donde no se ofrece, no aparece', (tester) async {
    tester.view.physicalSize = const Size(480, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> open(ProviderContainer c) async {
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: SoundScreen(perDeviceAvailable: false)),
      ));
      await tester.pumpAndSettle();
    }

    await open(make(on: false, output: _Dac(device: null, rates: const [])));
    expect(find.textContaining('empieza con el volumen del DAC bajo'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sound-bit-perfect')));
    await tester.pumpAndSettle();
    expect(find.textContaining('No hay un DAC USB compatible conectado.'), findsOneWidget);
    await open(make());
    expect(find.byKey(const Key('sound-bit-perfect')), findsNothing);
  });
}
