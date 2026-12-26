// Tocar play se ve enseguida: mientras la canción se prepara (YouTube tarda unos segundos) gira un anillo alrededor del
// play, y los avisos de reproducción salen arriba, sin tapar el play (24/12/2026).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/playback_extras/car_mode.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/home/home_screen.dart';
import 'package:kiji_player/screens/player/player_screen.dart';
import 'package:kiji_player/widgets/mini_player.dart';

const _track = Track(
  id: 'local-inventada',
  title: 'Marea de vidrio',
  artist: 'The Velvet Tides',
  coverColor: Color(0xFF3A6EA5),
  audioUrl: '',
  source: TrackSource.local,
);

class _Playback extends PlaybackNotifier {
  _Playback(this.loading);
  final bool loading;
  var taps = 0;

  @override
  Future<void> togglePlayPause() async => taps++;

  @override
  PlaybackState build() => PlaybackState(
    track: _track,
    isPlaying: false,
    position: const Duration(seconds: 30),
    duration: const Duration(minutes: 3),
    shuffleEnabled: false,
    isInitialized: !loading,
    queue: const [_track, _track],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
    isLoading: loading,
  );
}

Future<Directory> _noDisk() async => throw const FileSystemException('sin disco en el test');

void main() {
  const ring = Key('loading-ring');

  Future<ProviderContainer> show(WidgetTester tester, Widget screen, {bool loading = true, String mode = 'normal'}) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        playbackProvider.overrideWith(() => _Playback(loading)),
        settingsProvider.overrideWith(() => SettingsNotifier(directory: _noDisk)),
      ],
    );
    addTearDown(container.dispose);
    await container.read(settingsProvider.notifier).update((s) => s.copyWith(playerMode: mode));
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp(home: screen)));
    await tester.pump(const Duration(milliseconds: 400));
    return container;
  }

  for (final mode in ['normal', 'compact', 'immersive']) {
    testWidgets('Reproductor $mode: el anillo gira mientras carga, y el play se sigue pudiendo tocar', (tester) async {
      final semantics = tester.ensureSemantics();
      final container = await show(tester, const PlayerScreen(), mode: mode);
      expect(find.byKey(ring), findsOneWidget);
      expect(find.bySemanticsLabel('Cargando'), findsOneWidget);
      // El anillo no se come los toques.
      await tester.tapAt(tester.getCenter(find.byKey(ring)));
      expect((container.read(playbackProvider.notifier) as _Playback).taps, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      semantics.dispose();
    });
  }

  testWidgets('Sin nada cargando no hay anillo', (tester) async {
    await show(tester, const PlayerScreen(), loading: false);
    expect(find.byKey(ring), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Modo auto: el anillo también se ve en el botón grande', (tester) async {
    await show(tester, const CarModeScreen());
    expect(find.byKey(ring), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('El aviso de reproducción sale arriba y no tapa el play del mini-reproductor', (tester) async {
    final container = await show(tester, const HomeScreen());
    final mini = find.byType(MiniPlayer);
    expect(find.descendant(of: mini, matching: find.byKey(ring)), findsOneWidget);
    container.read(playbackNoticeProvider.notifier).state = const PlaybackNotice(
      'No se pudo reproducir. Toca play para probar otra vez.',
      action: NoticeAction.openDownloads,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final notice = find.byKey(const Key('top-notice'));
    expect(notice, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.getRect(notice).overlaps(tester.getRect(mini)), isFalse);
    expect(tester.getRect(notice).bottom, lessThan(915 / 2));
    expect(find.byKey(const Key('top-notice-action')), findsOneWidget);
    expect(container.read(playbackNoticeProvider), isNull);
    await tester.pump(const Duration(seconds: 9));
    expect(notice, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
