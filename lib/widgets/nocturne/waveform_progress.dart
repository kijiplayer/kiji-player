import 'dart:math';

import 'package:flutter/material.dart';

import '../../features/loudness/domain/loudness.dart';
import '../../theme/kiji_tokens.dart';
import 'ornament_loop.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Alturas (0..1) de las barras de la onda para [seed] (el id de la canción).
/// Son siempre las mismas para la misma canción, sin analizar el audio:
/// es una firma visual, no un espectro real.
List<double> waveformBars(String seed, int count) {
  final random = Random(seed.hashCode);
  final bars = <double>[];
  var previous = 0.5;
  for (var i = 0; i < count; i++) {
    // Suavizado: cada barra se parece a la anterior, como una onda.
    final target = 0.2 + random.nextDouble() * 0.8;
    previous = previous * 0.45 + target * 0.55;
    // Las puntas (inicio y final) más bajas, como un fade.
    final edge = min(1.0, min(i, count - 1 - i) / 4 + 0.35);
    bars.add((previous * edge).clamp(0.12, 1.0));
  }
  return bars;
}

/// Barra de progreso como **forma de onda**: barras finas; lo
/// reproducido en violeta → cian y lo que falta en blanco 16 % (Grafito: blanco y blanco 18 %;
/// Papel: tinta y #CFCAC0). Se toca o se
/// arrastra para buscar. Con [marker], una luna sobre la onda marca dónde se
/// va a pausar (temporizador "momento exacto").
class WaveformProgress extends StatefulWidget {
  const WaveformProgress({
    super.key,
    required this.seed,
    required this.progress,
    required this.onSeek,
    this.height = 44,
    this.barWidth = 3,
    this.gap = 2,
    this.marker,
    this.alive = false,
    this.animateIn = false,
    this.loudness,
    this.position = Duration.zero,
  });

  final String seed;
  final double progress;
  final ValueChanged<double> onSeek;
  final double height;
  final double barWidth;
  final double gap;

  /// Fracción (0..1) donde va la luna, o null.
  final double? marker;

  /// Las barras se mueven suave (mientras suena, sin "Reducir animaciones").
  final bool alive;

  /// Se dibuja de izquierda a derecha al aparecer.
  final bool animateIn;

  /// Volumen real de la canción (modo alto rendimiento): con [alive], las barras cerca de la
  /// posición saltan con la música. null = el movimiento suave de siempre.
  final Loudness? loudness;

  /// Posición de la canción (para sincronizar con [loudness]).
  final Duration position;

  @override
  State<WaveformProgress> createState() => _WaveformProgressState();
}

class _WaveformProgressState extends State<WaveformProgress> with TickerProviderStateMixin {
  double? _drag;
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: KijiMotion.waveReveal,
    value: widget.animateIn ? 0 : 1,
  );
  late final OrnamentLoop _live = OrnamentLoop(vsync: this, period: const Duration(milliseconds: 1800));

  // En segundo plano (o minimizada en la PC) la onda no se mueve.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(onStateChange: (_) => _syncLive());

  // La posición llega cada ~200 ms: entre medio se avanza con el reloj, para que se vea fluido.
  Duration _anchor = Duration.zero;
  final _sinceAnchor = Stopwatch();

  bool get _shouldMove =>
      widget.alive &&
      (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) == AppLifecycleState.resumed;

  void _syncLive() {
    if (_shouldMove && !_live.isAnimating) {
      _live.repeat();
    } else if (!_shouldMove && _live.isAnimating) {
      _live.stop();
    }
  }

  void _setAnchor() {
    _anchor = widget.position;
    _sinceAnchor
      ..reset()
      ..start();
  }

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _setAnchor();
    if (widget.animateIn) _reveal.forward();
    _syncLive();
  }

  @override
  void didUpdateWidget(WaveformProgress old) {
    super.didUpdateWidget(old);
    if (old.seed != widget.seed && widget.animateIn) _reveal.forward(from: 0);
    if (old.position != widget.position) _setAnchor();
    _syncLive();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _reveal.dispose();
    _live.dispose();
    super.dispose();
  }

  double _fraction(Offset local, double width) => (local.dx / width).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    // Capa propia: la onda se anima sola sin redibujar lo que la rodea.
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final count = max(8, (width / (widget.barWidth + widget.gap)).floor());
          final bars = waveformBars(widget.seed, count);
          final progress = (_drag ?? widget.progress).clamp(0.0, 1.0);

          return Semantics(
            container: true,
            slider: true,
            label: tx.progresoDeLaCancion,
            value: '${(progress * 100).round()} %',
            increasedValue: '${min(100, (progress * 100).round() + 5)} %',
            decreasedValue: '${max(0, (progress * 100).round() - 5)} %',
            onIncrease: () => widget.onSeek(min(1.0, progress + 0.05)),
            onDecrease: () => widget.onSeek(max(0.0, progress - 0.05)),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) => widget.onSeek(_fraction(details.localPosition, width)),
              onHorizontalDragStart: (details) => setState(() => _drag = _fraction(details.localPosition, width)),
              onHorizontalDragUpdate: (details) => setState(() => _drag = _fraction(details.localPosition, width)),
              onHorizontalDragEnd: (_) {
                final value = _drag;
                setState(() => _drag = null);
                if (value != null) widget.onSeek(value);
              },
              child: SizedBox(
                height: widget.height,
                width: width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_reveal, _live]),
                        builder: (context, _) => CustomPaint(
                          painter: _WaveformPainter(
                            bars: bars,
                            progress: progress,
                            barWidth: widget.barWidth,
                            gap: widget.gap,
                            marker: widget.marker,
                            reveal: Curves.easeOutCubic.transform(_reveal.value),
                            phase: _live.isAnimating ? _live.value : null,
                            loudness: _live.isAnimating ? widget.loudness : null,
                            time: _anchor + Duration(milliseconds: min(1000, _sinceAnchor.elapsedMilliseconds)),
                          ),
                        ),
                      ),
                    ),
                    if (widget.marker != null)
                      Positioned(
                        left: (widget.marker!.clamp(0.0, 1.0) * width) - 9,
                        top: -16,
                        child: Icon(
                          Icons.bedtime_rounded,
                          key: const Key('waveform-moon'),
                          size: 18,
                          color: KijiColors.cyan,
                          semanticLabel: tx.pausaDelTemporizador,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required this.bars,
    required this.progress,
    required this.barWidth,
    required this.gap,
    this.marker,
    this.reveal = 1,
    this.phase,
    this.loudness,
    this.time = Duration.zero,
  });

  final List<double> bars;

  /// Cuánto de la onda ya se dibujó (0..1, de izquierda a derecha).
  final double reveal;

  /// Fase (0..1) del movimiento suave de las barras, o null si están quietas.
  final double? phase;

  /// Volumen real (solo mientras se mueve) y el momento de la canción que se dibuja.
  final Loudness? loudness;
  final Duration time;

  /// El estilo con el que se dibujó (cambia los colores de la onda).
  final KijiStyle style = KijiLook.style;
  final double? marker;
  final double progress;
  final double barWidth;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    _paintBars(canvas, size);
    final mark = marker;
    if (mark != null) {
      // Línea fina debajo de la luna.
      final x = mark.clamp(0.0, 1.0) * size.width;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..color = KijiColors.cyan
          ..strokeWidth = 1.5,
      );
    }
  }

  /// Cuánto se ve lo que falta por sonar (con el color del acento).
  static const restAlpha = 0.35;

  void _paintBars(Canvas canvas, Size size) {
    // En Grafito y Papel el acento es un solo color: la onda queda monocroma (blanco o tinta).
    final played = Paint()..shader = KijiColors.accentGradient.createShader(Offset.zero & size);
    // Lo que falta, con el mismo degradado más tenue: la onda nace ya con el color del estilo (antes,
    // al empezar una canción quedaba toda gris).
    final gradient = KijiColors.accentGradient;
    final rest = Paint()
      ..shader = LinearGradient(
        colors: [for (final c in gradient.colors) c.withValues(alpha: c.a * restAlpha)],
        stops: gradient.stops,
        begin: gradient.begin,
        end: gradient.end,
      ).createShader(Offset.zero & size);
    final step = size.width / bars.length;
    final radius = Radius.circular(barWidth / 2);

    final visible = (bars.length * reveal).ceil();
    final live = loudness;
    final playhead = progress * bars.length - 0.5;
    for (var i = 0; i < visible; i++) {
      final double height;
      // Lejos de la posición la barra en vivo es igual a la de siempre: no se calcula.
      if (live != null && (i - playhead).abs() <= 12) {
        // Cada barra mira el volumen un poco antes o después (80 ms por barra): la onda fluye.
        final level = live.at(time + Duration(milliseconds: ((i - playhead) * 80).round()));
        height = liveBarHeight(base: bars[i], index: i, playhead: playhead, level: level);
      } else {
        final wobble = phase == null ? 1.0 : 0.88 + 0.12 * sin(2 * pi * (phase! + i / 14));
        height = bars[i] * wobble;
      }
      final h = max(barWidth, height * size.height);
      final x = i * step + (step - barWidth) / 2;
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, (size.height - h) / 2, barWidth, h), radius);
      canvas.drawRRect(rect, (i + 0.5) / bars.length <= progress ? played : rest);
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) =>
      // Al cambiar de estilo cambian los colores.
      old.style != style ||
      old.progress != progress ||
      old.bars != bars ||
      old.barWidth != barWidth ||
      old.marker != marker ||
      old.reveal != reveal ||
      old.phase != phase ||
      old.loudness != loudness ||
      old.time != time;
}
