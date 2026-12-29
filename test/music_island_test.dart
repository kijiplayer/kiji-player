// La isla de música: en el teléfono, siempre a la vista con su propio lugar; en la PC ancha, solo al cambiar de canción.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/widgets/global_mini_player.dart';
import 'package:kiji_player/widgets/music_island.dart';

import 'helpers/motion.dart';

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
  final asked = <String>[];

  @override
  Future<void> togglePlayPause() async => state = state.copyWith(isPlaying: !state.isPlaying);
  @override
  Future<void> nextTrack() async => show(state.currentIndex + 1);
  @override
  Future<void> previousTrack() async => show(state.currentIndex - 1);
  @override
  Future<void> seekToProgress(double progress) async => asked.add(progress.toStringAsFixed(1));
}

Future<Directory> _noDisk() async => throw const FileSystemException('sin disco en el test');

/// La isla como en la app: encima del Navigator y con su lugar reservado arriba.
Future<(ProviderContainer, _Playback)> _open(
  WidgetTester tester, {
  Size size = const Size(400, 850),
  double top = 38,
  bool still = false,
  double scale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: top)
    ..viewPadding = FakeViewPadding(top: top);
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      playbackProvider.overrideWith(_Playback.new),
      settingsProvider.overrideWith(() => SettingsNotifier(directory: _noDisk)),
    ],
  );
  addTearDown(container.dispose);
  final routes = MiniPlayerRouteObserver();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: kijiNavigatorKey,
        navigatorObservers: [routes],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still, textScaler: TextScaler.linear(scale)),
          child: Stack(
            children: [
              IslandSpace(observer: routes, child: child!),
              Positioned.fill(
                child: Overlay(initialEntries: [OverlayEntry(builder: (_) => MusicIsland(observer: routes))]),
              ),
            ],
          ),
        ),
        home: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Pantalla')),
            body: Column(
              children: [
                const Spacer(),
                TextButton(
                  onPressed: () => showDialog<void>(context: context, builder: (_) => const Dialog(child: Text('Aviso'))),
                  child: const Text('Diálogo'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      settings: const RouteSettings(name: KijiRoutes.welcome),
                      builder: (_) => const Scaffold(body: Text('Bienvenida')),
                    ),
                  ),
                  child: const Text('Abrir'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  return (container, container.read(playbackProvider.notifier) as _Playback);
}

final _island = find.byKey(const Key('music-island'));
final _play = find.byKey(const Key('music-island-play'));

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('Teléfono: siempre a la vista, sonando o en pausa, y sin tapar nada', (tester) async {
    final semantics = tester.ensureSemantics();
    final (container, playback) = await _open(tester);
    expect(_island.hitTestable(), findsOneWidget, reason: 'sin cambiar de canción');
    final pill = tester.getRect(_island);
    expect(pill.top, greaterThanOrEqualTo(38), reason: 'debajo de la barra de estado y de la cámara');
    expect(pill.width, lessThan(140));
    expect(pill.center.dx, 200);
    expect(tester.getRect(find.byType(AppBar)).top, 0, reason: 'el fondo sigue llegando arriba');
    expect(tester.getRect(find.text('Pantalla')).top, greaterThan(pill.bottom));
    expect(find.text('Canción inventada 0'), findsNothing, reason: 'cápsula: portada y barras');
    expect(find.bySemanticsLabel(tx.islaSonando('Canción inventada 0', 'Grupo Inventado')), findsOneWidget);
    expect(await isMoving(tester), isTrue, reason: 'las barritas bailan');

    await playback.togglePlayPause();
    await _settle(tester);
    expect(_island.hitTestable(), findsOneWidget, reason: 'en pausa también');
    expect(await isMoving(tester), isFalse, reason: 'en pausa, quietas');
    expect(find.bySemanticsLabel(tx.islaEnPausa('Canción inventada 0', 'Grupo Inventado')), findsOneWidget);

    // Se apaga en Ajustes, y el lugar vuelve al contenido.
    final before = tester.getRect(find.text('Pantalla')).top;
    await container.read(settingsProvider.notifier).update((s) => s.copyWith(musicIsland: false));
    await _settle(tester);
    expect(_island.hitTestable(), findsNothing);
    expect(tester.getRect(find.text('Pantalla')).top, lessThan(before - 30));
    semantics.dispose();
  });

  testWidgets('Al cambiar de canción se estira con título y artista, y vuelve a cápsula', (tester) async {
    final (_, playback) = await _open(tester);
    final bar = tester.getRect(find.text('Pantalla')).top;
    playback.show(1);
    await _settle(tester);
    expect(find.text('Canción inventada 1'), findsOneWidget);
    expect(find.text('Grupo Inventado'), findsOneWidget);
    expect(tester.getRect(_island).width, closeTo(300, 3));
    expect(tester.getRect(_island).bottom, lessThan(bar), reason: 'estirada tampoco tapa nada');
    await tester.pump(MusicIsland.newsStay);
    await _settle(tester);
    expect(find.text('Canción inventada 1'), findsNothing);
    expect(tester.getRect(_island).width, lessThan(140));
  });

  testWidgets('Tocarla la abre con controles y progreso; tocar fuera y «Atrás» la cierran', (tester) async {
    final (_, playback) = await _open(tester);
    await tester.tap(_island);
    await _settle(tester);
    expect(_play.hitTestable(), findsOneWidget);
    expect(find.text('3:00'), findsOneWidget);
    // Cambiar de canción no la cierra.
    await tester.tap(find.byKey(const Key('music-island-next')));
    await _settle(tester);
    expect(find.text('Canción inventada 1'), findsOneWidget);
    await tester.tap(find.byKey(const Key('music-island-previous')));
    await _settle(tester);
    expect(find.text('Canción inventada 0'), findsOneWidget);
    await tester.tap(_play);
    await _settle(tester);
    expect(playback.state.isPlaying, isFalse);
    await tester.tap(find.byKey(const Key('music-island-progress'))); // En el medio.
    await _settle(tester);
    expect(playback.asked, ['0.5']);
    expect(_play, findsOneWidget, reason: 'sigue abierta');

    // Fuera: se cierra, y el toque no llega a lo de abajo.
    await tester.tapAt(tester.getCenter(find.text('Diálogo')));
    await _settle(tester);
    expect(_play, findsNothing);
    expect(find.text('Aviso'), findsNothing);
    expect(_island.hitTestable(), findsOneWidget, reason: 'vuelve a cápsula');

    // «Atrás» la cierra y no sale de la pantalla.
    await tester.tap(_island);
    await _settle(tester);
    expect(_play, findsOneWidget);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(_play, findsNothing);
    expect(find.text('Pantalla'), findsOneWidget);
    // Y lo de abajo vuelve a responder.
    await tester.tap(find.text('Diálogo'));
    await _settle(tester);
    expect(find.text('Aviso'), findsOneWidget);
    expect(_island, findsOneWidget, reason: 'con un diálogo sigue a la vista');
    await tester.tapAt(tester.getCenter(_island));
    await _settle(tester);
    expect((find.text('Aviso').evaluate().length, _play.evaluate().length), (0, 0), reason: 'cierra el diálogo');
  });

  testWidgets('En la bienvenida no va', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Abrir'));
    await tester.pump();
    await _settle(tester);
    expect(find.text('Bienvenida'), findsOneWidget);
    expect(_island.hitTestable(), findsNothing);
    expect(tester.getRect(find.text('Bienvenida')).top, 0);
  });

  for (final (size, top, scale) in const [
    (Size(320, 568), 24.0, 2.0),
    (Size(850, 390), 24.0, 1.0),
    (Size(640, 320), 0.0, 1.6),
    (Size(1280, 800), 24.0, 1.0),
  ]) {
    testWidgets('Entra en ${size.width.round()} × ${size.height.round()} con letra ×$scale', (tester) async {
      final (_, playback) = await _open(tester, size: size, top: top, scale: scale);
      final pill = tester.getRect(_island);
      expect(pill.bottom, lessThanOrEqualTo(tester.getRect(find.text('Pantalla')).top + 0.1));
      playback.show(1);
      await _settle(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(_island);
      await _settle(tester);
      expect(tester.takeException(), isNull);
      final open = tester.getRect(_island);
      expect(open.bottom, lessThanOrEqualTo(size.height));
      expect(open.right, lessThanOrEqualTo(size.width));
    });
  }

  testWidgets('Con «reducir animaciones» no se mueve nada', (tester) async {
    final (_, playback) = await _open(tester, still: true);
    expect(await isMoving(tester), isFalse);
    playback.show(1);
    await tester.pump();
    await tester.pump();
    expect(find.text('Canción inventada 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(MusicIsland.newsStay);
  });

  testWidgets('PC ancha: solo al cambiar de canción y sin ocupar lugar; escondida no se anima (batería)', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final (_, playback) = await _open(tester, size: const Size(1280, 800), top: 0);
    expect(_island.hitTestable(), findsNothing);
    expect(await isMoving(tester), isFalse, reason: 'antes de aparecer');
    playback.show(2);
    await _settle(tester);
    expect(find.text('Canción inventada 2'), findsOneWidget);
    expect(await isMoving(tester), isTrue);
    await tester.pump(MusicIsland.newsStay);
    await _settle(tester);
    expect(_island.hitTestable(), findsNothing);
    expect(await isMoving(tester), isFalse, reason: 'escondida otra vez');
    debugDefaultTargetPlatformOverride = null;
  });
}
