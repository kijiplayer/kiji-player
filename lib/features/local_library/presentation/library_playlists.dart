import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/track.dart';
import '../../../providers/downloads_provider.dart';
import '../../../store_flavor.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/bar_title.dart';
import '../../../widgets/menu_chip.dart';
import '../../../widgets/side_scroller.dart';
import '../../account/data/account_store.dart';
import '../../account/data/yt_sync.dart';
import '../../account/presentation/account_screens.dart' show syncWithYouTube;
import '../../customize/presentation/customize_sheets.dart' show PlaylistCover;
import '../../playlists/data/playlist_looks.dart';
import '../../playlists/domain/library_playlists.dart';
import '../../playlists/domain/playlist.dart';
import '../../playlists/playlists_provider.dart';
import '../../playlists/presentation/playlist_screens.dart';
import '../../settings/data/settings_store.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/local_groups.dart' show LocalGroup;
import 'library_shelves.dart';
import 'local_group_screen.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Las playlists de la Biblioteca con [filter] y [sort], juntas y sin repetidas.
List<Playlist> watchLibraryPlaylists(
  WidgetRef ref, {
  PlaylistFilter filter = PlaylistFilter.all,
  String sort = 'recent', // l10n-ignore
}) => arrangePlaylists(
  ref.watch(playlistsProvider),
  sort: sort,
  filter: filter,
  opened: {
    for (final e in ref.watch(playlistLooksProvider).entries)
      if (e.value.openedAt != null) e.key: e.value.openedAt!,
  },
  downloaded: ref.watch(downloadsProvider.select((d) => d.completed)).containsKey,
);

/// ¿Hay una cuenta con la sincronización prendida? (y no es la versión de la tienda).
bool watchYtSyncOn(WidgetRef ref) =>
    !isPlayStore && ref.watch(accountProvider) != null && ref.watch(settingsProvider.select((s) => s.ytSync));

/// «Sincronizar» con YouTube Music.
class YtSyncButton extends ConsumerWidget {
  const YtSyncButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!watchYtSyncOn(ref)) return const SizedBox.shrink();
    final syncing = ref.watch(ytSyncProvider.select((s) => s.syncing));
    return IconButton(
      key: const Key('yt-sync-now'),
      tooltip: tx.sincronizar,
      onPressed: syncing ? null : () => syncWithYouTube(context, ref),
      icon: syncing
          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.sync_rounded),
    );
  }
}

/// Lo de la cuenta que no es una playlist: «Me gusta de YouTube» y lo agregado a su biblioteca.
class YtAccountRows extends ConsumerWidget {
  const YtAccountRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!watchYtSyncOn(ref)) return const SizedBox.shrink();
    final sync = ref.watch(ytSyncProvider);
    Widget row(String id, IconData icon, String name, List<Track> tracks) => ListTile(
      key: Key('yt-sync-$id'),
      leading: SizedBox.square(dimension: 56, child: Icon(icon, color: KijiColors.cyan)),
      title: Text(name),
      subtitle: Text(
        '${tx.nCanciones(tracks.length)} · ${tx.youtubeMusicNombre}',
        style: TextStyle(color: KijiColors.muted),
      ),
      onTap: () => LocalGroupScreen.open(
        context,
        LocalGroup(key: 'yt:$id', name: name, tracks: tracks),
        LocalGroupKind.playlist,
      ),
    );
    return Column(
      children: [
        if (sync.liked.isNotEmpty) row('liked', Icons.thumb_up_alt_outlined, tx.meGustaDeYoutube, sync.liked),
        if (sync.recent.isNotEmpty)
          row('recent', Icons.library_add_check_outlined, tx.agregadasATuBiblioteca, sync.recent),
      ],
    );
  }
}

/// Una playlist en la lista: portada, nombre, de dónde es, si está descargada y «⋮».
class PlaylistRow extends ConsumerWidget {
  const PlaylistRow({super.key, required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloaded = ref.watch(downloadsProvider.select((d) => playlistDownloaded(playlist, d.completed.containsKey)));
    return ListTile(
      key: Key('playlist-${playlist.id}'),
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: PlaylistCover(playlist: playlist, size: 56, radius: KijiLook.cover(12)),
      title: Row(
        children: [
          if (playlist.pinned) ...[
            Icon(Icons.push_pin_rounded, size: 14, color: KijiColors.cyan, semanticLabel: tx.fijada),
            const SizedBox(width: 4),
          ],
          Expanded(child: Text(playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ],
      ),
      subtitle: Text(
        [tx.nCanciones(playlist.tracks.length), if (playlist.yt != null) tx.youtubeMusicNombre].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: KijiColors.muted),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (downloaded)
            Icon(Icons.check_circle_rounded, size: 22, color: KijiColors.cyan, semanticLabel: tx.descargada),
          IconButton(
            key: Key('playlist-more-${playlist.id}'),
            tooltip: tx.masOpciones,
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () => openPlaylistMenu(context, ref, playlist),
          ),
        ],
      ),
      onTap: () => PlaylistScreen.open(context, playlist.id),
      onLongPress: () => openPlaylistMenu(context, ref, playlist),
    );
  }
}

/// «Todas las playlists (N)»: el orden, los filtros y la lista (en dos columnas si hay lugar).
class PlaylistListSliver extends ConsumerStatefulWidget {
  const PlaylistListSliver({super.key, this.filter = PlaylistFilter.all, this.search, this.view});

  /// Con cuál empieza.
  final PlaylistFilter filter;

  /// Los botones de buscar y de vista, a los lados del de filtrar.
  final Widget? search;
  final Widget? view;

  @override
  ConsumerState<PlaylistListSliver> createState() => _PlaylistListSliverState();
}

class _PlaylistListSliverState extends ConsumerState<PlaylistListSliver> {
  late PlaylistFilter _filter = widget.filter;
  final _chipScroll = ScrollController();

  @override
  void dispose() {
    _chipScroll.dispose();
    super.dispose();
  }

  String _label(PlaylistFilter filter) => switch (filter) {
    PlaylistFilter.all => tx.todas,
    PlaylistFilter.mine => tx.filtroMias,
    PlaylistFilter.youtube => tx.youtubeMusicNombre,
    PlaylistFilter.downloaded => tx.descargadas,
    PlaylistFilter.pinned => tx.filtroFijadas,
  };

  String _sortLabel(String sort) => switch (sort) {
    'name' => tx.nombre,
    'count' => tx.ordenCantidadDeCanciones,
    _ => tx.recientesTitulo,
  };

  void _show(PlaylistFilter filter) => setState(() => _filter = filter);

  Widget _chips(String sort) => SizedBox(
    height: 52,
    child: SideScroller(
      child: SingleChildScrollView(
        controller: _chipScroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            MenuChip<String>(
              key: const Key('playlists-sort'),
              label: _sortLabel(sort),
              tooltip: tx.ordenar,
              selected: sort,
              items: () => [
                for (final value in AppSettings.playlistsSorts)
                  checkedItem(
                    value,
                    _sortLabel(value),
                    key: Key('playlists-sort-$value'),
                    selected: value == sort,
                  ),
              ],
              onSelected: (value) =>
                  ref.read(settingsProvider.notifier).update((s) => s.copyWith(playlistsSort: value)),
            ),
            // «Fijadas» no tiene chip fijo: se ve, primero, cuando está puesto desde el botón de filtrar.
            for (final filter in [
              if (_filter == PlaylistFilter.pinned) PlaylistFilter.pinned,
              ...PlaylistFilter.values.where((f) => f != PlaylistFilter.pinned),
            ])
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ChoiceChip(
                  key: Key('playlists-filter-${filter.name}'),
                  label: Text(filter == PlaylistFilter.youtube ? tx.filtroYt : _label(filter)),
                  tooltip: filter == PlaylistFilter.youtube ? tx.youtubeMusicNombre : null,
                  selected: _filter == filter,
                  showCheckmark: false,
                  shape: const StadiumBorder(),
                  onSelected: (_) => _show(_filter == filter ? PlaylistFilter.all : filter),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final sort = ref.watch(settingsProvider.select((s) => s.playlistsSort));
    final playlists = watchLibraryPlaylists(ref, filter: _filter, sort: sort);
    final empty = ref.watch(playlistsProvider.select((p) => p.isEmpty));
    final scale = MediaQuery.textScalerOf(context).scale(15) / 15;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              LibraryHeading(
                tx.todasLasPlaylists,
                count: playlists.length,
                actions: [
                  ?widget.search,
                  Builder(
                    builder: (context) => IconButton(
                      key: const Key('playlists-filter'),
                      tooltip: tx.filtrarPlaylists,
                      isSelected: _filter != PlaylistFilter.all,
                      selectedIcon: Icon(Icons.filter_alt_rounded, color: KijiColors.cyan),
                      icon: const Icon(Icons.filter_alt_outlined),
                      onPressed: () async {
                        final chosen = await showMenuUnder<PlaylistFilter>(context, [
                          for (final filter in PlaylistFilter.values)
                            checkedItem(
                              filter,
                              _label(filter),
                              key: Key('filter-menu-${filter.name}'),
                              selected: filter == _filter,
                            ),
                        ], selected: _filter);
                        if (chosen == null || !mounted) return;
                        if (_chipScroll.hasClients) _chipScroll.jumpTo(0);
                        _show(chosen);
                      },
                    ),
                  ),
                  ?widget.view,
                ],
              ),
              if (!empty) _chips(sort),
              if (playlists.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    empty ? tx.todaviaSinPlaylists : tx.ningunaPlaylistConEsteFiltro,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: KijiColors.muted),
                  ),
                ),
              const SizedBox(height: 4),
            ],
          ),
        ),
        SliverLayoutBuilder(
          builder: (context, c) => SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: (c.crossAxisExtent / 420).floor().clamp(1, 4),
              mainAxisExtent: 26 + 48 * scale.clamp(1, 4).toDouble(),
            ),
            itemCount: playlists.length,
            itemBuilder: (context, i) => PlaylistRow(playlist: playlists[i]),
          ),
        ),
        if (_filter == PlaylistFilter.all || _filter == PlaylistFilter.youtube)
          const SliverToBoxAdapter(child: YtAccountRows()),
      ],
    );
  }
}

/// La lista completa que abre el «›» de un estante.
class AllPlaylistsScreen extends StatelessWidget {
  const AllPlaylistsScreen({super.key, required this.filter});

  final PlaylistFilter filter;

  static Future<void> open(BuildContext context, PlaylistFilter filter) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AllPlaylistsScreen(filter: filter)));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: BarTitle(tx.playlists)),
    body: CustomScrollView(
      slivers: [
        PlaylistListSliver(filter: filter),
        const SliverToBoxAdapter(child: SizedBox(height: 180)),
      ],
    ),
  );
}
