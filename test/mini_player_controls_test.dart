import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/favorites/favorites.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/widgets/mini_player.dart';

// Rediseño de la 1.0: el mini-reproductor tiene Me gusta, anterior, pausa y siguiente, y barra de progreso.

const _track = Track(
  id: 'yt-a',
  title: 'Glass Harbor',
  artist: 'The Velvet Tides',
  coverColor: Color(0xFF7C5CFF),
  audioUrl: '',
  source: TrackSource.youtube,
);

class _Playback extends PlaybackNotifier {
  final calls = <String>[];

  @override
  PlaybackState build() => PlaybackState.initial().copyWith(track: _track, queue: [_track], currentIndex: 0, isPlaying: true);

  @override
  Future<void> togglePlayPause() async {
    calls.add('play');
    state = state.copyWith(isPlaying: !state.isPlaying);
  }

  @override
  Future<void> nextTrack() async => calls.add('next');

  @override
  Future<void> previousTrack() async => calls.add('previous');
}

class _Favorites extends FavoritesNotifier {
  @override
  Map<String, Track> build() => {};

  @override
  void toggle(Track track) => state = state.containsKey(track.id) ? {} : {track.id: track};
}

void main() {
  Future<ProviderContainer> open(WidgetTester tester, double width, {double scale = 1}) async {
    tester.view.physicalSize = Size(width, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [playbackProvider.overrideWith(_Playback.new), favoritesProvider.overrideWith(_Favorites.new)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const Scaffold(body: Align(alignment: Alignment.bottomCenter, child: MiniPlayer())),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    return container;
  }

  testWidgets('Me gusta, anterior, pausa y siguiente hacen lo suyo', (tester) async {
    final container = await open(tester, 390);
    for (final key in ['mini-previous', 'mini-play', 'mini-next', 'mini-like']) {
      expect(find.byKey(Key(key)).hitTestable(), findsOneWidget, reason: key);
      expect(tester.getSize(find.byKey(Key(key))).shortestSide, greaterThanOrEqualTo(40), reason: key);
      await tester.tap(find.byKey(Key(key)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect((container.read(playbackProvider.notifier) as _Playback).calls, ['previous', 'play', 'next']);
    expect(container.read(favoritesProvider).keys, ['yt-a']);
    await tester.tap(find.byKey(const Key('mini-like')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(favoritesProvider), isEmpty, reason: 'se puede quitar');
  });

  testWidgets('Angosto o con letra grande: cede Me gusta y anterior, nunca pausa ni siguiente', (tester) async {
    await open(tester, 250);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('mini-like')), findsNothing);
    expect(find.byKey(const Key('mini-play')).hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('mini-next')).hitTestable(), findsOneWidget);
    await open(tester, 360, scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('mini-play')).hitTestable(), findsOneWidget);
    expect(find.text('Glass Harbor'), findsWidgets);
  });
}
