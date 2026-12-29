import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/discover/data/surprise.dart';
import 'package:kiji_player/features/discover/domain/discover.dart';
import 'package:kiji_player/features/discover/domain/surprise_filters.dart';
import 'package:kiji_player/features/discover/presentation/genre_art.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart' show listeningClockProvider;
import 'package:kiji_player/features/playlists/domain/playlist.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/recommendations/data/home_feed_provider.dart';
import 'package:kiji_player/features/recommendations/data/search_history.dart';
import 'package:kiji_player/features/recommendations/domain/home_feed.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/shuffle_wheel/data/wheel_pool.dart';
import 'package:kiji_player/features/yt_music/data/ytm_browse_parser.dart';
import 'package:kiji_player/features/yt_music/data/ytm_client.dart';
import 'package:kiji_player/features/yt_music/domain/search_suggestions.dart';
import 'package:kiji_player/features/yt_music/presentation/collection_screens.dart' show ytMusicClientProvider;
import 'package:kiji_player/features/yt_music/presentation/search_screen.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/local_library_provider.dart';
import 'package:kiji_player/providers/playback_provider.dart';

// Rediseño de Buscar (1.0): sugerencias, Sorpréndeme, ánimos y géneros. Todo con nombres inventados.

Track _t(String id, {String artist = 'Luna Nova', TrackSource source = TrackSource.local}) => Track(
  id: id,
  title: 'Tema $id',
  artist: artist,
  coverColor: const Color(0xFF7C5CFF),
  audioUrl: '',
  source: source,
);

const _artist = YtCollection(browseId: 'UC1', title: 'Luna Nova', kind: YtCollectionKind.artist);
const _song = YtMusicSearchResult(videoId: 'v1', title: 'Luces', artist: 'Hotel Cometa');
const _moods = [
  YtMood(title: 'Calma', params: 'calma', isGenre: false),
  YtMood(title: 'Concentración', params: 'foco', isGenre: false),
  YtMood(title: 'Pop japonés', params: 'jp', isGenre: true),
  YtMood(title: 'Rock en español', params: 're', isGenre: true),
  YtMood(title: 'Pop', params: 'pop', isGenre: true),
  YtMood(title: 'Rock', params: 'rock', isGenre: true),
];

class _Client extends YtMusicClient {
  final asked = <String>[];
  bool offline = false;

  @override
  void warmUp() {}
  @override
  Future<List<YtSuggestion>> suggestions(String text) async {
    if (offline) throw const SocketException('sin red');
    return const [YtSuggestion.collection(_artist), YtSuggestion.song(_song), YtSuggestion.query('luna nova en vivo')];
  }

  @override
  Future<YtTrends> trends() async => const YtTrends(artists: [_artist]);
  @override
  Future<YtTopResult?> searchTop(String query) async => null;
  @override
  Future<YtSearchPage<YtMusicSearchResult>> searchSongsPage(
    String query, {
    bool songsOnly = true,
    String? continuation,
  }) async {
    asked.add('canciones:$query');
    return const YtSearchPage([YtMusicSearchResult(videoId: 'r1', title: 'Resultado', artist: 'Grupo')], null);
  }

  @override
  Future<YtSearchPage<YtCollection>> searchCollectionsPage(
    String query,
    YtCollectionKind kind, {
    String? continuation,
  }) async {
    asked.add('${kind.name}:$query');
    return YtSearchPage([
      if (kind == YtCollectionKind.playlist) YtCollection(browseId: 'lista-$query', title: query, kind: kind),
    ], null);
  }

  @override
  Future<List<YtMood>> moods({String? language}) async => _moods;
  @override
  Future<List<YtShelf>> moodCategory(String params, {String? language}) async {
    if (offline) throw const SocketException('sin red');
    return [
      YtShelf(title: 'x', playlists: [YtPlaylistCard(playlistId: 'de-$params', title: 'x')]),
    ];
  }

  @override
  Future<YtPlaylist> playlist(String playlistId) async {
    asked.add('playlist:$playlistId');
    return YtPlaylist('x', [
      for (var i = 0; i < 60; i++) YtMusicSearchResult(videoId: '$playlistId-$i', title: 'T$i', artist: 'A'),
    ]);
  }
}

class _Playback extends PlaybackNotifier {
  List<Track> queue = const [];
  String? from;

  @override
  PlaybackState build() => PlaybackState.initial();
  @override
  Future<void> playQueue(List<Track> tracks, {int startIndex = 0, String? from}) async {
    queue = tracks;
    this.from = from;
  }

  @override
  Future<void> playTrack(Track track, {Duration startAt = Duration.zero}) async => queue = [track];
}

class _Settings extends SettingsNotifier {
  @override
  AppSettings build() => const AppSettings();
  @override
  Future<void> update(AppSettings Function(AppSettings) change) async => state = change(state);
}

class _Playlists extends PlaylistsNotifier {
  @override
  List<Playlist> build() => [
    Playlist(id: 'p', name: 'Lunes', tracks: [_t('1')], createdAt: DateTime(2026), updatedAt: DateTime(2026)),
  ];
}

class _History extends ListeningHistoryNotifier {
  _History(this.heard);
  final List<Track> heard;
  @override
  List<HistoryEntry> build() => [
    for (final t in heard) HistoryEntry(track: t, lastPlayed: DateTime(2026, 12, 28), playCount: 1),
  ];
}

ProviderContainer _container(_Client client, {bool online = true, List<Track> library = const [], List<Track> heard = const []}) {
  Future<String> noDisk() async => throw const FileSystemException('sin disco en el test');
  final container = ProviderContainer(
    overrides: [
      ytMusicClientProvider.overrideWithValue(client),
      searchClientProvider.overrideWithValue(client),
      playbackProvider.overrideWith(_Playback.new),
      settingsProvider.overrideWith(_Settings.new),
      playlistsProvider.overrideWith(_Playlists.new),
      localTracksProvider.overrideWith((ref) async => library),
      searchHistoryProvider.overrideWith(() => SearchHistoryNotifier(directory: noDisk)),
      homeOnlineCheckProvider.overrideWithValue(() async => online),
      homeFeedProvider.overrideWith((ref) async => const HomeFeed()),
      wheelLibraryProvider.overrideWithValue(library),
      wheelYouTubeProvider.overrideWithValue(const []),
      listeningHistoryProvider.overrideWith(() => _History(heard)),
      surpriseRandomProvider.overrideWithValue(Random(3)),
      listeningClockProvider.overrideWithValue(() => DateTime(2026, 12, 29, 23)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('Sugerencias de YouTube Music: los dos formatos, cada una con su tipo', () {
    Map<String, dynamic> row(String title, String subtitle, Map<String, dynamic> endpoint) => {
      'musicResponsiveListItemRenderer': {
        'flexColumns': [
          for (final t in [title, subtitle])
            {
              'musicResponsiveListItemFlexColumnRenderer': {
                'text': {
                  'runs': [
                    {'text': t},
                  ],
                },
              },
            },
        ],
        'navigationEndpoint': endpoint,
      },
    };
    Map<String, dynamic> page(String id, String type) => {
      'browseEndpoint': {
        'browseId': id,
        'browseEndpointContextSupportedConfigs': {
          'browseEndpointContextMusicConfig': {'pageType': type},
        },
      },
    };
    final items = [
      {
        'searchSuggestionRenderer': {
          'suggestion': {
            'runs': [
              {'text': 'luna', 'bold': true},
              {'text': ' nova'},
            ],
          },
          'navigationEndpoint': {
            'searchEndpoint': {'query': 'luna nova'},
          },
        },
      },
      row('Luna Nova', 'Artista • 2 M de oyentes', page('UC1', 'MUSIC_PAGE_TYPE_ARTIST')),
      row('Luces', 'Canción • Hotel Cometa', {
        'watchEndpoint': {'videoId': 'v1'},
      }),
      row('Lunario', 'Álbum • Marea Baja • 2024', page('MPREb_1', 'MUSIC_PAGE_TYPE_ALBUM')),
    ];
    for (final json in [
      {
        'contents': [
          {
            'searchSuggestionsSectionRenderer': {'contents': items},
          },
        ],
      },
      {
        'contents': [
          {
            'sectionListRenderer': {
              'contents': [
                {
                  'musicShelfRenderer': {'contents': items},
                },
              ],
            },
          },
        ],
      },
    ]) {
      final found = parseSuggestions(json);
      expect(found, hasLength(4));
      expect(found[0].query, 'luna nova');
      expect((found[1].collection!.kind, found[1].collection!.title), (YtCollectionKind.artist, 'Luna Nova'));
      expect((found[2].song!.videoId, found[2].song!.artist), ('v1', 'Hotel Cometa'));
      expect(found[3].collection!.subtitle, 'Marea Baja · 2024');
      final rows = SearchSuggestion.build(query: 'lu', remote: found, trends: const YtTrends(artists: [_artist]));
      expect(
        [for (final r in rows) r.detail(desktop: false)],
        ['Artista', 'Canción · Hotel Cometa', 'Álbum · Marea Baja · 2024', 'Búsqueda'],
      );
      expect([for (final r in rows) r.trending], [true, false, false, true], reason: 'solo lo que está en la lista');
    }
    expect(parseSuggestions(const {}), isEmpty);
  });

  test('Sugerencias: lo tuyo primero, sin repetir y sin lo que ya está escrito', () {
    final rows = SearchSuggestion.build(
      query: 'Lun',
      mine: [_t('1'), _t('1'), _t('2'), _t('3')],
      playlists: [Playlist(id: 'p', name: 'Lunes', tracks: const [], createdAt: DateTime(2026), updatedAt: DateTime(2026))],
      remote: const [YtSuggestion.query('lun'), YtSuggestion.query('luna'), YtSuggestion.query('Luna')],
    );
    expect([for (final r in rows) r.title], ['Lunes', 'Tema 1', 'Tema 2', 'luna']);
    expect(rows[1].detail(desktop: false), 'En tu teléfono · Luna Nova');
    expect(SearchSuggestion.build(query: ' ', mine: [_t('1')]), isEmpty);
  });

  test('Ánimos y géneros: se encuentran en los dos idiomas y los conocidos van primero', () {
    for (final list in [
      ['Sentirse bien', 'Calma', 'Energía', 'Triste', 'Concentración', 'Romance'],
      ['Feel good', 'Chill', 'Energize', 'Sad', 'Focus', 'Romance'],
    ]) {
      final moods = [for (final m in list) YtMood(title: m, params: m, isGenre: false)];
      expect([for (final m in KijiMood.values) m.among(moods)?.title], list);
    }
    expect(KijiMood.happy.among(const []), isNull);
    expect(
      [for (final m in featuredFirst(_moods.where((m) => m.isGenre).toList())) m.title],
      ['Pop', 'Rock', 'Pop japonés', 'Rock en español'],
    );
    expect(KijiMood.forMoment(DateTime(2026, 12, 29, 23)), KijiMood.calm);
    expect(KijiMood.forMoment(DateTime(2026, 12, 29, 8)), KijiMood.happy);
  });

  test('Los dibujos: todos se pintan, en cualquier tamaño, y cada género conocido tiene el suyo', () async {
    for (final scene in GenreScene.values) {
      for (final size in const [Size(170, 100), Size(400, 104), Size(20, 200)]) {
        final recorder = ui.PictureRecorder();
        final painter = (GenreArt(scene).build(_NoContext()) as ExcludeSemantics).child! as RepaintBoundary;
        (painter.child! as CustomPaint).painter!.paint(Canvas(recorder), size);
        recorder.endRecording().dispose();
      }
    }
    expect(sceneFor('Rock en español'), GenreScene.guitar);
    expect(sceneFor('R&B y soul'), GenreScene.silk);
    expect(sceneFor('Hip-hop'), GenreScene.city);
    expect(sceneFor('Algo nuevo'), sceneFor('Algo nuevo'));
  });

  group('Sorpréndeme', () {
    test('Con conexión: una playlist del ánimo del momento, hasta 50 y al azar', () async {
      final client = _Client();
      final c = _container(client);
      final result = await c.read(surpriseProvider.notifier).play(const SurpriseFilters());
      final playback = c.read(playbackProvider.notifier) as _Playback;
      expect(client.asked, ['playlist:de-calma'], reason: 'a las 23, calma');
      expect((result!.count, result.notice, playback.queue.length), (50, null, 50));
      expect(playback.from, 'Sorpréndeme · Calma');
      expect(c.read(surpriseProvider), isFalse);
    });

    test('Década o país: se busca una playlist', () async {
      final client = _Client();
      final c = _container(client);
      await c.read(surpriseProvider.notifier).play(const SurpriseFilters(decade: '80'));
      expect(client.asked, ['playlist:éxitos de los años 80', 'playlist:lista-éxitos de los años 80']);
      expect((c.read(playbackProvider.notifier) as _Playback).from, 'Sorpréndeme · Años 80');
    });

    test('Sin conexión, o si YouTube falla: tu música, lo menos escuchado primero, y se avisa', () async {
      for (final online in [false, true]) {
        final c = _container(_Client()..offline = true, online: online, library: [_t('1'), _t('2'), _t('3')], heard: [_t('2')]);
        final result = await c.read(surpriseProvider.notifier).play(SurpriseFilters.of(_moods.first));
        expect(result!.notice, tx.sorprendemeSinRed);
        final queue = (c.read(playbackProvider.notifier) as _Playback).queue;
        expect(queue, hasLength(3));
        expect(queue.last.id, '2', reason: 'sonó ayer');
      }
      final empty = _container(_Client(), online: false);
      final result = await empty.read(surpriseProvider.notifier).play(const SurpriseFilters());
      expect((result!.count, result.notice), (0, tx.sorprendemeSinMusica));
    });

    test('Nunca escuché: solo lo que nunca sonó; si ya sonó todo, algo nuevo', () async {
      final c = _container(_Client(), library: [_t('1'), _t('2')], heard: [_t('2')]);
      await c.read(surpriseProvider.notifier).play(const SurpriseFilters(unheard: true));
      expect([for (final t in (c.read(playbackProvider.notifier) as _Playback).queue) t.id], ['1']);
      final all = _container(_Client(), library: [_t('2')], heard: [_t('2')]);
      final result = await all.read(surpriseProvider.notifier).play(const SurpriseFilters(unheard: true));
      expect((result!.count, result.notice), (50, tx.sorprendemeTodoEscuchado));
    });
  });

  group('Filtros de Sorpréndeme', () {
    Track tagged(String id, {String? genre, int? year}) => Track(
      id: id,
      title: 'Tema $id',
      artist: 'Luna Nova',
      coverColor: const Color(0xFF333333),
      audioUrl: '',
      source: TrackSource.local,
      genre: genre,
      year: year,
    );
    final rock = _moods.firstWhere((m) => m.title == 'Rock');

    Future<(SurpriseResult?, _Playback, _Client)> play(
      SurpriseFilters saved, {
      SurpriseFilters chosen = const SurpriseFilters(),
      bool online = true,
      List<Track> library = const [],
      List<Track> heard = const [],
      _Client? client,
    }) async {
      final used = client ?? _Client();
      final c = _container(used, online: online, library: library, heard: heard);
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(surpriseFilters: saved.toJson()));
      final result = await c.read(surpriseProvider.notifier).play(chosen);
      return (result, c.read(playbackProvider.notifier) as _Playback, used);
    }

    test('Se guardan y se leen igual; lo que no se entiende se ignora', () {
      final all = SurpriseFilters(
        genre: rock, mood: _moods.first, decade: '80', place: 'japan', unheard: true, downloaded: true, //
      );
      final json = jsonDecode(jsonEncode(AppSettings(surpriseFilters: all.toJson()).toJson())) as Map<String, dynamic>;
      final back = SurpriseFilters.fromJson(AppSettings.fromJson(json).surpriseFilters);
      expect(back.toJson(), all.toJson());
      expect((back.count, back.genre!.isGenre, back.mood!.isGenre), (6, true, false));
      expect(const SurpriseFilters().toJson(), isEmpty);
      expect(SurpriseFilters.fromJson(const {'decade': '1850', 'place': 'luna', 'genre': 'x', 'unheard': 1}).isEmpty, isTrue);
    });

    test('Género por la etiqueta del archivo, en los dos idiomas', () {
      for (final (title, tag, matches) in [
        ('Rock', 'Alternative Rock', true),
        ('Clásica', 'Classical', true),
        ('Electrónica', 'electronic', true),
        ('Latino', 'Latin', true),
        ('Hip-hop', 'Hip Hop/Rap', true),
        ('R&B y soul', 'Soul', true),
        ('R&B y soul', 'R&B', true),
        ('Pop japonés', 'Pop', false),
        ('Rock', 'Pop', false),
        ('Rock', null, false),
        ('Rock', '', false),
      ]) {
        expect(matchesGenre(title, tag), matches, reason: '$title / $tag');
      }
    });

    test('Uno solo usa su página; combinados se buscan juntos, y un atajo se suma', () async {
      var (_, playback, client) = await play(SurpriseFilters(genre: rock));
      expect(client.asked, ['playlist:de-rock']);
      expect(playback.from, 'Sorpréndeme · Rock');

      (_, playback, client) = await play(SurpriseFilters(genre: rock, decade: '80', place: 'japan'));
      expect(client.asked.first, 'playlist:lo mejor de la música japonesa Rock años 80');
      expect(playback.from, 'Sorpréndeme · Rock · Años 80 · Japonesa');

      (_, playback, client) = await play(SurpriseFilters(genre: rock), chosen: const SurpriseFilters(decade: '90'));
      expect(client.asked.first, 'playlist:Rock años 90');
    });

    test('Solo lo que nunca escuché: también en lo que llega de YouTube', () async {
      final heard = [for (var i = 0; i < 55; i++) _t('yt-de-rock-$i')];
      final (result, playback, _) = await play(SurpriseFilters(genre: rock, unheard: true), heard: heard);
      expect(result!.notice, isNull);
      expect(playback.queue, isNotEmpty);
      expect({for (final t in playback.queue) t.id}.intersection({for (final t in heard) t.id}), isEmpty);
    });

    test('Solo descargadas: nada de YouTube, y el género y la década salen del archivo', () async {
      final library = [tagged('a', genre: 'Rock', year: 1984), tagged('b', genre: 'Rock', year: 1999), tagged('c')];
      var (result, playback, client) = await play(const SurpriseFilters(downloaded: true), library: library);
      expect((result!.count, client.asked.length), (3, 0));

      (result, playback, client) = await play(
        SurpriseFilters(genre: rock, decade: '80', downloaded: true),
        library: library,
      );
      expect([for (final t in playback.queue) t.id], ['a']);

      (result, playback, client) = await play(const SurpriseFilters(decade: '60', downloaded: true), library: library);
      expect((result!.count, result.notice, playback.queue.length), (0, tx.sorprendemeSinResultados, 0));

      // El ánimo de un archivo no se sabe: el guardado no cuenta; pedirlo en un atajo avisa.
      (result, playback, client) = await play(SurpriseFilters(mood: _moods.first, downloaded: true), library: library);
      expect(result!.count, 3);
      (result, playback, client) = await play(
        const SurpriseFilters(downloaded: true),
        chosen: SurpriseFilters.of(_moods.first),
        library: library,
      );
      expect((result!.count, result.notice), (0, tx.sorprendemeSinResultados));
    });

    test('Sin conexión se cumple lo que se puede saber y se avisa del resto', () async {
      final library = [tagged('a', genre: 'Rock'), tagged('b', genre: 'Jazz')];
      var (result, playback, _) = await play(SurpriseFilters(genre: rock), online: false, library: library);
      expect((playback.queue.single.id, result!.notice), ('a', tx.sorprendemeSinRed));
      (result, playback, _) = await play(
        SurpriseFilters(genre: rock, place: 'japan'), online: false, library: library, //
      );
      expect((playback.queue.single.id, result!.notice), ('a', tx.sorprendemeSinRedFiltros));
      (result, playback, _) = await play(const SurpriseFilters(decade: '80'), online: false, library: library);
      expect((result!.count, result.notice), (0, tx.sorprendemeSinResultados));
    });
  });

  group('La pantalla', () {
    Future<(ProviderContainer, _Client)> open(
      WidgetTester tester, {
      Size size = const Size(400, 900),
      double scale = 1,
      _Client? with_,
      List<Track> library = const [],
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final client = with_ ?? _Client();
      final c = _container(client, library: library);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true),
              child: child!,
            ),
            home: const Scaffold(body: SearchScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (c, client);
    }

    testWidgets('Escribir: sugerencias con tipo y tendencia; la flecha completa; la equis borra', (tester) async {
      final (_, client) = await open(tester, library: [_t('1')]);
      expect(find.byKey(const Key('search-clear')), findsNothing);
      await tester.enterText(find.byType(TextField), 'lun');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('suggestions')), findsOneWidget);
      expect(find.text('Lunes'), findsOneWidget);
      expect(find.text('Artista'), findsOneWidget);
      expect(find.text(tx.tendencia), findsOneWidget);
      expect(find.text('Resultado'), findsOneWidget, reason: 'los resultados siguen llegando debajo');

      // La flecha completa el texto y sigue sugiriendo.
      await tester.tap(find.byTooltip(tx.completarCon('luna nova en vivo')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'luna nova en vivo');
      expect(find.byKey(const Key('suggestions')), findsOneWidget);

      await tester.tap(find.byKey(const Key('search-clear')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('surprise-card')), findsOneWidget);
      expect(find.byKey(const Key('suggestions')), findsNothing);
      expect(client.asked, isNot(contains('canciones:')));
    });

    testWidgets('Tocar una sugerencia: una canción suena, un texto se busca', (tester) async {
      final (c, client) = await open(tester, library: [_t('1')]);
      await tester.enterText(find.byType(TextField), 'lun');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Luces'));
      await tester.pumpAndSettle();
      expect((c.read(playbackProvider.notifier) as _Playback).queue.single.title, 'Luces');
      await tester.tap(find.text('luna nova en vivo'));
      await tester.pumpAndSettle();
      expect(client.asked, contains('canciones:luna nova en vivo'));
      expect(find.byKey(const Key('suggestions')), findsNothing, reason: 'ya se confirmó');
      expect(c.read(searchHistoryProvider).first, 'luna nova en vivo');
    });

    testWidgets('Sin conexión: quedan las sugerencias tuyas', (tester) async {
      await open(tester, with_: _Client()..offline = true, library: [_t('1')]);
      await tester.enterText(find.byType(TextField), 'lun');
      await tester.pumpAndSettle();
      expect(find.text('Lunes'), findsOneWidget);
      expect(find.text('Tema 1'), findsOneWidget);
    });

    testWidgets('El botón de opciones elige qué buscar, también antes de escribir', (tester) async {
      await open(tester);
      expect(find.byType(ChoiceChip), findsNothing);
      await tester.tap(find.byKey(const Key('search-options')));
      await tester.pumpAndSettle();
      for (final kind in SearchKind.values) {
        expect(find.byKey(Key('kind-${kind.name}')), findsOneWidget);
      }
      await tester.tap(find.byKey(const Key('kind-artists')));
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, tx.artistas)).selected, isTrue);
    });

    testWidgets('Sorpréndeme: el botón pone música; cada atajo ofrece lo suyo', (tester) async {
      final (c, client) = await open(tester);
      final playback = c.read(playbackProvider.notifier) as _Playback;
      await tester.tap(find.byKey(const Key('surprise-play')));
      await tester.pumpAndSettle();
      expect(playback.queue, hasLength(50));
      for (final (key, option, asked) in [
        ('genre', 'Rock', 'playlist:de-rock'),
        ('decade', 'Años 80', 'playlist:éxitos de los años 80'),
        ('mood', 'Concentración', 'playlist:de-foco'),
        ('place', 'Japonesa', 'playlist:lo mejor de la música japonesa'),
      ]) {
        client.asked.clear();
        await tester.ensureVisible(find.byKey(Key('surprise-$key')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key('surprise-$key')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('surprise-random')), findsOneWidget, reason: key);
        await tester.ensureVisible(find.byKey(Key('surprise-option-$option')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key('surprise-option-$option')));
        await tester.pumpAndSettle();
        expect(client.asked, contains(asked));
      }
      await tester.ensureVisible(find.byKey(const Key('surprise-unheard')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('surprise-unheard')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(tx.sorprendemeTodoEscuchado), findsOneWidget);
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
    });

    testWidgets('Filtros: la hoja los guarda, el punto avisa y Sorpréndeme los respeta', (tester) async {
      final semantics = tester.ensureSemantics();
      final (c, client) = await open(tester);
      final button = find.byKey(const Key('surprise-filters'));
      bool dot() => tester.widget<Badge>(find.byKey(const Key('surprise-filters-dot'))).isLabelVisible;
      expect(dot(), isFalse);
      expect(find.bySemanticsLabel(tx.filtros), findsOneWidget);

      await tester.tap(button);
      await tester.pumpAndSettle();
      Future<void> touch(String key) async {
        await tester.scrollUntilVisible(
          find.byKey(Key(key)), 120,
          scrollable: find.descendant(of: find.byKey(const Key('surprise-filters-sheet')), matching: find.byType(Scrollable)),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
      }

      await touch('filter-unheard');
      await touch('filter-genre-rock');
      await touch('filter-decade-80');
      expect(c.read(surpriseFiltersProvider).count, 3);
      await touch('filter-decade-80'); // Tocar la elegida la quita.
      expect(c.read(surpriseFiltersProvider).decade, isNull);
      Navigator.of(tester.element(find.byKey(const Key('surprise-filters-sheet')))).pop();
      await tester.pumpAndSettle();
      expect(dot(), isTrue);
      expect(find.bySemanticsLabel('Filtros, 2 activos'), findsOneWidget);

      await tester.tap(find.byKey(const Key('surprise-play')));
      await tester.pumpAndSettle();
      expect(client.asked, contains('playlist:de-rock'));

      await tester.tap(button);
      await tester.pumpAndSettle();
      // Con «Solo descargadas», el ánimo y el país no se pueden elegir.
      await tester.tap(find.byKey(const Key('filter-downloaded')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('filter-place-japan')), 120,
        scrollable: find.descendant(of: find.byKey(const Key('surprise-filters-sheet')), matching: find.byType(Scrollable)),
      );
      expect(tester.widget<ChoiceChip>(find.byKey(const Key('filter-place-japan'))).onSelected, isNull);
      await touch('filters-clear');
      expect(c.read(surpriseFiltersProvider).isEmpty, isTrue);
      semantics.dispose();
    });

    for (final size in const [Size(320, 640), Size(800, 360), Size(1300, 800)]) {
      testWidgets('Filtros con letra al 160 %, ${size.width.round()} × ${size.height.round()}', (tester) async {
        await open(tester, size: size, scale: 1.6);
        await tester.ensureVisible(find.byKey(const Key('surprise-filters')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('surprise-filters')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('surprise-filters-sheet')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Ánimos y géneros abren lo suyo; «Ver todo» los muestra todos', (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('mood-focused')));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Concentración'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      // Un ánimo que YouTube no mandó: se busca por su nombre.
      await tester.tap(find.byKey(const Key('mood-romantic')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, tx.animoRomantico);
      await tester.tap(find.byKey(const Key('search-clear')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byKey(const Key('genres-more')), 200, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('genres-more')));
      await tester.pumpAndSettle();
      expect(find.text(tx.animosYGeneros), findsOneWidget);
      expect(find.text('Rock en español'), findsOneWidget);
      await tester.tap(find.text('Pop japonés'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Pop japonés'), findsOneWidget);
    });

    for (final (name, size, scale) in [
      ('angosto con letra grande', const Size(320, 640), 2.0),
      ('horizontal', const Size(800, 360), 1.0),
      ('PC', const Size(1400, 900), 1.0),
    ]) {
      testWidgets('Entra sin desbordar: $name', (tester) async {
        await open(tester, size: size, scale: scale);
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('surprise-play')).hitTestable(), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'lun');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}

class _NoContext extends Fake implements BuildContext {}
