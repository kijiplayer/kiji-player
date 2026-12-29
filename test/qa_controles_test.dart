// Arreglos de la auditoría de la 1.0 (docs/QA-1.0.md): controles que se veían bien pero no decían qué eran, no
// respondían o no servían para nada. Datos inventados.
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/scrobble/lastfm_tile.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/style/presentation/accent_picker.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';
import 'package:kiji_player/widgets/nocturne/breathing_play_button.dart';
import 'package:kiji_player/widgets/nocturne/waveform_progress.dart';

Future<Directory> _noDisk() async => throw const FileSystemException('sin disco en el test');

Widget _app(Widget child) => ProviderScope(
  overrides: [settingsProvider.overrideWith(() => SettingsNotifier(directory: _noDisk))],
  child: MaterialApp(home: Scaffold(body: child)),
);

void main() {
  testWidgets('Color de acento: cada muestra dice si está elegida', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const AccentPicker()));
    await tester.pump();
    SemanticsData dot() => tester
        .getSemantics(find.descendant(of: find.byTooltip('#3D7BFF'), matching: find.byType(ClipOval)))
        .getSemanticsData();
    expect(dot().flagsCollection.isButton, isTrue);
    expect(dot().flagsCollection.isSelected, Tristate.isFalse);
    await tester.tap(find.byTooltip('#3D7BFF'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(dot().flagsCollection.isSelected, Tristate.isTrue);
    // Cada una con su nombre (al separarlas de la fila quedaban sin él).
    var swatches = 0;
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.flagsCollection.isButton) {
        swatches++;
        expect('${data.label}${data.tooltip}', isNotEmpty);
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(AccentPicker)));
    expect(swatches, greaterThan(10));
    await tester.pump(const Duration(seconds: 1));
    handle.dispose();
  });

  testWidgets('Last.fm: «Guardar» espera las dos claves (antes, vacías, no hacía nada)', (tester) async {
    await tester.pumpWidget(_app(const LastFmTile()));
    await tester.tap(find.byType(LastFmTile));
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('lastfm-save-keys'));
    if (save.evaluate().isEmpty) {
      // Compilada con clave: el formulario se abre con su botón.
      await tester.tap(find.byKey(const Key('lastfm-own-keys')));
      await tester.pumpAndSettle();
    }
    bool enabled() => tester.widget<FilledButton>(save).onPressed != null;
    expect(enabled(), isFalse);
    await tester.enterText(find.byType(TextField).first, 'clave-inventada');
    await tester.pump();
    expect(enabled(), isFalse);
    await tester.enterText(find.byType(TextField).last, 'secreto-inventado');
    await tester.pump();
    expect(enabled(), isTrue);
  });

  testWidgets('Reproducir y la onda: cada uno, un control propio para el lector de pantalla', (tester) async {
    final handle = tester.ensureSemantics();
    final seeks = <double>[];
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            const Text('Paper Lanterns'),
            BreathingPlayButton(isPlaying: false, onPressed: () {}),
            WaveformProgress(seed: 'inventada', progress: 0.5, onSeek: seeks.add, animateIn: false),
          ],
        ),
      ),
    );
    final play = tester.getSemantics(find.byType(BreathingPlayButton)).getSemanticsData();
    expect(play.label, isNot(contains('Paper Lanterns')));
    final wave = find.byType(WaveformProgress);
    final node = tester.getSemantics(find.descendant(of: wave, matching: find.byType(GestureDetector)).first);
    expect(node.getSemanticsData().hasAction(SemanticsAction.increase), isTrue);
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(type: SemanticsAction.increase, viewId: tester.view.viewId, nodeId: node.id),
    );
    expect(seeks.single, closeTo(0.55, 0.001));
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Reproductor inmersivo: el arco se arrastra con el dedo, también hacia arriba y abajo', (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        playbackProvider.overrideWith(_Playback.new),
        settingsProvider.overrideWith(() => SettingsNotifier(directory: _noDisk)),
      ],
    );
    addTearDown(container.dispose);
    await container.read(settingsProvider.notifier).update((s) => s.copyWith(playerMode: 'immersive'));
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MaterialApp(home: PlayerScreen())),
    );
    await tester.pump(const Duration(milliseconds: 600));
    final arc = tester.getRect(find.byKey(const Key('immersive-arc')));
    final playback = container.read(playbackProvider.notifier) as _Playback;
    // Desde la izquierda, siguiendo el arco: al principio el dedo se mueve casi en vertical.
    for (final direction in [-1.0, 1.0]) {
      playback.seeks.clear();
      final finger = await tester.startGesture(Offset(arc.left + 14, arc.center.dy));
      for (var i = 0; i < 12; i++) {
        await finger.moveBy(Offset(1, 5 * direction));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      await tester.pump(const Duration(milliseconds: 300));
      expect(playback.seeks, hasLength(1), reason: 'dirección $direction');
      expect(find.byType(PlayerScreen), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 40));
  });
}

const _track = Track(
  id: 'local-inventada',
  title: 'Paper Lanterns',
  artist: 'Mira Solenne',
  coverColor: Color(0xFF3A6EA5),
  audioUrl: '',
  source: TrackSource.local,
);

class _Playback extends PlaybackNotifier {
  final seeks = <double>[];

  @override
  PlaybackState build() => const PlaybackState(
    track: _track,
    isPlaying: false,
    position: Duration(seconds: 30),
    duration: Duration(minutes: 3),
    shuffleEnabled: false,
    isInitialized: true,
    queue: [_track],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );

  @override
  Future<void> seekToProgress(double progress) async => seeks.add(progress);
}
