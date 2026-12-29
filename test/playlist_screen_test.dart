import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiji_player/features/downloads/domain/download_failure.dart';
import 'package:kiji_player/features/downloads/domain/downloaded_track.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/playlists/presentation/playlist_screens.dart';
import 'package:kiji_player/features/backup/data/backup_service.dart' show backedUpFiles;
import 'package:kiji_player/features/favorites/favorites.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/playlists/data/playlist_looks.dart';
import 'package:kiji_player/features/playlists/presentation/collection_header.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/downloads_provider.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/theme/kiji_tokens.dart';
import 'package:kiji_player/widgets/keyboard_focus.dart';

class _EmptyPlayback extends PlaybackNotifier {
  @override
  PlaybackState build() => PlaybackState.initial();
}

Track _t(String id) => Track(
      id: 'yt-$id',
      title: 'Canción $id',
      artist: 'Artista',
      coverColor: const Color(0xFF7C5CFF),
      audioUrl: '',
      source: TrackSource.youtube,
    );

/// Una descargada (a) y una con error (c): así aparecen los cuatro filtros.
class _SomeDownloads extends DownloadsNotifier {
  @override
  DownloadsState build() => DownloadsState(
    loaded: true,
    completed: {
      'a': DownloadedTrack(
        videoId: 'a',
        title: 'Canción a',
        artist: 'Artista',
        coverColor: const Color(0xFF7C5CFF),
        fileName: 'a.m4a',
        sizeBytes: 100,
        downloadedAt: DateTime(2026, 10, 21),
      ),
    },
    active: {
      'c': ActiveDownload(track: _t('c'), status: ActiveDownloadStatus.failed, failure: DownloadFailure.unknown),
    },
  );
}

class _Favorites extends FavoritesNotifier {
  @override
  Map<String, Track> build() => {'yt-b': _t('b')};
}

class _History extends ListeningHistoryNotifier {
  @override
  List<HistoryEntry> build() => [
    HistoryEntry(track: _t('b'), lastPlayed: DateTime(2026, 12, 1), playCount: 9),
    HistoryEntry(track: _t('d'), lastPlayed: DateTime(2026, 12, 20), playCount: 1),
  ];
}

void main() {
  testWidgets('Quitar una canción de una playlist ofrece Deshacer', (tester) async {
    // Sin disco en testWidgets (el tiempo es simulado): queda en memoria.
    Future<Directory> noDisk() async => throw const FileSystemException('sin disco en el test');
    final container = ProviderContainer(overrides: [
      playlistsProvider.overrideWith(() => PlaylistsNotifier(directory: noDisk)),
      playbackProvider.overrideWith(_EmptyPlayback.new),
    ]);
    addTearDown(container.dispose);
    final playlist = container.read(playlistsProvider.notifier).create('Mía', tracks: [_t('a'), _t('b')]);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: PlaylistScreen(playlistId: playlist.id)),
    ));
    await tester.pump();
    expect(find.text('Mía'), findsOneWidget);
    expect(find.text('Kiji · 2 canciones'), findsOneWidget);

    // Está en el «…» de su fila.
    await tester.tap(find.byTooltip(tx.opcionesDe('Canción a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('row-remove')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 800)); // el aviso termina de entrar
    expect(find.text('Canción a'), findsNothing);
    expect(find.text('Se quitó «Canción a»'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Canción a'), findsOneWidget);
    expect(container.read(playlistsProvider).single.tracks.first.id, 'yt-a');
  });

  testWidgets('Buscar dentro de la playlist: sin importar mayúsculas ni tildes', (tester) async {
    Future<Directory> noDisk() async => throw const FileSystemException('sin disco en el test');
    final container = ProviderContainer(overrides: [
      playlistsProvider.overrideWith(() => PlaylistsNotifier(directory: noDisk)),
      playbackProvider.overrideWith(_EmptyPlayback.new),
    ]);
    addTearDown(container.dispose);
    final otra = _t('b').copyWith(title: 'Río de cristal', artist: 'The Velvet Tides');
    final playlist = container.read(playlistsProvider.notifier).create('Mía', tracks: [_t('a'), otra, _t('c')]);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: PlaylistScreen(playlistId: playlist.id)),
    ));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'RIO');
    await tester.pump();
    expect(find.text('Río de cristal'), findsOneWidget);
    expect(find.text('Canción a'), findsNothing);

    await tester.enterText(find.byType(TextField), 'velvet');
    await tester.pump();
    expect(find.text('Río de cristal'), findsOneWidget, reason: 'también por artista');

    await tester.tap(find.byTooltip('Borrar la búsqueda'));
    await tester.pump();
    expect(find.text('Canción a'), findsOneWidget);
    expect(find.text('Canción c', skipOffstage: false), findsOneWidget);
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
    List<Track>? tracks,
  }) async {
    Future<Directory> noDisk() async => throw const FileSystemException('sin disco en el test');
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        playlistsProvider.overrideWith(() => PlaylistsNotifier(directory: noDisk)),
        playlistLooksProvider.overrideWith(() => PlaylistLooksNotifier(directory: noDisk)),
        playbackProvider.overrideWith(_EmptyPlayback.new),
        downloadsProvider.overrideWith(_SomeDownloads.new),
        favoritesProvider.overrideWith(_Favorites.new),
        listeningHistoryProvider.overrideWith(_History.new),
      ],
    );
    addTearDown(container.dispose);
    final playlist = container
        .read(playlistsProvider.notifier)
        .create('Mía', tracks: tracks ?? [for (final id in ['a', 'b', 'c', 'd', 'e']) _t(id)]);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: PlaylistScreen(playlistId: playlist.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> filterBy(WidgetTester tester, String name) async {
    await tester.tap(find.byKey(const Key('collection-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('filter-$name')));
    await tester.pumpAndSettle();
  }

  List<String> shown(WidgetTester tester) => [
    for (final e in find.textContaining(RegExp(r'^Canción '), skipOffstage: false).evaluate())
      (e.widget as Text).data!.split(' ').last,
  ];

  testWidgets('Filtros, artistas y orden: cada uno muestra lo suyo y se quita', (tester) async {
    final container = await open(tester, scale: 1.3);
    expect(tester.takeException(), isNull);
    expect(shown(tester), ['a', 'b', 'c', 'd', 'e']);

    await tester.ensureVisible(find.byKey(const Key('chip-downloaded')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chip-downloaded')));
    await tester.pumpAndSettle();
    expect(shown(tester), ['a']);
    await tester.ensureVisible(find.byKey(const Key('chip-recent')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chip-recent')));
    await tester.pumpAndSettle();
    expect(shown(tester), ['d', 'b'], reason: 'lo último que sonó, primero');
    await filterBy(tester, 'missing');
    expect(shown(tester), ['b', 'c', 'd', 'e']);
    expect(find.byKey(const Key('chip-extra'), skipOffstage: false), findsOneWidget, reason: 'se ve cuál está puesto');
    await filterBy(tester, 'failed');
    expect(shown(tester), ['c']);
    await filterBy(tester, 'liked');
    expect(shown(tester), ['b']);
    await filterBy(tester, 'all');

    await tester.ensureVisible(find.byKey(const Key('collection-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('collection-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sort-recent')));
    await tester.pumpAndSettle();
    expect(shown(tester), ['e', 'd', 'c', 'b', 'a']);
    final playlist = container.read(playlistsProvider).single;
    expect(playlist.tracks.map((t) => t.id), ['yt-a', 'yt-b', 'yt-c', 'yt-d', 'yt-e'], reason: 'la lista no cambia');
    expect(container.read(playlistLooksProvider)[playlist.id]!.sort, 'recent', reason: 'se recuerda');

    await tester.ensureVisible(find.byKey(const Key('chip-artists')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chip-artists')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('artist-Artista')));
    await tester.pumpAndSettle();
    expect(shown(tester), hasLength(5));
    expect(find.byKey(const Key('chip-artist'), skipOffstage: false), findsOneWidget);
  });

  testWidgets('Al bajar, la cabecera se encoge a la barra con el título y el play; al subir, vuelve', (tester) async {
    await open(tester, tracks: [for (var i = 0; i < 30; i++) _t('n$i')]);
    expect(find.byKey(const Key('bar-play')), findsNothing);
    expect(find.byKey(const Key('collection-share')), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bar-play')).hitTestable(), findsOneWidget);
    expect(find.text('Mía').hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('collection-more')).hitTestable(), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bar-play')), findsNothing);
  });

  testWidgets('Personalizar cabecera: imagen, tamaño y difuminado, solo de esa playlist', (tester) async {
    final container = await open(tester);
    final id = container.read(playlistsProvider).single.id;
    final tall = tester.getSize(find.byType(CollectionHeader)).height;
    await tester.tap(find.byKey(const Key('collection-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('option-header')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('header-compact')));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(CollectionHeader)).height, lessThan(tall));
    await tester.tap(find.byKey(const Key('header-blur')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('header-blur-amount')), findsNothing);
    expect(tester.widget<HeaderBackdrop>(find.byType(HeaderBackdrop)).sigma, 0);
    await tester.tap(find.byKey(const Key('header-none')));
    await tester.pumpAndSettle();
    expect(find.byType(HeaderBackdrop), findsNothing);
    final look = container.read(playlistLooksProvider)[id]!;
    expect((look.image, look.large, look.blur), (HeaderImage.none, false, false));
    expect(PlaylistLook.fromJson(look.toJson()), look);
    expect(container.read(playlistsProvider).single.toJson().toString(), isNot(contains('blur')), reason: 'no viaja');
    expect(backedUpFiles, isNot(contains('playlist_looks.json')), reason: 'solo en este dispositivo');
  });

  test('El texto de la tarjeta se lee en todos los estilos, sea cual sea la imagen', () {
    for (final style in KijiStyle.values) {
      for (final theme in style == KijiStyle.nocturne ? ['dark', 'darker', 'light'] : ['dark']) {
        final palette = KijiPalette.forStyle(style, theme: theme);
        final worst = palette.isLight ? Colors.black : Colors.white;
        final behind = Color.lerp(worst, palette.background, collectionScrim(palette))!;
        for (final color in [palette.text, palette.muted]) {
          expect(KijiPalette.contrastOf(color, behind), greaterThanOrEqualTo(4.5), reason: '$style $theme');
        }
        expect(KijiPalette.contrastOf(palette.onAccent, palette.cyan), greaterThanOrEqualTo(4.5), reason: 'play $style $theme');
      }
    }
  });

  testWidgets('Teléfono en horizontal: la cabecera se desplaza y la lista se ve y se reordena (QA 1.0 en Android)', (
    tester,
  ) async {
    Future<Directory> noDisk() async => throw const FileSystemException('sin disco en el test');
    tester.view.physicalSize = const Size(915, 412);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        playlistsProvider.overrideWith(() => PlaylistsNotifier(directory: noDisk)),
        playbackProvider.overrideWith(_EmptyPlayback.new),
        downloadsProvider.overrideWith(_SomeDownloads.new),
      ],
    );
    addTearDown(container.dispose);
    final playlist = container
        .read(playlistsProvider.notifier)
        .create('Mía', tracks: [for (final id in ['a', 'b', 'c', 'd', 'e']) _t(id)]);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: PlaylistScreen(playlistId: playlist.id)),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'antes se desbordaba');
    await tester.tap(find.byKey(const Key('collection-more')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('option-reorder')));
    await tester.tap(find.byKey(const Key('option-reorder')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Canción b').hitTestable(), findsOneWidget);

    final handle = find.byIcon(Icons.drag_handle_rounded).hitTestable().first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(0, 12));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(container.read(playlistsProvider).single.tracks.map((t) => t.id), isNot(playlist.tracks.map((t) => t.id)));
  });

  testWidgets('Teléfono en horizontal con la cámara al costado: nada queda debajo (celular, 29/12)', (tester) async {
    tester.view.padding = const FakeViewPadding(left: 48);
    await open(tester, size: const Size(960, 432));
    expect(tester.takeException(), isNull);
    double left(Finder f) => tester.getTopLeft(f).dx;
    expect(left(find.byKey(const Key('collection-play'))), greaterThan(48));
    expect(left(find.text('Mía').first), greaterThanOrEqualTo(48 + 16));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(left(find.byKey(const Key('collection-search'))), greaterThanOrEqualTo(48 + 16));
    expect(left(find.byKey(const Key('chip-all'))), greaterThanOrEqualTo(48 + 16));
  });

  testWidgets('«Atrás» con canciones elegidas quita la selección, no sale de la playlist (celular, 29/12)', (tester) async {
    await open(tester);
    await tester.longPress(find.text('Canción a'));
    await tester.pumpAndSettle();
    expect(find.text(tx.nSeleccionadas(1)), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(tx.nSeleccionadas(1)), findsNothing);
    expect(find.byType(PlaylistScreen), findsOneWidget);
  });

  testWidgets('Buscar en la playlist con el teclado abierto: el cuadro no se cierra y deja escribir (David, 29/12)', (
    tester,
  ) async {
    Future<Directory> noDisk() async => throw const FileSystemException('sin disco en el test');
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        playlistsProvider.overrideWith(() => PlaylistsNotifier(directory: noDisk)),
        playbackProvider.overrideWith(_EmptyPlayback.new),
        downloadsProvider.overrideWith(_SomeDownloads.new),
      ],
    );
    addTearDown(container.dispose);
    final playlist = container
        .read(playlistsProvider.notifier)
        .create('Mía', tracks: [for (final id in ['a', 'b', 'c', 'd', 'e']) _t(id)]);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (_, child) => KeyboardFocus(child: child!),
          home: PlaylistScreen(playlistId: playlist.id),
        ),
      ),
    );
    await tester.pump();
    final field = find.byType(TextField);
    await tester.tap(field);
    await tester.pump();
    bool focused() => tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;
    expect(focused(), isTrue);
    // El teclado sube de a poco, como en el teléfono.
    for (final keyboard in [120.0, 260.0, 380.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pump(const Duration(milliseconds: 60));
      expect(focused(), isTrue, reason: 'teclado de $keyboard px');
    }
    // Lo que llega del teclado va al mismo cuadro (sin volver a tocarlo).
    tester.testTextInput.enterText('Canción d');
    await tester.pump();
    expect(find.text('Canción d').hitTestable(), findsWidgets);
    expect(find.text('Canción a'), findsNothing);
    // Al cerrar el teclado, lo escrito sigue.
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, 'Canción d');
    // «Atrás» cerró el teclado: el foco se va con él (si no, volvía a salir solo al cerrar una hoja).
    expect(focused(), isFalse);
    // Y sin nada escrito vuelve la cabecera entera, sin la barra encogida encima (celular, 29/12).
    await tester.tap(find.byTooltip(tx.borrarBusqueda));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bar-play')), findsNothing);
    expect(find.byKey(const Key('collection-share')).hitTestable(), findsOneWidget);
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bar-play')), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 380);
    await tester.pump(const Duration(milliseconds: 60));
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bar-play')), findsNothing, reason: 'la barra se quedaba puesta');
  });
}
