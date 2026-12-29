import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/track.dart';
import '../../../providers/appearance_provider.dart';
import '../../../providers/downloads_provider.dart';
import '../../../providers/local_library_provider.dart';
import '../../../providers/playback_provider.dart';
import '../../../providers/shell_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/album_cover.dart';
import '../../../widgets/centered_message.dart';
import '../../../widgets/kiji_logo.dart';
import '../../../widgets/menu_chip.dart';
import '../../../widgets/nocturne/glow.dart';
import '../../../widgets/nocturne/staggered.dart';
import '../../desktop/desktop_window.dart';
import '../../discover/presentation/discover_sections.dart';
import '../../downloads/presentation/download_button.dart';
import '../../playlists/playlists_provider.dart';
import '../../playlists/presentation/playlist_screens.dart' show PlaylistScreen;
import '../../queue/presentation/track_actions.dart';
import '../../selection/track_selection.dart';
import '../../../theme/app_theme.dart' show KijiSelected;
import '../data/ytm_browse_parser.dart';
import '../data/ytm_client.dart';
import 'collection_screens.dart';
import '../domain/search_suggestions.dart';
import 'recent_searches_card.dart';
import 'suggestions_panel.dart';
import '../domain/yt_track_mapper.dart';
import '../../customize/presentation/track_text.dart';
import '../../history/listening_history.dart';
import '../../recommendations/data/home_feed_provider.dart';
import '../../recommendations/data/search_history.dart';
import '../../settings/data/settings_store.dart';
import '../../recommendations/presentation/home_sections.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../../utils/image_decode.dart';
import '../../../widgets/smooth_size.dart';

/// Qué se busca.
enum SearchKind {
  all,
  songs,
  artists,
  albums,
  playlists,
  myFiles;

  String get label => switch (this) {
    SearchKind.all => tx.todo,
    SearchKind.songs => tx.canciones,
    SearchKind.artists => tx.artistas,
    SearchKind.albums => tx.albumes,
    SearchKind.playlists => tx.playlists,
    SearchKind.myFiles => DesktopWindow.isDesktop ? tx.enMiPc : tx.enMiTelefono,
  };
}

/// Pestaña Todo: el resultado principal y unos pocos de cada tipo, en este orden.
class SearchOverview {
  const SearchOverview({
    this.top,
    this.songs = const [],
    this.artists = const [],
    this.albums = const [],
    this.playlists = const [],
  });

  /// Arma la vista sin repetir el resultado principal en su sección.
  factory SearchOverview.from({
    YtTopResult? top,
    List<YtMusicSearchResult> songs = const [],
    List<YtCollection> artists = const [],
    List<YtCollection> albums = const [],
    List<YtCollection> playlists = const [],
    int songsShown = 4,
    int othersShown = 3,
  }) {
    final topSong = top?.song?.videoId;
    final topCollection = top?.collection?.browseId;
    List<YtCollection> pick(List<YtCollection> list) =>
        list.where((c) => c.browseId != topCollection).take(othersShown).toList();
    return SearchOverview(
      top: top,
      songs: songs.where((s) => s.videoId != topSong).take(songsShown).toList(),
      artists: pick(artists),
      albums: pick(albums),
      playlists: pick(playlists),
    );
  }

  final YtTopResult? top;
  final List<YtMusicSearchResult> songs;
  final List<YtCollection> artists;
  final List<YtCollection> albums;
  final List<YtCollection> playlists;

  bool get isEmpty => top == null && songs.isEmpty && artists.isEmpty && albums.isEmpty && playlists.isEmpty;
}

/// Filtra [tracks] por título, artista o álbum (sin distinguir mayúsculas).
List<Track> filterMyFiles(List<Track> tracks, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  return tracks
      .where(
        (t) =>
            t.title.toLowerCase().contains(q) ||
            t.artist.toLowerCase().contains(q) ||
            (t.album?.toLowerCase().contains(q) ?? false),
      )
      .toList();
}

/// El cliente de la búsqueda (se cambia en las pruebas).
final searchClientProvider = Provider<YtMusicClient>((ref) => YtMusicClient());

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.client});

  /// Para pruebas; si es null usa uno propio.
  final YtMusicClient? client;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final YtMusicClient _client = widget.client ?? ref.read(searchClientProvider);
  final _controller = TextEditingController();
  Timer? _debounce;

  List<YtMusicSearchResult> _results = const [];
  List<YtCollection> _collections = const [];
  bool _loading = false;
  String? _error;
  String? _resolvingVideoId;
  SearchKind _kind = SearchKind.all;
  SearchOverview _overview = const SearchOverview();

  /// Selección múltiple de canciones (mantener presionada una, o Ctrl/Shift + clic en la PC).
  final _selection = TrackSelection();

  @override
  void initState() {
    super.initState();
    _selection.addListener(_onSelection);
  }

  void _onSelection() => setState(() {});

  /// Las canciones que se ven ahora, en orden (para Shift + clic y "Seleccionar todas").
  List<MapEntry<String, Track>> _visibleSongs({bool listen = true}) {
    final songs = switch (_kind) {
      SearchKind.songs => [for (final r in _results) ytTrackFromResult(r, audioUrl: '')],
      SearchKind.all => [
        if (_overview.top?.song case final top?) ytTrackFromResult(top, audioUrl: ''),
        for (final r in _overview.songs) ytTrackFromResult(r, audioUrl: ''),
      ],
      SearchKind.myFiles => _myFiles(listen: listen),
      _ => const <Track>[],
    };
    final seen = <String>{};
    return [
      for (final t in songs)
        if (seen.add(t.id)) MapEntry(t.id, t),
    ];
  }

  @override
  void dispose() {
    _selection
      ..removeListener(_onSelection)
      ..dispose();
    _debounce?.cancel();
    _suggestDebounce?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // «Sugerencias mientras escribes» (1.0): desde la primera letra hasta que se confirma la búsqueda.
  bool _typing = false;
  Timer? _suggestDebounce;
  List<SearchSuggestion> _suggestions = const [];
  List<YtSuggestion> _remote = const [];
  YtTrends _trends = const YtTrends();
  bool _trendsAsked = false;

  void _suggest(String query) {
    _suggestDebounce?.cancel();
    _typing = query.trim().isNotEmpty;
    // Las de antes no son de lo que se escribe ahora.
    _remote = const [];
    _refreshSuggestions();
    if (!_typing || _kind != SearchKind.all) return;
    _suggestDebounce = Timer(const Duration(milliseconds: 180), () async {
      unawaited(_loadTrends());
      try {
        final found = await _client.suggestions(query);
        if (!mounted || !_typing || _controller.text != query) return;
        setState(() {
          _remote = found;
          _refreshSuggestions();
        });
      } catch (error) {
        // Sin sugerencias de YouTube quedan las tuyas; la búsqueda sigue igual.
        debugPrint('=== BÚSQUEDA: sin sugerencias: ${_brief(error)} ===');
      }
    });
  }

  void _refreshSuggestions() => _suggestions = !_typing
      ? const []
      : SearchSuggestion.build(
          query: _controller.text,
          mine: _myFiles(listen: false),
          playlists: ref.read(playlistsProvider),
          remote: _remote,
          trends: _trends,
        );

  /// Lo que es tendencia se pide una vez, recién al escribir.
  Future<void> _loadTrends() async {
    if (_trendsAsked) return;
    _trendsAsked = true;
    try {
      final trends = await _client.trends();
      if (!mounted) return;
      setState(() {
        _trends = trends;
        _refreshSuggestions();
      });
    } catch (error) {
      _trendsAsked = false;
      debugPrint('=== BÚSQUEDA: sin tendencias: ${_brief(error)} ===');
    }
  }

  void _stopSuggesting() {
    _suggestDebounce?.cancel();
    _typing = false;
    _suggestions = const [];
  }

  void _openSuggestion(SearchSuggestion s) {
    if (s.track case final track?) {
      _remember(_controller.text);
      unawaited(ref.read(playbackProvider.notifier).playTrack(track));
    } else if (s.playlist case final playlist?) {
      _remember(playlist.name);
      unawaited(PlaylistScreen.open(context, playlist.id));
    } else if (s.remote!.song case final song?) {
      unawaited(_play(song));
    } else if (s.remote!.collection case final collection?) {
      _remember(collection.title);
      unawaited(openCollection(context, collection));
    } else {
      _searchFor(s.title);
    }
  }

  void _setText(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _onChanged(text);
  }

  void _onChanged(String query) {
    _suggest(query);
    _debounce?.cancel();
    // Con la primera letra se abren las conexiones: la búsqueda llega antes (sin mandar el texto).
    if (query.trim().isNotEmpty) _client.warmUp();
    // Una pausa corta mientras se escribe (350 ms; antes 500): no se busca letra por letra.
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(query));
    setState(() {}); // refresca el mensaje vacío/placeholder al instante
  }

  final _chips = {for (final kind in SearchKind.values) kind: GlobalKey()};

  /// Marca de YouTube Music para la página siguiente (null: no hay más).
  String? _continuation;
  bool _loadingMore = false;

  /// Sube con cada búsqueda nueva: lo que llegue de una búsqueda vieja se descarta.
  int _generation = 0;

  YtCollectionKind get _collectionKind => switch (_kind) {
    SearchKind.artists => YtCollectionKind.artist,
    SearchKind.playlists => YtCollectionKind.playlist,
    _ => YtCollectionKind.album,
  };

  /// YouTube respondió, pero no quiso (403, 429, 5xx).
  static bool _refused(Object error) => error is DioException && error.response != null;

  /// Para el registro: sin el párrafo de ayuda de Dio en cada falla.
  static String _brief(Object error) =>
      error is DioException ? '${error.type.name} ${error.response?.statusCode ?? ''}'.trim() : '$error';

  /// Pestaña Todo: todo a la vez; si una parte falla, se muestra el resto. Con [onPartial], se
  /// muestra apenas llegan el resultado principal y las canciones, y se completa con artistas,
  /// álbumes y playlists a medida que llegan (antes se esperaba al más lento de los cinco).
  Future<SearchOverview> _loadOverview(String query, {void Function(SearchOverview overview)? onPartial}) async {
    var failures = 0;
    Object? lastError;
    Future<T?> part<T>(String what, Future<T> future) async {
      try {
        return await future;
      } catch (error) {
        failures++;
        // Una respuesta de rechazo dice más que un corte: es la que se muestra.
        if (lastError == null || _refused(error)) lastError = error;
        debugPrint('=== BÚSQUEDA: Todo sin $what: ${_brief(error)} ===');
        return null;
      }
    }

    YtTopResult? top;
    YtSearchPage<YtMusicSearchResult>? songs;
    YtSearchPage<YtCollection>? artists, albums, playlists;
    var mainReady = false;
    SearchOverview build() => SearchOverview.from(
      top: top,
      songs: songs?.items ?? const [],
      artists: artists?.items ?? const [],
      albums: albums?.items ?? const [],
      playlists: playlists?.items ?? const [],
    );
    void emit() {
      if (mainReady && onPartial != null) onPartial(build());
    }

    final main = [
      part('resultado principal', _client.searchTop(query)).then((v) => top = v), // l10n-ignore (registro)
      part('canciones', _client.searchSongsPage(query)).then((v) => songs = v), // l10n-ignore (registro)
    ];
    final rest = [
      part('artistas', _client.searchCollectionsPage(query, YtCollectionKind.artist)) // l10n-ignore (registro)
          .then((v) => artists = v)
          .then((_) => emit()),
      part('álbumes', _client.searchCollectionsPage(query, YtCollectionKind.album)) // l10n-ignore (registro)
          .then((v) => albums = v)
          .then((_) => emit()),
      part('playlists', _client.searchCollectionsPage(query, YtCollectionKind.playlist)) // l10n-ignore (registro)
          .then((v) => playlists = v)
          .then((_) => emit()),
    ];
    await Future.wait(main);
    mainReady = true;
    emit();
    await Future.wait(rest);
    final overview = build();
    // Vacío y con alguna parte fallida: no se sabe si no hay nada; se dice el error, no «Sin resultados».
    if (overview.isEmpty && failures > 0) throw lastError ?? StateError('falló la búsqueda');
    return overview;
  }

  Future<void> _search(String query) async {
    final generation = ++_generation;
    // Multibúsqueda (0.9): lo elegido se mantiene al buscar otra cosa, para juntar canciones de
    // varias búsquedas y descargarlas (o agregarlas) todas juntas. Se suelta con la ✕ de la barra.
    _continuation = null;
    _loadingMore = false;
    if (query.trim().isEmpty) {
      setState(() {
        _results = const [];
        _collections = const [];
        _overview = const SearchOverview();
        _error = null;
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    if (_kind == SearchKind.myFiles) {
      // Mis archivos se filtra en pantalla, sin internet.
      setState(() => _loading = false);
      return;
    }
    try {
      if (_kind == SearchKind.all) {
        final overview = await _loadOverview(
          query,
          onPartial: (partial) {
            if (!mounted || generation != _generation || partial.isEmpty) return;
            setState(() {
              _overview = partial;
              _loading = false;
            });
          },
        );
        if (!mounted || generation != _generation) return;
        setState(() {
          _overview = overview;
          _loading = false;
        });
      } else if (_kind == SearchKind.songs) {
        final page = await _client.searchSongsPage(query);
        if (!mounted || generation != _generation) return;
        setState(() {
          _results = page.items;
          _continuation = page.continuation;
          _loading = false;
        });
        _fillScreen();
      } else {
        final page = await _client.searchCollectionsPage(query, _collectionKind);
        if (!mounted || generation != _generation) return;
        setState(() {
          _collections = page.items;
          _continuation = page.continuation;
          _loading = false;
        });
        _fillScreen();
      }
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        // Con internet pero YouTube frenando (403, 429): no mandar a revisar la conexión.
        _error = _refused(error) ? tx.busquedaFrenada : tx.noSePudoBuscarRevisaTu;
        _loading = false;
      });
      debugPrint('=== BÚSQUEDA: error al buscar ${_kind.name}: ${_brief(error)} ===');
    }
  }

  /// Trae la página siguiente de la pestaña actual (al llegar cerca del final).
  Future<void> _loadMore() async {
    final token = _continuation;
    if (token == null || _loadingMore || _loading || _kind == SearchKind.myFiles || _kind == SearchKind.all) return;
    final generation = _generation;
    setState(() => _loadingMore = true);
    try {
      if (_kind == SearchKind.songs) {
        final page = await _client.searchSongsPage(_controller.text, continuation: token);
        if (!mounted || generation != _generation) return;
        final seen = {for (final r in _results) r.videoId};
        setState(() {
          _results = [..._results, ...page.items.where((r) => seen.add(r.videoId))];
          _continuation = page.items.isEmpty ? null : page.continuation;
        });
      } else {
        final page = await _client.searchCollectionsPage(_controller.text, _collectionKind, continuation: token);
        if (!mounted || generation != _generation) return;
        final seen = {for (final c in _collections) c.browseId};
        setState(() {
          _collections = [..._collections, ...page.items.where((c) => seen.add(c.browseId))];
          _continuation = page.items.isEmpty ? null : page.continuation;
        });
      }
    } catch (error) {
      // Sin aviso: lo ya cargado queda, y al volver a bajar se reintenta.
      debugPrint('=== BÚSQUEDA: no se pudo traer más resultados: ${_brief(error)} ===');
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loadingMore = false);
        _fillScreen();
      }
    }
  }

  /// Envuelve una lista de resultados: cerca del final pide la página siguiente.
  Widget _withMore(Widget list) => NotificationListener<ScrollNotification>(
    onNotification: (notification) {
      if (notification.metrics.axis == Axis.vertical && notification.metrics.extentAfter < 600) _loadMore();
      return false;
    },
    child: list,
  );

  /// La lista de resultados que se ve (canciones o colecciones: una a la vez).
  final _scroll = ScrollController();

  /// Si la página no llena la pantalla (ventana muy alta), no hay nada que bajar: después de
  /// dibujarla, si queda poco abajo, se pide la siguiente sola.
  void _fillScreen() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_scroll.hasClients || _continuation == null) return;
    if (_scroll.position.extentAfter < 600) _loadMore();
  });

  /// Al pie de la lista, mientras llega la página siguiente.
  Widget get _moreIndicator => const Padding(
    padding: EdgeInsets.symmetric(vertical: 16),
    child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
  );

  /// Guarda la búsqueda en "Recientes" (solo al confirmarla: Enter o tocar
  /// un resultado; no cada letra).
  /// Con «Guardar búsquedas recientes» apagado, no se guarda nada.
  void _remember(String query) {
    if (!ref.read(settingsProvider).searchHistoryOn) return;
    ref.read(searchHistoryProvider.notifier).add(query);
  }

  void _searchFor(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    _remember(query);
    _debounce?.cancel();
    _stopSuggesting();
    FocusManager.instance.primaryFocus?.unfocus();
    _search(query);
  }

  /// Antes de escribir: «Sorpréndeme», ánimos, búsquedas recientes y géneros.
  Widget _buildBeforeTyping() {
    final isNew = ref.watch(listeningHistoryProvider).isEmpty;
    final feed = isNew ? null : ref.watch(homeFeedProvider).valueOrNull;
    final suggestions = feed == null ? const <Track>[] : (feed.discover.isNotEmpty ? feed.discover : feed.mix);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 180),
      children: [
        const SurpriseCard(),
        MoodShortcuts(onSearch: _searchFor),
        RecentSearchesCard(onSearch: _searchFor),
        const GenreSection(),
        if (suggestions.isNotEmpty)
          TrackShelf(title: tx.tePuedeGustar, note: tx.segunLoQueEscuchas, tracks: suggestions),
      ],
    );
  }

  Future<void> _play(YtMusicSearchResult result) async {
    _remember(_controller.text);
    setState(() => _resolvingVideoId = result.videoId);

    try {
      // El reproductor resuelve el audio (descarga, caché o YouTube) y, si
      // falla, avisa en palabras simples (Modo de Gracia).
      await ref.read(playbackProvider.notifier).playTrack(ytTrackFromResult(result, audioUrl: ''));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tx.noSePudoReproducirEstaCancion)));
      }
      debugPrint('=== ERROR AL REPRODUCIR RESULTADO DE BÚSQUEDA ===\n$error');
    } finally {
      if (mounted) setState(() => _resolvingVideoId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _brand(context),
        Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 8), child: _searchField()),
        // Los filtros, solo cuando hay algo que filtrar (o uno puesto); siempre están en el botón del buscador.
        if (_controller.text.isNotEmpty || _kind != SearchKind.all) _kindChips(),
        Expanded(
          // La barra de la selección queda encima de los resultados mientras se elige.
          child: Stack(
            children: [
              Positioned.fill(
                child: switch (_kind) {
                  SearchKind.all => _buildOverview(),
                  SearchKind.songs => _buildBody(),
                  SearchKind.myFiles => _buildMyFiles(),
                  SearchKind.artists || SearchKind.albums || SearchKind.playlists => _buildCollections(),
                },
              ),
              if (_selection.active)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SelectionBar(selection: _selection, all: Map.fromEntries(_visibleSongs())),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// El logo de Kiji, arriba del buscador. En la PC ya está en la barra lateral, y al escribir le deja el lugar.
  Widget _brand(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final show = size.width < 700 && size.height > 620 && _controller.text.isEmpty;
    return SmoothSize(
      child: !show
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 2),
              child: Row(
                children: [
                  const ExcludeSemantics(child: KijiLogo(size: 40)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Kiji', // l10n-ignore
                      style: KijiText.title(size: 28),
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// El buscador grande que brilla. Ctrl K lo enfoca desde cualquier lado.
  Widget _searchField() => GlowPanel(
    radius: KijiRadii.pill,
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: ref.watch(searchFocusProvider),
            onChanged: _onChanged,
            onSubmitted: (query) {
              _remember(query);
              _debounce?.cancel();
              _stopSuggesting();
              _search(query);
            },
            textInputAction: TextInputAction.search,
            style: TextStyle(color: KijiColors.text, fontSize: 17),
            decoration: InputDecoration(
              // Entero también en la ventana mínima con una fuente ancha (Consola).
              hint: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(tx.buscarCancionesArtistas, maxLines: 1, style: TextStyle(color: AppColors.onSurfaceMuted)),
              ),
              prefixIcon: Icon(Icons.search_rounded, color: KijiColors.cyan, size: 26),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 16),
            ),
          ),
        ),
        if (_controller.text.isNotEmpty)
          IconButton(
            key: const Key('search-clear'),
            tooltip: tx.borrarTexto,
            onPressed: () {
              _setText('');
              _debounce?.cancel();
              _search('');
              ref.read(searchFocusProvider).requestFocus();
            },
            icon: Icon(Icons.cancel_rounded, color: KijiColors.muted),
          ),
        SizedBox(height: 26, child: VerticalDivider(width: 1, color: KijiColors.glassBorder)),
        Builder(
          builder: (context) => IconButton(
            key: const Key('search-options'),
            tooltip: tx.queBuscar,
            onPressed: () async {
              final kind = await showMenuUnder<SearchKind>(context, [
                for (final k in SearchKind.values)
                  checkedItem(k, k.label, key: Key('kind-${k.name}'), selected: k == _kind),
              ], selected: _kind);
              if (kind != null && mounted) _switchTo(kind);
            },
            icon: Icon(Icons.tune_rounded, color: _kind == SearchKind.all ? KijiColors.text : KijiColors.cyan),
          ),
        ),
        const SizedBox(width: 6),
      ],
    ),
  );

  Widget _kindChips() => SizedBox(
    height: 44,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final kind in SearchKind.values)
            Padding(
              key: _chips[kind],
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(kind.label),
                selected: _kind == kind,
                showCheckmark: false,
                // Colores de lo elegido: los del tema (KijiSelected).
                shape: const StadiumBorder(),
                onSelected: (_) => _switchTo(kind),
              ),
            ),
        ],
      ),
    ),
  );

  /// Nada para mostrar: «Sin resultados», pero solo si ya se buscó. Mientras se escribe, la búsqueda todavía no salió
  /// (antes se leía «Sin resultados» desde la primera letra).
  Widget _nothingFound() => _debounce?.isActive ?? false
      ? const Center(child: CircularProgressIndicator())
      : CenteredMessage(tx.sinResultados);

  /// Artistas o álbumes de YouTube Music (anónimo).
  Widget _buildCollections() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return CenteredMessage(_error!);
    }
    if (_controller.text.trim().isEmpty) return _buildBeforeTyping();
    if (_collections.isEmpty) {
      return _nothingFound();
    }
    return _withMore(
      ListView.builder(
        controller: _scroll,
        padding: const EdgeInsets.only(bottom: 180),
        itemCount: _collections.length + (_loadingMore ? 1 : 0),
        itemBuilder: (context, index) =>
            index == _collections.length ? _moreIndicator : CollectionTile(collection: _collections[index]),
      ),
    );
  }

  /// Canciones locales y descargadas que coinciden, sin internet.
  Widget _buildMyFiles() {
    final query = _controller.text;
    final results = _myFiles();

    if (query.trim().isEmpty) {
      return CenteredMessage(tx.buscaEntreTuMusicaGuardadaY);
    }
    if (results.isEmpty) {
      return CenteredMessage(tx.noHayCoincidenciasEnTusArchivos);
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 180),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final track = results[index];
        return GestureDetector(
          // Solo para el clic derecho: si no, los lectores de pantalla leen una fila vacía de más.
          excludeFromSemantics: true,
          onSecondaryTap: () => showTrackActions(context, ref, track),
          child: ListTile(
            selected: _selection.contains(track.id),
            selectedTileColor: KijiSelected.tile,
            leading: _leading(track, TrackArtwork(track: track, size: 44, radius: 8)),
            title: TrackTitleText(track, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: TrackArtistText(track, maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () =>
                _tapSong(track, () => ref.read(playbackProvider.notifier).playQueue(results, startIndex: index)),
            // Mantener presionada: empieza a elegir (con una sola, "Más" trae el menú de siempre).
            onLongPress: () => _selection.toggle(track.id, track),
          ),
        );
      },
    );
  }

  /// Canciones locales y descargadas que coinciden con lo escrito.
  /// [listen]: false fuera de `build` (en un toque).
  List<Track> _myFiles({bool listen = true}) {
    final local =
        (listen ? ref.watch(localTracksProvider) : ref.read(localTracksProvider)).valueOrNull ?? const <Track>[];
    final completed = listen
        ? ref.watch(downloadsProvider.select((d) => d.completed))
        : ref.read(downloadsProvider).completed;
    final downloaded = [for (final d in completed.values) d.toTrack()];
    return filterMyFiles([...downloaded, ...local], _controller.text);
  }

  /// Toque en una canción: con Ctrl/Shift (PC) o mientras se elige, marca; si no, [play].
  void _tapSong(Track track, VoidCallback play) {
    if (_selection.tapWithKeys(track.id, track, _visibleSongs(listen: false))) return;
    _selection.active ? _selection.toggle(track.id, track) : play();
  }

  /// La casilla y la carátula de una fila (la casilla, solo mientras se elige).
  Widget _leading(Track track, Widget artwork) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (_selection.active) ...[SelectionCheck(selected: _selection.contains(track.id)), const SizedBox(width: 10)],
      artwork,
    ],
  );

  void _switchTo(SearchKind kind) {
    setState(() {
      _kind = kind;
      _stopSuggesting();
    });
    // En el celular no entran todas: la elegida se trae a la vista (recién dibujadas, si no estaban).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_chips[kind]?.currentContext case final chip?) {
        Scrollable.ensureVisible(
          chip,
          alignment: 0.5,
          duration: reduceMotion(context, ref) ? Duration.zero : KijiMotion.normal,
        );
      }
    });
    _search(_controller.text);
  }

  /// Una canción de los resultados. Mantener presionado (celular) o clic
  /// derecho (PC): "Reproducir a continuación" / "Agregar a la cola".
  Widget _songTile(YtMusicSearchResult result) {
    final isResolving = _resolvingVideoId == result.videoId;
    final track = ytTrackFromResult(result, audioUrl: '');
    return GestureDetector(
      // Solo para el clic derecho: si no, los lectores de pantalla leen una fila vacía de más.
      excludeFromSemantics: true,
      onSecondaryTap: () => showTrackActions(context, ref, track),
      child: ListTile(
        selected: _selection.contains(track.id),
        selectedTileColor: KijiSelected.tile,
        leading: _leading(track, _Thumbnail(url: result.thumbnailUrl)),
        title: Text(result.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(result.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: isResolving
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : DownloadButton(track: track),
        onTap: isResolving ? null : () => _tapSong(track, () => _play(result)),
        // Mantener presionada: empieza a elegir (con una sola, "Más" trae el menú de siempre).
        onLongPress: () => _selection.toggle(track.id, track),
      ),
    );
  }

  /// Título de una sección de la pestaña Todo, con "Ver todo" si tiene pestaña propia.
  Widget _sectionHeader(String title, {SearchKind? more}) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
    child: Row(
      children: [
        Expanded(child: Text(title.toUpperCase(), style: KijiText.mono(size: 11))),
        if (more != null) TextButton(onPressed: () => _switchTo(more), child: Text(tx.verTodo)),
      ],
    ),
  );

  /// Pestaña Todo: primero lo más exacto, después canciones, artistas, álbumes y playlists.
  Widget _buildOverview() {
    if (_controller.text.trim().isEmpty) return _buildBeforeTyping();
    final panel = _suggestions.isEmpty
        ? null
        : SuggestionsPanel(
            suggestions: _suggestions,
            onOpen: _openSuggestion,
            onComplete: (s) => _setText(s.completion),
          );
    // Las sugerencias arriba y, debajo, los resultados a medida que llegan.
    Widget under(Widget child) => panel == null
        ? child
        : ListView(
            padding: const EdgeInsets.only(bottom: 180),
            children: [
              panel,
              Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: child),
            ],
          );
    if (_loading) return under(const Center(child: CircularProgressIndicator()));
    if (_error != null) return under(CenteredMessage(_error!));
    final o = _overview;
    if (o.isEmpty) return under(_nothingFound());
    final top = o.top;
    final children = <Widget>[
      ?panel,
      if (top != null) ...[
        _sectionHeader(tx.resultadoPrincipal),
        if (top.song != null) _songTile(top.song!) else CollectionTile(collection: top.collection!),
      ],
      if (o.songs.isNotEmpty) ...[
        _sectionHeader(tx.canciones, more: SearchKind.songs),
        for (final song in o.songs) _songTile(song),
      ],
      for (final (title, kind, list) in [
        (tx.artistas, SearchKind.artists, o.artists),
        (tx.albumes, SearchKind.albums, o.albums),
        (tx.playlists, SearchKind.playlists, o.playlists),
      ])
        if (list.isNotEmpty) ...[
          _sectionHeader(title, more: kind),
          for (final collection in list) CollectionTile(collection: collection),
        ],
    ];
    return StaggerScope(
      generation: o,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 180),
        itemCount: children.length,
        itemBuilder: (context, index) => StaggeredEntrance(index: index, child: children[index]),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return CenteredMessage(_error!);
    }
    if (_controller.text.trim().isEmpty) return _buildBeforeTyping();
    if (_results.isEmpty) {
      return _nothingFound();
    }

    // Los resultados entran escalonados; otra búsqueda vuelve a escalonar.
    return StaggerScope(
      generation: _results,
      child: _withMore(
        ListView.separated(
          controller: _scroll,
          padding: const EdgeInsets.only(bottom: 180),
          itemCount: _results.length + (_loadingMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox.shrink(),
          itemBuilder: (context, index) {
            if (index == _results.length) return _moreIndicator;
            return StaggeredEntrance(index: index, child: _songTile(_results[index]));
          },
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: 44,
        height: 44,
        child: url != null
            ? Image.network(
                url!,
                fit: BoxFit.cover,
                cacheHeight: decodeSize(context, 44),
                errorBuilder: (_, _, _) => const _FallbackThumb(),
              )
            : const _FallbackThumb(),
      ),
    );
  }
}

class _FallbackThumb extends StatelessWidget {
  const _FallbackThumb();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceContainer,
      child: const Icon(Icons.music_note_rounded, color: Colors.white70, size: 20),
    );
  }
}
