import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/kiji_tokens.dart';

/// El dado de «Sorpréndeme»: un cubo de verdad, dibujado por código (propio de Kiji), con estrellas y burbujas.
/// [spin]: 0 = quieto; de 0 a 1 da la vuelta y cae en la misma pose.
class SurpriseDice extends StatelessWidget {
  const SurpriseDice({super.key, required this.spin, required this.color});

  final Animation<double> spin;

  /// El color de los puntos y del brillo.
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _DicePainter(spin, color, light: KijiColors.palette.isLight),
      ),
    ),
  );
}

typedef _P = ({double x, double y, double z});

class _DicePainter extends CustomPainter {
  _DicePainter(this.spin, this.color, {required this.light}) : super(repaint: spin);

  final Animation<double> spin;
  final Color color;
  final bool light;

  static const _restX = 0.62, _restY = -0.62, _restZ = 0.2;

  _P _turn(_P p, double t) {
    // Rueda y frena: dos vueltas en un eje y una en el otro.
    final e = Curves.easeOutCubic.transform(t);
    final ax = _restX + e * math.pi * 4, ay = _restY + e * math.pi * 2;
    var (x, y, z) = (p.x, p.y, p.z);
    (x, y) = (x * math.cos(_restZ) - y * math.sin(_restZ), x * math.sin(_restZ) + y * math.cos(_restZ));
    (x, z) = (x * math.cos(ay) + z * math.sin(ay), -x * math.sin(ay) + z * math.cos(ay));
    (y, z) = (y * math.cos(ax) - z * math.sin(ax), y * math.sin(ax) + z * math.cos(ax));
    return (x: x, y: y, z: z);
  }

  /// Centro y dos ejes de cada cara, y sus puntos (las opuestas suman 7).
  static const _faces = <(_P, _P, _P, int)>[
    ((x: 0, y: 0, z: 1), (x: 1, y: 0, z: 0), (x: 0, y: 1, z: 0), 5),
    ((x: 0, y: 0, z: -1), (x: 1, y: 0, z: 0), (x: 0, y: 1, z: 0), 2),
    ((x: 1, y: 0, z: 0), (x: 0, y: 0, z: 1), (x: 0, y: 1, z: 0), 3),
    ((x: -1, y: 0, z: 0), (x: 0, y: 0, z: 1), (x: 0, y: 1, z: 0), 4),
    ((x: 0, y: -1, z: 0), (x: 1, y: 0, z: 0), (x: 0, y: 0, z: 1), 6),
    ((x: 0, y: 1, z: 0), (x: 1, y: 0, z: 0), (x: 0, y: 0, z: 1), 1),
  ];

  static const _pips = {
    1: [(0.0, 0.0)],
    2: [(-0.45, -0.45), (0.45, 0.45)],
    3: [(-0.5, -0.5), (0.0, 0.0), (0.5, 0.5)],
    4: [(-0.45, -0.45), (0.45, -0.45), (-0.45, 0.45), (0.45, 0.45)],
    5: [(-0.48, -0.48), (0.48, -0.48), (0.0, 0.0), (-0.48, 0.48), (0.48, 0.48)],
    6: [(-0.45, -0.52), (0.45, -0.52), (-0.45, 0.0), (0.45, 0.0), (-0.45, 0.52), (0.45, 0.52)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final t = spin.value;
    final s = size.shortestSide;
    final hop = math.sin(t * math.pi) * s * 0.1;
    final at = Offset(size.width / 2, size.height / 2 - hop);
    final r = s * 0.235;

    canvas.drawCircle(
      at,
      s * 0.52,
      Paint()
        ..shader = RadialGradient(colors: [color.withValues(alpha: 0.5), color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: at, radius: s * 0.52)),
    );
    for (final (x, y, k) in [
      (0.12, 0.2, 0.05),
      (0.86, 0.14, 0.035),
      (0.93, 0.5, 0.05),
      (0.2, 0.84, 0.035),
      (0.62, 0.06, 0.03),
    ]) {
      _star(
        canvas,
        Offset(size.width / 2 + (x - 0.5) * s * 1.05, size.height * y),
        s * k * (1 + 0.5 * math.sin(t * math.pi)),
      );
    }
    for (final (x, y, k) in [(0.9, 0.82, 0.085), (0.06, 0.6, 0.045), (0.3, 0.1, 0.04)]) {
      _bubble(canvas, Offset(size.width / 2 + (x - 0.5) * s * 1.05, size.height * y - hop * 0.6), s * k);
    }

    final visible = [
      for (final (n, u, v, dots) in _faces) (_turn(n, t), _turn(u, t), _turn(v, t), dots),
    ].where((f) => f.$1.z > 0.02).toList()..sort((a, b) => a.$1.z.compareTo(b.$1.z));
    // Primero el cuerpo, con las esquinas redondeadas; encima, cada cara.
    for (final pass in [0, 1]) {
      for (final (n, u, v, dots) in visible) {
        Offset p(double a, double b) => at + Offset((n.x + u.x * a + v.x * b) * r, (n.y + u.y * a + v.y * b) * r);
        final shade = (0.62 + 0.3 * n.z - 0.26 * n.y - 0.1 * n.x).clamp(0.0, 1.0);
        final face = Color.lerp(
          Color.lerp(color, const Color(0xFF1B2140), 0.55),
          const Color(0xFFFFFFFF),
          0.3 + 0.7 * shade,
        )!;
        const inset = 0.84;
        final quad = Path()..addPolygon([p(-inset, -inset), p(inset, -inset), p(inset, inset), p(-inset, inset)], true);
        if (pass == 0) {
          canvas.drawPath(
            quad,
            Paint()
              ..color = Color.lerp(face, const Color(0xFF243056), 0.12)!
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = r * 0.36,
          );
          continue;
        }
        canvas
          ..drawPath(quad, Paint()..color = face)
          ..drawPath(
            quad,
            Paint()
              ..color = face
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = r * 0.2,
          );
        for (final (a, b) in _pips[dots]!) {
          final path = Path();
          for (var i = 0; i < 20; i++) {
            final w = i / 20 * math.pi * 2;
            final o = p(a * 1.1 + math.cos(w) * 0.17, b * 1.1 + math.sin(w) * 0.17);
            i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
          }
          canvas
            ..drawPath(path..close(), Paint()..color = Color.lerp(color, const Color(0xFF0B1030), 0.45)!)
            ..drawPath(path.shift(Offset(r * 0.012, r * 0.03)), Paint()..color = color);
        }
      }
    }
  }

  Color get _sparkle => light ? Color.lerp(color, const Color(0xFF000000), 0.15)! : const Color(0xFFFFFFFF);

  void _star(Canvas canvas, Offset at, double r) {
    final path = Path()..moveTo(at.dx, at.dy - r);
    for (var i = 1; i <= 4; i++) {
      final a = -math.pi / 2 + i * math.pi / 2;
      path.quadraticBezierTo(at.dx, at.dy, at.dx + math.cos(a) * r, at.dy + math.sin(a) * r);
    }
    canvas.drawPath(path, Paint()..color = _sparkle.withValues(alpha: 0.9));
  }

  void _bubble(Canvas canvas, Offset at, double r) {
    final rect = Rect.fromCircle(center: at, radius: r);
    canvas
      ..drawCircle(
        at,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.4),
            colors: [_sparkle.withValues(alpha: 0.55), color.withValues(alpha: 0.12), color.withValues(alpha: 0.45)],
            stops: const [0, 0.45, 1],
          ).createShader(rect),
      )
      ..drawCircle(
        at,
        r,
        Paint()
          ..color = _sparkle.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.06,
      );
  }

  @override
  bool shouldRepaint(_DicePainter old) => old.color != color || old.light != light || old.spin != spin;
}
