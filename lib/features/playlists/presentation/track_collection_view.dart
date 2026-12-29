import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../models/track.dart';
import '../../../providers/downloads_provider.dart';
import '../../../providers/playback_provider.dart';
import '../../../theme/app_theme.dart' show KijiSelected;
import '../../../theme/kiji_tokens.dart';
import '../../../utils/duration_formatter.dart';
import '../../../widgets/album_cover.dart';
import '../../../widgets/menu_chip.dart';
import '../../../widgets/nocturne/glow.dart';
import '../../../widgets/track_columns.dart';
import '../../customize/presentation/track_text.dart';
import '../../downloads/data/playlist_download.dart';
import '../../downloads/presentation/download_status.dart';
import '../../favorites/favorites.dart';
import '../../history/listening_history.dart';
import '../../queue/presentation/track_actions.dart';
import '../../selection/track_selection.dart';
import '../../settings/domain/setting_search.dart' show normalizeForSearch;
import '../data/playlist_looks.dart';
import '../domain/track_arrange.dart';
import 'collection_header.dart';
import 'playlist_screens.dart' show playTracks;

import 'package:kiji_player/l10n/l10n.dart';

import '../../../widgets/smooth_size.dart';

/// Lo que ofrece la pantalla a su menú «…».
typedef CollectionActions = ({VoidCallback play, VoidCallback shuffle, VoidCallback? reorder});

/// Una lista de canciones con la cabecera grande (1.0, «Midnight Drive»): la usan las playlists y las listas
/// inteligentes. Buscador, filtros, artistas y orden; la que suena, resaltada; y al bajar, una barra fija.
class TrackCollectionView extends ConsumerStatefulWidget {
  const TrackCollectionView({
    super.key,
    required this.id,
    required this.kicker,
    required this.title,
    required this.origin,
    required this.tracks,
    required this.cover,
    required this.emptyText,
    this.image,
    this.tint,
    this.description,
    this.footer,
    this.banner,
    this.onMore,
    this.onShare,
    this.onDownload,
    this.downloadId,
    this.keyOf,
    this.rowKeyPrefix,
    this.remove,
    this.onRemove,
    this.onMove,
  });

  /// Con qué se guarda su cabecera (el id de la playlist).
  final String id;
  final String kicker;
  final String title;

  /// «Kiji», «YouTube Music», «Importada de…» o la regla de una lista inteligente.
  final String origin;
  final List<Track> tracks;
  final Widget Function(double size, double radius) cover;
  final String emptyText;

  /// La portada propia de la lista (si no, la de su primera canción).
  final ImageProvider? image;
  final Color? tint;
  final String? description;
  final Widget? footer;

  /// Debajo de la cabecera (el avance de la descarga).
  final Widget? banner;
  final void Function(CollectionActions actions)? onMore;
  final VoidCallback? onShare;
  final VoidCallback? onDownload;

  /// La playlist cuya descarga se sigue en el botón.
  final String? downloadId;

  /// La clave de cada fila en la selección (de fábrica, su lugar).
  final String Function(int index)? keyOf;
  final String? rowKeyPrefix;
  final SelectionRemoveAction? remove;

  /// Quitar una (desde el «…» de su fila).
  final void Function(int index)? onRemove;
  final void Function(int from, int to)? onMove;

  @override
  ConsumerState<TrackCollectionView> createState() => _TrackCollectionViewState();
}

class _TrackCollectionViewState extends ConsumerState<TrackCollectionView> {
  final _scroll = ScrollController();
  final _headerKey = GlobalKey();
  final _collapse = ValueNotifier<double>(0);
  final _selection = TrackSelection();
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  TrackFilter _filter = TrackFilter.all;

  /// Viendo la lista de artistas, o las canciones de uno.
  bool _artists = false;
  String? _artist;
  bool _reordering = false;

  bool get _searching => _query.isNotEmpty || _searchFocus.hasFocus;

  @override
  void initState() {
    super.initState();
    _selection.addListener(_changed);
    _searchFocus.addListener(_onFocus);
    _scroll.addListener(_onScroll);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _selection
      ..removeListener(_changed)
      ..dispose();
    _searchFocus
      ..removeListener(_onFocus)
      ..dispose();
    _search.dispose();
    _scroll.dispose();
    _collapse.dispose();
    super.dispose();
  }

  /// Al tocar el buscador la cabecera se pliega: con el teclado abierto, los resultados tienen el lugar.
  void _onFocus() {
    if (_searchFocus.hasFocus && _scroll.hasClients && _scroll.offset > 0) _scroll.jumpTo(0);
    setState(() {});
    _headerBack();
  }

  /// La barra encogida, al día con la cabecera, que recién vuelve a existir en el próximo cuadro.
  void _headerBack() {
    _onScroll();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onScroll();
    });
  }

  void _onScroll() {
    final header = _headerKey.currentContext?.findRenderObject();
    if (_searching) {
      _collapse.value = 1;
      return;
    }
    if (!_scroll.hasClients || header is! RenderBox || !header.hasSize) return;
    final bar = collectionBarHeight + MediaQuery.paddingOf(context).top;
    final end = header.size.height - bar - 40;
    _collapse.value = ((_scroll.offset - end + 70) / 70).clamp(0.0, 1.0);
  }

  void _setView({TrackFilter? filter, bool artists = false, String? artist}) {
    _selection.clear();
    setState(() {
      _reordering = false;
      _artists = artists;
      _artist = artist;
      if (filter != null) _filter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tracks = widget.tracks;
    final look = ref.watch(playlistLooksProvider.select((l) => l[widget.id])) ?? const PlaylistLook();
    final currentId = ref.watch(playbackProvider.select((s) => s.track?.id));
    final isPlaying = ref.watch(playbackProvider.select((s) => s.isPlaying));
    final fromHere = ref.watch(playingFromProvider.select((from) => from == widget.title));

    // Estado de descarga de cada canción, como texto (un carácter por canción): la pantalla solo se redibuja si cambió.
    final code = ref.watch(
      downloadsProvider.select(
        (s) => String.fromCharCodes([
          for (final t in tracks)
            48 + (t.youtubeVideoId == null ? DownloadMark.none : downloadMarkOf(s, t.youtubeVideoId!).$1).index,
        ]),
      ),
    );
    final marks = [for (final c in code.codeUnits) DownloadMark.values[c - 48]];
    final fromYouTube = tracks.where((t) => t.youtubeVideoId != null).length;
    final downloaded = marks.where((m) => m == DownloadMark.done).length;
    final failed = marks.where((m) => m == DownloadMark.failed).length;
    final liked = ref.watch(favoritesProvider.select((f) => tracks.where((t) => f.containsKey(t.id)).length)) > 0
        ? ref.watch(favoritesProvider).keys.toSet()
        : const <String>{};
    var filter = _filter;
    if (filter == TrackFilter.failed && failed == 0) filter = TrackFilter.all;

    final arranged = arrangeTracks(
      tracks,
      filter: filter,
      sort: look.sort,
      artist: _artist,
      isDownloaded: (i) => marks[i] == DownloadMark.done,
      isFailed: (i) => marks[i] == DownloadMark.failed,
      isLiked: (i) => liked.contains(tracks[i].id),
      lastPlayed: filter == TrackFilter.recent
          ? {for (final h in ref.watch(listeningHistoryProvider)) h.track.id: h.lastPlayed}
          : const {},
    );
    final visible = _query.isEmpty
        ? arranged
        : [
            for (final i in arranged)
              if (normalizeForSearch('${tracks[i].title} ${tracks[i].artist} ${tracks[i].album ?? ''}')
                  .contains(_query))
                i,
          ];
    // La cola, en el orden en que se ve (al buscar se encuentra una canción, no se achica la cola).
    List<Track> queue() => [for (final i in arranged) tracks[i]];
    final currentHere = fromHere && tracks.any((t) => t.id == currentId);
    final playingHere = currentHere && isPlaying;
    void play() => currentHere
        ? ref.read(playbackProvider.notifier).togglePlayPause()
        : playTracks(ref, queue(), from: widget.title);
    void shuffle() => playTracks(ref, queue(), shuffle: true, from: widget.title);
    final canReorder = widget.onMove != null && tracks.length > 1;
    final columns = useTrackColumns(context);

    String keyOf(int i) => widget.keyOf?.call(i) ?? '$i';

    void openMenu(int index) => showTrackActions(
      context,
      ref,
      tracks[index],
      extra: [
        if (widget.onRemove != null && widget.remove != null)
          (
            key: const Key('row-remove'),
            icon: widget.remove!.icon,
            label: widget.remove!.label,
            onTap: () => widget.onRemove!(index),
          ),
      ],
    );

    Widget row(int index, {int? number}) {
      final track = tracks[index];
      final key = keyOf(index);
      final failedHere = marks[index] == DownloadMark.failed;
      final videoId = track.youtubeVideoId;
      final error = failedHere
          ? Text(
              ref.read(downloadsProvider).active[videoId]?.errorMessage ?? tx.noSePudoDescargar2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: downloadWarningColor),
            )
          : null;
      return _TrackRow(
        key: ValueKey(widget.rowKeyPrefix == null ? '${track.id}#$index' : '${widget.rowKeyPrefix}${track.id}'),
        track: track,
        number: number,
        columns: columns,
        current: track.id == currentId,
        playing: track.id == currentId && isPlaying,
        liked: liked.contains(track.id),
        error: error,
        selecting: _selection.active,
        selected: _selection.contains(key),
        onTap: () {
          // Ctrl/Shift + clic en la PC: elegir sin reproducir.
          if (_selection.tapWithKeys(key, track, [for (final i in visible) MapEntry(keyOf(i), tracks[i])])) return;
          if (_selection.active) return _selection.toggle(key, track);
          ref
              .read(playbackProvider.notifier)
              .playQueue(queue(), startIndex: arranged.indexOf(index), from: widget.title);
        },
        // Mantener presionada: empieza a elegir (con una sola, "Más" trae el menú de siempre).
        onLongPress: () => _selection.toggle(key, track),
        onMore: () => openMenu(index),
        onLike: () => ref.read(favoritesProvider.notifier).toggle(track),
        onWhyFailed: failedHere && videoId != null ? () => showDownloadFailureSheet(context, ref, videoId) : null,
        reorderIndex: _reordering ? index : null,
        onRemove: _reordering && widget.onRemove != null ? () => widget.onRemove!(index) : null,
        removeTooltip: widget.remove?.label,
      );
    }

    final header = CollectionHeader(
      look: look,
      image: _headerImage(look),
      tint: widget.tint ?? tracks.firstOrNull?.coverColor ?? KijiColors.violet,
      cover: (size) => widget.cover(size, 16),
      kicker: widget.kicker,
      title: widget.title,
      info: [widget.origin, tx.nCanciones(tracks.length), ?_totalDuration(tracks)].join(' · '),
      description: widget.description,
      footer: widget.footer,
      playing: playingHere,
      onPlay: arranged.isEmpty ? null : play,
      onShuffle: arranged.isEmpty ? null : shuffle,
      download: widget.onDownload == null
          ? null
          : Consumer(
              builder: (context, ref, _) {
                final status = ref.watch(playlistDownloadsProvider.select((all) => all[widget.downloadId]));
                return DownloadAllButton(
                  key: const Key('playlist-download-all'),
                  done: downloaded,
                  total: fromYouTube,
                  progress: status == null || status.finished ? null : status.progress,
                  onPressed: widget.onDownload!,
                );
              },
            ),
    );
    final bar = collectionBarHeight + MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: SmoothSize(
                  alignment: Alignment.bottomCenter,
                  child: _searching
                      ? SizedBox(height: bar + 8, width: double.infinity)
                      : KeyedSubtree(key: _headerKey, child: header),
                ),
              ),
              for (final sliver in [
                if (widget.banner != null) SliverToBoxAdapter(child: widget.banner),
                if (tracks.length > 1) ...[
                  SliverToBoxAdapter(
                    child: _searchField(filter, failed: failed, downloadable: fromYouTube > 0),
                  ),
                  SliverToBoxAdapter(
                    child: _chips(filter, look.sort, downloadable: fromYouTube > 0, hasLiked: liked.isNotEmpty),
                  ),
                ],
                if (_reordering) SliverToBoxAdapter(child: _reorderBanner()),
                if (columns && visible.isNotEmpty && !_artists)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: TrackColumnsHeader(trailingWidth: _TrackRow.columnsTrailing, leadingWidth: 40),
                    ),
                  ),
                if (tracks.isEmpty)
                  _message(widget.emptyText)
                else if (_artists)
                  _artistsSliver(arranged)
                else if (visible.isEmpty)
                  _message(filter == TrackFilter.recent ? tx.nadaRecienteEnLaPlaylist : tx.ningunaCancionConEsteFiltro)
                else
                  _panel(
                    _reordering
                        ? SliverReorderableList(
                            itemCount: tracks.length,
                            onReorderItem: (from, to) {
                              // Las claves son lugares: al mover, la selección ya no vale.
                              _selection.clear();
                              widget.onMove!(from, to);
                            },
                            // La fila que se arrastra va suelta sobre la pantalla: necesita su propio Material.
                            proxyDecorator: (child, _, _) => Material(
                              color: KijiColors.surfaceHigh,
                              borderRadius: BorderRadius.circular(KijiRadii.tile),
                              child: child,
                            ),
                            itemBuilder: (context, index) => row(index),
                          )
                        : SliverList.builder(
                            itemCount: visible.length,
                            itemBuilder: (context, i) => row(visible[i], number: columns ? visible[i] + 1 : null),
                          ),
                  ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
              ])
                SliverSafeArea(top: false, bottom: false, sliver: sliver),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CollectionBar(
              collapse: _collapse,
              cover: widget.cover(38, 8),
              title: widget.title,
              playing: playingHere,
              onPlay: arranged.isEmpty ? null : play,
              onShare: widget.onShare,
              onMore: widget.onMore == null
                  ? null
                  : () => widget.onMore!((play: play, shuffle: shuffle, reorder: canReorder ? _startReordering : null)),
            ),
          ),
          // La barra de la selección va encima: la lista no se corre bajo el dedo.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: SelectionBar(
                selection: _selection,
                all: {for (final i in visible) keyOf(i): tracks[i]},
                remove: widget.remove,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Reordenar solo tiene sentido con la lista entera y en su orden.
  void _startReordering() {
    _search.clear();
    _searchFocus.unfocus();
    _query = '';
    ref.read(playlistLooksProvider.notifier).update(widget.id, (l) => l.copyWith(sort: 'playlist')); // l10n-ignore
    _setView(filter: TrackFilter.all); // l10n-ignore
    setState(() => _reordering = true);
  }

  ImageProvider? _headerImage(PlaylistLook look) {
    if (look.image == HeaderImage.none) return null;
    if (look.image == HeaderImage.photo && look.photo != null) {
      final folder = ref.watch(headerPhotosFolderProvider).valueOrNull;
      if (folder != null) return FileImage(File(p.join(folder.path, look.photo)));
    }
    if (widget.image != null) return widget.image;
    final first = widget.tracks.firstOrNull;
    return first == null ? null : trackImageProvider(ref, first, pixels: 544);
  }

  /// La duración de todas, si se sabe la de casi todas (si no, se diría de menos).
  static String? _totalDuration(List<Track> tracks) {
    final known = tracks.where((t) => t.durationMs > 0).toList();
    if (tracks.isEmpty || known.length < tracks.length * 0.9) return null;
    final minutes = known.fold<int>(0, (sum, t) => sum + t.durationMs) ~/ 60000;
    return minutes < 60 ? tx.minutosEnTotal(minutes) : tx.horasYMinutosEnTotal(minutes ~/ 60, minutes % 60);
  }

  Widget _message(String text) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: KijiColors.muted),
      ),
    ),
  );

  Widget _panel(Widget sliver) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
    sliver: DecoratedSliver(
      decoration: BoxDecoration(
        color: KijiColors.surface,
        borderRadius: BorderRadius.circular(KijiRadii.card),
        border: Border.all(color: KijiColors.glassBorder),
      ),
      sliver: SliverPadding(padding: const EdgeInsets.all(6), sliver: sliver),
    ),
  );

  Widget _searchField(TrackFilter filter, {required int failed, required bool downloadable}) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
    child: GlowPanel(
      radius: KijiRadii.pill,
      strength: _searching ? 0.8 : 0.2,
      fill: KijiLook.nocturne ? KijiColors.background.withValues(alpha: 0.4) : null,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('collection-search'),
              controller: _search,
              focusNode: _searchFocus,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                prefixIcon: Icon(Icons.search_rounded, color: KijiColors.cyan),
                hintText: tx.buscarEnLaPlaylist,
                hintMaxLines: 1,
                hintStyle: TextStyle(color: KijiColors.muted),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: tx.borrarBusqueda,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          _selection.clear();
                          setState(() => _query = '');
                          _headerBack();
                        },
                      ),
              ),
              onChanged: (text) {
                _selection.clear();
                setState(() {
                  _reordering = false;
                  _artists = false;
                  _query = normalizeForSearch(text.trim());
                });
                _onScroll();
              },
            ),
          ),
          Builder(
            builder: (context) => IconButton(
              key: const Key('collection-filter'),
              tooltip: tx.filtrarCanciones,
              color: filter == TrackFilter.all ? KijiColors.text : KijiColors.cyan,
              icon: const Icon(Icons.tune_rounded),
              onPressed: () async {
                PopupMenuItem<TrackFilter> item(TrackFilter value, String label) =>
                    checkedItem(value, label, key: Key('filter-${value.name}'), selected: filter == value);
                final value = await showMenuUnder<TrackFilter>(context, [
                  item(TrackFilter.all, tx.todas),
                  item(TrackFilter.recent, tx.filtroRecientes),
                  item(TrackFilter.liked, tx.meGusta2),
                  if (downloadable) ...[
                    item(TrackFilter.downloaded, tx.descargadas),
                    item(TrackFilter.missing, tx.sinDescargar),
                  ],
                  if (failed > 0) item(TrackFilter.failed, '${tx.conError2} ($failed)'),
                ]);
                if (value != null) _setView(filter: value);
              },
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
    ),
  );

  static String sortLabel(String sort) => switch (sort) {
    'recent' => tx.ordenMasRecientes,
    'title' => tx.titulo,
    'artist' => tx.artista,
    'duration' => tx.duracion,
    _ => tx.ordenDeLaPlaylist,
  };

  Widget _chips(TrackFilter filter, String sort, {required bool downloadable, required bool hasLiked}) {
    Widget chip(String key, String label, bool selected, VoidCallback onTap, {IconData? icon}) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        key: Key('chip-$key'),
        avatar: icon == null ? null : Icon(icon, size: 18, color: selected ? null : KijiColors.cyan),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        shape: const StadiumBorder(),
        onSelected: (_) => onTap(),
      ),
    );
    final plain = !_artists && _artist == null;
    return SizedBox(
      height: 52,
      // Pocos: todos montados, también para lectores de pantalla.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            chip('all', tx.todas, plain && filter == TrackFilter.all, () => _setView(filter: TrackFilter.all)),
            chip(
              'recent',
              tx.filtroRecientes,
              plain && filter == TrackFilter.recent,
              () => _setView(filter: TrackFilter.recent),
            ),
            if (downloadable)
              chip(
                'downloaded',
                tx.descargadas,
                plain && filter == TrackFilter.downloaded,
                () => _setView(filter: TrackFilter.downloaded),
                icon: Icons.download_done_rounded,
              ),
            // Los del menú de filtros que no tienen chip fijo: se ve cuál está puesto y se quita ahí mismo.
            if (plain && (filter == TrackFilter.missing || filter == TrackFilter.failed || filter == TrackFilter.liked))
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InputChip(
                  key: const Key('chip-extra'),
                  selected: true,
                  showCheckmark: false,
                  shape: const StadiumBorder(),
                  label: Text(switch (filter) {
                    TrackFilter.missing => tx.sinDescargar,
                    TrackFilter.failed => tx.conError2,
                    _ => tx.meGusta2,
                  }),
                  deleteButtonTooltipMessage: tx.quitarFiltro,
                  onDeleted: () => _setView(filter: TrackFilter.all),
                  onPressed: () => _setView(filter: TrackFilter.all),
                ),
              ),
            if (_artist case final artist?)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InputChip(
                  key: const Key('chip-artist'),
                  selected: true,
                  showCheckmark: false,
                  shape: const StadiumBorder(),
                  label: Text(artist),
                  deleteButtonTooltipMessage: tx.quitarFiltro,
                  onDeleted: () => _setView(filter: TrackFilter.all),
                  onPressed: () => _setView(filter: TrackFilter.all, artists: true),
                ),
              )
            else
              chip('artists', tx.artistas, _artists, () => _setView(filter: TrackFilter.all, artists: true)), // l10n-ignore
            Align(
              child: MenuChip<String>(
                key: const Key('collection-sort'),
                label: sortLabel(sort),
                tooltip: tx.ordenar,
                selected: sort,
                items: () => [
                  for (final value in PlaylistLook.sorts)
                    checkedItem(value, sortLabel(value), key: Key('sort-$value'), selected: value == sort),
                ],
                onSelected: (value) {
                  _selection.clear();
                  setState(() {
                    _reordering = false;
                    _artists = false;
                  });
                  ref.read(playlistLooksProvider.notifier).update(widget.id, (l) => l.copyWith(sort: value));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reorderBanner() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 16, 6),
    child: Row(
      children: [
        Expanded(
          child: Text(tx.reordenarNota, style: TextStyle(color: KijiColors.muted)),
        ),
        const SizedBox(width: 12),
        FilledButton(
          key: const Key('reorder-done'),
          onPressed: () => setState(() => _reordering = false),
          child: Text(tx.listo),
        ),
      ],
    ),
  );

  Widget _artistsSliver(List<int> arranged) {
    final groups = artistsOf([for (final i in arranged) widget.tracks[i]]);
    return _panel(
      SliverList.builder(
        itemCount: groups.length,
        itemBuilder: (context, i) {
          final (name, list) = groups[i];
          return Material(
            type: MaterialType.transparency,
            child: ListTile(
              key: Key('artist-$name'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KijiRadii.tile)),
              leading: TrackArtwork(track: list.first, size: 48, radius: 24, showDownloadState: false),
              title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(tx.nCanciones(list.length), style: TextStyle(color: KijiColors.muted)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _setView(artist: name),
            ),
          );
        },
      ),
    );
  }
}

/// Una canción de la lista. La que suena, resaltada y con las barras; el corazón solo si te gusta; la descarga es un check
/// en la portada, y todo lo demás está en «…».
class _TrackRow extends StatelessWidget {
  const _TrackRow({
    super.key,
    required this.track,
    required this.number,
    required this.columns,
    required this.current,
    required this.playing,
    required this.liked,
    required this.error,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onMore,
    required this.onLike,
    required this.onWhyFailed,
    required this.reorderIndex,
    required this.onRemove,
    required this.removeTooltip,
  });

  final Track track;

  /// Su lugar de verdad en la lista (solo en pantallas anchas).
  final int? number;
  final bool columns;
  final bool current;
  final bool playing;
  final bool liked;
  final Widget? error;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onMore;
  final VoidCallback onLike;
  final VoidCallback? onWhyFailed;
  final int? reorderIndex;
  final VoidCallback? onRemove;
  final String? removeTooltip;

  static const columnsTrailing = 90.0;
  static const numberWidth = 44.0;

  @override
  Widget build(BuildContext context) {
    final artSize = columns ? 40.0 : 48.0;
    final duration = track.durationMs <= 0 ? null : formatDuration(Duration(milliseconds: track.durationMs));
    final title = TrackTitleText(
      track,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontWeight: FontWeight.w600, color: KijiColors.text),
    );
    Widget button(IconData icon, String tooltip, VoidCallback onPressed, {Color? color, Key? key}) => IconButton(
      key: key,
      tooltip: tooltip,
      icon: Icon(icon),
      iconSize: 22,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 42, height: 48),
      color: color ?? KijiColors.muted,
      onPressed: onPressed,
    );
    final artwork = Stack(
      alignment: Alignment.center,
      children: [
        TrackArtwork(track: track, size: artSize, radius: 8),
        if (current && number == null)
          Container(
            width: artSize,
            height: artSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // Sobre la portada, sea cual sea: siempre oscuro, con las barras claras.
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(KijiLook.cover(8)),
            ),
            child: PlayingBars(playing: playing, size: 20, color: Colors.white),
          ),
      ],
    );
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: !current
            ? const BoxDecoration()
            : BoxDecoration(
                borderRadius: BorderRadius.circular(KijiRadii.tile),
                border: Border.all(color: KijiColors.cyan.withValues(alpha: 0.35)),
                gradient: LinearGradient(
                  colors: [KijiColors.cyan.withValues(alpha: 0.24), KijiColors.cyan.withValues(alpha: 0.07)],
                ),
              ),
        child: GestureDetector(
          // Solo para el clic derecho: si no, los lectores de pantalla leen una fila vacía de más.
          excludeFromSemantics: true,
          onSecondaryTap: onMore,
          child: ListTile(
            selected: selected,
            selectedTileColor: KijiSelected.tile,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KijiRadii.tile)),
            contentPadding: const EdgeInsets.only(left: 10, right: 4),
            horizontalTitleGap: 12,
            dense: columns,
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selecting) ...[SelectionCheck(selected: selected), const SizedBox(width: 10)],
                if (number != null)
                  SizedBox(
                    width: numberWidth,
                    child: current
                        ? Align(
                            alignment: Alignment.centerLeft,
                            child: PlayingBars(playing: playing),
                          )
                        : Text('$number', style: KijiText.mono(size: 12)),
                  ),
                artwork,
              ],
            ),
            title: columns ? TrackColumnsRow(track: track, note: error) : title,
            subtitle: columns
                ? null
                : error ??
                      TrackArtistText(
                        track,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: KijiColors.muted),
                      ),
            onTap: reorderIndex != null ? null : onTap,
            onLongPress: reorderIndex != null ? null : onLongPress,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (reorderIndex case final index?) ...[
                  if (onRemove != null) button(Icons.close_rounded, removeTooltip ?? tx.quitar, onRemove!),
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Icon(Icons.drag_handle_rounded, semanticLabel: tx.arrastrarParaMover),
                    ),
                  ),
                ] else ...[
                  if (onWhyFailed != null)
                    button(
                      Icons.warning_amber_rounded,
                      tx.porQueNoSeDescargo,
                      onWhyFailed!,
                      color: downloadWarningColor,
                    ),
                  if (liked)
                    button(Icons.favorite_rounded, tx.quitarDeMeGusta, onLike, color: KijiColors.heart)
                  else if (columns)
                    // Su lugar, para que las columnas queden derechas; en la PC sobra espacio para el botón.
                    button(Icons.favorite_border_rounded, tx.agregarAMeGusta, onLike),
                  if (!columns && duration != null && !selecting)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(duration, style: KijiText.mono(size: 12)),
                    ),
                  button(Icons.more_horiz_rounded, tx.opcionesDe(track.title), onMore),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
