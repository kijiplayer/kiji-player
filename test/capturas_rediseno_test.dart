// Capturas del rediseño (Biblioteca, Playlist, Buscar y mini-reproductor) con datos y portadas inventados. A mano:
//   flutter test test/capturas_rediseno_test.dart --dart-define=KIJI_CAPTURAS=<carpeta>
//     --dart-define=KIJI_PORTADAS=<carpeta con portadas .png inventadas> [--plain-name «telefono nocturne»]
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/downloads/domain/downloaded_track.dart';
import 'package:kiji_player/features/extractor/data/auto_tests.dart';
import 'package:kiji_player/features/favorites/favorites.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/playlists/data/playlist_looks.dart';
import 'package:kiji_player/features/playlists/domain/playlist.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/playlists/presentation/playlist_screens.dart';
import 'package:kiji_player/features/recommendations/data/home_feed_provider.dart';
import 'package:kiji_player/features/recommendations/data/search_history.dart';
import 'package:kiji_player/features/recommendations/domain/home_feed.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/updates/update_checker.dart';
import 'package:kiji_player/features/yt_music/data/ytm_browse_parser.dart';
import 'package:kiji_player/features/yt_music/data/ytm_client.dart';
import 'package:kiji_player/features/yt_music/presentation/search_screen.dart' show searchClientProvider;
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/downloads_provider.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/shell_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';
import 'package:kiji_player/widgets/global_mini_player.dart' show kijiNavigatorKey;

const _captures = String.fromEnvironment('KIJI_CAPTURAS');
const _coversDir = String.fromEnvironment('KIJI_PORTADAS');

const _titles = [
  'Glass Harbor', 'Paper Lanterns', 'Second Sunrise', 'Slow Neon', 'Tidewater', 'Moss Radio', 'Quiet Comets',
  'Amber Room', 'Northern Static', 'Violet Hour', 'Copper Rain', 'Small Planets',
]; // l10n-ignore
const _artists = ['The Velvet Tides', 'Luna Nova', 'Neon Orchard', 'Marea Baja', 'Hotel Cometa']; // l10n-ignore

final _covers = !Directory(_coversDir).existsSync()
    ? const <String>[]
    : [for (final f in Directory(_coversDir).listSync().whereType<File>()) f.path]
  ..sort();

final _tracks = [
  for (var i = 0; i < 24; i++)
    Track(
      id: 'yt-inventada$i',
      title: _titles[i % _titles.length] + (i >= _titles.length ? ' II' : ''),
      artist: _artists[i * 3 % _artists.length],
      coverColor: Colors.primaries[i % Colors.primaries.length],
      audioUrl: '',
      album: 'Álbum inventado ${'ABC'[i % 3]}',
      source: TrackSource.youtube,
      durationMs: 150000 + i * 7000,
    ),
];

String? _cover(int i) => _covers.isEmpty ? null : _covers[i % _covers.length];

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => PlaybackState(
    track: _tracks[2],
    isPlaying: true,
    position: const Duration(seconds: 78),
    duration: const Duration(minutes: 3, seconds: 20),
    shuffleEnabled: false,
    isInitialized: true,
    queue: _tracks,
    currentIndex: 2,
    repeatMode: PlaybackRepeatMode.off,
  );
  @override
  Future<void> togglePlayPause() async => state = state.copyWith(isPlaying: !state.isPlaying);

  void advance() => state = state.copyWith(track: _tracks[3], currentIndex: 3);
}

final _names = [
  'Medianoche en la ciudad', 'Mi lofi', 'Para el viaje', 'Entrenar', 'Domingo tranquilo', 'Fiesta en casa', // l10n-ignore
  'Lluvia', 'Descubiertas', 'Clásicos de siempre', 'Concentración', 'Atardeceres', 'Karaoke', // l10n-ignore
];

class _Playlists extends PlaylistsNotifier {
  @override
  List<Playlist> build() => [
    for (final (i, name) in _names.indexed)
      Playlist(
        id: 'pl-$i',
        name: name,
        createdAt: DateTime(2026, 1, i + 1),
        updatedAt: DateTime(2026, 12, 28 - i),
        tracks: [for (var k = 0; k < 10 + i; k++) _tracks[(i + k) % _tracks.length]],
        yt: i % 4 == 1 ? YtLink(id: 'yt$i', base: const []) : null,
      ),
  ];
}

class _Downloads extends DownloadsNotifier {
  @override
  DownloadsState build() => DownloadsState(
    loaded: true,
    directoryPath: _coversDir,
    completed: {
      for (var i = 0; i < 16; i++)
        'inventada$i': DownloadedTrack(
          videoId: 'inventada$i',
          title: _tracks[i].title,
          artist: _tracks[i].artist,
          coverColor: _tracks[i].coverColor,
          fileName: 'x$i.m4a',
          thumbnailFileName: _cover(i)?.split(RegExp(r'[\\/]')).last,
          sizeBytes: 3000000,
          downloadedAt: DateTime(2026, 12, 20),
        ),
    },
  );
}

class _Favorites extends FavoritesNotifier {
  @override
  Map<String, Track> build() => {for (final i in [1, 4, 7]) _tracks[i].id: _tracks[i]};
}

class _History extends ListeningHistoryNotifier {
  @override
  List<HistoryEntry> build() => [
    for (final (i, t) in _tracks.take(8).indexed)
      HistoryEntry(track: t, lastPlayed: DateTime(2026, 12, 20 - i), playCount: 20 - i),
  ];
}

class _Searches extends SearchHistoryNotifier {
  @override
  List<String> build() => const ['Luna Nova', 'lofi para estudiar', 'Neon Orchard']; // l10n-ignore
}

/// YouTube Music de mentira, con nombres inventados.
class _Client extends YtMusicClient {
  @override
  void warmUp() {}
  @override
  Future<List<YtSuggestion>> suggestions(String text) async => const [
    YtSuggestion.collection(YtCollection(browseId: 'UC1', title: 'Luna Nova', kind: YtCollectionKind.artist)),
    YtSuggestion.song(YtMusicSearchResult(videoId: 'v1', title: 'Luces del puerto', artist: 'Hotel Cometa')), // l10n-ignore
    YtSuggestion.collection(
      YtCollection(browseId: 'a1', title: 'Lunario', kind: YtCollectionKind.album, subtitle: 'Marea Baja · 2024'), // l10n-ignore
    ),
    YtSuggestion.query('luna nova en vivo'), // l10n-ignore
    YtSuggestion.query('lullaby'),
  ];
  @override
  Future<YtTrends> trends() async => const YtTrends(
    artists: [YtCollection(browseId: 'UC1', title: 'Luna Nova', kind: YtCollectionKind.artist)],
  );
  @override
  Future<YtTopResult?> searchTop(String query) async => null;
  @override
  Future<YtSearchPage<YtMusicSearchResult>> searchSongsPage(
    String query, {
    bool songsOnly = true,
    String? continuation,
  }) async => YtSearchPage([
    for (final t in _tracks.take(8)) YtMusicSearchResult(videoId: t.id, title: t.title, artist: t.artist),
  ], null);
  @override
  Future<YtSearchPage<YtCollection>> searchCollectionsPage(
    String query,
    YtCollectionKind kind, {
    String? continuation,
  }) async => const YtSearchPage([], null);
}

class _Looks extends PlaylistLooksNotifier {
  @override
  Map<String, PlaylistLook> build() => const {};
}

class _Settings extends SettingsNotifier {
  _Settings(this.initial);
  final AppSettings initial;
  @override
  AppSettings build() => initial;
  @override
  Future<void> update(AppSettings Function(AppSettings) change) async => state = change(state);
}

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
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> run(
    WidgetTester tester,
    String name, {
    required Size size,
    String style = 'nocturne',
    String theme = 'dark',
    String language = 'es',
    double scale = 1,
  }) async {
    binding.platformDispatcher.localeTestValue = Locale(language);
    await tester.runAsync(() async {
      await _font('Inter', 'assets/fonts/inter/Inter-Variable.ttf');
      await _font('FlutterTest', 'assets/fonts/inter/Inter-Variable.ttf');
      await _font('Roboto', 'assets/fonts/inter/Inter-Variable.ttf');
      await _font('JetBrainsMono', 'assets/fonts/jetbrains_mono/JetBrainsMono-Variable.ttf');
      await _font('SpaceGrotesk', 'assets/fonts/space_grotesk/SpaceGrotesk-Variable.ttf');
      await _font('Newsreader', 'assets/fonts/newsreader/Newsreader-Variable.ttf');
      await _font(
        'MaterialIcons',
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      );
    });
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is MissingPluginException) return;
      previous?.call(details);
    };
    addTearDown(() => FlutterError.onError = previous);
    Directory(_captures).createSync(recursive: true);
    const ratio = 2.0;
    tester.view
      ..physicalSize = size * ratio
      ..devicePixelRatio = ratio;
    // Teléfono: el lugar de la barra de estado y la cámara.
    if (size.width < 1000) {
      final bar = FakeViewPadding(top: (size.height > size.width ? 38 : 24) * ratio);
      tester.view
        ..padding = bar
        ..viewPadding = bar;
    }
    addTearDown(tester.view.reset);
    binding.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(binding.platformDispatcher.clearTextScaleFactorTestValue);
    final key = GlobalKey();
    final container = ProviderContainer(
      overrides: [
        playbackProvider.overrideWith(_Playback.new),
        playingFromProvider.overrideWith((ref) => _names.first),
        settingsProvider.overrideWith(
          () => _Settings(
            AppSettings(personalized: true, styleChosen: true, style: style, theme: theme, phoneMusic: 'off', shelvesSuggested: name != 'telefono-nocturne', musicIsland: !const bool.fromEnvironment('KIJI_SIN_ISLA')),
          ),
        ),
        playlistsProvider.overrideWith(_Playlists.new),
        playlistLooksProvider.overrideWith(_Looks.new),
        downloadsProvider.overrideWith(_Downloads.new),
        favoritesProvider.overrideWith(_Favorites.new),
        listeningHistoryProvider.overrideWith(_History.new),
        searchHistoryProvider.overrideWith(_Searches.new),
        homeOnlineCheckProvider.overrideWithValue(() async => false),
        homeFeedProvider.overrideWith((ref) async => const HomeFeed()),
        moodsProvider.overrideWith(
          (ref) async => [
            for (final (i, m) in ['Feliz', 'Relajación', 'Energía', 'Tristeza', 'Concentración', 'Romance'].indexed) // l10n-ignore
              YtMood(title: m, params: 'm$i', isGenre: false),
            for (final (i, g) in ['Pop', 'Rock', 'Hip-hop', 'Latino', 'Electrónica', 'Clásica', 'Jazz', 'R&B y soul'].indexed) // l10n-ignore
              YtMood(title: g, params: 'g$i', isGenre: true),
          ],
        ),
        searchClientProvider.overrideWithValue(_Client()),
        updateProvider.overrideWith(_NoUpdates.new),
        extractorAutoTestsProvider.overrideWith(_NoAutoTests.new),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: UncontrolledProviderScope(container: container, child: const KijiApp()),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        // Las portadas se leen y se decodifican de verdad (fuera del reloj de la prueba).
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pump(const Duration(milliseconds: 90));
      }
    }

    Future<void> shot(String what) => tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: ratio);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_captures/$name-$what.png').writeAsBytesSync(png!.buffer.asUint8List());
    });

    await settle();
    final nav = kijiNavigatorKey.currentState!;
    const only = String.fromEnvironment('KIJI_SOLO');
    bool want(String part) => only.isEmpty || only.contains(part);
    if (want('isla')) {
      final island = find.byKey(const Key('music-island'));
      await shot('isla-inicio');
      (container.read(playbackProvider.notifier) as _Playback).advance();
      await settle();
      await shot('isla-cancion');
      await tester.tap(island, warnIfMissed: false);
      await settle();
      await shot('isla-abierta');
      nav.maybePop().ignore();
      await settle();
      PlayerScreen.open(nav.context).ignore();
      await settle();
      await shot('isla-reproductor');
      nav.pop();
      await settle();
      container.read(shellTabProvider.notifier).state = ShellTab.search;
      await settle();
      final filters = find.byKey(const Key('surprise-filters'));
      await tester.ensureVisible(filters);
      await settle();
      await shot('filtros-boton');
      await tester.tap(filters);
      await settle();
      for (final key in ['filter-genre-g1', 'filter-decade-80']) {
        if (find.byKey(Key(key)).evaluate().isNotEmpty) await tester.tap(find.byKey(Key(key)), warnIfMissed: false);
        await settle();
      }
      await shot('filtros');
      nav.pop();
      await settle();
      await shot('filtros-puestos');
      container.read(shellTabProvider.notifier).state = ShellTab.home;
      await settle();
    }
    if (want('playlist')) {
      PlaylistScreen.open(nav.context, 'pl-0').ignore();
      await settle();
      await shot('playlist');
      await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -420));
      await settle();
      await shot('playlist-abajo');
      nav.pop();
      await settle();
    }
    if (want('biblioteca')) {
      container.read(shellTabProvider.notifier).state = ShellTab.library;
      await settle();
      await shot('biblioteca');
      if (container.read(settingsProvider).libraryStyle == 'carousel') {
        await container.read(settingsProvider.notifier).update((s) => s.copyWith(libraryStyle: 'shelves'));
        await settle();
        await shot('estanteria');
      }
    }
    if (want('buscar')) {
      container.read(shellTabProvider.notifier).state = ShellTab.search;
      await settle();
      await shot('buscar');
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -520));
      await settle();
      await shot('buscar-abajo');
      await tester.drag(find.byType(Scrollable).last, const Offset(0, 520));
      await settle();
      await tester.enterText(find.byType(TextField).first, 'lu');
      await settle();
      await shot('buscar-escribiendo');
    }
  }

  const phone = Size(411, 914);
  for (final style in ['nocturne', 'graphite', 'paper', 'marea', 'recorte', 'consola', 'tocadiscos']) {
    testWidgets('telefono $style', (tester) => run(tester, 'telefono-$style', size: phone, style: style));
  }
  testWidgets('telefono claro', (tester) => run(tester, 'telefono-claro', size: phone, theme: 'light'));
  testWidgets('telefono ingles', (tester) => run(tester, 'telefono-en', size: phone, language: 'en'));
  testWidgets('horizontal nocturne', (tester) => run(tester, 'horizontal', size: const Size(914, 411)));
  testWidgets('angosto letra grande', (tester) => run(tester, 'angosto-grande', size: const Size(360, 640), scale: 1.5));
  testWidgets('pc nocturne', (tester) => run(tester, 'pc-nocturne', size: const Size(1400, 900)));
  testWidgets('pc paper', (tester) => run(tester, 'pc-papel', size: const Size(1400, 900), style: 'paper'));
}
