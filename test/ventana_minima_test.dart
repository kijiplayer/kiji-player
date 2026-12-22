// En la ventana mínima de la PC (y en un celular chico con letra grande) los textos de Kiji se ven enteros.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiji_player/features/remote/presentation/servers_screen.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/widgets/bar_title.dart';

void main() {
  tearDown(() => setKijiLocale(const Locale('es')));

  for (final language in ['es', 'en']) {
    testWidgets('«Servidores y carpetas en red» y su diálogo entran en 380 px con letra al 130 % ($language)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(380, 620);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      setKijiLocale(Locale(language));
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const ServersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final title = find.descendant(of: find.byType(BarTitle), matching: find.byType(RichText));
      expect(tester.renderObject(title), isNot(predicate((r) => (r as dynamic).didExceedMaxLines as bool)));
      expect(tester.getRect(title).right, lessThanOrEqualTo(380));

      await tester.tap(find.text(tx.agregarServidor));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('server-kind')), findsOneWidget);
      expect(tester.takeException(), isNull); // el desplegable se salía 73 px
    });
  }
}
