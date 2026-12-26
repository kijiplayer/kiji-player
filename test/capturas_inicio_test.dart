// Capturas del Inicio 1.0 con datos inventados (sin portadas ni canciones reales). Solo corre a mano:
//   flutter test test/capturas_inicio_test.dart --dart-define=KIJI_CAPTURAS=<carpeta>
// Deja inicio-antes.png e inicio-despues.png (después de girar la ruleta) en esa carpeta.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/extractor/data/auto_tests.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/lyrics/domain/lyrics.dart';
import 'package:kiji_player/features/lyrics/lyrics_provider.dart';
import 'package:kiji_player/widgets/mini_player.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/features/playlists/domain/playlist.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/playlists/presentation/playlist_screens.dart';
import 'package:kiji_player/features/recommendations/data/home_feed_provider.dart';
import 'package:kiji_player/features/recommendations/domain/home_feed.dart';
import 'package:kiji_player/features/updates/update_checker.dart';
import 'package:kiji_player/features/yt_music/data/ytm_browse_parser.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';

const _captures = String.fromEnvironment('KIJI_CAPTURAS');

const _colors = [
  Color(0xFF7C5CFF),
  Color(0xFF22D3EE),
  Color(0xFFF472B6),
  Color(0xFFF59E0B),
  Color(0xFF10B981),
  Color(0xFF6366F1),
  Color(0xFFEF4444),
  Color(0xFF14B8A6),
  Color(0xFFA855F7),
  Color(0xFF84CC16),
  Color(0xFF0EA5E9),
  Color(0xFFE11D48),
  Color(0xFFFB923C),
  Color(0xFF64748B),
];
const _artists = ['Glass Harbor', 'The Velvet Tides', 'Paper Lanterns', 'Moss Radio', 'Neon Orchard', 'Quiet Comets'];

final _tracks = [
  for (var i = 0; i < 14; i++)
    Track(
      id: 'local-$i',
      title: 'Canción inventada ${i + 1}',
      artist: _artists[i % _artists.length],
      coverColor: _colors[i],
      audioUrl: '/inventada/$i.mp3',
      album: 'Álbum inventado ${'ABC'[i % 3]}',
      source: TrackSource.local,
      durationMs: 150000 + i * 7000,
    ),
];

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => PlaybackState(
    track: _tracks[2],
    isPlaying: false,
    position: const Duration(seconds: 58),
    duration: const Duration(minutes: 3, seconds: 20),
    shuffleEnabled: false,
    isInitialized: true,
    queue: [_tracks[2]],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );

  @override
  Future<void> playTrack(Track track, {Duration startAt = Duration.zero}) async {
    state = state.copyWith(track: track, queue: [track], currentIndex: 0);
  }
}

class _Playlists extends PlaylistsNotifier {
  @override
  List<Playlist> build() => [
    Playlist(id: 'pl', name: 'Inventada', createdAt: DateTime(2026), updatedAt: DateTime(2026), tracks: _tracks),
  ];
}

class _History extends ListeningHistoryNotifier {
  @override
  List<HistoryEntry> build() => [
    for (final (i, t) in _tracks.indexed)
      HistoryEntry(track: t, lastPlayed: DateTime(2026, 12, 16), playCount: 30 - i * 2),
  ];
}

class _Stats extends ListeningStatsNotifier {
  @override
  ListeningLog build() {
    final now = DateTime(2026, 12, 16, 20);
    var log = const ListeningLog();
    for (var d = 0; d < 7; d++) {
      log = log.add('Glass Harbor', 900 + d * 300, now.subtract(Duration(days: d)));
      log = log.add('Paper Lanterns', 600, now.subtract(Duration(days: d)));
    }
    return log;
  }
}

/// Kiji ya personalizado: sin el asistente de bienvenida encima.
class _Settings extends SettingsNotifier {
  _Settings({this.mode = 'normal'});

  final String mode;

  @override
  AppSettings build() => AppSettings(personalized: true, styleChosen: true, playerMode: mode, playerLyrics: true);
}

/// Letra inventada (nunca una real).
final _lyrics = Lyrics(
  synced: [
    for (var i = 0; i < 12; i++)
      LyricLine(
        Duration(seconds: 50 + i * 6),
        ['Luces de papel sobre el puerto', 'el mar guarda lo que no dijimos', 'y la radio canta sola'][i % 3],
      ),
  ],
);

class _NoAutoTests extends ExtractorAutoTests {
  _NoAutoTests(super.ref);
  @override
  Future<void> start() async {}
}

class _NoUpdates extends UpdateNotifier {
  @override
  Future<void> checkIfDue() async {}
}

Future<void> _font(String family, String path) async {
  final loader = FontLoader(family)..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await loader.load();
}

void main() {
  if (_captures.isEmpty) return;
  TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.localeTestValue = const Locale('es', 'EC');

  Future<void> run(
    WidgetTester tester,
    String mode,
    Future<void> Function(Future<void> Function(String) shot, Future<void> Function() settle) steps, {
    Size size = const Size(780, 1688),
  }) async {
    await tester.runAsync(() async {
      await _font('Inter', 'assets/fonts/inter/Inter-Variable.ttf');
      await _font('JetBrainsMono', 'assets/fonts/jetbrains_mono/JetBrainsMono-Variable.ttf');
      await _font('SpaceGrotesk', 'assets/fonts/space_grotesk/SpaceGrotesk-Variable.ttf');
      await _font('Newsreader', 'assets/fonts/newsreader/Newsreader-Variable.ttf');
      await _font(
        'MaterialIcons',
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      );
    });
    // Los plugins nativos no existen en la prueba: no son fallas de Inicio.
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is MissingPluginException) return;
      previous?.call(details);
    };
    addTearDown(() => FlutterError.onError = previous);
    Directory(_captures).createSync(recursive: true);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            playbackProvider.overrideWith(_Playback.new),
            settingsProvider.overrideWith(() => _Settings(mode: mode)),
            lyricsProvider.overrideWith((ref, request) async => _lyrics),
            lyricsOffsetProvider.overrideWith((ref, id) async => Duration.zero),
            playlistsProvider.overrideWith(_Playlists.new),
            listeningHistoryProvider.overrideWith(_History.new),
            listeningStatsProvider.overrideWith(_Stats.new),
            listeningClockProvider.overrideWithValue(() => DateTime(2026, 12, 16, 20)),
            homeOnlineCheckProvider.overrideWithValue(() async => false),
            homeFeedProvider.overrideWith((ref) async => const HomeFeed()),
            moodsProvider.overrideWith((ref) async => const <YtMood>[]),
            updateProvider.overrideWith(_NoUpdates.new),
            extractorAutoTestsProvider.overrideWith(_NoAutoTests.new),
          ],
          child: const KijiApp(),
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> shot(String name) => tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_captures/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });

    await settle();
    await steps(shot, settle);
  }

  testWidgets('capturas del Inicio 1.0', (tester) async {
    await run(tester, 'normal', (shot, settle) async {
      await shot('inicio-antes');
      await tester.tap(find.byKey(const Key('shuffle-wheel-spin')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await shot('inicio-girando');
      await tester.pump(const Duration(milliseconds: 2400));
      await settle();
      await shot('inicio-despues');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await settle();
      await shot('inicio-abajo');
    });
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('capturas del reproductor inmersivo', (tester) async {
    await run(tester, 'immersive', (shot, settle) async {
      await tester.tap(find.descendant(of: find.byType(MiniPlayer), matching: find.text('Canción inventada 3')));
      await settle();
      await shot('reproductor-inmersivo');
    });
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('capturas de la PC (Inicio ancho y panel derecho)', (tester) async {
    await run(tester, 'normal', size: const Size(2800, 1800), (shot, settle) async {
      await shot('pc-inicio');
      await tester.tap(find.text('Sonando').first);
      await settle();
      await shot('pc-panel-sonando');
      // La playlist en columnas y la isla del reproductor abajo.
      PlaylistScreen.open(tester.element(find.byType(Scaffold).first), 'pl').ignore();
      await settle();
      await shot('pc-playlist-columnas');
    });
  }, timeout: const Timeout(Duration(minutes: 3)));
}
