import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/playback_provider.dart';
import '../audio_quality/data/audio_quality_source.dart';
import '../dev_tools/dev_build.dart';
import '../equalizer/data/equalizer_engine.dart';
import '../equalizer/data/equalizer_notifier.dart';
import '../settings/data/settings_store.dart';

/// Salida bit-perfect por un DAC USB: la música llega al DAC sin que el sistema la mezcle ni la convierta.
abstract class DacOutput {
  /// null: este equipo no puede (menos de Android 14, PC). Sin DAC compatible, [DacStatus.device] es null.
  Future<DacStatus?> status();

  /// Pide la salida directa a [rate] Hz. false: el DAC no acepta esa frecuencia y suena como siempre.
  Future<bool> apply(int rate);

  /// Vuelve a la salida de siempre.
  Future<void> clear();
}

typedef DacStatus = ({String? device, List<int> rates});

/// Android 14+ (`BitPerfect.kt`).
class AndroidDacOutput implements DacOutput {
  static const _channel = MethodChannel('kiji/dac');

  @override
  Future<DacStatus?> status() async {
    final found = await _channel.invokeMapMethod<String, Object?>('status');
    if (found == null) return null;
    return (device: found['device'] as String?, rates: (found['rates'] as List? ?? const []).cast<int>());
  }

  @override
  Future<bool> apply(int rate) async => await _channel.invokeMethod<bool>('apply', rate) ?? false;

  @override
  Future<void> clear() => _channel.invokeMethod<void>('clear');
}

/// Dónde se ofrece. null: no aparece en ningún lado. Falta oírla con un DAC de verdad: hasta entonces, solo en Kiji Dev
/// (cuando se pruebe: quitar `isDevBuild` y pasar el permiso de `src/dev/AndroidManifest.xml` al principal).
final dacOutputProvider = Provider<DacOutput?>(
  (ref) => isDevBuild && !kIsWeb && Platform.isAndroid ? AndroidDacOutput() : null,
);

class BitPerfectState {
  const BitPerfectState({this.available = false, this.device, this.trackRate, this.active = false});

  /// Este Android puede (14 o más nuevo).
  final bool available;

  /// El DAC conectado, si hay uno compatible.
  final String? device;

  /// La frecuencia de la canción que suena.
  final int? trackRate;

  /// La música va directa al DAC ahora.
  final bool active;
}

final bitPerfectProvider = NotifierProvider<BitPerfectNotifier, BitPerfectState>(BitPerfectNotifier.new);

/// Sigue a la canción, al ajuste y a los auriculares: cada vez que algo cambia, pide la salida directa con la frecuencia de
/// la canción, o la suelta. Mientras está activa, Kiji no toca el sonido (ver [EqualizerNotifier.setBypassed]).
class BitPerfectNotifier extends Notifier<BitPerfectState> {
  DacOutput? _output;
  ProviderSubscription<AsyncValue<TrackAudioFacts>>? _facts;
  int? _rate;
  bool _held = false;
  Future<void> _work = Future.value();

  @override
  BitPerfectState build() {
    _output = ref.watch(dacOutputProvider);
    if (_output == null) return const BitPerfectState();
    ref.listen(settingsProvider.select((s) => s.bitPerfect), (_, _) => refresh());
    ref.listen(playbackProvider.select((s) => s.track == null ? null : trackKey(s.track!)), (_, key) {
      _facts?.close();
      _rate = null;
      _facts = key == null
          ? null
          : ref.listen(trackAudioFactsProvider(key), (_, next) {
              final rate = next.value?.quality?.sampleRate;
              if (rate == null || rate == _rate) return;
              _rate = rate;
              refresh();
            }, fireImmediately: true);
    }, fireImmediately: true);
    final changes = ref.watch(audioOutputMonitorProvider).changes.listen(
      (_) => refresh(),
      onError: (Object error) => debugPrint('=== DAC: no se pudo seguir la salida: $error ==='),
    );
    ref.onDispose(changes.cancel);
    ref.onDispose(() => _facts?.close());
    Future.microtask(refresh);
    return const BitPerfectState();
  }

  /// De a una a la vez, y siempre con lo último.
  Future<void> refresh() => _work = _work.then((_) => _refresh());

  Future<void> _refresh() async {
    final output = _output;
    if (output == null) return;
    var next = const BitPerfectState();
    try {
      final status = await output.status();
      if (status != null) {
        final rate = _rate;
        final wanted = ref.read(settingsProvider).bitPerfect && status.device != null;
        // Primero Kiji deja de tocar el sonido: con un efecto puesto, Android no da la salida directa.
        final possible = wanted && rate != null && status.rates.contains(rate);
        if (possible) await ref.read(equalizerProvider.notifier).setBypassed(true);
        final active = possible && await output.apply(rate);
        if (!active && _held) await output.clear();
        if (!active) await ref.read(equalizerProvider.notifier).setBypassed(false);
        _held = active;
        next = BitPerfectState(available: true, device: status.device, trackRate: rate, active: active);
      }
    } catch (error) {
      debugPrint('=== DAC: no se pudo cambiar la salida (${error.runtimeType}) ===');
      await ref.read(equalizerProvider.notifier).setBypassed(false);
    }
    if (next.active != state.active) debugPrint('=== DAC: salida directa ${next.active ? 'activa a ${next.trackRate} Hz' : 'apagada'} ===');
    state = next;
  }
}
