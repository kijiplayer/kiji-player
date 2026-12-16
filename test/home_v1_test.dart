// Inicio 1.0: la ruleta gira y pone a sonar la ganadora; «Tu semana» y la constelación salen del
// registro del dispositivo. Canciones y artistas inventados.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/listening_stats/constellation.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/features/recommendations/data/home_feed_provider.dart';
import 'package:kiji_player/features/shuffle_wheel/data/wheel_pool.dart';
import 'package:kiji_player/features/shuffle_wheel/presentation/shuffle_wheel_card.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/home/home_v1_sections.dart';

Track _t(String id, {String artist = 'The Velvet Tides', TrackSource source = TrackSource.local}) => Track(
  id: id,
  title: 'Glass Harbor $id',
  artist: artist,
  coverColor: const Color(0xFF7C5CFF),
  audioUrl: '',
  source: source,
);

class _Playback extends PlaybackNotifier {
  _Playback(this.played);

  final List<Track> played;

  @override
  PlaybackState build() => PlaybackState.initial();

  @override
  Future<void> playTrack(Track track, {Duration startAt = Duration.zero}) async => played.add(track);
}

void main() {
  group('Registro de escucha', () {
    test('suma por día y por artista, y resume la semana', () {
      final now = DateTime(2026, 12, 16, 20);
      var log = const ListeningLog();
      log = log.add('Glass Harbor', 600, now);
      log = log.add('Glass Harbor', 300, now.subtract(const Duration(days: 2)));
      log = log.add('Paper Lanterns', 120, now);
      log = log.add('Antiguo', 6000, now.subtract(const Duration(days: 10)));
      final week = log.summary(now);
      expect(week.minutes, 17);
      expect(week.topArtist, 'Glass Harbor');
      expect(week.perDayMinutes, hasLength(7));
      expect(week.perDayMinutes.last, 12);
      expect(log.summary(now, span: 30).topArtist, 'Antiguo');
    });

    test('olvida lo de hace más de 120 días y se guarda y se lee igual', () {
      final now = DateTime(2026, 12, 16);
      final log = const ListeningLog()
          .add('Viejo', 60, now.subtract(const Duration(days: 200)))
          .add('Nuevo', 60, now);
      expect(log.days.keys, [ListeningLog.dayKey(now)]);
      final again = ListeningLog.fromJson(log.toJson());
      expect(again.summary(now).minutes, 1);
    });
  });

  test('Constelación: los más escuchados más grandes y algunos nuevos de YouTube', () {
    final now = DateTime(2026, 12, 16);
    final history = [
      HistoryEntry(track: _t('a', artist: 'Glass Harbor'), lastPlayed: now, playCount: 10),
      HistoryEntry(track: _t('b', artist: 'Paper Lanterns'), lastPlayed: now, playCount: 5),
      HistoryEntry(track: _t('c', artist: 'Glass Harbor'), lastPlayed: now, playCount: 10),
    ];
    final stars = constellationFor(history, [
      _t('y1', artist: 'Paper Lanterns', source: TrackSource.youtube),
      _t('y2', artist: 'Moss Radio', source: TrackSource.youtube),
    ]);
    expect([for (final s in stars) s.artist], ['Glass Harbor', 'Paper Lanterns', 'Moss Radio']);
    expect(stars.first.weight, 1);
    expect(stars[1].weight, 0.25);
    expect(stars.last.isNew, isTrue);
  });

  test('Constelación: los círculos no se pisan y quedan dentro', () {
    for (final width in [340.0, 390.0, 900.0]) {
      const height = 290.0;
      final sizes = <double>[96, 80, 70, 64, 58, 52, 52, 52, 52, 52];
      final points = constellationLayout(sizes, Size(width, height));
      for (var i = 0; i < sizes.length; i++) {
        expect(points[i].dx - sizes[i] / 2, greaterThanOrEqualTo(-0.01));
        expect(points[i].dx + sizes[i] / 2, lessThanOrEqualTo(width + 0.01));
        expect(points[i].dy + sizes[i] / 2 + constellationLabel, lessThanOrEqualTo(height + 0.01));
        for (var j = i + 1; j < sizes.length; j++) {
          expect((points[i] - points[j]).distance, greaterThan((sizes[i] + sizes[j]) / 2), reason: 'ancho $width: $i y $j');
        }
      }
    }
  });

  testWidgets('La ruleta gira ~3 s, marca la ganadora y la pone a sonar; sin red, de tu biblioteca', (tester) async {
    setKijiLocale(const Locale('es'));
    final played = <Track>[];
    final library = [for (var i = 0; i < 15; i++) _t('l$i')];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playbackProvider.overrideWith(() => _Playback(played)),
          wheelLibraryProvider.overrideWithValue(library),
          wheelYouTubeProvider.overrideWithValue([_t('y0', source: TrackSource.youtube)]),
          homeOnlineCheckProvider.overrideWithValue(() async => false),
        ],
        child: MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: ShuffleWheelCard(random: Random(5)))),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('shuffle-wheel-spin')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    expect(played, isEmpty, reason: 'todavía gira');
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump(const Duration(milliseconds: 300));
    expect(played, hasLength(1));
    expect(played.single.id, startsWith('l'), reason: 'sin red, solo la biblioteca');
    expect(find.textContaining('· de tu biblioteca'), findsOneWidget);
  });
}
