// La isla de música: aparece al cambiar de canción, se va sola y, escondida, no hace dibujar nada.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/widgets/global_mini_player.dart';
import 'package:kiji_player/widgets/music_island.dart';

Track _track(int i) => Track(
  id: 'local-inventada$i',
  title: 'Canción inventada $i',
  artist: 'Grupo Inventado',
  coverColor: const Color(0xFF3A6EA5),
  audioUrl: '',
  source: TrackSource.local,
);

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => PlaybackState(
    track: _track(0),
    isPlaying: true,
    position: Duration.zero,
    duration: const Duration(minutes: 3),
    shuffleEnabled: false,
    isInitialized: true,
    queue: [_track(0), _track(1), _track(2)],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );

  void show(int i) => state = state.copyWith(track: _track(i), currentIndex: i);
}

Future<Directory> _noDisk() async => throw const FileSystemException('sin disco en el test');

void main() {
  testWidgets('escondida, sus barritas no se animan aunque suene música (QA 1.0 en Android: batería)', (tester) async {
    final container = ProviderContainer(
      overrides: [
        playbackProvider.overrideWith(_Playback.new),
        settingsProvider.overrideWith(() => SettingsNotifier(directory: _noDisk)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: MusicIsland(observer: MiniPlayerRouteObserver())),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.transientCallbackCount, 0, reason: 'antes de aparecer');

    final playback = container.read(playbackProvider.notifier) as _Playback;
    playback.show(1); // La primera no se anuncia.
    await tester.pump();
    playback.show(2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Canción inventada 2'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, greaterThan(0), reason: 'a la vista, las barritas bailan');

    await tester.pump(MusicIsland.shortStay);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.binding.transientCallbackCount, 0, reason: 'escondida otra vez');
  });
}
