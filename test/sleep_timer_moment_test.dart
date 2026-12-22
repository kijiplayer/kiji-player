// Temporizador → «En un momento exacto»: en los extremos, el botón que no puede hacer nada se ve apagado.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/sleep_timer/presentation/sleep_timer_sheet.dart';

void main() {
  testWidgets('«−5 s» apagado en 0:00 y «+5 s» apagado al final', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showExactMomentDialog(context, const Duration(seconds: 8), Duration.zero),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    bool enabled(String label) =>
        tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, label)).onPressed != null;
    Future<void> press(String label) async {
      while (enabled(label)) {
        await tester.tap(find.text(label));
        await tester.pump();
      }
    }

    await press('−5 s');
    expect(find.text('0:00'), findsOneWidget);
    expect(enabled('+5 s'), isTrue);
    await press('+5 s');
    expect(find.text('0:08'), findsOneWidget);
    expect(enabled('−5 s'), isTrue);
  });
}
