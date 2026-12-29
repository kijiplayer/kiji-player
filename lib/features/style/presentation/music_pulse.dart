import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/playback_provider.dart';
import '../../settings/data/settings_store.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/nocturne/ornament_loop.dart';
import '../../loudness/data/loudness_analyzer.dart';
import '../../loudness/domain/loudness.dart';

/// Tema en vivo (1.0): cuánto "late" la música ahora, de 0 a 1, para que el fondo reaccione.
///
/// - Con la canción en el dispositivo, el volumen real (la misma envolvente que la onda,
///   analizada del archivo; nunca del micrófono).
/// - Sin envolvente (YouTube, un servidor): una respiración tranquila, ~70 latidos por minuto.
/// - Apagado (ajuste `liveTheme`), en pausa, con "reducir animaciones" o con Kiji en segundo
///   plano: `null` y el fondo queda como siempre.
class MusicPulse extends ConsumerStatefulWidget {
  const MusicPulse({super.key, required this.builder});

  final Widget Function(BuildContext context, ValueListenable<double>? pulse) builder;

  @override
  ConsumerState<MusicPulse> createState() => _MusicPulseState();
}

/// El paso del latido sin envolvente: sube rápido y baja despacio, como un pulso.
@visibleForTesting
double breathAt(double seconds) {
  final phase = (seconds * 70 / 60) % 1;
  return phase < 0.18 ? sin(phase / 0.18 * pi / 2) : pow(1 - (phase - 0.18) / 0.82, 2).toDouble();
}

/// Sigue a [target]: sube rápido con cada golpe y baja despacio.
@visibleForTesting
double followLevel(double current, double target) =>
    target > current ? current + (target - current) * 0.45 : current + (target - current) * 0.07;

class _MusicPulseState extends ConsumerState<MusicPulse> with SingleTickerProviderStateMixin {
  final _level = ValueNotifier<double>(0);
  late final SparseTicker _ticker = SparseTicker(this, _tick);
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onStateChange: (_) => mounted ? setState(() {}) : null,
  );
  Loudness? _loudness;
  Duration _anchor = Duration.zero;
  final _sinceAnchor = Stopwatch();

  Duration _lastTick = Duration.zero;

  void _tick(Duration elapsed) {
    final steps = ((elapsed - _lastTick).inMicroseconds / 16667).round().clamp(1, 6);
    _lastTick = elapsed;
    final loudness = _loudness;
    final target = loudness == null
        ? 0.55 * breathAt(elapsed.inMicroseconds / 1e6)
        : loudness.at(_anchor + Duration(milliseconds: min(1000, _sinceAnchor.elapsedMilliseconds)));
    // [followLevel] es un paso de 1/60 s: a 30 cuadros por segundo van dos.
    var level = _level.value;
    for (var i = 0; i < steps; i++) {
      level = followLevel(level, target);
    }
    _level.value = level;
  }

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ticker.dispose();
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = ref.watch(settingsProvider.select((s) => s.liveTheme)) && KijiLook.nocturne;
    final trackId = ref.watch(playbackProvider.select((p) => p.track?.id));
    final playing = ref.watch(playbackProvider.select((p) => p.isPlaying));
    _loudness = on && trackId != null ? ref.watch(loudnessProvider(trackId)).valueOrNull : null;
    ref.listen(playbackProvider.select((p) => p.position), (_, position) {
      _anchor = position;
      _sinceAnchor
        ..reset()
        ..start();
    });
    final visible =
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) == AppLifecycleState.resumed;
    final run = on && playing && visible && !KijiEffects.still(context);
    // Después del cuadro: avisar a los que escuchan el nivel durante el build no se puede.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (run && !_ticker.isActive) {
        _ticker.start();
      } else if (!run && _ticker.isActive) {
        _ticker.stop();
        _level.value = 0;
      }
    });
    return widget.builder(context, on ? _level : null);
  }
}
