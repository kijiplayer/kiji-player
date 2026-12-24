import 'dart:math';

import 'package:flutter/material.dart';

import '../../../theme/kiji_tokens.dart';
import '../../../widgets/nocturne/ornament_loop.dart';

/// Estilo Tocadiscos (1.0): la portada como la etiqueta de un disco de vinilo, con sus surcos, que
/// gira mientras suena (una vuelta cada [turn]) y se detiene suave al pausar. Con "reducir
/// animaciones" queda quieto.
class VinylCover extends StatefulWidget {
  const VinylCover({super.key, required this.size, required this.playing, required this.still, required this.child});

  final double size;
  final bool playing;
  final bool still;

  /// La portada (se recorta en círculo, al centro del disco).
  final Widget child;

  /// Más lento que 33⅓ rpm de verdad (1,8 s): a esa velocidad la portada no se distingue.
  static const turn = Duration(seconds: 6);

  /// La etiqueta ocupa este tanto del disco.
  static const labelRatio = 0.58;

  @override
  State<VinylCover> createState() => _VinylCoverState();
}

class _VinylCoverState extends State<VinylCover> with SingleTickerProviderStateMixin {
  // 60 por segundo: a 30, el giro de la portada se ve a saltos.
  late final OrnamentLoop _spin = OrnamentLoop(vsync: this, period: VinylCover.turn, fps: 60);

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(VinylCover old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.playing && !widget.still) {
      if (!_spin.isAnimating) _spin.repeat();
    } else if (_spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.size * VinylCover.labelRatio;
    return SizedBox.square(
      dimension: widget.size,
      child: RotationTransition(
        turns: _spin,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(size: Size.square(widget.size), painter: const VinylPainter()),
            ClipOval(child: SizedBox.square(dimension: label, child: FittedBox(fit: BoxFit.cover, child: widget.child))),
            // El agujero del centro.
            Container(
              width: max(6, widget.size * 0.035),
              height: max(6, widget.size * 0.035),
              decoration: BoxDecoration(color: KijiColors.background, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    );
  }
}

/// El disco: negro con surcos finos y un brillo en diagonal (que gira con él).
class VinylPainter extends CustomPainter {
  const VinylPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(center, radius, Paint()..color = KijiColors.vinyl);
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = KijiColors.vinylGroove;
    for (var r = radius * (VinylCover.labelRatio / 2 + 0.04); r < radius * 0.97; r += radius * 0.028) {
      canvas.drawCircle(center, r, groove);
    }
    // Brillo: dos cuñas de luz opuestas, como la luz de la sala sobre el vinilo.
    final shine = Paint()
      ..shader = SweepGradient(
        colors: [
          KijiColors.vinylShine.withValues(alpha: 0),
          KijiColors.vinylShine,
          KijiColors.vinylShine.withValues(alpha: 0),
          KijiColors.vinylShine.withValues(alpha: 0),
          KijiColors.vinylShine,
          KijiColors.vinylShine.withValues(alpha: 0),
        ],
        stops: const [0.05, 0.12, 0.2, 0.55, 0.62, 0.7],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, shine);
  }

  @override
  bool shouldRepaint(VinylPainter old) => false;
}
