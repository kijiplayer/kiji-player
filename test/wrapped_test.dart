import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/listening_stats/achievements.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/features/listening_stats/wrapped.dart';
import 'package:kiji_player/features/listening_stats/wrapped_screen.dart';
import 'package:kiji_player/l10n/app_localizations.dart';
import 'package:kiji_player/models/track.dart';

Track _t(String id, String artist) => Track(
  id: id,
  title: 'Canción $id',
  artist: artist,
  coverColor: const Color(0xFF7C5CFF),
  audioUrl: '',
  source: TrackSource.local,
);

class _Log extends ListeningStatsNotifier {
  _Log(this.initial);
  final ListeningLog initial;
  @override
  ListeningLog build() => initial;
}

void main() {
  final now = DateTime(2026, 12, 16, 21);
  final a = _t('a', 'Glass Harbor'), b = _t('b', 'Paper Lanterns'), c = _t('c', 'Glass Harbor');

  // En orden, como pasa el tiempo: lo de marzo primero.
  ListeningLog sample() => const ListeningLog()
      .add('Antiguo', 3000, DateTime(2026, 3, 10, 8), track: _t('d', 'Antiguo'))
      .add(a.artist, 1200, now, track: a)
      .add(b.artist, 600, now.subtract(const Duration(days: 1, hours: 12)), track: b)
      .add(c.artist, 300, now.subtract(const Duration(days: 3)), track: c);

  group('Tu resumen', () {
    test('semana: minutos, artistas, canciones, días y hora pico', () {
      final week = wrappedFor(sample(), WrappedPeriod.week(now));
      expect(week.minutes, 35);
      expect(week.activeDays, 3);
      expect(week.topArtists.first, ('Glass Harbor', 1500));
      expect([for (final (t, _) in week.topTracks) t.id], ['a', 'b', 'c']);
      expect(week.peakHour, 21);
      expect(week.dayPart, DayPart.night);
      expect(week.bestDay!.$1, DateTime(2026, 12, 16));
    });

    test('lo de hace más de 120 días se resume por mes y sigue contando en el año', () {
      final log = sample();
      expect(log.days.keys.any((d) => d.startsWith('2026-03')), isFalse, reason: 'salió del detalle');
      expect(log.months['2026-03']!.seconds, 3000);
      final year = wrappedFor(log, WrappedPeriod.year(2026));
      expect(year.minutes, 85);
      expect(year.topArtists.first.$1, 'Antiguo');
      expect(year.dayPart, isNotNull);
      final march = wrappedFor(log, WrappedPeriod.month(2026, 3));
      expect(march.minutes, 50);
      expect(march.topTracks.single.$1.id, 'd');
      // Y se guarda y se lee igual.
      final again = ListeningLog.fromJson(log.toJson());
      expect(wrappedFor(again, WrappedPeriod.year(2026)).minutes, 85);
      expect(wrappedFor(again, WrappedPeriod.week(now)).topTracks.first.$1.title, 'Canción a');
    });

    test('historial: los meses y años con música, del más nuevo al más viejo', () {
      final periods = wrappedHistory(sample(), now);
      expect(
        [for (final p in periods) (p.kind, p.from)],
        [
          (WrappedKind.month, DateTime(2026, 12)),
          (WrappedKind.month, DateTime(2026, 3)),
          (WrappedKind.year, DateTime(2026)),
        ],
      );
    });

    test('el registro viejo (solo artistas) se sigue leyendo', () {
      final old = ListeningLog.fromJson({
        'days': {
          '2026-12-16': {'Glass Harbor': 600},
        },
      });
      final week = wrappedFor(old, WrappedPeriod.week(now));
      expect(week.minutes, 10);
      expect(week.topTracks, isEmpty);
      expect(week.peakHour, isNull);
    });

    testWidgets('la pantalla pasa las tarjetas y termina en el póster', (tester) async {
      tester.view.physicalSize = const Size(800, 1300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            listeningStatsProvider.overrideWith(() => _Log(sample())),
            listeningClockProvider.overrideWithValue(() => now),
          ],
          child: const MaterialApp(
            locale: Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: WrappedScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wrapped-minutes')), findsOneWidget);
      expect(find.text('35'), findsOneWidget);
      for (final key in ['wrapped-artists', 'wrapped-tracks', 'wrapped-moment', 'wrapped-poster']) {
        await tester.tap(find.byKey(const Key('wrapped-next')));
        await tester.pumpAndSettle();
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.byKey(const Key('wrapped-next')), findsNothing);
      await tester.tap(find.byKey(const Key('wrapped-year')));
      await tester.pumpAndSettle();
      expect(find.text('85'), findsOneWidget);
    });

    testWidgets('teléfono en horizontal: la tarjeta usa el alto y los botones van al lado (QA 1.0 en Android)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(915, 412);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            listeningStatsProvider.overrideWith(() => _Log(sample())),
            listeningClockProvider.overrideWithValue(() => now),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: WrappedScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byKey(const Key('wrapped-pages'))).height, greaterThan(300));
      expect(find.byKey(const Key('wrapped-year')).hitTestable(), findsOneWidget);
      expect(find.byKey(const Key('wrapped-share')).hitTestable(), findsOneWidget);
    });

    testWidgets('sin música: una sola tarjeta que lo dice, sin póster', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            listeningStatsProvider.overrideWith(() => _Log(const ListeningLog())),
            listeningClockProvider.overrideWithValue(() => now),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: WrappedScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wrapped-empty')), findsOneWidget);
      expect(find.byKey(const Key('wrapped-share')), findsNothing);
    });

    test('logros de escucha: horas, artistas y días de siempre (también lo resumido por mes)', () {
      final all = listeningAchievements(sample());
      ListeningAchievement of(AchievementKind k, int goal) => all.firstWhere((a) => a.kind == k && a.goal == goal);
      expect(of(AchievementKind.hours, 1).earned, isTrue);
      expect(of(AchievementKind.hours, 10).value, 1);
      expect(of(AchievementKind.artists, 10).value, 3);
      expect(of(AchievementKind.days, 7).value, 4);
      expect(of(AchievementKind.days, 7).earned, isFalse);
    });
  });
}
