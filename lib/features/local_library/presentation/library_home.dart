import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/track.dart';
import '../../../providers/downloads_provider.dart';
import '../../../providers/local_library_provider.dart';
import '../../../providers/playback_provider.dart';
import '../../../providers/shell_provider.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/album_cover.dart';
import '../../../widgets/list_search_field.dart';
import '../../../widgets/menu_chip.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../../widgets/nocturne/kiji_sheet.dart';
import '../../../widgets/scroll_to_top_on_reselect.dart';
import '../../customize/presentation/track_text.dart';
import '../../moments/presentation/moments_screen.dart';
import '../../playlists/domain/library_playlists.dart';
import '../../playlists/domain/playlist.dart';
import '../../playlists/domain/smart_lists.dart';
import '../../playlists/playlists_provider.dart';
import '../../playlists/presentation/playlist_screens.dart';
import '../../selection/track_selection.dart';
import '../../settings/data/settings_store.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/domain/setting_search.dart' show normalizeForSearch;
import '../../account/presentation/account_screens.dart' show SessionExpiredBanner, YtConnectCard;
import 'library_playlists.dart';
import 'library_shelves.dart';
import 'local_library_screen.dart';

import '../../remote/presentation/free_music_screen.dart';
import '../../remote/presentation/servers_screen.dart';
import 'package:kiji_player/l10n/l10n.dart';

/// Cuántas playlists hacen falta para sugerir (una sola vez) la Estantería.
const shelvesSuggestedFrom = 12;

/// Biblioteca (1.0): los accesos, tus playlists (las de Kiji y las de YouTube Music, juntas) y todo lo demás en «…». Se ve
/// como «Carrusel y lista» o como «Estantería»; lo elige el usuario con el botón de vista y nunca cambia solo.
class LibraryHome extends ConsumerStatefulWidget {
  const LibraryHome({super.key});

  @override
  ConsumerState<LibraryHome> createState() => _LibraryHomeState();
}

class _LibraryHomeState extends ConsumerState<LibraryHome> {
  String _query = '';
  bool _searching = false;

  /// La sugerencia de la Estantería se muestra en esta visita (y ya no vuelve).
  bool _suggesting = false;
  final _selection = TrackSelection();

  @override
  void initState() {
    super.initState();
    _selection.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _selection
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  /// Descargadas y, con la música del dispositivo, las locales.
  List<Track> _allSongs() {
    final downloaded = ref.watch(downloadsProvider.select((d) => d.completed)).values.toList()
      ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return [for (final d in downloaded) d.toTrack(), ...?ref.watch(localTracksProvider).valueOrNull];
  }

  void _closeSearch() {
    _selection.clear();
    setState(() {
      _searching = false;
      _query = '';
    });
  }

  void _setStyle(String style) {
    setState(() => _suggesting = false);
    ref.read(settingsProvider.notifier).update((s) => s.copyWith(libraryStyle: style, shelvesSuggested: true));
  }

  Future<void> _create() async {
    final name = await promptPlaylistName(context);
    if (name != null) ref.read(playlistsProvider.notifier).create(name);
  }

  Widget get _searchButton => IconButton(
    key: const Key('library-search'),
    tooltip: tx.buscarEnTuBiblioteca,
    icon: const Icon(Icons.search_rounded),
    onPressed: () => setState(() => _searching = true),
  );

  Widget _viewButton(String style) => Builder(
    builder: (context) => IconButton(
      key: const Key('library-view'),
      tooltip: tx.comoSeVeLaBiblioteca,
      icon: Icon(style == 'shelves' ? Icons.shelves : Icons.format_list_bulleted_rounded),
      onPressed: () async {
        final chosen = await showMenuUnder<String>(context, [
          checkedItem(
            'carousel', // l10n-ignore
            tx.vistaCarrusel,
            key: const Key('library-view-carousel'),
            icon: Icons.view_carousel_outlined,
            selected: style == 'carousel',
          ),
          checkedItem(
            'shelves', // l10n-ignore
            tx.vistaEstanteria,
            key: const Key('library-view-shelves'),
            icon: Icons.shelves,
            selected: style == 'shelves',
          ),
        ], selected: style);
        if (chosen != null && chosen != style && mounted) _setStyle(chosen);
      },
    ),
  );

  Widget _newButton() => TextButton.icon(
    key: const Key('library-new-playlist'),
    onPressed: _create,
    icon: const Icon(Icons.add_rounded),
    label: Text(tx.nueva),
  );

  LibraryShortcuts _shortcuts(AppSettings settings) {
    final phone = settings.showsPhoneMusic;
    final tab = phone ? LibraryTab.artists : LibraryTab.songs;
    return LibraryShortcuts(
      shortcuts: [
        (
          id: 'liked', // l10n-ignore
          icon: Icons.favorite_border_rounded,
          label: tx.meGusta2,
          onTap: () => SmartListScreen.open(context, SmartList.liked),
        ),
        (
          id: 'moments', // l10n-ignore
          icon: Icons.graphic_eq_rounded,
          label: tx.momentos2,
          onTap: () => MomentsScreen.open(context),
        ),
        (
          id: 'downloads', // l10n-ignore
          icon: Icons.file_download_outlined,
          label: tx.descargas,
          onTap: () => LocalLibraryScreen.openSection(context, LibraryTab.downloads),
        ),
        // Los artistas salen de la música del dispositivo: sin ella, las canciones.
        (
          id: tab.name,
          icon: phone ? Icons.person_outline_rounded : Icons.music_note_rounded,
          label: tab.label,
          onTap: () => LocalLibraryScreen.openSection(context, tab),
        ),
        (
          id: 'more', // l10n-ignore
          icon: Icons.more_horiz_rounded,
          label: tx.seleccionMas,
          onTap: () => showLibraryMoreSheet(context),
        ),
      ],
    );
  }

  Widget _suggestion(int count) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Glass(
      key: const Key('shelves-suggestion'),
      blur: false,
      radius: KijiRadii.card,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shelves, color: KijiColors.cyan),
              const SizedBox(width: 10),
              Expanded(child: Text(tx.probarEstanteria, style: KijiText.title(size: 17))),
            ],
          ),
          const SizedBox(height: 6),
          Text(tx.probarEstanteriaNota(count), style: TextStyle(color: KijiColors.muted)),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 8,
              children: [
                TextButton(
                  key: const Key('shelves-later'),
                  onPressed: () => setState(() => _suggesting = false),
                  child: Text(tx.ahoraNo),
                ),
                FilledButton(
                  key: const Key('shelves-try'),
                  onPressed: () => _setStyle('shelves'),
                  child: Text(tx.probar),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _carousel(AppSettings settings, List<Playlist> all) => [
    SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LibraryHeading(tx.tusPlaylistsTitulo, actions: [const YtSyncButton(), _newButton()]),
          if (all.isNotEmpty)
            PlaylistCarousel(
              playlists: all.take(12).toList(),
              downloaded: (pl) => playlistDownloaded(pl, ref.read(downloadsProvider).completed.containsKey),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
    PlaylistListSliver(search: _searchButton, view: _viewButton(settings.libraryStyle)),
  ];

  List<Widget> _shelves(List<Playlist> all) {
    final mine = [for (final pl in all) if (pl.yt == null) pl];
    final youtube = [for (final pl in all) if (pl.yt != null) pl];
    // Si todas vienen de YouTube Music, un solo estante: «Todavía no tienes playlists» encima de ellas confundía.
    final onlyYoutube = mine.isEmpty && youtube.isNotEmpty;
    void open(PlaylistFilter filter) => AllPlaylistsScreen.open(context, filter);
    return [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Con pocas, sería el mismo estante dos veces.
            if (all.length > 4) ...[
              LibraryHeading(tx.playlistsRecientes, onOpen: () => open(PlaylistFilter.all)),
              PlaylistShelf(id: 'recent', playlists: all.take(10).toList()), // l10n-ignore
              const SizedBox(height: 10),
            ],
            LibraryHeading(
              tx.tusPlaylistsTitulo,
              onOpen: all.isEmpty ? null : () => open(onlyYoutube ? PlaylistFilter.all : PlaylistFilter.mine),
              actions: [if (onlyYoutube) const YtSyncButton(), _newButton()],
            ),
            if (onlyYoutube) ...[
              PlaylistShelf(id: 'youtube', playlists: youtube.take(20).toList(), turn: 1), // l10n-ignore
              const YtAccountRows(),
            ] else if (mine.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(tx.todaviaSinPlaylists, style: TextStyle(color: KijiColors.muted)),
              )
            else
              PlaylistShelf(id: 'mine', playlists: mine.take(20).toList(), turn: 3), // l10n-ignore
            if (!onlyYoutube && (youtube.isNotEmpty || watchYtSyncOn(ref))) ...[
              const SizedBox(height: 10),
              LibraryHeading(
                tx.playlistsDeYoutubeMusic,
                youtube: true,
                onOpen: youtube.isEmpty ? null : () => open(PlaylistFilter.youtube),
                actions: const [YtSyncButton()],
              ),
              if (youtube.isNotEmpty)
                PlaylistShelf(id: 'youtube', playlists: youtube.take(20).toList(), turn: 1), // l10n-ignore
              const YtAccountRows(),
            ],
            const SizedBox(height: 18),
          ],
        ),
      ),
    ];
  }

  Widget _results() {
    final songs = _allSongs();
    final results = [
      for (final t in songs)
        if (trackMatches(t, _query)) t,
    ];
    final playlists = [
      for (final p in watchLibraryPlaylists(ref))
        if (normalizeForSearch(p.name).contains(_query)) p,
    ];
    if (results.isEmpty && playlists.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            tx.nadaEnTuBiblioteca,
            textAlign: TextAlign.center,
            style: TextStyle(color: KijiColors.muted),
          ),
        ),
      );
    }
    return SliverList.builder(
      itemCount: playlists.length + results.length,
      itemBuilder: (context, i) {
        if (i < playlists.length) return PlaylistRow(playlist: playlists[i]);
        final at = i - playlists.length;
        final t = results[at];
        return _ResultTile(
          track: t,
          selecting: _selection.active,
          selected: _selection.contains(t.id),
          onTap: () => _selection.active
              ? _selection.toggle(t.id, t)
              : ref.read(playbackProvider.notifier).playQueue(results, startIndex: at),
          onLongPress: () => _selection.toggle(t.id, t),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final showPlaylists = settings.libraryEntries.contains('playlists');
    final all = watchLibraryPlaylists(ref);
    final shelves = settings.libraryStyle == 'shelves';
    if (!_suggesting && !shelves && showPlaylists && !settings.shelvesSuggested && all.length >= shelvesSuggestedFrom) {
      _suggesting = true;
      // Se anota al mostrarla: si no la contesta, tampoco vuelve.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(settingsProvider.notifier).update((s) => s.copyWith(shelvesSuggested: true));
      });
    }

    final title = Row(
      children: [
        Expanded(child: Text(tx.navLibrary, style: KijiText.title(size: 28))),
        if (shelves || !showPlaylists) _searchButton,
        if (shelves && showPlaylists) _viewButton(settings.libraryStyle),
      ],
    );
    final searchField = Row(
      children: [
        IconButton(
          key: const Key('library-search-close'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _closeSearch,
        ),
        Expanded(
          child: ListSearchField(
            autofocus: true,
            hint: tx.buscarEnTuBiblioteca,
            onChanged: (q) => setState(() => _query = q),
          ),
        ),
      ],
    );

    final list = ScrollToTopOnReselect(
      tab: ShellTab.library,
      builder: (context, controller) => CustomScrollView(
        controller: controller,
        slivers: [
          SliverPadding(
            padding: _searching ? const EdgeInsets.fromLTRB(4, 12, 16, 8) : const EdgeInsets.fromLTRB(16, 12, 8, 10),
            sliver: SliverToBoxAdapter(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: _searching ? searchField : title,
              ),
            ),
          ),
          if (_searching && _query.isNotEmpty)
            _results()
          else if (_searching)
            const PlaylistListSliver()
          else ...[
            if (!shelves || !showPlaylists) SliverToBoxAdapter(child: _shortcuts(settings)),
            if (settings.phoneMusic == 'ask')
              const SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(child: PhoneMusicQuestion()),
              ),
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(child: SessionExpiredBanner()),
            ),
            if (_suggesting && !shelves) SliverToBoxAdapter(child: _suggestion(all.length)),
            if (showPlaylists) ...[
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              ...shelves ? _shelves(all) : _carousel(settings, all),
              if (shelves) SliverToBoxAdapter(child: _shortcuts(settings)),
            ],
            // «Conecta tu YouTube Music (opcional)», al final: no tapa lo de arriba.
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(child: YtConnectCard()),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 180)),
        ],
      ),
    );

    // «Atrás» cierra la búsqueda antes de salir.
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (popped, _) {
        // Con canciones elegidas, primero se quita la selección (SelectionBar).
        if (!popped && _searching && !_selection.active) _closeSearch();
      },
      child: Stack(
        children: [
          list,
          if (_selection.active)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: SelectionBar(
                  selection: _selection,
                  all: {
                    for (final t in _allSongs())
                      if (trackMatches(t, _query)) t.id: t,
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// «…»: el resto de la Biblioteca (canciones, álbumes, carpetas, listas inteligentes, servidores…).
Future<void> showLibraryMoreSheet(BuildContext context) => showKijiSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (sheet) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(tx.navLibrary, style: KijiText.title(size: 20))),
            IconButton(
              key: const Key('library-choose-entries'),
              tooltip: tx.queVerEnLaBiblioteca,
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => showLibraryEntriesSheet(sheet),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const _MusicCard(),
      ],
    ),
  ),
);

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.track,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final Track track;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('library-result-${track.id}'),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    leading: selecting ? SelectionCheck(selected: selected) : TrackArtwork(track: track, size: 48, radius: 8),
    title: TrackTitleText(track, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: TrackArtistText(
      track,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: KijiColors.muted),
    ),
    onTap: onTap,
    onLongPress: onLongPress,
  );
}

/// Las entradas de «Tu música», cada una abre su pantalla.
class _MusicCard extends ConsumerWidget {
  const _MusicCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final songCount =
        ref.watch(downloadsProvider.select((d) => d.completed.length)) +
        (ref.watch(localTracksProvider).valueOrNull?.length ?? 0);
    final entries = settings.libraryEntries;
    final phone = settings.showsPhoneMusic;
    final downloads = ref.watch(downloadsProvider.select((d) => d.completed.length));
    Widget entry(LibraryTab tab, IconData icon, [String? subtitle]) => ListTile(
      key: Key('library-entry-${tab.name}'),
      leading: Icon(icon, color: KijiColors.cyan),
      title: Text(tab.label),
      subtitle: subtitle == null ? null : Text(subtitle, style: TextStyle(color: KijiColors.muted)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => LocalLibraryScreen.openSection(context, tab),
    );
    final tiles = [
      if (entries.contains('songs')) entry(LibraryTab.songs, Icons.music_note_rounded, tx.nCanciones(songCount)),
      if (entries.contains('downloads'))
        entry(LibraryTab.downloads, Icons.download_done_rounded, '${tx.nCanciones(downloads)} · ${tx.sinInternet}'),
      // Artistas, Álbumes y Carpetas salen de la música del dispositivo.
      if (phone && entries.contains('artists')) entry(LibraryTab.artists, Icons.person_outline_rounded),
      if (phone && entries.contains('albums')) entry(LibraryTab.albums, Icons.album_outlined),
      if (phone && entries.contains('folders')) entry(LibraryTab.folders, Icons.folder_outlined),
      // Las listas inteligentes (Más escuchadas, Recientes…), juntas en su pantalla.
      ListTile(
        key: const Key('library-entry-smart'),
        leading: Icon(Icons.auto_awesome_rounded, color: KijiColors.cyan),
        title: Text(tx.listasInteligentes),
        subtitle: Text(tx.calculadasEnTuTelefono, style: TextStyle(color: KijiColors.muted)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => SmartListsScreen.open(context),
      ),
      // Fuera del dispositivo: discos libres del Internet Archive y los servidores propios.
      ListTile(
        key: const Key('library-entry-free-music'),
        leading: Icon(Icons.library_music_outlined, color: KijiColors.cyan),
        title: Text(tx.musicaLibreFlac),
        subtitle: Text(tx.musicaLibreSubtitulo, style: TextStyle(color: KijiColors.muted)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => FreeMusicScreen.open(context),
      ),
      ListTile(
        key: const Key('library-entry-servers'),
        leading: Icon(Icons.dns_outlined, color: KijiColors.cyan),
        title: Text(tx.servidoresYCarpetasEnRed),
        subtitle: Text(tx.servidoresSubtitulo, style: TextStyle(color: KijiColors.muted)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => ServersScreen.open(context),
      ),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();
    return Glass(
      blur: false,
      radius: KijiRadii.tile,
      child: Material(
        type: MaterialType.transparency,
        child: Column(children: tiles),
      ),
    );
  }
}

/// La primera vez: ¿mostrar la música del dispositivo? (también en Configuración).
class PhoneMusicQuestion extends ConsumerWidget {
  const PhoneMusicQuestion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> choose(String value) async {
      // La tarjeta se va al elegir: lo de Riverpod se toma antes (su `ref` deja de servir).
      final container = ProviderScope.containerOf(context, listen: false);
      await container.read(settingsProvider.notifier).update((s) => s.copyWith(phoneMusic: value));
      if (value != 'on') return;
      // «Sí»: el permiso se pide ahora (en Android; en la PC se elige la carpeta al abrir Canciones).
      final source = container.read(localLibrarySourceProvider);
      if (!source.usesFolders && !await source.hasAccess()) await source.requestAccess();
      container.invalidate(localTracksProvider);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Glass(
        key: const Key('phone-music-question'),
        blur: false,
        radius: KijiRadii.tile,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx.musicaDelDispositivoPregunta, style: KijiText.title(size: 17)),
              const SizedBox(height: 6),
              Text(tx.musicaDelDispositivoPreguntaNota, style: TextStyle(color: KijiColors.muted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.end,
                children: [
                  TextButton(
                    key: const Key('phone-music-no'),
                    onPressed: () => choose('off'),
                    child: Text(tx.noSoloKiji),
                  ),
                  FilledButton(
                    key: const Key('phone-music-yes'),
                    onPressed: () => choose('on'),
                    child: Text(tx.siMostrarla),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Qué ver en la Biblioteca»: un interruptor por entrada.
Future<void> showLibraryEntriesSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const _EntriesSheet(),
);

class _EntriesSheet extends ConsumerWidget {
  const _EntriesSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    String label(String name) => switch (name) {
      'playlists' => tx.playlists, // l10n-ignore
      'songs' => tx.canciones, // l10n-ignore
      'downloads' => tx.descargadas,
      'artists' => tx.artistas, // l10n-ignore
      'albums' => tx.albumes,
      _ => tx.carpetas,
    };
    const local = {'artists', 'albums', 'folders'}; // l10n-ignore
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(tx.queVerEnLaBiblioteca, style: KijiText.title(size: 20)),
              subtitle: Text(tx.queVerEnLaBibliotecaNota),
            ),
            SwitchListTile(
              key: const Key('entries-phone-music'),
              title: Text(tx.musicaDelDispositivo),
              subtitle: Text(tx.musicaDelDispositivoNota),
              value: settings.showsPhoneMusic,
              onChanged: (on) => notifier.update((s) => s.copyWith(phoneMusic: on ? 'on' : 'off')),
            ),
            const Divider(),
            for (final name in AppSettings.libraryEntryNames)
              SwitchListTile(
                key: Key('entries-$name'),
                title: Text(label(name)),
                subtitle: local.contains(name) && !settings.showsPhoneMusic
                    ? Text(tx.necesitaMusicaDelDispositivo)
                    : null,
                value: settings.libraryEntries.contains(name),
                onChanged: local.contains(name) && !settings.showsPhoneMusic
                    ? null
                    : (on) => notifier.update(
                        (s) => s.copyWith(
                          libraryEntries: [
                            for (final n in AppSettings.libraryEntryNames)
                              if (n == name ? on : s.libraryEntries.contains(n)) n,
                          ],
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
