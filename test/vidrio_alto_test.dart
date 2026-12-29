// En una tarjeta alta (Configuración → Reproductor y audio), el reflejo diagonal del vidrio se cortaba con una línea vertical:
// al desplazarse, una franja más oscura tapaba el lado izquierdo.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/theme/kiji_tokens.dart';
import 'package:kiji_player/widgets/nocturne/liquid_glass.dart';

void main() {
  testWidgets('el reflejo de una tarjeta alta no se corta en ninguna posición', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: KijiColors.background,
            child: SingleChildScrollView(
              controller: scroll,
              child: const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 900),
                child: LiquidGlass(
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                  child: SizedBox(height: 1400, width: double.infinity),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    for (final at in [0.0, 300.0, 450.0, 600.0, 750.0, 900.0]) {
      scroll.jumpTo(at);
      await tester.pump();
      final image = (await tester.runAsync(
        () => (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(),
      ))!;
      final data = (await tester.runAsync(() => image.toByteData(format: ui.ImageByteFormat.rawRgba)))!;
      image.dispose();
      int light(int x, int y) {
        final i = (y * 400 + x) * 4;
        return data.getUint8(i) + data.getUint8(i + 1) + data.getUint8(i + 2);
      }

      // El reflejo es un degradado: de una columna a la siguiente casi no cambia. Un corte es un salto en casi toda la fila.
      for (var x = 40; x < 360; x++) {
        var jump = 0;
        for (var y = 100; y < 480; y += 20) {
          jump += (light(x + 1, y) - light(x, y)).abs();
        }
        expect(jump / 19, lessThan(6), reason: 'corte vertical en x=$x con la lista en $at');
      }
    }
  });
}
