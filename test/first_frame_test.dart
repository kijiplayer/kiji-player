import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/utils/first_frame.dart';

/// Al abrir no se ve el estilo de fábrica antes del elegido: la primera imagen espera a los ajustes.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(binding.resetFirstFrameSent);

  testWidgets('La primera imagen sale cuando los ajustes están listos, no antes', (tester) async {
    final settings = Completer<int>();
    holdFirstFrameFor(settings.future);
    expect(binding.sendFramesToEngine, isFalse);
    await tester.pump(const Duration(milliseconds: 300));
    expect(binding.sendFramesToEngine, isFalse);
    settings.complete(1);
    await tester.pump();
    expect(binding.sendFramesToEngine, isTrue);
  });

  testWidgets('Si los ajustes no llegan (o fallan), Kiji se ve igual al segundo', (tester) async {
    holdFirstFrameFor(Completer<int>().future);
    await tester.pump(const Duration(milliseconds: 990));
    expect(binding.sendFramesToEngine, isFalse);
    await tester.pump(const Duration(milliseconds: 20));
    expect(binding.sendFramesToEngine, isTrue);
    binding.resetFirstFrameSent();
    holdFirstFrameFor(Future<int>.error('disco'));
    await tester.pump();
    expect(binding.sendFramesToEngine, isTrue);
  });
}
