import 'package:flutter_test/flutter_test.dart';

/// ¿Hay algo moviéndose? Los adornos (SparseTicker) descansan entre un cuadro y otro: mirar un solo instante diría
/// que está quieto. Se deja pasar el tiempo, sin dibujar, y se mira si pidieron el cuadro siguiente.
Future<bool> isMoving(WidgetTester tester) async {
  await tester.binding.delayed(const Duration(milliseconds: 100));
  return tester.hasRunningAnimations;
}
