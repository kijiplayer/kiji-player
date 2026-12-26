// La 0.9.1 en la app real de Windows (solo en la PC):
//   flutter test integration_test/app_0_9_1_test.dart -d windows
// Con una carpeta de datos temporal (nunca la de Kiji de la PC) y volumen en cero: arma una playlist con
// canciones de YouTube, las hace sonar de verdad una tras otra, revisa «Reproduciendo desde» en el
// reproductor y prueba el interruptor «Actualizar el descifrador de YouTube» desde Configuración.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/settings/presentation/settings_screen.dart';
import 'package:kiji_player/features/yt_music/data/solver_updates.dart';
import 'package:kiji_player/features/yt_music/data/ytm_client.dart';
import 'package:kiji_player/features/yt_music/domain/yt_track_mapper.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';
import 'package:kiji_player/version.dart';
import 'package:kiji_player/widgets/global_mini_player.dart' show kijiNavigatorKey;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _TempPaths extends PathProviderPlatform {
  _TempPaths(this.dir);
  final Directory dir;
  String _sub(String name) => (Directory('${dir.path}/$name')..createSync(recursive: true)).path;
  @override
  Future<String?> getApplicationSupportPath() async => _sub('support');
  @override
  Future<String?> getApplicationDocumentsPath() async => _sub('documents');
  @override
  Future<String?> getApplicationCachePath() async => _sub('cache');
  @override
  Future<String?> getTemporaryPath() async => _sub('tmp');
  @override
  Future<String?> getDownloadsPath() async => _sub('downloads');
}

const _queries = ['queen bohemian rhapsody', 'daft punk get lucky', 'soda stereo de musica ligera'];
const _playlist = 'Prueba 0.9.1';

Future<void> _settle(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  testWidgets('0.9.1: suenan varias de YouTube, «Reproduciendo desde» y el interruptor del solver', (tester) async {
    final root = Directory('${Directory.systemTemp.path}/kiji_0_9_1')..createSync(recursive: true);
    for (final old in ['support', 'cache']) {
      if (Directory('${root.path}/$old').existsSync()) Directory('${root.path}/$old').deleteSync(recursive: true);
    }
    PathProviderPlatform.instance = _TempPaths(root);
    final support = Directory('${root.path}/support')..createSync(recursive: true);
    File('${support.path}/settings.json').writeAsStringSync(
      jsonEncode(
        const AppSettings(
          checkUpdates: false,
          autoExtractorTests: false,
        ).copyWith(language: 'es', styleChosen: true, personalized: true, lastSeenVersion: kijiVersion).toJson(),
      ),
    );
    File('${support.path}/welcome.json').writeAsStringSync(jsonEncode({'seen': true}));
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final tracks = await tester.runAsync(() async {
      final client = YtMusicClient();
      return [
        for (final q in _queries)
          if ((await client.search(q, songsOnly: true)) case final results when results.isNotEmpty)
            ytTrackFromResult(results.first, audioUrl: ''),
      ];
    });
    expect(tracks, hasLength(_queries.length));

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const KijiApp()));
    await _settle(tester, 30);

    // Una playlist con las tres, y a sonar desde ella.
    final playlists = container.read(playlistsProvider.notifier);
    playlists.create(_playlist, tracks: tracks!);
    final playback = container.read(playbackProvider.notifier);
    await tester.runAsync(() => playback.changeVolume(-1));
    await tester.runAsync(() => playback.playQueue(tracks, from: _playlist));

    Future<Track?> waitPlaying(String id) async {
      for (var i = 0; i < 120; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
        await tester.pump();
        final s = container.read(playbackProvider);
        if (s.track?.id == id && s.isPlaying && s.position > const Duration(seconds: 2)) return s.track;
      }
      return null;
    }

    for (var i = 0; i < tracks.length; i++) {
      final playing = await waitPlaying(tracks[i].id);
      debugPrint(
        '=== PRUEBA: ${tracks[i].title} · ${tracks[i].artist}: ${playing != null ? 'suena' : 'NO suena'} '
        '(${container.read(audioOriginProvider)?.origin.name}) ===',
      );
      expect(playing, isNotNull, reason: '${tracks[i].title} tiene que sonar');
      if (i == 0) {
        // «Reproduciendo desde» en el reproductor: el nombre de la playlist.
        PlayerScreen.open(kijiNavigatorKey.currentContext!).ignore();
        await _settle(tester);
        expect(find.text(_playlist.toUpperCase()), findsOneWidget);
        debugPrint('=== PRUEBA: «Reproduciendo desde» dice ${_playlist.toUpperCase()} ===');
        Navigator.of(kijiNavigatorKey.currentContext!).pop();
        await _settle(tester);
      }
      if (i + 1 < tracks.length) await tester.runAsync(playback.nextTrack);
    }
    await tester.runAsync(playback.togglePlayPause);

    // El interruptor del descifrador, desde Configuración.
    expect(SolverUpdates.instance.enabled, isTrue, reason: 'de fábrica, encendido');
    SettingsScreen.open(kijiNavigatorKey.currentContext!).ignore();
    await _settle(tester);
    await tester.enterText(
      find.descendant(of: find.byType(SettingsScreen), matching: find.byType(TextField)).first,
      'descifrador',
    );
    await _settle(tester);
    // La búsqueda muestra el resultado; tocarlo abre Privacidad con la opción.
    await tester.tap(find.byKey(ValueKey('resultado-${tx.actualizarElDescifrador}')));
    await _settle(tester);
    final tile = find.byKey(const Key('settings-solver-updates'));
    expect(tile, findsOneWidget);
    expect(find.text(tx.actualizarElDescifradorNota), findsOneWidget);
    await tester.tap(tile);
    await _settle(tester);
    expect(container.read(settingsProvider).solverUpdates, isFalse);
    expect(SolverUpdates.instance.enabled, isFalse, reason: 'apagado: Kiji no baja solvers');
    await tester.tap(tile);
    await _settle(tester);
    expect(SolverUpdates.instance.enabled, isTrue);
    debugPrint('=== PRUEBA: el interruptor del descifrador apaga y enciende ===');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
