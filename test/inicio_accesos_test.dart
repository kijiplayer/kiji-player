// Inicio 1.0: lo que promete se abre de verdad. «Estadísticas» abría «Tu resumen» y dejaba su
// pantalla (semana, logros, artistas del mes) sin entrada; la racha y la frase del día tenían
// interruptor en Ajustes pero ya no se mostraban. Datos inventados.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/quotes/quote_card.dart';
import 'package:kiji_player/features/quotes/quotes.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/streaks/streak_widgets.dart';
import 'package:kiji_player/features/streaks/streaks.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/home/home_v1_sections.dart';
import 'package:kiji_player/screens/home/inicio_tab.dart';
import 'package:kiji_player/theme/app_theme.dart';

Future<Directory> _noDisk() async => throw const FileSystemException('sin disco en el test');

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => PlaybackState.initial();
}

class _Streaks extends StreaksNotifier {
  @override
  StreakData build() => const StreakData();
}

const _quote = Quote(id: 'inventada', author: 'Autora', source: 'Libro Inventado', es: 'Una frase.', en: 'A quote.');

Widget _app(Widget home) => ProviderScope(
  overrides: [
    settingsProvider.overrideWith(() => SettingsNotifier(directory: _noDisk)),
    playbackProvider.overrideWith(_Playback.new),
    streaksProvider.overrideWith(_Streaks.new),
    currentQuoteProvider.overrideWith(
      (ref) => ref.watch(settingsProvider.select((s) => s.dailyQuotes)) ? _quote : null,
    ),
  ],
  child: MaterialApp(
    theme: AppTheme.darkWith(),
    home: Scaffold(body: SingleChildScrollView(child: home)),
  ),
);

void main() {
  setUp(() => setKijiLocale(const Locale('es')));

  testWidgets('El acceso «Estadísticas» abre Estadísticas, y desde ahí se llega a «Tu resumen»', (tester) async {
    await tester.pumpWidget(_app(const QuickTiles()));
    await tester.tap(find.byTooltip('Estadísticas'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StatsScreen), findsOneWidget);
    expect(find.byKey(const Key('stats-open-wrapped')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final wide in [false, true]) {
    testWidgets('La racha y la frase se ven, y su interruptor las quita (${wide ? 'PC' : 'teléfono'})', (tester) async {
      await tester.pumpWidget(_app(StreakAndQuote(wide: wide)));
      await tester.pump();
      expect(find.byType(StreakCard), findsOneWidget);
      expect(find.byType(DailyQuoteCard), findsOneWidget);
      final settings = ProviderScope.containerOf(tester.element(find.byType(StreakAndQuote))).read(settingsProvider.notifier);
      await settings.update((s) => s.copyWith(streakCard: false));
      await tester.pump();
      expect(find.byType(StreakCard), findsNothing);
      expect(find.byType(DailyQuoteCard), findsOneWidget);
      await settings.update((s) => s.copyWith(dailyQuotes: false));
      await tester.pump();
      expect(find.byType(DailyQuoteCard), findsNothing);
      expect(tester.getSize(find.byType(StreakAndQuote)).height, 0);
      expect(tester.takeException(), isNull);
    });
  }

  test('Ninguna pantalla con «open» queda sin que alguien la abra', () {
    final sources = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart')) f.readAsStringSync(),
    ];
    final all = sources.join('\n');
    final orphans = <String>[];
    for (final source in sources) {
      for (final m in RegExp(r'^class (\w+) extends \w*Widget \{([\s\S]*?)^\}', multiLine: true).allMatches(source)) {
        if (!RegExp(r'static \S+ open\(').hasMatch(m.group(2)!)) continue;
        if (!all.contains('${m.group(1)}.open')) orphans.add(m.group(1)!);
      }
    }
    expect(orphans, isEmpty);
  });

  test('Los números en singular se leen bien en los dos idiomas', () {
    setKijiLocale(const Locale('es'));
    expect(tx.resumenDiasYArtistas(1, 34), 'En 1 día con música, con 34 artistas distintos.');
    expect(tx.resumenDiasYArtistas(3, 1), 'En 3 días con música, con 1 artista distinto.');
    expect(tx.resumenMejorDia('hoy', 1), 'Tu mejor día: hoy, 1 minuto');
    expect(tx.cancionesRecordadas(1), '1 canción recordada');
    expect(tx.logroHorasDeMusica(1), 'hora de música');
    expect(tx.diasDeRacha(1), 'día de racha');
    setKijiLocale(const Locale('en'));
    expect(tx.resumenDiasYArtistas(1, 1), 'Across 1 day with music, with 1 artist.');
    expect(tx.cancionesParaBajar(1), '1 song to download.');
    setKijiLocale(const Locale('es'));
  });
}
