// QA 1.0 en Android: con la letra del sistema al 200 % o el teléfono en horizontal, nada se desborda.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/queue/presentation/queue_screen.dart';
import 'package:kiji_player/features/recommendations/presentation/home_sections.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/share_cards/now_playing_card.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/shell_provider.dart';
import 'package:kiji_player/screens/home/home_screen.dart';
import 'package:kiji_player/screens/player/player_screen.dart';

const _track = Track(
  id: 'local-inventada',
  title: 'Una canción inventada con un título largo',
  artist: 'Grupo Inventado',
  coverColor: Color(0xFF3A6EA5),
  audioUrl: '',
  source: TrackSource.local,
);

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState(
    track: _track,
    isPlaying: false,
    position: Duration(seconds: 30),
    duration: Duration(minutes: 3),
    shuffleEnabled: false,
    isInitialized: true,
    queue: [_track, _track],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );
}

/// Abre la pantalla de la tarjeta apenas se dibuja.
class _OpenShareCard extends StatefulWidget {
  const _OpenShareCard();
  @override
  State<_OpenShareCard> createState() => _OpenShareCardState();
}

class _OpenShareCardState extends State<_OpenShareCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => showShareCardScreen(context, _track));
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}

Future<Directory> _noDisk() async => throw const FileSystemException('sin disco en el test');

void main() {
  final screens = <String, (String, Widget Function())>{
    for (final mode in ['normal', 'compact', 'immersive']) 'reproductor $mode': (mode, () => const PlayerScreen()),
    // Pantalla dividida y tableta: el armazón entero, con el mini-reproductor y las pestañas.
    'armazón de Inicio': ('normal', () => const HomeScreen()),
    'cola': ('normal', () => const QueueScreen()),
    'fila de canciones': (
      'normal',
      () => Scaffold(
        body: ListView(children: const [TrackShelf(title: 'Escuchado recientemente', tracks: [_track, _track])]),
      ),
    ),
    'compartir tarjeta': ('normal', () => const _OpenShareCard()),
  };
  for (final MapEntry(key: name, value: (mode, build)) in screens.entries) {
    for (final (size, scale) in const [(Size(360, 740), 2.0), (Size(412, 915), 2.0), (Size(915, 412), 1.0), (Size(915, 412), 2.0), (Size(412, 440), 1.0), (Size(412, 440), 2.0)]) {
      testWidgets('$name a ${size.width.toInt()}×${size.height.toInt()}, letra al ${(scale * 100).toInt()} %', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final container = ProviderContainer(
          overrides: [
            playbackProvider.overrideWith(_Playback.new),
            settingsProvider.overrideWith(() => SettingsNotifier(directory: _noDisk)),
          ],
        );
        addTearDown(container.dispose);
        await container.read(settingsProvider.notifier).update((s) => s.copyWith(playerMode: mode));
        await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp(home: build())));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('Tableta en horizontal con el teclado abierto: nada se desborda', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        playbackProvider.overrideWith(_Playback.new),
        settingsProvider.overrideWith(() => SettingsNotifier(directory: _noDisk)),
      ],
    );
    addTearDown(container.dispose);
    container.read(shellTabProvider.notifier).state = ShellTab.search;
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const MaterialApp(home: HomeScreen())));
    await tester.pump(const Duration(milliseconds: 300));
    tester.view.viewInsets = const FakeViewPadding(bottom: 560);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
