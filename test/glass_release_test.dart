// El vidrio se hunde al apretarlo. Si se va mientras el dedo sigue apoyado (mantener presionado abrió otra cosa), soltar
// no puede fallar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/widgets/nocturne/liquid_glass.dart';

void main() {
  testWidgets('Soltar cuando el vidrio ya no está no da error', (tester) async {
    final shown = ValueNotifier(true);
    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder(
          valueListenable: shown,
          builder: (_, on, _) => on
              ? const Center(
                  child: LiquidGlass(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    child: SizedBox.square(dimension: 100),
                  ),
                )
              : const SizedBox(),
        ),
      ),
    );
    final finger = await tester.startGesture(tester.getCenter(find.byType(LiquidGlass)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    shown.value = false;
    await tester.pump();
    await finger.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
