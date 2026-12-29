// La Biblioteca de la 1.0: «Carrusel y lista» y «Estantería», las playlists tuyas y de YouTube Music juntas y sin
// repetidas, y la sugerencia que sale una sola vez. Datos inventados.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/downloads/domain/downloaded_track.dart';
import 'package:kiji_player/features/local_library/presentation/library_home.dart';
import 'package:kiji_player/features/playlists/data/playlist_looks.dart';
import 'package:kiji_player/features/playlists/domain/library_playlists.dart';
import 'package:kiji_player/features/playlists/domain/playlist.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/downloads_provider.dart';
import 'package:kiji_player/providers/playback_provider.dart';

Track _t(int i) => Track(
  id: 'yt-$i',
  title: 'Canción $i',
  artist: 'Nadie Inventado',
  coverColor: const Color(0xFF3DF5FF),
  audioUrl: '',
  source: TrackSource.youtube,
);

Playlist _pl(String id, String name, List<int> tracks, {String? yt, int day = 1, bool pinned = false}) => Playlist(
  id: id,
  name: name,
  tracks: [for (final i in tracks) _t(i)],
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026, 12, day),
  pinned: pinned,
  yt: yt == null ? null : YtLink(id: yt, base: const []),
);

class _Settings extends SettingsNotifier {
  _Settings(this.initial);
  final AppSettings initial;
  @override
  AppSettings build() => initial;
  @override
  Future<void> update(AppSettings Function(AppSettings) change) async => state = change(state);
}

class _Playlists extends PlaylistsNotifier {
  _Playlists(this.initial);
  final List<Playlist> initial;
  @override
  List<Playlist> build() => initial;
}

class _Looks extends PlaylistLooksNotifier {
  @override
  Map<String, PlaylistLook> build() => const {};
  @override
  Future<void> opened(String id) async => state = {...state, id: PlaylistLook(openedAt: DateTime.now())};
}

class _Downloads extends DownloadsNotifier {
  @override
  DownloadsState build() => DownloadsState(
    loaded: true,
    completed: {
      for (final i in [1, 2])
        '$i': DownloadedTrack(
          videoId: '$i',
          title: 'Canción $i',
          artist: 'Nadie Inventado',
          coverColor: const Color(0xFF7C5CFF),
          fileName: '$i.m4a',
          sizeBytes: 1,
          downloadedAt: DateTime(2026),
        ),
    },
  );
}

class _Idle extends PlaybackNotifier {
  List<Track>? played;
  @override
  PlaybackState build() => const PlaybackState(
    track: null,
    isPlaying: false,
    position: Duration.zero,
    duration: Duration.zero,
    shuffleEnabled: false,
    isInitialized: false,
    queue: [],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );
  @override
  Future<void> playQueue(List<Track> tracks, {int startIndex = 0, String? from}) async => played = tracks;
}

void main() {
  group('Qué se ve y en qué orden', () {
    test('Sin repetidas: ni dos veces la misma de YouTube Music, ni su copia igual', () {
      final list = [
        _pl('a', 'Mi lofi', [1, 2]), // copia importada, igual a la vinculada
        _pl('b', 'mi Lofi', [2, 1], yt: 'x'),
        _pl('c', 'Mi lofi', [1, 2, 3]), // mismo nombre, otras canciones: se ve
        _pl('d', 'Otra', [1, 2], yt: 'x'), // la misma playlist de la cuenta
        _pl('e', 'Vacía', []),
        _pl('f', 'Vacía', [], yt: 'y'),
      ];
      expect([for (final p in withoutRepeated(list)) p.id], ['b', 'c', 'e', 'f']);
    });

    test('Orden: fijadas primero; recientes por última vez abierta o cambiada, nombre y cantidad', () {
      final list = [
        _pl('a', 'Árbol', [1], day: 3),
        _pl('b', 'barco', [1, 2, 3], day: 5),
        _pl('c', 'Casa', [1, 2], day: 1, pinned: true),
        _pl('d', 'Aire', [1, 2], day: 2),
      ];
      List<String> ids(String sort) => [
        for (final p in arrangePlaylists(list, sort: sort, opened: {'d': DateTime(2026, 12, 20)})) p.id,
      ];
      expect(ids('recent'), ['c', 'd', 'b', 'a']);
      expect(ids('name'), ['c', 'd', 'a', 'b']);
      expect(ids('count'), ['c', 'b', 'd', 'a']);
    });

    test('Descargadas: solo las que se escuchan enteras sin internet', () {
      final list = [
        _pl('a', 'Entera', [1, 2]),
        _pl('b', 'A medias', [1, 5]),
        _pl('c', 'Vacía', []),
        _pl('d', 'De YouTube', [2], yt: 'x'),
      ];
      List<String> ids(PlaylistFilter f) => [
        for (final p in arrangePlaylists(list, filter: f, sort: 'name', downloaded: {'1', '2'}.contains)) p.id,
      ];
      expect(ids(PlaylistFilter.downloaded), ['d', 'a']);
      expect(ids(PlaylistFilter.mine), ['b', 'a', 'c']);
      expect(ids(PlaylistFilter.youtube), ['d']);
    });
  });

  test('Cuándo se abrió se guarda, sin pisar la cabecera personalizada', () async {
    final dir = await Directory.systemTemp.createTemp('kiji_looks');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Windows lo tiene abierto un instante más: queda en la carpeta temporal.
      }
    });
    ProviderContainer open() => ProviderContainer(
      overrides: [
        playlistLooksProvider.overrideWith(() => PlaylistLooksNotifier(directory: () async => dir)),
        playlistsProvider.overrideWith(() => _Playlists([_pl('x', 'Mía', [1])])),
      ],
    );
    final first = open();
    first.read(playlistLooksProvider);
    await first.read(playlistLooksProvider.notifier).opened('x');
    first.read(playlistLooksProvider.notifier).update('x', (l) => l.copyWith(large: false, sort: 'title'));
    // Hasta que llegue al disco (con la PC cargada tarda).
    bool saved() => dir.listSync(recursive: true).whereType<File>().any((f) {
      try {
        return f.path.endsWith('.json') && f.readAsStringSync().contains('"title"');
      } on FileSystemException {
        return false; // justo se está reemplazando
      }
    });
    for (var i = 0; i < 100 && !saved(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    first.dispose();
    // Otra vez que se abre Kiji: abrir la playlist antes de que termine la lectura no borra lo elegido.
    final second = open();
    addTearDown(second.dispose);
    await second.read(playlistLooksProvider.notifier).opened('x');
    final look = second.read(playlistLooksProvider)['x']!;
    expect(look.large, isFalse);
    expect(look.sort, 'title');
    expect(look.openedAt, isNotNull);
    await Future<void>.delayed(const Duration(milliseconds: 300)); // que termine de guardar
  });

  Future<(ProviderContainer, _Idle)> pump(
    WidgetTester tester,
    List<Playlist> playlists, {
    AppSettings settings = const AppSettings(phoneMusic: 'off'),
    Size size = const Size(411, 1400),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final playback = _Idle();
    final c = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(() => _Settings(settings)),
        playlistsProvider.overrideWith(() => _Playlists(playlists)),
        playlistLooksProvider.overrideWith(_Looks.new),
        downloadsProvider.overrideWith(_Downloads.new),
        playbackProvider.overrideWith(() => playback),
      ],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: const Scaffold(body: LibraryHome()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (c, playback);
  }

  final few = [
    _pl('a', 'Para el viaje', [1, 2], day: 9),
    _pl('b', 'De la cuenta', [1, 7], day: 8, yt: 'x'),
    _pl('c', 'Lluvia', [5], day: 7),
  ];
  final many = [for (var i = 0; i < 14; i++) _pl('p$i', 'Playlist $i', [i], day: 20 - i, yt: i.isOdd ? 'y$i' : null)];

  testWidgets('Carrusel y lista: juntas, con su check, su filtro y su «⋮»', (tester) async {
    final (c, playback) = await pump(tester, few);
    expect(find.byKey(const Key('carousel-a')), findsOneWidget);
    for (final id in ['a', 'b', 'c']) {
      expect(find.byKey(Key('playlist-$id')), findsOneWidget);
    }
    final rowA = find.byKey(const Key('playlist-a'));
    expect(find.descendant(of: rowA, matching: find.byIcon(Icons.check_circle_rounded)), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget, reason: 'solo la que está entera');

    await tester.ensureVisible(find.byKey(const Key('playlists-filter-youtube')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('playlists-filter-youtube')));
    await tester.pumpAndSettle();
    expect(rowA, findsNothing);
    expect(find.byKey(const Key('playlist-b')), findsOneWidget);
    await tester.tap(find.byKey(const Key('playlists-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter-menu-pinned')));
    await tester.pumpAndSettle();
    expect(find.text('Ninguna playlist con este filtro.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('playlists-filter-pinned')));
    await tester.pumpAndSettle();
    expect(rowA, findsOneWidget);

    await tester.tap(find.byKey(const Key('playlists-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('playlists-sort-name')));
    await tester.pumpAndSettle();
    expect(c.read(settingsProvider).playlistsSort, 'name');
    expect(
      tester.getTopLeft(find.byKey(const Key('playlist-b'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('playlist-c'))).dy),
    );

    await tester.tap(find.byKey(const Key('playlist-more-c')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reproducir'));
    await tester.pumpAndSettle();
    expect(playback.played?.single.id, 'yt-5');
  });

  testWidgets('Borrar desde la Biblioteca se puede deshacer', (tester) async {
    await pump(tester, few, size: const Size(411, 1800));
    await tester.tap(find.byKey(const Key('playlist-more-c')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('playlist-c')), findsNothing);
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('playlist-c')), findsOneWidget);
  });

  testWidgets('Buscar se abre, deja escribir, encuentra playlists y se cierra con «Atrás»', (tester) async {
    await pump(tester, few);
    await tester.tap(find.byKey(const Key('library-search')));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('list-search'));
    expect(tester.widget<TextField>(field).autofocus, isTrue);
    await tester.enterText(field, 'lluv');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('playlist-c')), findsOneWidget);
    expect(find.byKey(const Key('playlist-a')), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(field, findsNothing);
    expect(find.byKey(const Key('carousel-a')), findsOneWidget);
  });

  testWidgets('El botón de vista cambia a la Estantería y vuelve; se recuerda', (tester) async {
    final (c, _) = await pump(tester, many, settings: const AppSettings(phoneMusic: 'off', shelvesSuggested: true));
    expect(find.byKey(const Key('shelves-suggestion')), findsNothing);
    await tester.tap(find.byKey(const Key('library-view')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('library-view-shelves')));
    await tester.pumpAndSettle();
    expect(c.read(settingsProvider).libraryStyle, 'shelves');
    expect(find.byKey(const Key('shelf-recent-p0')), findsOneWidget);
    expect(find.byKey(const Key('shelf-mine-p0')), findsOneWidget);
    expect(find.byKey(const Key('shelf-youtube-p1')), findsOneWidget);
    expect(find.byKey(const Key('library-shortcut-more')), findsOneWidget);

    // El «›» de las de YouTube Music abre solo esas.
    await tester.tap(find.text('Playlists de YouTube Music'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('playlist-p1')), findsOneWidget);
    expect(find.byKey(const Key('playlist-p2')), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('library-view')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('library-view-carousel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('carousel-p0')), findsOneWidget);
  });

  testWidgets('Estantería con todas de YouTube Music: un solo estante, sin «Todavía no tienes playlists»', (tester) async {
    const settings = AppSettings(phoneMusic: 'off', libraryStyle: 'shelves');
    await pump(tester, [_pl('y1', 'Una', [1], yt: 'x'), _pl('y2', 'Dos', [2], yt: 'y')], settings: settings);
    expect(find.text(tx.todaviaSinPlaylists), findsNothing);
    expect(find.text(tx.playlistsDeYoutubeMusic), findsNothing);
    expect(find.byKey(const Key('shelf-youtube-y1')), findsOneWidget);
    await pump(tester, const [], settings: settings);
    expect(find.text(tx.todaviaSinPlaylists), findsOneWidget);
  });

  testWidgets('La Estantería se sugiere una sola vez y nunca cambia sola', (tester) async {
    final (c, _) = await pump(tester, many);
    expect(find.byKey(const Key('shelves-suggestion')), findsOneWidget);
    expect(c.read(settingsProvider).shelvesSuggested, isTrue, reason: 'aunque no la conteste, no vuelve');
    expect(c.read(settingsProvider).libraryStyle, 'carousel');
    await tester.tap(find.byKey(const Key('shelves-later')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shelves-suggestion')), findsNothing);
    expect(c.read(settingsProvider).libraryStyle, 'carousel');
  });

  testWidgets('Con pocas playlists no se sugiere; «Probar» la pone', (tester) async {
    await pump(tester, few);
    expect(find.byKey(const Key('shelves-suggestion')), findsNothing);
    final (c, _) = await pump(tester, many);
    await tester.tap(find.byKey(const Key('shelves-try')));
    await tester.pumpAndSettle();
    expect(c.read(settingsProvider).libraryStyle, 'shelves');
  });

  testWidgets('En un teléfono de 360 px entran los cinco accesos', (tester) async {
    await pump(tester, few, size: const Size(360, 740));
    expect(tester.getRect(find.byKey(const Key('library-shortcut-more'))).right, lessThanOrEqualTo(345));
  });

  testWidgets('«Me gusta» vacía: el menú no ofrece reproducir', (tester) async {
    await pump(tester, few);
    await tester.tap(find.byKey(const Key('library-shortcut-liked')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Más opciones').hitTestable().first);
    await tester.pumpAndSettle();
    for (final label in ['Reproducir', 'Aleatorio']) {
      expect(tester.widget<ListTile>(find.widgetWithText(ListTile, label)).enabled, isFalse, reason: label);
    }
  });

  for (final style in ['carousel', 'shelves']) {
    for (final (name, size, scale) in [
      ('angosto con letra enorme', const Size(320, 640), 2.0),
      ('horizontal', const Size(800, 360), 1.0),
      ('PC', const Size(1400, 900), 1.0),
    ]) {
      testWidgets('$style en $name: nada se sale', (tester) async {
        final settings = AppSettings(phoneMusic: 'ask', libraryStyle: style);
        await pump(tester, many, settings: settings, size: size, scale: scale);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await pump(tester, const [], settings: settings, size: size, scale: scale);
        expect(tester.takeException(), isNull, reason: 'sin playlists');
      });
    }
  }
}
