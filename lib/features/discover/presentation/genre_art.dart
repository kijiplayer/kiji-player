import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Los dibujos de géneros y ánimos (1.0): escenas propias de Kiji, dibujadas por código. Sin fotos, sin personajes y sin
/// nada de nadie más. Los colores son los del dibujo (como en una portada), no los del estilo elegido.
enum GenreScene {
  disco(Color(0xFF2A0B4A), Color(0xFFE0409F)),
  guitar(Color(0xFF2B0A0A), Color(0xFFF0562E)),
  city(Color(0xFF120A33), Color(0xFFF2A33A)),
  sunset(Color(0xFF46105A), Color(0xFFFF8A4C)),
  bars(Color(0xFF07163F), Color(0xFF25D5F2)),
  piano(Color(0xFF14182B), Color(0xFFD9B26A)),
  jazz(Color(0xFF0D1B3A), Color(0xFFE6A34A)),
  silk(Color(0xFF310A3D), Color(0xFFB765F0)),
  hills(Color(0xFF123A38), Color(0xFFF1C262)),
  shards(Color(0xFF110B12), Color(0xFFC4213E)),
  palms(Color(0xFF083B34), Color(0xFFF5CB3F)),
  cassette(Color(0xFF123248), Color(0xFFFF7E67)),
  retro(Color(0xFF1B0B45), Color(0xFFFF5CA8)),
  hearts(Color(0xFF3D0B35), Color(0xFFFF6E9C)),
  mosaic(Color(0xFF3B1408), Color(0xFFEFA02F)),
  cinema(Color(0xFF11131F), Color(0xFFF0D79A)),
  balloons(Color(0xFF0F3560), Color(0xFFFFC94D)),
  rays(Color(0xFF3A1D5C), Color(0xFFFFD98A)),
  moon(Color(0xFF070B26), Color(0xFF9BB2FF)),
  waves(Color(0xFF05304A), Color(0xFF6FE0D8)),
  bolt(Color(0xFF3B0A1D), Color(0xFFFF7A3D)),
  rings(Color(0xFF052E26), Color(0xFF45DE9B)),
  rain(Color(0xFF111C38), Color(0xFF6C8CF5)),
  snow(Color(0xFF0B2C3E), Color(0xFFE4F3FF)),
  pixels(Color(0xFF150B3B), Color(0xFF63F06A));

  const GenreScene(this.dark, this.light);

  final Color dark;
  final Color light;
}

/// Qué escena va con cada género, por palabras del nombre (YouTube los manda en el idioma de la app).
const _scenes = <(GenreScene, List<String>)>[
  (GenreScene.hearts, ['k-pop', 'romance', 'japon', 'j-pop', 'mando', 'canto', 'romantic', 'románt']), // l10n-ignore
  (GenreScene.sunset, ['latin', 'bachata', 'cumbia', 'tropical', 'salsa', 'vallenato', 'merengue']),
  (GenreScene.mosaic, ['bollywood', 'árabe', 'arab', 'african', 'brasil', 'brazil', 'mexican', 'desi']), // l10n-ignore
  (GenreScene.city, ['hip', 'rap', 'urban', 'reggaet', 'transporte', 'commute']),
  (GenreScene.palms, ['reggae', 'carib']),
  (GenreScene.shards, ['metal', 'punk']),
  (GenreScene.guitar, ['rock']),
  (GenreScene.disco, ['fiesta', 'party', 'disco']),
  (GenreScene.bars, ['electr', 'dance', 'house', 'techno']),
  (GenreScene.piano, ['clásica', 'classical', 'piano']), // l10n-ignore
  (GenreScene.jazz, ['jazz', 'blues']),
  (GenreScene.silk, ['r&b', 'soul', 'funk']),
  (GenreScene.hills, ['country', 'folk', 'regional', 'tradicional', 'americana']),
  (GenreScene.cassette, ['indie', 'alternativ']),
  (GenreScene.retro, ['década', 'decade', 'retro']), // l10n-ignore
  (GenreScene.cinema, ['banda', 'soundtrack', 'musicales', 'musical', 'cine']),
  (GenreScene.balloons, ['famil', 'niñ', 'kids']), // l10n-ignore
  (GenreScene.rays, ['cristian', 'christian', 'gospel', 'góspel', 'sentirse', 'feel', 'feliz', 'happy']), // l10n-ignore
  (GenreScene.moon, ['dormir', 'sleep']),
  (GenreScene.waves, ['calma', 'chill', 'relax']),
  (GenreScene.bolt, ['energ', 'ejercicio', 'workout']),
  (GenreScene.rings, ['concentra', 'focus']),
  (GenreScene.rain, ['trist', 'sad']),
  (GenreScene.snow, ['navidad', 'christmas', 'holiday']),
  (GenreScene.pixels, ['gaming', 'juego']),
  (GenreScene.disco, ['pop']),
]; // l10n-ignore

/// La escena de [name]; si no se conoce, una fija según el nombre (siempre la misma).
GenreScene sceneFor(String name) {
  final n = name.toLowerCase();
  for (final (scene, words) in _scenes) {
    if (words.any(n.contains)) return scene;
  }
  final sum = n.codeUnits.fold(0, (a, b) => a + b);
  return const [GenreScene.waves, GenreScene.silk, GenreScene.rings, GenreScene.retro, GenreScene.hills][sum % 5];
}

/// La ilustración de una escena, a lo ancho y alto que haya.
class GenreArt extends StatelessWidget {
  const GenreArt(this.scene, {super.key});

  final GenreScene scene;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(size: Size.infinite, isComplex: true, painter: _GenrePainter(scene)),
    ),
  );
}

class _GenrePainter extends CustomPainter {
  const _GenrePainter(this.scene);

  final GenreScene scene;

  @override
  bool shouldRepaint(_GenrePainter old) => old.scene != scene;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    _Brush(canvas, size, scene).draw();
    canvas.restore();
  }
}

/// Todo en proporción a la tarjeta. El motivo va a la derecha: abajo a la izquierda va el nombre.
class _Brush {
  _Brush(this.c, this.size, this.scene) : rnd = math.Random(scene.index + 7);

  final Canvas c;
  final Size size;
  final GenreScene scene;
  final math.Random rnd;

  double get w => size.width;
  double get h => size.height;
  Color get light => scene.light;
  Color get mid => Color.lerp(scene.dark, scene.light, 0.45)!;

  /// Centro del motivo.
  Offset get focus => Offset(w * 0.68, h * 0.45);

  Paint fill(Color color, [double alpha = 1]) => Paint()..color = color.withValues(alpha: alpha);
  Paint line(Color color, double width, [double alpha = 1]) => Paint()
    ..color = color.withValues(alpha: alpha)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;

  void glow(Offset at, double r, Color color, [double alpha = 0.8]) => c.drawCircle(
    at,
    r,
    Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: at, radius: r)),
  );

  void draw() {
    c.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [scene.dark, Color.lerp(scene.dark, light, 0.25)!, Color.lerp(scene.dark, light, 0.62)!],
          stops: const [0, 0.5, 1],
        ).createShader(Offset.zero & size),
    );
    glow(focus, h * 0.95, light, 0.42);
    switch (scene) {
      case GenreScene.disco:
        _disco();
      case GenreScene.guitar:
        _guitar();
      case GenreScene.city:
        _stars(18);
        _city();
      case GenreScene.sunset:
        _sun(Offset(w * 0.66, h * 0.56), h * 0.3);
        _sea();
        _palm(Offset(w * 0.9, h * 1.02), h * 0.82, -0.18);
      case GenreScene.bars:
        _bars();
      case GenreScene.piano:
        _staff();
        _keys();
      case GenreScene.jazz:
        _vinyl(focus.translate(h * 0.1, h * 0.12), h * 0.5);
        _ribbons(3, 0.5);
      case GenreScene.silk:
        _ribbons(9, 0.8);
      case GenreScene.hills:
        _sun(Offset(w * 0.68, h * 0.4), h * 0.2);
        _hills();
      case GenreScene.shards:
        _shards();
      case GenreScene.palms:
        _sun(Offset(w * 0.6, h * 0.5), h * 0.3);
        _palm(Offset(w * 0.84, h * 1.02), h * 0.92, -0.12);
        _palm(Offset(w * 0.98, h * 1.05), h * 0.66, 0.1);
      case GenreScene.cassette:
        _cassette();
      case GenreScene.retro:
        _sun(Offset(w * 0.68, h * 0.5), h * 0.36, cut: true);
        _grid();
      case GenreScene.hearts:
        _stars(14);
        _heart(focus, h * 0.36, 0.95);
        _heart(Offset(w * 0.88, h * 0.28), h * 0.14, 0.7);
        _heart(Offset(w * 0.46, h * 0.24), h * 0.1, 0.5);
        _heart(Offset(w * 0.93, h * 0.76), h * 0.1, 0.45);
      case GenreScene.mosaic:
        _mosaic();
      case GenreScene.cinema:
        _cinema();
      case GenreScene.balloons:
        _balloons();
      case GenreScene.rays:
        _rays();
      case GenreScene.moon:
        _stars(34);
        _moon();
      case GenreScene.waves:
        _moonOnWater();
      case GenreScene.bolt:
        _shardsSoft();
        _bolt();
      case GenreScene.rings:
        _rings();
      case GenreScene.rain:
        _rain();
      case GenreScene.snow:
        _stars(40);
        _tree();
      case GenreScene.pixels:
        _pixels();
    }
    // Para que el nombre (blanco, abajo a la izquierda) se lea sobre cualquier dibujo.
    c.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.7, 1),
          end: Alignment(0.35, -0.5),
          colors: [Color(0xD9000000), Color(0x8C000000), Color(0x00000000)],
          stops: [0, 0.4, 1],
        ).createShader(Offset.zero & size),
    );
  }

  void _stars(int count) {
    for (var i = 0; i < count; i++) {
      final at = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.85);
      final r = h * (0.006 + rnd.nextDouble() * 0.012);
      c.drawCircle(at, r, fill(Colors.white, 0.35 + rnd.nextDouble() * 0.55));
    }
  }

  void _sun(Offset at, double r, {bool cut = false}) {
    glow(at, r * 2.2, light, 0.55);
    c.save();
    if (cut) {
      final path = Path()..addRect(Offset.zero & size);
      for (var i = 0; i < 5; i++) {
        final y = at.dy + r * (0.05 + i * 0.2);
        path.addRect(Rect.fromLTWH(0, y, w, r * (0.05 + i * 0.022)));
      }
      c.clipPath(path..fillType = PathFillType.evenOdd);
    }
    c
      ..drawCircle(
        at,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(light, Colors.white, 0.65)!, light],
          ).createShader(Rect.fromCircle(center: at, radius: r)),
      )
      ..restore();
  }

  void _sea() {
    for (var i = 0; i < 6; i++) {
      final y = h * (0.66 + i * 0.065);
      c.drawRect(Rect.fromLTWH(0, y, w, h * 0.07), fill(Color.lerp(mid, scene.dark, i / 6)!));
      final x = w * (0.52 + rnd.nextDouble() * 0.12);
      c.drawLine(Offset(x, y), Offset(x + w * (0.24 - i * 0.025), y), line(light, h * 0.012, 0.75));
    }
  }

  void _palm(Offset foot, double tall, double lean) {
    final top = foot.translate(tall * lean, -tall);
    final dark = Color.lerp(scene.dark, Colors.black, 0.55)!;
    c.drawPath(
      Path()
        ..moveTo(foot.dx, foot.dy)
        ..quadraticBezierTo(foot.dx, foot.dy - tall * 0.6, top.dx, top.dy),
      line(dark, tall * 0.045),
    );
    for (var i = 0; i < 8; i++) {
      final a = math.pi * (1.02 + i * 0.137) + (i.isEven ? 0.05 : -0.05);
      final reach = tall * 0.46;
      final tip = top + Offset(math.cos(a) * reach, math.sin(a) * reach * 0.42 + reach * 0.26);
      final bend = top + Offset(math.cos(a) * reach * 0.55, math.sin(a) * reach * 0.62 - reach * 0.06);
      c.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(bend.dx, bend.dy, tip.dx, tip.dy)
          ..quadraticBezierTo(bend.dx, bend.dy + tall * 0.085, top.dx, top.dy)
          ..close(),
        fill(dark),
      );
    }
  }

  void _city() {
    for (final (depth, color) in [(0.0, mid), (1.0, Color.lerp(scene.dark, Colors.black, 0.35)!)]) {
      var x = w * 0.18;
      while (x < w) {
        final bw = w * (0.05 + rnd.nextDouble() * 0.05);
        final top = h * (depth == 0 ? 0.18 : 0.38) + rnd.nextDouble() * h * 0.34;
        c.drawRect(Rect.fromLTWH(x, top, bw, h), fill(color, depth == 0 ? 0.55 : 1));
        if (depth == 1) {
          for (var wy = top + h * 0.05; wy < h; wy += h * 0.085) {
            for (var wx = x + bw * 0.18; wx < x + bw * 0.8; wx += bw * 0.3) {
              if (rnd.nextDouble() < 0.5) c.drawRect(Rect.fromLTWH(wx, wy, bw * 0.14, h * 0.035), fill(light, 0.9));
            }
          }
        }
        x += bw + w * 0.006;
      }
    }
  }

  void _bars() {
    const n = 17;
    for (var i = 0; i < n; i++) {
      final t = i / (n - 1);
      final x = w * (0.3 + 0.68 * t);
      final tall = h * (0.16 + 0.62 * (math.sin(t * math.pi * 3.1 + 0.6).abs() * (0.45 + 0.55 * rnd.nextDouble())));
      final rect = Rect.fromCenter(center: Offset(x, h * 0.52), width: w * 0.022, height: tall);
      c.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(w * 0.011)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [light, const Color(0xFF8A5BFF)],
          ).createShader(rect),
      );
    }
  }

  void _keys() {
    c
      ..save()
      ..translate(w * 0.36, h * 1.02)
      ..rotate(-0.2)
      ..skew(-0.25, 0);
    final kw = w * 0.075, kh = h * 0.62;
    for (var i = 0; i < 9; i++) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(i * kw, -kh, kw * 0.94, kh * 1.4), Radius.circular(kw * 0.12)),
        fill(Color.lerp(const Color(0xFFFFFBF0), light, 0.12 + i * 0.03)!),
      );
    }
    for (final i in [0, 1, 3, 4, 5, 7]) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(i * kw + kw * 0.66, -kh, kw * 0.56, kh * 0.6), Radius.circular(kw * 0.1)),
        fill(const Color(0xFF0B0D16)),
      );
    }
    c.restore();
  }

  void _staff() {
    for (var i = 0; i < 5; i++) {
      final path = Path()..moveTo(w * 0.2, h * (0.12 + i * 0.055));
      path.cubicTo(w * 0.45, h * (-0.05 + i * 0.055), w * 0.7, h * (0.34 + i * 0.055), w, h * (0.1 + i * 0.055));
      c.drawPath(path, line(light, h * 0.008, 0.6));
    }
  }

  void _vinyl(Offset at, double r) {
    c.drawCircle(at, r, fill(const Color(0xFF0A0A10)));
    for (var i = 0; i < 6; i++) {
      c.drawCircle(at, r * (0.46 + i * 0.09), line(Colors.white, h * 0.005, 0.14));
    }
    c
      ..drawArc(Rect.fromCircle(center: at, radius: r * 0.8), -1.0, 0.6, false, line(Colors.white, r * 0.18, 0.12))
      ..drawCircle(at, r * 0.36, fill(light))
      ..drawCircle(at, r * 0.05, fill(scene.dark));
  }

  void _ribbons(int count, double alpha) {
    for (var i = 0; i < count; i++) {
      final t = count == 1 ? 0.0 : i / (count - 1);
      final path = Path()..moveTo(-w * 0.05, h * (0.95 - t * 0.35));
      path.cubicTo(w * 0.35, h * (1.2 - t * 0.8), w * 0.55, h * (-0.15 + t * 0.55), w * 1.05, h * (0.18 + t * 0.6));
      c.drawPath(
        path,
        line(Color.lerp(light, Colors.white, t * 0.45)!, h * (0.012 + 0.03 * (1 - t)), alpha * (0.35 + 0.5 * t)),
      );
    }
  }

  void _hills() {
    for (var i = 0; i < 4; i++) {
      final base = h * (0.52 + i * 0.13);
      final path = Path()..moveTo(0, h);
      path.lineTo(0, base + h * 0.05 * (i.isEven ? 1 : -1));
      for (var k = 1; k <= 4; k++) {
        final x = w * k / 4;
        path.quadraticBezierTo(
          x - w / 8,
          base - h * (0.12 + rnd.nextDouble() * 0.14),
          x,
          base + h * 0.03 * (k.isEven ? 1 : -1),
        );
      }
      path.lineTo(w, h);
      c.drawPath(path..close(), fill(Color.lerp(mid, Color.lerp(scene.dark, Colors.black, 0.3), (i + 0.6) / 4)!));
    }
  }

  void _shards() {
    for (var i = 0; i < 22; i++) {
      final a = i / 22 * math.pi * 2 + rnd.nextDouble() * 0.2;
      final far = h * (0.55 + rnd.nextDouble() * 0.7);
      final near = h * (0.1 + rnd.nextDouble() * 0.1);
      final spread = 0.05 + rnd.nextDouble() * 0.07;
      Offset at(double angle, double r) => focus + Offset(math.cos(angle) * r * 1.35, math.sin(angle) * r);
      final tip = at(a, far), l = at(a - spread, near), r = at(a + spread, near);
      c.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(l.dx, l.dy)
          ..lineTo(r.dx, r.dy)
          ..close(),
        fill(
          i % 3 == 0 ? Colors.white : Color.lerp(light, scene.dark, rnd.nextDouble() * 0.5)!,
          i % 3 == 0 ? 0.5 : 0.95,
        ),
      );
    }
    c.drawCircle(focus, h * 0.13, fill(Color.lerp(scene.dark, Colors.black, 0.4)!));
  }

  void _shardsSoft() {
    for (var i = 0; i < 9; i++) {
      final y = h * (0.05 + i * 0.12);
      final x = w * (0.35 + rnd.nextDouble() * 0.3);
      c.drawLine(
        Offset(x, y),
        Offset(x + w * (0.2 + rnd.nextDouble() * 0.3), y - h * 0.06),
        line(light, h * 0.014, 0.3),
      );
    }
  }

  void _guitar() {
    c
      ..save()
      ..translate(w * 0.62, h * 0.52)
      ..rotate(-0.62);
    final body = fill(Color.lerp(light, const Color(0xFFB01E2C), 0.35)!);
    final r = h * 0.3;
    c
      ..drawCircle(Offset(-r * 0.75, 0), r, body)
      ..drawCircle(Offset(r * 0.35, 0), r * 0.76, body)
      ..drawCircle(Offset(-r * 0.2, 0), r * 0.36, fill(const Color(0xFF1A0708)))
      ..drawRect(Rect.fromLTWH(r * 0.2, -r * 0.13, r * 3.6, r * 0.26), fill(const Color(0xFF3A1A12)))
      ..drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(r * 3.7, -r * 0.22, r * 0.8, r * 0.44), Radius.circular(r * 0.1)),
        fill(const Color(0xFF1A0708)),
      );
    for (var i = 0; i < 5; i++) {
      final y = r * (-0.09 + i * 0.045);
      c.drawLine(Offset(-r * 1.1, y), Offset(r * 4.2, y), line(const Color(0xFFFFE6C8), h * 0.005, 0.9));
    }
    for (var i = 1; i < 9; i++) {
      final x = r * (0.6 + i * 0.36);
      c.drawLine(Offset(x, -r * 0.12), Offset(x, r * 0.12), line(light, h * 0.006, 0.8));
    }
    c.restore();
    _sparks(12);
  }

  void _sparks(int count) {
    for (var i = 0; i < count; i++) {
      final at = Offset(w * (0.35 + rnd.nextDouble() * 0.62), rnd.nextDouble() * h);
      c.drawCircle(at, h * (0.006 + rnd.nextDouble() * 0.014), fill(Color.lerp(light, Colors.white, 0.5)!, 0.85));
    }
  }

  void _disco() {
    final r = h * 0.34;
    for (var i = 0; i < 9; i++) {
      final a = i / 9 * math.pi * 2;
      final far = Offset(math.cos(a), math.sin(a)) * w * 0.6;
      final side = Offset(-math.sin(a), math.cos(a)) * h * 0.09;
      final p = Path()
        ..moveTo(focus.dx, focus.dy)
        ..lineTo((focus + far + side).dx, (focus + far + side).dy)
        ..lineTo((focus + far - side).dx, (focus + far - side).dy)
        ..close();
      c.drawPath(p, fill(i.isEven ? light : const Color(0xFF63D8FF), 0.2));
    }
    c
      ..drawLine(Offset(focus.dx, 0), focus, line(Colors.white, h * 0.01, 0.6))
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: focus, radius: r)));
    const rows = 8;
    for (var row = 0; row < rows; row++) {
      final y0 = -math.cos(row / rows * math.pi), y1 = -math.cos((row + 1) / rows * math.pi);
      for (var col = 0; col < 8; col++) {
        final x0 = -math.cos(col / 8 * math.pi), x1 = -math.cos((col + 1) / 8 * math.pi);
        final shade = rnd.nextDouble();
        c.drawRect(
          Rect.fromLTRB(focus.dx + x0 * r, focus.dy + y0 * r, focus.dx + x1 * r - 0.6, focus.dy + y1 * r - 0.6),
          fill(Color.lerp(shade > 0.75 ? Colors.white : light, scene.dark, shade > 0.75 ? 0 : shade * 0.8)!),
        );
      }
    }
    c.restore();
    _sparks(22);
  }

  void _cassette() {
    c
      ..save()
      ..translate(focus.dx, focus.dy)
      ..rotate(-0.14);
    final cw = h * 1.05, ch = h * 0.66;
    final box = Rect.fromCenter(center: Offset.zero, width: cw, height: ch);
    c
      ..drawRRect(RRect.fromRectAndRadius(box, Radius.circular(ch * 0.1)), fill(light))
      ..drawRRect(
        RRect.fromRectAndRadius(box.deflate(ch * 0.1).translate(0, -ch * 0.04), Radius.circular(ch * 0.06)),
        fill(const Color(0xFFFFF3E2)),
      )
      ..drawRect(Rect.fromLTWH(-cw * 0.4, -ch * 0.34, cw * 0.8, ch * 0.1), fill(const Color(0xFF3FB9B1)))
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(0, ch * 0.03), width: cw * 0.6, height: ch * 0.3),
          Radius.circular(ch * 0.15),
        ),
        fill(const Color(0xFF1C2B38)),
      );
    for (final side in [-1.0, 1.0]) {
      final at = Offset(side * cw * 0.18, ch * 0.03);
      c.drawCircle(at, ch * 0.11, fill(const Color(0xFFFFF3E2)));
      for (var i = 0; i < 3; i++) {
        final a = i * math.pi * 2 / 3;
        c.drawLine(at, at + Offset(math.cos(a), math.sin(a)) * ch * 0.09, line(const Color(0xFF1C2B38), ch * 0.03));
      }
    }
    c.restore();
    _sparks(10);
  }

  void _grid() {
    final y0 = h * 0.66;
    c.drawRect(Rect.fromLTRB(0, y0, w, h), fill(scene.dark));
    for (var i = -9; i <= 9; i++) {
      c.drawLine(Offset(w * 0.68 + i * w * 0.03, y0), Offset(w * 0.68 + i * w * 0.2, h), line(light, h * 0.008, 0.75));
    }
    for (var i = 0; i < 6; i++) {
      final y = y0 + (h - y0) * math.pow(i / 5, 1.8);
      c.drawLine(Offset(0, y), Offset(w, y), line(light, h * 0.008, 0.75));
    }
  }

  void _heart(Offset at, double s, double alpha) {
    final p = Path()
      ..moveTo(at.dx, at.dy + s * 0.8)
      ..cubicTo(at.dx - s * 1.35, at.dy - s * 0.1, at.dx - s * 0.7, at.dy - s, at.dx, at.dy - s * 0.35)
      ..cubicTo(at.dx + s * 0.7, at.dy - s, at.dx + s * 1.35, at.dy - s * 0.1, at.dx, at.dy + s * 0.8)
      ..close();
    glow(at, s * 1.9, light, 0.5 * alpha);
    c
      ..drawPath(
        p,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(light, Colors.white, 0.45)!.withValues(alpha: alpha),
              mid.withValues(alpha: alpha),
            ],
          ).createShader(Rect.fromCircle(center: at, radius: s)),
      )
      ..drawPath(p, line(Colors.white, s * 0.04, 0.5 * alpha));
  }

  void _mosaic() {
    final step = h * 0.34;
    const tones = [Color(0xFF1F7A78), Color(0xFFD9483B), Color(0xFFFFF0D0)];
    for (var row = -1; row < 5; row++) {
      for (var col = 0; col < w / step + 1; col++) {
        final at = Offset(col * step + (row.isOdd ? step / 2 : 0), row * step * 0.72);
        for (final (i, k) in [1.0, 0.68, 0.36].indexed) {
          final r = step * 0.48 * k;
          c.drawPath(
            Path()
              ..moveTo(at.dx, at.dy - r)
              ..lineTo(at.dx + r, at.dy)
              ..lineTo(at.dx, at.dy + r)
              ..lineTo(at.dx - r, at.dy)
              ..close(),
            fill(i == 0 ? light : tones[(row + col + i) % 3], 0.85),
          );
        }
      }
    }
  }

  void _cinema() {
    final from = Offset(w * 0.98, h * 0.12);
    c.drawPath(
      Path()
        ..moveTo(from.dx, from.dy)
        ..lineTo(w * 0.3, h * 0.2)
        ..lineTo(w * 0.42, h * 1.1)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [light.withValues(alpha: 0.9), light.withValues(alpha: 0.05)],
        ).createShader(Offset.zero & size),
    );
    c
      ..save()
      ..translate(w * 0.66, h * 0.62)
      ..rotate(-0.18);
    final fw = h * 0.42;
    for (var i = -2; i <= 2; i++) {
      final frame = Rect.fromCenter(center: Offset(i * fw, 0), width: fw * 0.98, height: h * 0.44);
      c
        ..drawRect(frame, fill(const Color(0xFF08090F)))
        ..drawRect(frame.deflate(h * 0.065), fill(Color.lerp(mid, light, rnd.nextDouble())!, 0.9));
      for (var k = 0; k < 4; k++) {
        for (final y in [-h * 0.19, h * 0.19]) {
          c.drawRect(
            Rect.fromCenter(center: Offset(frame.left + fw * (0.14 + k * 0.24), y), width: h * 0.035, height: h * 0.03),
            fill(light, 0.9),
          );
        }
      }
    }
    c.restore();
  }

  void _balloons() {
    const tones = [Color(0xFFFF6B6B), Color(0xFFFFC94D), Color(0xFF59D6A8), Color(0xFF7FA8FF), Color(0xFFFF9ED2)];
    for (final (i, at) in [
      Offset(w * 0.56, h * 0.36),
      Offset(w * 0.7, h * 0.24),
      Offset(w * 0.84, h * 0.4),
      Offset(w * 0.64, h * 0.58),
      Offset(w * 0.93, h * 0.2),
    ].indexed) {
      final r = h * (0.15 + (i % 3) * 0.02);
      c
        ..drawPath(
          Path()
            ..moveTo(at.dx, at.dy + r)
            ..quadraticBezierTo(at.dx + r * 0.4, h * 0.85, w * 0.74, h * 1.05),
          line(Colors.white, h * 0.006, 0.6),
        )
        ..drawOval(Rect.fromCenter(center: at, width: r * 1.7, height: r * 2.05), fill(tones[i]))
        ..drawOval(
          Rect.fromCenter(center: at.translate(-r * 0.3, -r * 0.45), width: r * 0.35, height: r * 0.55),
          fill(Colors.white, 0.55),
        );
    }
  }

  void _rays() {
    final at = Offset(w * 0.72, h * 0.62);
    for (var i = 0; i < 20; i++) {
      final a = i / 20 * math.pi * 2;
      const half = 0.075;
      final far = w;
      c.drawPath(
        Path()
          ..moveTo(at.dx, at.dy)
          ..lineTo(at.dx + math.cos(a - half) * far, at.dy + math.sin(a - half) * far)
          ..lineTo(at.dx + math.cos(a + half) * far, at.dy + math.sin(a + half) * far)
          ..close(),
        fill(light, 0.3),
      );
    }
    _sun(at, h * 0.26);
  }

  void _moon() {
    final r = h * 0.3;
    glow(focus, r * 2.3, light, 0.5);
    final full = Path()..addOval(Rect.fromCircle(center: focus, radius: r));
    final bite = Path()..addOval(Rect.fromCircle(center: focus.translate(r * 0.5, -r * 0.28), radius: r * 0.88));
    c.drawPath(Path.combine(PathOperation.difference, full, bite), fill(const Color(0xFFF4F1DC)));
    _cloud(Offset(w * 0.8, h * 0.78), h * 0.17, 0.35);
  }

  void _cloud(Offset at, double s, double alpha) {
    final p = Path()
      ..addOval(Rect.fromCircle(center: at, radius: s))
      ..addOval(Rect.fromCircle(center: at.translate(-s * 1.1, s * 0.3), radius: s * 0.7))
      ..addOval(Rect.fromCircle(center: at.translate(s * 1.15, s * 0.25), radius: s * 0.75))
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(at.dx - s * 1.8, at.dy + s * 0.2, at.dx + s * 1.9, at.dy + s),
          Radius.circular(s * 0.4),
        ),
      );
    c.drawPath(p, fill(Color.lerp(light, Colors.white, 0.5)!, alpha));
  }

  void _moonOnWater() {
    _sun(Offset(w * 0.68, h * 0.34), h * 0.19);
    for (var i = 0; i < 7; i++) {
      final y = h * (0.5 + i * 0.085);
      final path = Path()..moveTo(0, y);
      for (var x = 0.0; x < w; x += w / 5) {
        path.quadraticBezierTo(x + w / 20, y - h * 0.045, x + w / 10, y);
        path.quadraticBezierTo(x + w * 0.15, y + h * 0.045, x + w / 5, y);
      }
      path
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      c.drawPath(path, fill(Color.lerp(mid, scene.dark, i / 6)!, 0.8));
    }
  }

  void _bolt() {
    final s = h * 0.44;
    final p = Path()
      ..moveTo(focus.dx + s * 0.25, focus.dy - s)
      ..lineTo(focus.dx - s * 0.55, focus.dy + s * 0.14)
      ..lineTo(focus.dx - s * 0.04, focus.dy + s * 0.14)
      ..lineTo(focus.dx - s * 0.28, focus.dy + s)
      ..lineTo(focus.dx + s * 0.58, focus.dy - s * 0.2)
      ..lineTo(focus.dx + s * 0.06, focus.dy - s * 0.2)
      ..close();
    c
      ..drawPath(p, line(light, h * 0.07, 0.35))
      ..drawPath(
        p,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFFFFF3C4), light],
          ).createShader(Rect.fromCircle(center: focus, radius: s)),
      );
    _sparks(14);
  }

  void _rings() {
    for (var i = 7; i >= 0; i--) {
      c.drawCircle(
        focus,
        h * (0.07 + i * 0.1),
        line(Color.lerp(light, Colors.white, i.isEven ? 0.2 : 0)!, h * 0.014, 1 - i * 0.11),
      );
    }
    c.drawCircle(focus, h * 0.045, fill(Colors.white));
  }

  void _rain() {
    _cloud(Offset(w * 0.68, h * 0.3), h * 0.18, 0.75);
    for (var i = 0; i < 26; i++) {
      final at = Offset(w * (0.4 + rnd.nextDouble() * 0.58), h * (0.52 + rnd.nextDouble() * 0.46));
      c.drawLine(at, at.translate(-h * 0.03, h * 0.09), line(light, h * 0.012, 0.5 + rnd.nextDouble() * 0.4));
    }
  }

  void _tree() {
    final x = w * 0.72;
    for (var i = 0; i < 3; i++) {
      final top = h * (0.14 + i * 0.2), half = h * (0.18 + i * 0.09);
      c.drawPath(
        Path()
          ..moveTo(x, top)
          ..lineTo(x + half, top + h * 0.32)
          ..lineTo(x - half, top + h * 0.32)
          ..close(),
        fill(Color.lerp(const Color(0xFF2FA37A), scene.dark, i * 0.18)!),
      );
    }
    c.drawCircle(Offset(x, h * 0.13), h * 0.035, fill(const Color(0xFFFFD25A)));
    for (var i = 0; i < 9; i++) {
      final t = 0.35 + rnd.nextDouble() * 0.5;
      final at = Offset(x + (rnd.nextDouble() - 0.5) * h * 0.55 * t, h * t);
      c.drawCircle(at, h * 0.018, fill(i.isEven ? const Color(0xFFFF6B6B) : const Color(0xFFFFD25A)));
    }
    c.drawOval(Rect.fromLTRB(-w * 0.1, h * 0.84, w * 1.2, h * 1.3), fill(light));
  }

  void _pixels() {
    final u = h * 0.085;
    // Un mando de juegos.
    const shape = [
      '............',
      '..###..###..',
      '.##########.',
      '##.######.##',
      '#...####.#.#',
      '##.######.##',
      '############',
      '###......###',
      '.#........#.',
    ];
    for (final (row, text) in shape.indexed) {
      for (var col = 0; col < text.length; col++) {
        if (text[col] == '#') {
          c.drawRect(
            Rect.fromLTWH(focus.dx + (col - 6) * u, focus.dy + (row - 4.5) * u, u * 0.92, u * 0.92),
            fill(light),
          );
        }
      }
    }
    for (var i = 0; i < 18; i++) {
      final at = Offset((rnd.nextDouble() * w / u).floor() * u, (rnd.nextDouble() * h / u).floor() * u);
      c.drawRect(at & Size.square(u * 0.4), fill(light, 0.35));
    }
  }
}
