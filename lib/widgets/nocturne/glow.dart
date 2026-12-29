import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/kiji_tokens.dart';
import 'glass.dart';
import 'ornament_loop.dart';

/// Panel de vidrio con el borde que brilla (1.0: buscador, tarjeta de la playlist, mini-reproductor). En los estilos con
/// vidrio, un borde del acento y un resplandor suave; en los planos (Grafito, Papel, Recorte, Consola), una línea.
class GlowPanel extends StatelessWidget {
  const GlowPanel({
    super.key,
    required this.child,
    this.radius = KijiRadii.card,
    this.strength = 1,
    this.fill,
    this.floating = false,
  });

  final Widget child;
  final double radius;

  /// 0 = apenas un borde; 1 = el del buscador.
  final double strength;

  /// Encima del vidrio (para que se lea sobre una foto).
  final Color? fill;

  /// Encima de contenido que se mueve (ver [Glass.floating]).
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final glow = KijiLook.nocturne && !KijiColors.palette.isLight;
    final shape = BorderRadius.circular(radius);
    final inner = ClipRRect(
      borderRadius: BorderRadius.circular(math.max(0, radius - 1.4)),
      child: fill == null ? child : ColoredBox(color: fill!, child: child),
    );
    if (!glow) return Glass(radius: radius, blur: false, floating: floating, child: inner);
    Color edge(Color c, double a) => c.withValues(alpha: a * (0.45 + 0.55 * strength));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: KijiColors.cyan.withValues(alpha: 0.05 + 0.17 * strength),
            blurRadius: 14 + 12 * strength,
            // Solo hacia afuera: adentro mancharía el vidrio.
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: _EdgePainter(radius, [
          edge(KijiColors.cyan, 0.95),
          edge(Color.lerp(KijiColors.cyan, KijiColors.violet, 0.5)!, 0.35),
          edge(KijiColors.violet, 0.75),
          edge(KijiColors.cyan, 0.9),
        ]),
        child: Glass(radius: radius, blur: false, floating: floating, child: inner),
      ),
    );
  }
}

/// El borde degradado, dibujado encima (sin tapar el vidrio).
class _EdgePainter extends CustomPainter {
  const _EdgePainter(this.radius, this.colors);

  final double radius;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(math.min(radius, size.shortestSide / 2))),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
          stops: const [0, 0.38, 0.72, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) => old.radius != radius || !identical(old.colors, colors);
}

/// Barras que se mueven junto a la canción que suena. Quietas en pausa y con «reducir animaciones».
class PlayingBars extends StatefulWidget {
  const PlayingBars({super.key, required this.playing, this.size = 18, this.color});

  final bool playing;
  final double size;
  final Color? color;

  @override
  State<PlayingBars> createState() => _PlayingBarsState();
}

class _PlayingBarsState extends State<PlayingBars> with SingleTickerProviderStateMixin {
  // A 15 cuadros por segundo: es un adorno chico y suena durante horas.
  late final _loop = OrnamentLoop(vsync: this, period: const Duration(milliseconds: 1600), fps: 15);

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.playing && !KijiEffects.still(context) ? _loop.repeat() : _loop.stop();
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _BarsPainter(_loop, widget.color ?? KijiColors.cyan),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.phase, this.color) : super(repaint: phase);

  final Animation<double> phase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const bars = 4;
    final gap = size.width / (bars * 3 - 1);
    final width = gap * 2;
    for (var i = 0; i < bars; i++) {
      // Vueltas enteras de cada barra por ciclo: al volver a empezar no salta.
      final wave = math.sin(2 * math.pi * (phase.value * (1 + i % 3) + i * 0.27));
      final height = size.height * (0.55 + 0.4 * wave).clamp(0.18, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * (width + gap), size.height - height, width, height),
          Radius.circular(width / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.color != color;
}
