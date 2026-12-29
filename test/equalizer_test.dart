// ignore_for_file: experimental_member_use

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/equalizer/data/equalizer_engine.dart';
import 'package:kiji_player/features/equalizer/data/equalizer_notifier.dart';
import 'package:kiji_player/features/equalizer/domain/equalizer_model.dart';

/// Motor de sonido falso: anota lo último que se le pidió.
class FakeSoundEngine extends SoundEngine {
  FakeSoundEngine({this.centers = phoneBands, this.caps = const SoundCapabilities(bass: true, reverb: true)});

  static const phoneBands = [60.0, 230.0, 910.0, 3600.0, 14000.0];
  final List<double> centers;
  final SoundCapabilities caps;
  SoundMix? last;
  int? session;

  bool get enabled => last?.enabled ?? false;
  List<double>? get gains => last?.gains;

  @override
  bool get isSupported => true;
  @override
  Future<EqBands?> bands() async => EqBands(centers: centers, minDb: -15, maxDb: 15);
  @override
  Future<SoundCapabilities> capabilities() async => caps;
  @override
  void setAudioSession(int? id) => session = id;
  @override
  Future<void> apply(SoundMix mix) async => last = mix;
}

class _FakeMonitor extends AudioOutputMonitor {
  _FakeMonitor(this.output);
  AudioOutputKind output;
  final controller = StreamController<AudioOutputKind>.broadcast();

  void plug(AudioOutputKind kind) {
    output = kind;
    controller.add(kind);
  }

  @override
  Future<AudioOutputKind> current() async => output;
  @override
  Stream<AudioOutputKind> get changes => controller.stream;
}

/// Las capacidades del teléfono llegan justo mientras se lee la salida de audio.
class _LateCapsEngine extends FakeSoundEngine {
  final ready = Completer<void>();
  @override
  Future<SoundCapabilities> capabilities() => ready.future.then((_) => caps);
}

class _SlowMonitor extends _FakeMonitor {
  _SlowMonitor(super.output, this.engine);
  final _LateCapsEngine engine;
  @override
  Future<AudioOutputKind> current() async {
    engine.ready.complete();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    return output;
  }
}

// Deja correr los microtasks y futures pendientes (carga y aplicación).
Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 50));

/// Espera a que se cumpla [done] (con la PC cargada, una espera fija puede quedarse corta).
Future<void> _until(bool Function() done) async {
  final deadline = DateTime.now().add(const Duration(seconds: 3));
  while (!done() && DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

List<double> _gains(String presetId, [List<double> centers = FakeSoundEngine.phoneBands]) =>
    EqProfile(presetId: presetId).gainsFor(centers);

void main() {
  group('curva y presets', () {
    test('gainAt interpola en escala logarítmica y se queda en los extremos', () {
      const points = {100: 0.0, 1000: 10.0};
      expect(gainAt(points, 100), 0);
      expect(gainAt(points, 1000), 10);
      // 316 Hz está a mitad de camino entre 100 y 1000 en escala logarítmica.
      expect(gainAt(points, 316.2278), closeTo(5, 0.01));
      expect(gainAt(points, 20), 0);
      expect(gainAt(points, 20000), 10);
      expect(gainAt(const {}, 500), 0);
    });

    test('los presets de fábrica: Normal, Bajos, Voz, Rock, Electrónica, Acústico y Noche', () {
      expect(eqPresets.map((p) => p.label), ['Normal', 'Bajos', 'Voz', 'Rock', 'Electrónica', 'Acústico', 'Noche']);
      for (final preset in eqPresets) {
        expect(preset.points.keys, [for (final hz in tenBands) hz.round()], reason: preset.id);
      }
    });

    test('un preset de 10 bandas se adapta a las 5 de un teléfono y respeta su rango', () {
      const profile = EqProfile(presetId: 'bass');
      expect(profile.gainsFor(tenBands), [6, 6, 5, 3, 1, 0, 0, 0, 0, 0], reason: 'en la PC, tal cual');
      final phone = profile.gainsFor(FakeSoundEngine.phoneBands);
      expect(phone.first, 6);
      expect(phone[1], inInclusiveRange(3, 5));
      expect(phone.last, 0);
      // Un rango chico (±3 dB) recorta.
      expect(profile.gainsFor([60], min: -3, max: 3), [3]);
    });

    test('mover una banda pasa a Personalizado sin tocar las demás', () {
      final before = _gains('rock', tenBands);
      final edited = const EqProfile(presetId: 'rock').withBand(tenBands, 2, 6);
      expect(edited.presetId, EqProfile.custom);
      expect(edited.label, 'Personalizado');
      expect(edited.gainsFor(tenBands), [...before.take(2), 6, ...before.skip(3)]);
    });

    test('un perfil guardado con un preset que ya no existe queda Personalizado con la misma curva', () {
      final old = EqProfile.fromJson({'preset': 'pop'});
      expect(old.presetId, EqProfile.custom);
      expect(old.gainsFor(FakeSoundEngine.phoneBands), [-1, 2, 4, 2, -1]);
    });

    test('los ajustes se guardan y se leen igual; un archivo raro vuelve a lo de fábrica', () {
      const preset = EqUserPreset(id: 'a1', name: 'Mi preset', points: {60: 3, 14000: -2});
      final settings = const EqualizerSettings(enabled: true, perDevice: true).copyWith(
        byOutput: {
          AudioOutputKind.headphones: const EqProfile(presetId: 'bass'),
          AudioOutputKind.bluetooth: const EqProfile(presetId: EqProfile.custom, points: {60: 2, 14000: -1}),
          AudioOutputKind.speaker: EqProfile(presetId: preset.profileId, points: preset.points, name: preset.name),
        },
        userPresets: [preset],
        bass: 0.4,
        reverb: ReverbMode.room,
      );
      final back = EqualizerSettings.fromJson(settings.toJson());
      expect(back.enabled, isTrue);
      expect(back.perDevice, isTrue);
      expect(back.profileFor(AudioOutputKind.headphones).presetId, 'bass');
      expect(back.profileFor(AudioOutputKind.bluetooth).points, {60: 2, 14000: -1});
      expect(back.profileFor(AudioOutputKind.speaker).label, 'Mi preset');
      expect(back.userPresets.single.points, {60: 3, 14000: -2});
      expect(back.bass, 0.4);
      expect(back.reverb, ReverbMode.room);

      final weird = EqualizerSettings.fromJson({
        'enabled': 'sí',
        'general': {'preset': 'no-existe'},
        'byOutput': {'bluetooth': 7},
        'userPresets': [7, {'id': '', 'name': 'x'}],
        'bass': 9,
        'reverb': 'catedral',
      });
      expect(weird.enabled, isFalse);
      expect(weird.general.presetId, 'flat');
      expect(weird.userPresets, isEmpty);
      expect(weird.bass, 1);
      expect(weird.reverb, ReverbMode.off);
      expect(const EqualizerSettings().enabled, isFalse, reason: 'apagado de fábrica');
    });

    test('velocidad y tono se guardan solo si se eligió mantenerlos entre canciones', () {
      const passing = EqualizerSettings(enabled: true, speed: 1.5, semitones: 2);
      final notKept = EqualizerSettings.fromJson(passing.toJson());
      expect((notKept.speed, notKept.semitones), (1.0, 0));
      final kept = EqualizerSettings.fromJson(passing.copyWith(keepSpeedPitch: true).toJson());
      expect((kept.speed, kept.semitones), (1.5, 2));
      // Con "Efectos" apagado, el reproductor va siempre normal.
      expect(passing.copyWith(enabled: false).playbackRate, (speed: 1.0, pitch: 1.0));
      expect(passing.playbackRate.pitch, closeTo(1.1225, 0.0001), reason: '2 semitonos');
    });

    test('la salida se deduce de los dispositivos conectados', () {
      expect(outputKindFrom([AudioDeviceType.builtInSpeaker]), AudioOutputKind.speaker);
      expect(outputKindFrom([AudioDeviceType.builtInSpeaker, AudioDeviceType.bluetoothA2dp]),
          AudioOutputKind.bluetooth);
      expect(outputKindFrom([AudioDeviceType.wiredHeadphones]), AudioOutputKind.headphones);
      // El cable gana sobre el Bluetooth, como en Android.
      expect(outputKindFrom([AudioDeviceType.bluetoothA2dp, AudioDeviceType.wiredHeadset]),
          AudioOutputKind.headphones);
    });
  });

  group('margen de seguridad (para que no sature)', () {
    test('sin subas o con subas chicas no se toca el volumen', () {
      expect(headroomGain(centers: tenBands, gains: List.filled(10, 0)), 1);
      expect(headroomGain(centers: tenBands, gains: [3, 2, 0, 0, 0, 0, 0, 0, 0, -6]), 1, reason: 'hasta 3 dB, nada');
      expect(headroomGain(centers: tenBands, gains: List.filled(10, -5)), 1, reason: 'bajar nunca satura');
    });

    test('baja lo que pase de 3 dB en la banda que más sube, con los bajos sumados en las graves', () {
      double db(double gain) => 20 * math.log(gain) / math.ln10;
      // Preset Bajos (+6 en 31/62 Hz) y refuerzo al máximo (+10): 16 dB arriba → baja 13 dB.
      final bass = headroomGain(centers: tenBands, gains: const EqProfile(presetId: 'bass').gainsFor(tenBands), bass: 1);
      expect(db(bass), closeTo(-13, 0.01));
      // Agudos +9 y bajos al máximo (+10 en las graves): manda la que más sube, 10 dB → baja 7.
      expect(db(headroomGain(centers: tenBands, gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 9], bass: 1)), closeTo(-7, 0.01));
      // Sin ecualizador (bandas todavía no leídas), solo los bajos.
      expect(db(headroomGain(centers: const [], gains: const [], bass: 0.5)), closeTo(-2, 0.01));
    });

    test('el estado del ecualizador da el margen solo con "Efectos" encendido', () {
      const bands = EqBands(centers: tenBands, minDb: -12, maxDb: 12);
      const loud = EqualizerSettings(enabled: true, general: EqProfile(presetId: 'bass'), bass: 1);
      const on = EqualizerState(settings: loud, bands: bands, capabilities: SoundCapabilities(bass: true));
      expect(on.headroom, lessThan(0.3));
      expect(EqualizerState(settings: loud.copyWith(enabled: false), bands: bands).headroom, 1);
      const noBass = EqualizerState(settings: loud, bands: bands);
      expect(noBass.headroom, greaterThan(on.headroom), reason: 'sin refuerzo de bajos en el dispositivo, no se cuenta');
    });
  });

  group('PC (mpv)', () {
    test('la cadena de filtros: una banda por ganancia distinta de 0 y los bajos aparte', () {
      expect(mpvEffects(const SoundMix(enabled: false, gains: [3]), tenBands), isNull, reason: 'Efectos apagado');
      expect(mpvEffects(SoundMix(enabled: true, gains: List.filled(10, 0)), tenBands), isNull,
          reason: 'todo en 0: el audio sale tal cual, sin filtros');
      final chain = mpvEffects(
        const SoundMix(enabled: true, gains: [0, 4, 0, 0, 0, 0, 0, 0, 0, -2.5], bass: 0.5),
        tenBands,
      );
      expect(
        chain,
        'equalizer=f=62:t=o:w=1:g=4.0,equalizer=f=16000:t=o:w=1:g=-2.5,equalizer=f=70:t=o:w=2:g=5.0',
      );
    });

    test('el motor de la PC tiene 10 bandas y bajos, pero no reverb', () async {
      String? applied = 'sin llamar';
      final engine = MpvSoundEngine(setEffects: (effects) async => applied = effects);
      expect((await engine.bands())!.centers, tenBands);
      final caps = await engine.capabilities();
      expect(caps.bass, isTrue);
      expect(caps.reverb, isFalse);
      await engine.apply(const SoundMix(enabled: true, gains: [1]));
      expect(applied, 'equalizer=f=31:t=o:w=1:g=1.0');
    });

    test('8D en la PC: sin tocar los filtros de mpv, solo cuando cambia, y al cerrar queda apagado', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      const channel = MethodChannel('kiji/spatial');
      final calls = <Object?>[];
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method == 'set' ? call.arguments : call.method);
        return call.method == 'available' ? true : null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      String? filters = 'sin llamar';
      final engine = MpvSoundEngine(setEffects: (effects) async => filters = effects, spatialChannel: channel);
      expect((await engine.capabilities()).spatial, isTrue);
      await engine.apply(const SoundMix(enabled: true, gains: []));
      await engine.apply(const SoundMix(enabled: true, gains: [], spatial: true));
      await engine.apply(const SoundMix(enabled: true, gains: [], spatial: true, bass: 0));
      expect(filters, isNull);
      await engine.apply(const SoundMix(enabled: false, gains: [], spatial: true)); // «Efectos» apagado
      await engine.apply(const SoundMix(enabled: true, gains: [], spatial: true));
      await engine.dispose();
      expect(calls, ['available', true, false, true, false]);
    });
  });

  group('EqualizerNotifier', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('kiji_eq_'));
    tearDown(() async {
      await _settle();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    ProviderContainer container(FakeSoundEngine engine, _FakeMonitor monitor) {
      final c = ProviderContainer(overrides: [
        equalizerEngineProvider.overrideWithValue(engine),
        audioOutputMonitorProvider.overrideWithValue(monitor),
        equalizerProvider.overrideWith(() => EqualizerNotifier(directory: () async => dir)),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    test('Elegir un preset con los efectos apagados no los prende (queda elegido)', () async {
      final engine = FakeSoundEngine();
      final monitor = _FakeMonitor(AudioOutputKind.speaker);
      final c = container(engine, monitor);
      final eq = c.read(equalizerProvider.notifier);
      c.read(equalizerProvider);
      await _settle();
      await eq.setEnabled(false);
      await eq.selectPreset(AudioOutputKind.speaker, 'bass');
      expect(c.read(equalizerProvider).settings.enabled, isFalse);
      expect(c.read(equalizerProvider).settings.profileFor(AudioOutputKind.speaker).presetId, 'bass');
      expect(engine.enabled, isFalse);
    });

    test('Sonido 8D: apagado de fábrica, solo con efectos encendidos y solo donde hay cómo hacerlo', () async {
      final engine = FakeSoundEngine(caps: const SoundCapabilities(bass: true, reverb: true, spatial: true));
      final c = container(engine, _FakeMonitor(AudioOutputKind.speaker));
      final eq = c.read(equalizerProvider.notifier);
      c.read(equalizerProvider);
      await _settle();
      expect(c.read(equalizerProvider).settings.spatial, isFalse);
      expect(engine.last?.spatial ?? false, isFalse);
      await eq.setEnabled(true);
      await eq.setSpatial(true);
      expect(engine.last!.spatial, isTrue);
      expect(EqualizerSettings.fromJson(c.read(equalizerProvider).settings.toJson()).spatial, isTrue);

      // La PC (sin 8D): aunque quede guardado, no se pide.
      final pc = FakeSoundEngine();
      final c2 = container(pc, _FakeMonitor(AudioOutputKind.speaker));
      c2.read(equalizerProvider);
      await _until(() => pc.last != null);
      await _settle();
      expect(c2.read(equalizerProvider).settings.spatial, isTrue);
      expect(pc.last!.spatial, isFalse);
    });

    test('apagado de fábrica: no cambia el sonido', () async {
      final engine = FakeSoundEngine();
      final c = container(engine, _FakeMonitor(AudioOutputKind.speaker));
      c.read(equalizerProvider);
      await _settle();
      expect(engine.enabled, isFalse);
      expect(engine.gains, [0, 0, 0, 0, 0]);
    });

    test('perfil por dispositivo: cambia solo al conectar los auriculares y se recuerda', () async {
      final engine = FakeSoundEngine();
      final monitor = _FakeMonitor(AudioOutputKind.speaker);
      final c = container(engine, monitor);
      final eq = c.read(equalizerProvider.notifier);
      c.read(equalizerProvider);
      await _settle();

      await eq.setEnabled(true);
      await eq.selectPreset(AudioOutputKind.speaker, 'vocal');
      expect(engine.enabled, isTrue);
      expect(engine.gains, _gains('vocal'));

      // Al activar el perfil por dispositivo, cada salida arranca igual que
      // el general: el sonido no cambia de golpe.
      await eq.setPerDevice(true);
      expect(engine.gains, _gains('vocal'));
      await eq.selectPreset(AudioOutputKind.headphones, 'bass');
      expect(engine.gains, _gains('vocal'), reason: 'suena el parlante, no los auriculares');

      monitor.plug(AudioOutputKind.headphones);
      await _until(() => c.read(equalizerProvider).output == AudioOutputKind.headphones && engine.gains?.first == 6);
      expect(engine.gains, _gains('bass'));

      monitor.plug(AudioOutputKind.speaker);
      await _until(() => engine.gains?.first == _gains('vocal').first);
      expect(engine.gains, _gains('vocal'));

      // Otra sesión lee lo mismo del disco.
      final engine2 = FakeSoundEngine();
      final c2 = container(engine2, _FakeMonitor(AudioOutputKind.headphones));
      c2.read(equalizerProvider);
      await c2.read(equalizerProvider.notifier).loaded;
      await _until(() => engine2.gains?.first == 6);
      expect(c2.read(equalizerProvider).settings.perDevice, isTrue);
      expect(engine2.enabled, isTrue);
      expect(engine2.gains, _gains('bass'));
    });

    test('mover una banda guarda un perfil personalizado y enciende los efectos', () async {
      final engine = FakeSoundEngine();
      final c = container(engine, _FakeMonitor(AudioOutputKind.speaker));
      c.read(equalizerProvider);
      await _settle();
      await c.read(equalizerProvider.notifier).setBand(AudioOutputKind.speaker, 4, -4.5);
      final state = c.read(equalizerProvider);
      expect(state.activeProfile.presetId, EqProfile.custom);
      expect(state.settings.enabled, isTrue, reason: 'si no, el cambio no se oiría');
      expect(engine.gains, [0, 0, 0, 0, -4.5]);
    });

    test('presets propios: guardar, renombrar y borrar sin que cambie lo que suena', () async {
      final engine = FakeSoundEngine();
      final c = container(engine, _FakeMonitor(AudioOutputKind.speaker));
      final eq = c.read(equalizerProvider.notifier);
      c.read(equalizerProvider);
      await _settle();
      await eq.setBand(AudioOutputKind.speaker, 0, 5);
      await eq.saveUserPreset(AudioOutputKind.speaker, '  Para el auto ');
      var state = c.read(equalizerProvider);
      final preset = state.settings.userPresets.single;
      expect(preset.name, 'Para el auto');
      expect(state.activeProfile.label, 'Para el auto');
      expect(engine.gains, [5, 0, 0, 0, 0]);

      await eq.selectPreset(AudioOutputKind.speaker, 'rock');
      await eq.selectPreset(AudioOutputKind.speaker, preset.profileId);
      expect(engine.gains, [5, 0, 0, 0, 0], reason: 'volver a elegirlo suena igual');

      await eq.renameUserPreset(preset.id, 'Auto');
      state = c.read(equalizerProvider);
      expect(state.settings.userPresets.single.name, 'Auto');
      expect(state.activeProfile.label, 'Auto', reason: 'el perfil que lo usa se renombra también');

      await eq.deleteUserPreset(preset.id);
      state = c.read(equalizerProvider);
      expect(state.settings.userPresets, isEmpty);
      expect(state.activeProfile.presetId, EqProfile.custom);
      expect(engine.gains, [5, 0, 0, 0, 0], reason: 'lo que suena no cambia');
    });

    test('bajos y reverb llegan al motor solo donde existen', () async {
      final engine = FakeSoundEngine(caps: const SoundCapabilities(bass: true));
      final c = container(engine, _FakeMonitor(AudioOutputKind.speaker));
      final eq = c.read(equalizerProvider.notifier);
      c.read(equalizerProvider);
      await _settle();
      await eq.setBass(0.6);
      await eq.setReverb(ReverbMode.stadium);
      expect(engine.last?.bass, 0.6);
      expect(engine.last?.reverb, ReverbMode.off, reason: 'este dispositivo no tiene reverb');
      expect(c.read(equalizerProvider).settings.reverb, ReverbMode.stadium, reason: 'queda elegida igual');
      eq.audioSessionChanged(42);
      expect(engine.session, 42);
    });

    test('lo que tiene el teléfono no se pierde si la salida de audio tarda en leerse', () async {
      // Pasaba en Android: las capacidades llegaban mientras se leía la salida, y se pisaban con el estado viejo.
      // Las secciones de bajos, reverb y 8D desaparecían hasta volver a abrir Kiji.
      final engine = _LateCapsEngine();
      final c = container(engine, _SlowMonitor(AudioOutputKind.speaker, engine));
      final eq = c.read(equalizerProvider.notifier);
      c.read(equalizerProvider);
      await eq.loaded;
      await eq.setBass(1);
      final state = c.read(equalizerProvider);
      expect(state.capabilities.bass, isTrue);
      expect(state.bands, isNotNull);
      expect(state.headroom, lessThan(1), reason: 'con los bajos al máximo hace falta margen');
      expect(engine.last?.bass, 1);
    });

    test('velocidad y tono vuelven a lo normal con otra canción, salvo que se mantengan', () async {
      final c = container(FakeSoundEngine(), _FakeMonitor(AudioOutputKind.speaker));
      final eq = c.read(equalizerProvider.notifier);
      c.read(equalizerProvider);
      await _settle();
      await eq.setSpeed(1.25);
      await eq.setSemitones(-3);
      expect(c.read(equalizerProvider).settings.playbackRate.speed, 1.25);
      await eq.trackChanged();
      expect(c.read(equalizerProvider).settings.speedPitchNormal, isTrue);

      await eq.setKeepSpeedPitch(true);
      await eq.setSpeed(0.75);
      await eq.trackChanged();
      expect(c.read(equalizerProvider).settings.speed, 0.75);
      await eq.resetSpeedPitch();
      expect(c.read(equalizerProvider).settings.speedPitchNormal, isTrue);
    });
  });
}
