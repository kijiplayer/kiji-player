// Gestos del mouse y teclas en la app real de Windows (solo en la PC), con datos inventados:
//   dart run tool/qa_windows.dart integracion --solo gestos
import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/features/local_library/presentation/local_library_screen.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_screen.dart';
import 'package:kiji_player/features/playlists/presentation/playlist_screens.dart';
import 'package:kiji_player/features/queue/presentation/queue_screen.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/shell_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';

import 'support/demo_app.dart';
import 'support/qa_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);
  demoRoot = Directory('${Directory.systemTemp.path}/kiji_gestos');

  PlaybackState now(QaApp app) => app.container.read(playbackProvider);
  List<String> queue(QaApp app) => [for (final t in now(app).queue) t.title];

  testWidgets('Cola: arrastrar, deslizar para quitar y quitar desde el panel', (tester) async {
    final app = await QaApp.start(tester, 'cola', size: const Size(1280, 720));
    await app.home();
    unawaited(QueueScreen.open(qaContext));
    await app.settle(12);
    final before = queue(app);
    // Arrastrar la segunda hasta el final desde su manija.
    final handles = find.byIcon(Icons.drag_handle_rounded);
    final drag = await tester.startGesture(tester.getCenter(handles.at(1)), kind: PointerDeviceKind.mouse);
    for (var i = 0; i < 12; i++) {
      await drag.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await drag.up();
    await app.settle(12);
    final moved = queue(app);
    expect(moved, isNot(before));
    expect(moved.toSet(), before.toSet());
    expect(moved.indexOf(before[1]), greaterThan(1));
    // Deslizar hacia la izquierda la última: se quita.
    await tester.fling(find.text(moved.last).last, const Offset(-900, 0), 3000);
    await app.settle(20);
    expect(queue(app), moved.sublist(0, moved.length - 1));
    // En el panel de la PC, angosto: «Quitar» está en el menú.
    await app.home();
    await app.settle(8);
    final panel = find.byType(QueueList);
    expect(panel, findsOneWidget);
    expect(find.descendant(of: panel, matching: find.byIcon(Icons.close_rounded)), findsNothing);
    await tester.tap(find.descendant(of: panel, matching: find.byIcon(Icons.more_vert_rounded)).last);
    await app.settle(12);
    await tester.tap(find.text(tx.quitarDeLaCola).last);
    await app.settle(12);
    expect(queue(app), moved.sublist(0, moved.length - 2));
    expect(await app.close(), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('Canciones: clic derecho, Ctrl + clic, Shift + clic, Ctrl + A y Esc', (tester) async {
    final app = await QaApp.start(
      tester,
      'elegir',
      size: const Size(1280, 720),
      settings: (s) => s.copyWith(phoneMusic: 'on'),
    );
    await app.home(ShellTab.library);
    unawaited(LocalLibraryScreen.openSection(qaContext, LibraryTab.songs));
    await app.settle(15);
    final (a, b, c) = (app.tracks[0].title, app.tracks[1].title, app.tracks[3].title);
    await tester.tap(find.text(a).first, buttons: kSecondaryButton, kind: PointerDeviceKind.mouse);
    await app.settle(12);
    expect(find.text(tx.agregarALaCola), findsOneWidget, reason: 'el clic derecho abre el menú de la canción');
    Navigator.of(qaContext).pop();
    await app.settle(12);

    Future<void> clickWith(LogicalKeyboardKey key, String title) async {
      await tester.sendKeyDownEvent(key);
      await tester.tap(find.text(title).first);
      await tester.sendKeyUpEvent(key);
      await app.settle(8);
    }

    final playing = now(app).track?.id;
    await clickWith(LogicalKeyboardKey.controlLeft, b);
    expect(find.text(tx.nSeleccionadas(1)), findsOneWidget);
    await clickWith(LogicalKeyboardKey.shiftLeft, c);
    expect(find.text(tx.nSeleccionadas(1)), findsNothing);
    await chord(tester, LogicalKeyboardKey.keyA, control: true);
    await app.settle(8);
    expect(find.text(tx.nSeleccionadas(demoSongs.length)), findsOneWidget);
    await chord(tester, LogicalKeyboardKey.escape);
    await app.settle(8);
    expect(find.text(tx.nSeleccionadas(demoSongs.length)), findsNothing);
    expect(now(app).track?.id, playing, reason: 'elegir no reproduce');
    expect(await app.close(), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('Playlist: arrastrar para reordenar. Reproductor: deslizar abre la letra y cierra. Teclas multimedia', (
    tester,
  ) async {
    final app = await QaApp.start(tester, 'deslizar', size: const Size(1280, 720));
    await app.home();
    unawaited(PlaylistScreen.open(qaContext, 'pl-demo0'));
    await app.settle(15);
    // Reordenar vive en «…»: ahí aparecen las asas.
    await tester.tap(find.byKey(const Key('collection-more')));
    await app.settle(15);
    await tester.ensureVisible(find.byKey(const Key('option-reorder')));
    await app.settle(5);
    await tester.tap(find.byKey(const Key('option-reorder')));
    await app.settle(20);
    // En una pantalla baja, la cabecera deja las canciones más abajo: se las trae a la vista.
    for (var i = 0; i < 6 && find.text(app.tracks[3].title).hitTestable().evaluate().isEmpty; i++) {
      await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -120));
      await app.settle(5);
    }
    List<double> tops() => [
      for (final t in [app.tracks[0], app.tracks[3]]) tester.getTopLeft(find.text(t.title).first).dy,
    ];
    final first = tops();
    final drag = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_handle_rounded).first),
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 6; i++) {
      await drag.moveBy(const Offset(0, 16));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await drag.up();
    await app.settle(15);
    expect(first[0] < first[1], isNot(tops()[0] < tops()[1]), reason: 'la primera pasó debajo de la segunda');

    await app.home();
    unawaited(PlayerScreen.open(qaContext));
    await app.settle(15);
    await tester.flingFrom(const Offset(200, 420), const Offset(0, -260), 1800);
    await app.settle(20);
    expect(find.byType(LyricsScreen), findsOneWidget, reason: 'deslizar hacia arriba abre la letra');
    Navigator.of(qaContext).pop();
    await app.settle(15);
    await tester.flingFrom(const Offset(200, 200), const Offset(0, 320), 1800);
    await app.settle(20);
    expect(find.byType(PlayerScreen), findsNothing, reason: 'deslizar hacia abajo cierra el reproductor');

    final id = now(app).track?.id;
    await tester.sendKeyEvent(
      LogicalKeyboardKey.mediaTrackNext,
      platform: 'android',
    ); // el simulador no las tiene para Windows
    await app.settle(20);
    expect(now(app).track?.id, isNot(id));
    final on = now(app).isPlaying;
    await tester.sendKeyEvent(
      LogicalKeyboardKey.mediaPlayPause,
      platform: 'android',
    ); // el simulador no las tiene para Windows
    await app.settle(10);
    expect(now(app).isPlaying, !on);
    await tester.sendKeyEvent(
      LogicalKeyboardKey.mediaTrackPrevious,
      platform: 'android',
    ); // el simulador no las tiene para Windows
    await app.settle(20);
    expect(now(app).track?.id, id);
    expect(await app.close(), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
