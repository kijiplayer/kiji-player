import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/yt_music/data/ytm_browse_parser.dart';
import 'package:kiji_player/features/yt_music/data/ytm_client.dart';
import 'package:kiji_player/features/recommendations/data/home_feed_provider.dart';
import 'package:kiji_player/features/recommendations/data/search_history.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/yt_music/presentation/collection_screens.dart';
import 'package:kiji_player/features/yt_music/presentation/search_screen.dart';
import 'package:kiji_player/l10n/l10n.dart';

/// YouTube Music de mentira: páginas de [pageSize] canciones inventadas, con marca para la siguiente.
class _FakeClient extends YtMusicClient {
  _FakeClient({this.pageSize = 3});

  final int pageSize;
  final requested = <String?>[];

  @override
  Future<YtSearchPage<YtMusicSearchResult>> searchSongsPage(
    String query, {
    bool songsOnly = true,
    String? continuation,
  }) async {
    requested.add(continuation);
    final page = continuation == null ? 1 : int.parse(continuation);
    return YtSearchPage([
      for (var i = 1; i <= pageSize; i++)
        YtMusicSearchResult(videoId: 'p${page}c$i', title: 'Canción $page.$i', artist: 'Grupo Inventado'),
    ], page < 3 ? '${page + 1}' : null);
  }

  @override
  void warmUp() {}

  @override
  Future<List<YtSuggestion>> suggestions(String text) async => const [];

  @override
  Future<YtTrends> trends() async => const YtTrends();

  @override
  Future<YtTopResult?> searchTop(String query) async => null;

  @override
  Future<YtSearchPage<YtCollection>> searchCollectionsPage(
    String query,
    YtCollectionKind kind, {
    String? continuation,
  }) async => const YtSearchPage([], null);
}

/// Artistas, álbumes y playlists tardan (no llegan hasta que se suelte [slow]).
class _SlowCollections extends _FakeClient {
  final slow = Completer<void>();

  @override
  Future<YtSearchPage<YtCollection>> searchCollectionsPage(
    String query,
    YtCollectionKind kind, {
    String? continuation,
  }) async {
    await slow.future;
    return const YtSearchPage([], null);
  }
}

/// YouTube frena las búsquedas ([status]) o, con null, no hay internet.
class _Failing extends _FakeClient {
  _Failing(this.status);
  final int? status;

  Never _fail() {
    final options = RequestOptions(path: '/search');
    throw DioException(
      requestOptions: options,
      type: status == null ? DioExceptionType.connectionError : DioExceptionType.badResponse,
      response: status == null ? null : Response(requestOptions: options, statusCode: status),
    );
  }

  @override
  Future<YtSearchPage<YtMusicSearchResult>> searchSongsPage(String q, {bool songsOnly = true, String? continuation}) async =>
      _fail();
  @override
  Future<YtTopResult?> searchTop(String query) async => _fail();
  @override
  Future<YtSearchPage<YtCollection>> searchCollectionsPage(String q, YtCollectionKind k, {String? continuation}) async =>
      _fail();
}

/// Apunta en qué idioma se piden los géneros.
class _Moods extends _FakeClient {
  final asked = <String?>[];

  @override
  Future<List<YtMood>> moods({String? language}) async {
    asked.add(language);
    return const [];
  }

  @override
  Future<List<YtShelf>> moodCategory(String params, {String? language}) async {
    asked.add(language);
    return const [];
  }
}

class _Settings extends SettingsNotifier {
  @override
  AppSettings build() => const AppSettings();
  @override
  Future<void> update(AppSettings Function(AppSettings) change) async => state = change(state);
}

/// Elige qué buscar desde el botón del buscador (los chips salen recién al escribir).
Future<void> pickKind(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(const Key('search-options')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.byKey(Key('kind-$name')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('Mientras se escribe no dice «Sin resultados»: todavía no se buscó (QA 1.0 en Android)', (tester) async {
    Future<String> noDisk() async => throw const FileSystemException('sin disco en el test');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(_Settings.new),
          searchHistoryProvider.overrideWith(() => SearchHistoryNotifier(directory: noDisk)),
        ],
        child: MaterialApp(home: Scaffold(body: SearchScreen(client: _FakeClient(pageSize: 0)))),
      ),
    );
    await tester.enterText(find.byType(TextField), 'inv');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(tx.sinResultados), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // Ya se buscó y no hay nada: ahora sí.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(tx.sinResultados), findsOneWidget);
  });

  testWidgets('En el celular: la pestaña elegida queda a la vista y el aviso largo, centrado y con margen', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<String> noDisk() async => throw const FileSystemException('sin disco en el test');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(_Settings.new),
          searchHistoryProvider.overrideWith(() => SearchHistoryNotifier(directory: noDisk)),
        ],
        child: MaterialApp(home: Scaffold(body: SearchScreen(client: _Failing(403)))),
      ),
    );
    await tester.enterText(find.byType(TextField), 'inventada');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text(tx.playlists));
    await tester.pump();
    await tester.tap(find.text(tx.playlists), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final chip = tester.getRect(find.widgetWithText(ChoiceChip, tx.playlists));
    expect(chip.left, greaterThanOrEqualTo(0));
    expect(chip.right, lessThanOrEqualTo(360));
    final message = tester.getRect(find.text(tx.busquedaFrenada));
    expect(message.left, greaterThanOrEqualTo(32));
    expect(tester.widget<Text>(find.text(tx.busquedaFrenada)).textAlign, TextAlign.center);
  });

  test('Los géneros se piden en el idioma recién elegido, no en el anterior (QA 1.0 en Android)', () async {
    setKijiLocale(const Locale('en'));
    addTearDown(() => setKijiLocale(const Locale('es')));
    final client = _Moods();
    final container = ProviderContainer(
      overrides: [settingsProvider.overrideWith(_Settings.new), ytMusicClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    container.listen(moodsProvider, (_, _) {});
    container.listen(moodCategoryProvider('p1'), (_, _) {});
    await container.read(settingsProvider.notifier).update((s) => s.copyWith(language: 'en'));
    await container.pump();
    client.asked.clear();
    // La app aplica el idioma nuevo después (al dibujarse): acá sigue el anterior.
    await container.read(settingsProvider.notifier).update((s) => s.copyWith(language: 'es'));
    await container.pump();
    expect(kijiLanguage, 'en');
    expect(client.asked, ['es', 'es']);
  });

  for (final (status, reason) in [(403, 'YouTube frena'), (null, 'sin internet')]) {
    testWidgets('Buscar cuando no se puede: el aviso dice lo que pasa ($reason, QA 1.0 en Android)', (tester) async {
      Future<String> noDisk() async => throw const FileSystemException('sin disco en el test');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsProvider.overrideWith(_Settings.new),
            searchHistoryProvider.overrideWith(() => SearchHistoryNotifier(directory: noDisk)),
          ],
          child: MaterialApp(home: Scaffold(body: SearchScreen(client: _Failing(status)))),
        ),
      );
      await tester.enterText(find.byType(TextField), 'inventada');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(status == null ? tx.noSePudoBuscarRevisaTu : tx.busquedaFrenada), findsOneWidget);
    });
  }

  testWidgets('Recientes: Ocultar y Mostrar, siempre en el mismo lugar y sin borrar nada (David, 29/12)', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<String> noDisk() async => throw const FileSystemException('sin disco en el test');
    final c = ProviderContainer(overrides: [
      settingsProvider.overrideWith(_Settings.new),
      searchHistoryProvider.overrideWith(() => SearchHistoryNotifier(directory: noDisk)),
    ]);
    addTearDown(c.dispose);
    c.read(searchHistoryProvider.notifier)
      ..add('búsqueda inventada')
      ..add('otra inventada');
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(home: Scaffold(body: SearchScreen(client: _FakeClient()))),
    ));
    await tester.pumpAndSettle();
    final toggle = find.byKey(const Key('recent-searches-toggle'));
    expect(find.text('búsqueda inventada'), findsOneWidget);
    final right = tester.getTopRight(toggle);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('búsqueda inventada'), findsNothing);
    expect(find.text(tx.mostrar), findsOneWidget, reason: 'antes el botón desaparecía');
    expect(tester.getTopRight(toggle), right, reason: 'en el mismo lugar');
    expect(c.read(searchHistoryProvider), hasLength(2), reason: 'ocultar no borra');

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('búsqueda inventada'), findsOneWidget);

    // Quitar una.
    await tester.tap(find.byTooltip(tx.quitarBusqueda('otra inventada')));
    await tester.pumpAndSettle();
    expect(c.read(searchHistoryProvider), ['búsqueda inventada']);

    // Con el historial apagado (Privacidad, o el botón de antes): se vuelve a prender desde acá.
    await setSearchHistoryOnFor(c, false);
    await tester.pumpAndSettle();
    expect(find.text('búsqueda inventada'), findsNothing);
    expect(find.text(tx.volverAGuardarlas), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(c.read(settingsProvider).searchHistoryOn, isTrue);
    expect(c.read(settingsProvider).recentSearchesOpen, isTrue);
    // Prendido y todavía sin búsquedas, la tarjeta sigue ahí y se puede volver a apagar.
    expect(find.text(tx.aquiTusBusquedas), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(c.read(settingsProvider).searchHistoryOn, isFalse);
    expect(find.text(tx.volverAGuardarlas), findsOneWidget);
  });

  test('Con «Guardar búsquedas recientes» apagado, se borran las que hay', () async {
    Future<String> noDisk() async => throw const FileSystemException('sin disco en el test');
    final c = ProviderContainer(overrides: [
      settingsProvider.overrideWith(_Settings.new),
      searchHistoryProvider.overrideWith(() => SearchHistoryNotifier(directory: noDisk)),
    ]);
    addTearDown(c.dispose);
    c.read(searchHistoryProvider.notifier).add('búsqueda inventada');
    await setSearchHistoryOnFor(c, false);
    expect(c.read(searchHistoryProvider), isEmpty);
  });

  testWidgets('Todo: las canciones aparecen sin esperar a artistas, álbumes y playlists', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = _SlowCollections();
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(home: Scaffold(body: SearchScreen(client: client))),
    ));
    await tester.enterText(find.byType(TextField), 'algo inventado');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Canción 1.1'), findsOneWidget, reason: 'sin esperar a lo que tarda');
    client.slow.complete();
    await tester.pumpAndSettle();
    expect(find.text('Canción 1.1'), findsOneWidget);
  });

  testWidgets('Si la primera página no llena la pantalla, pide la siguiente sola', (tester) async {
    tester.view.physicalSize = const Size(800, 2400); // ventana muy alta
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = _FakeClient();
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(home: Scaffold(body: SearchScreen(client: client))),
    ));
    await pickKind(tester, 'songs');
    await tester.enterText(find.byType(TextField), 'algo inventado');
    await tester.pump(const Duration(milliseconds: 600)); // la espera mientras se escribe
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Tres páginas de 3 entran en la pantalla: se pidieron todas sin mover la lista, y no más.
    expect(client.requested, [null, '2', '3']);
    expect(find.text('Canción 3.3'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('Si la página llena la pantalla, espera a que se baje', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = _FakeClient(pageSize: 20); // la primera página sobra de largo
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(home: Scaffold(body: SearchScreen(client: client))),
    ));
    await pickKind(tester, 'songs');
    await tester.enterText(find.byType(TextField), 'algo inventado');
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(client.requested, [null]);
    await tester.pumpAndSettle();
  });

  // Multibúsqueda (0.9): lo elegido se mantiene al buscar otra cosa.
  testWidgets('Lo elegido se mantiene al buscar otra cosa', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [settingsProvider.overrideWith(_Settings.new)],
      child: MaterialApp(home: Scaffold(body: SearchScreen(client: _FakeClient()))),
    ));
    await tester.enterText(find.byType(TextField), 'primera búsqueda');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Canción 1.1'));
    await tester.pumpAndSettle();
    expect(find.text(tx.nSeleccionadas(1)), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'segunda búsqueda');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text(tx.nSeleccionadas(1)), findsOneWidget, reason: 'sigue elegida');
  });
}