import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiji_player/features/lyrics/domain/lyrics.dart';
import 'package:kiji_player/features/lyrics/lyrics_provider.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_screen.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_views.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';

// Letra inventada (nunca letras reales).

const _track = Track(
  id: 'yt-inventada',
  title: 'Paper Lanterns',
  artist: 'Mira Solenne',
  coverColor: Color(0xFF3A6EA5),
  audioUrl: '',
  source: TrackSource.youtube,
);

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState(
    track: _track,
    isPlaying: false,
    position: Duration(seconds: 3),
    duration: Duration(minutes: 3),
    shuffleEnabled: false,
    isInitialized: true,
    queue: [_track],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );
}

class _Settings extends SettingsNotifier {
  _Settings() : super(directory: () async => throw const FileSystemException('sin disco en el test'));

  @override
  AppSettings build() => const AppSettings().copyWith(lyricsPanel: 'simple');
}

void main() {
  // (alto, tamaño del texto, ¿el panel entero?)
  for (final (height, scale, panel) in [(440.0, 2.0, false), (440.0, 1.0, false), (915.0, 2.0, true), (740.0, 2.0, true)]) {
    testWidgets('Letra simple en 412x${height.toInt()} al ${(scale * 100).toInt()} %: nada se sale y se ve la letra', (tester) async {
      tester.view.physicalSize = Size(412, height);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          playbackProvider.overrideWith(_Playback.new),
          settingsProvider.overrideWith(_Settings.new),
          lyricsProvider.overrideWith(
            (ref, request) async => Lyrics(
              synced: [for (var i = 0; i < 8; i++) LyricLine(Duration(seconds: 2 * i), 'Línea inventada $i')],
              source: LyricsSource.lrclib,
            ),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(onPressed: () => LyricsScreen.open(context), child: const Text('abrir')),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(LyricsSimplePanel), panel ? findsOneWidget : findsNothing);
      if (!panel) expect(find.byType(LyricsControlsPill), findsOneWidget);
      expect(tester.getSize(find.byType(SyncedLyricsView)).height, greaterThan(100));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
