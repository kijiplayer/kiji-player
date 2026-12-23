import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/widgets/list_search_field.dart';

void main() {
  testWidgets('«Buscar en esta lista»: el texto, a la misma altura que la lupa (QA 1.0 en Android)', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ListSearchField(onChanged: (_) {}))));
    double gap(Finder text) => (tester.getCenter(text).dy - tester.getCenter(find.byIcon(Icons.search_rounded)).dy).abs();
    expect(gap(find.byType(EditableText)), lessThan(2));
    await tester.enterText(find.byType(TextField), 'faroles');
    await tester.pump();
    expect(gap(find.byType(EditableText)), lessThan(2));
  });
}
