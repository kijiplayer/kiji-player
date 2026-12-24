// Inspirado en Echo Music (https://github.com/EchoMusicApp/Echo-Music), GPL-3.0.
// Archivos de referencia: app/src/main/kotlin/.../ui/screens/playlist/LocalPlaylistScreen.kt y
// AutoPlaylistScreen.kt.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/track.dart';
import '../../../providers/downloads_provider.dart';
import '../../../providers/local_library_provider.dart';
import '../../../providers/playback_provider.dart';
import '../../../theme/app_theme.dart' show KijiSelected;
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/album_cover.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../favorites/favorites.dart';
import '../../history/listening_history.dart';
import '../../moments/data/moments_store.dart';
import '../../moments/presentation/moments_screen.dart';
import '../../../widgets/list_search_field.dart';
import '../../selection/track_selection.dart';
import '../../account/data/account_store.dart';
import '../../account/presentation/account_screens.dart'
    show SessionExpiredBanner, YtConnectCard, syncOneYouTubePlaylist, syncWithYouTube;
import '../../account/data/yt_sync.dart';
import '../../local_library/domain/local_groups.dart' show LocalGroup;
import '../../local_library/presentation/local_group_screen.dart';
import '../../settings/data/settings_store.dart';
import '../../settings/domain/setting_search.dart';
import '../domain/smart_lists.dart';
import '../playlists_provider.dart';
import '../../customize/presentation/track_text.dart';
import '../../customize/presentation/customize_sheets.dart';
import '../domain/playlist.dart';
import 'playlist_actions.dart';
import '../../downloads/presentation/download_status.dart';

import '../../../widgets/track_columns.dart';

import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/widgets/nocturne/kiji_sheet.dart';

import '../../../store_flavor.dart';
import '../../../widgets/bar_title.dart';

/// Datos de las listas inteligentes, calculados en el teléfono.
final smartListInputsProvider = Provider<SmartListInputs>(
  (ref) => SmartListInputs(
    now: DateTime.now(),
    liked: ref.watch(favoritesProvider).values.toList(),
    history: ref.watch(listeningHistoryProvider),
    downloaded: [for (final d in ref.watch(downloadsProvider.select((d) => d.completed)).values) d.toTrack()],
    local: ref.watch(localTracksProvider).value ?? const [],
  ),
);

/// Reproduce [tracks]; con [shuffle], activa el aleatorio y empieza por una al azar.
void _play(WidgetRef ref, List<Track> tracks, {bool shuffle = false, String? from}) {
  if (tracks.isEmpty) return;
  final notifier = ref.read(playbackProvider.notifier);
  if (shuffle && !ref.read(playbackProvider).shuffleEnabled) notifier.toggleShuffle();
  notifier.playQueue(tracks, startIndex: shuffle ? Random().nextInt(tracks.length) : 0, from: from);
}

/// Pide un nombre (crear o renombrar).
Future<String?> promptPlaylistName(BuildContext context, {String initial = '', String? title}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title ?? tx.nuevaPlaylist),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: tx.nombreDeLaPlaylist),
        onSubmitted: (value) => Navigator.pop(context, value.trim().isEmpty ? null : value.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tx.cancelar)),
        FilledButton(
          onPressed: () {
            final value = controller.text.trim();
            Navigator.pop(context, value.isEmpty ? null : value);
          },
          child: Text(tx.guardar),
        ),
      ],
    ),
  );
}

/// "Agregar a playlist" (desde el menú de cualquier canción).
Future<void> showAddToPlaylistSheet(BuildContext context, WidgetRef ref, List<Track> tracks) {
  final messenger = ScaffoldMessenger.of(context);
  final notifier = ref.read(playlistsProvider.notifier);
  void done(String message) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  return showKijiSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: Consumer(
        builder: (context, ref, _) {
          final playlists = ref.watch(playlistsProvider);
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(title: Text(tx.agregarAPlaylist)),
                ListTile(
                  leading: Icon(Icons.add_rounded, color: KijiColors.cyan),
                  title: Text(tx.nuevaPlaylist),
                  onTap: () async {
                    final name = await promptPlaylistName(context);
                    if (name == null) return;
                    final created = notifier.create(name, tracks: tracks);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                    done(tx.seCreo(created.name));
                  },
                ),
                // Primero las de Kiji; las de YouTube Music (0.9), marcadas, después.
                for (final playlist in [
                  ...playlists.where((pl) => pl.yt == null),
                  ...playlists.where((pl) => pl.yt != null),
                ])
                  ListTile(
                    leading: Icon(
                      playlist.yt == null ? Icons.queue_music_rounded : Icons.sync_rounded,
                      color: KijiColors.violet,
                    ),
                    title: Text(playlist.name),
                    subtitle: Text(
                      playlist.yt == null
                          ? _count(playlist.tracks.length)
                          : '${_count(playlist.tracks.length)} · ${tx.youtubeMusicNombre}',
                    ),
                    onTap: () {
                      final added = notifier.addTracks(playlist.id, tracks);
                      Navigator.pop(sheetContext);
                      done(added == 0 ? tx.yaEstabaEn(playlist.name) : tx.seAgregoA(playlist.name));
                    },
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

String _count(int n) => tx.nCanciones(n);

/// Pestaña Playlists de la Biblioteca: listas inteligentes y tus playlists (con [grid], tus
/// playlists como tarjetas con su portada).
class PlaylistsView extends ConsumerWidget {
  const PlaylistsView({super.key, this.grid = false, this.compact = false});

  final bool grid;

  /// Biblioteca 0.9: solo tus playlists y «Me gusta» (las demás listas inteligentes tienen su
  /// propia entrada), para que lo de abajo no quede lejos.
  final bool compact;

  Widget _card(BuildContext context, Playlist playlist, double width) => SizedBox(
    width: width,
    child: InkWell(
      key: Key('playlist-card-${playlist.id}'),
      borderRadius: BorderRadius.circular(KijiLook.cover(12) + 4),
      onTap: () => PlaylistScreen.open(context, playlist.id),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlaylistCover(playlist: playlist, size: width - 8, radius: KijiLook.cover(12)),
            const SizedBox(height: 6),
            Row(
              children: [
                if (playlist.pinned) ...[
                  Icon(Icons.push_pin_rounded, size: 13, color: KijiColors.cyan, semanticLabel: tx.fijada),
                  const SizedBox(width: 3),
                ],
                Expanded(
                  child: Text(
                    playlist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KijiText.title(size: 14),
                  ),
                ),
              ],
            ),
            Text(_count(playlist.tracks.length), style: TextStyle(color: KijiColors.muted, fontSize: 12)),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(playlistsProvider);
    // «Mis playlists» (de Kiji) y, aparte, las de YouTube Music (0.9): no se mezclan.
    final playlists = [
      for (final pl in all)
        if (pl.yt == null) pl,
    ];
    final linked = [
      for (final pl in all)
        if (pl.yt != null) pl,
    ];
    final inputs = ref.watch(smartListInputsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(child: Text(tx.misPlaylists, style: KijiText.mono(size: 11))),
              TextButton.icon(
                onPressed: () async {
                  final name = await promptPlaylistName(context);
                  if (name != null) ref.read(playlistsProvider.notifier).create(name);
                },
                icon: const Icon(Icons.add_rounded),
                label: Text(tx.nueva),
              ),
            ],
          ),
        ),
        // Compacta: «Me gusta» primero, siempre a mano.
        if (compact)
          ListTile(
            key: const Key('library-liked'),
            leading: Icon(Icons.favorite_rounded, color: KijiColors.violet),
            title: Text(SmartList.liked.title),
            subtitle: Text(_count(SmartList.liked.compute(inputs).length), style: TextStyle(color: KijiColors.muted)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => SmartListScreen.open(context, SmartList.liked),
          ),
        if (playlists.isEmpty && !compact)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(tx.todaviaNoCreasteNingunaMantenPresionada, style: TextStyle(color: KijiColors.muted)),
          ),
        if (grid && playlists.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: LayoutBuilder(
              builder: (context, c) {
                // Columnas de unos 180 px (dos, como mínimo).
                final columns = max(2, (c.maxWidth / 180).floor());
                final width = (c.maxWidth - 8 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: [
                    for (final playlist in PlaylistOps.pinnedFirst(playlists)) _card(context, playlist, width),
                  ],
                );
              },
            ),
          ),
        for (final playlist in grid ? const <Playlist>[] : PlaylistOps.pinnedFirst(playlists))
          ListTile(
            leading: PlaylistCover(playlist: playlist),
            title: Row(
              children: [
                if (playlist.pinned) ...[
                  Icon(Icons.push_pin_rounded, size: 14, color: KijiColors.cyan, semanticLabel: tx.fijada),
                  const SizedBox(width: 4),
                ],
                Expanded(child: Text(playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
            subtitle: Text(_count(playlist.tracks.length), style: TextStyle(color: KijiColors.muted)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => PlaylistScreen.open(context, playlist.id),
          ),
        ListTile(
          leading: Icon(Icons.bookmarks_outlined, color: KijiColors.cyan),
          title: Text(tx.momentos2),
          subtitle: Text(
            tx.segundosGuardadosDeTusCanciones(ref.watch(momentsProvider).length),
            style: TextStyle(color: KijiColors.muted),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => MomentsScreen.open(context),
        ),
        // Sin sesión: "Conecta tu YouTube Music (opcional)" (se puede cerrar para siempre).
        // En la Biblioteca 0.9 (compacta), esta tarjeta va al final, debajo de «Tu música».
        if (!compact) const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: YtConnectCard()),
        // Con sesión, si YouTube la rechazó: "Tu sesión venció. Vuelve a iniciarla".
        const SessionExpiredBanner(),
        // YouTube Music (0.9): «Me gusta» y lo agregado (solo lectura) y las playlists de la cuenta,
        // que son playlists de Kiji vinculadas: se sincronizan de ida y vuelta con «Sincronizar».
        // Solo con la sesión iniciada y la sincronización prendida, y solo en el sabor completo.
        ...() {
          final sync = ref.watch(ytSyncProvider);
          if (isPlayStore ||
              ref.watch(accountProvider) == null ||
              !ref.watch(settingsProvider.select((s) => s.ytSync)) ||
              (sync.isEmpty && linked.isEmpty && !sync.syncing)) {
            return const <Widget>[];
          }
          LocalGroup group(String key, String name, List<Track> tracks) =>
              LocalGroup(key: key, name: name, tracks: tracks);
          return <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  Expanded(child: Text(tx.seccionYoutubeMusic, style: KijiText.mono(size: 11))),
                  TextButton.icon(
                    key: const Key('yt-sync-now'),
                    onPressed: sync.syncing ? null : () => syncWithYouTube(context, ref),
                    icon: sync.syncing
                        ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.sync_rounded),
                    label: Text(tx.sincronizar),
                  ),
                ],
              ),
            ),
            if (sync.liked.isNotEmpty)
              ListTile(
                key: const Key('yt-sync-liked'),
                leading: Icon(Icons.thumb_up_alt_outlined, color: KijiColors.cyan),
                title: Text(tx.meGustaDeYoutube),
                subtitle: Text(_count(sync.liked.length), style: TextStyle(color: KijiColors.muted)),
                onTap: () => LocalGroupScreen.open(
                  context,
                  group('yt:liked', tx.meGustaDeYoutube, sync.liked),
                  LocalGroupKind.playlist,
                ),
              ),
            if (sync.recent.isNotEmpty)
              ListTile(
                key: const Key('yt-sync-recent'),
                leading: Icon(Icons.library_add_check_outlined, color: KijiColors.cyan),
                title: Text(tx.agregadasATuBiblioteca),
                subtitle: Text(_count(sync.recent.length), style: TextStyle(color: KijiColors.muted)),
                onTap: () => LocalGroupScreen.open(
                  context,
                  group('yt:recent', tx.agregadasATuBiblioteca, sync.recent),
                  LocalGroupKind.playlist,
                ),
              ),
            for (final pl in linked)
              ListTile(
                key: Key('yt-linked-${pl.id}'),
                leading: PlaylistCover(playlist: pl),
                title: Text(pl.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(_count(pl.tracks.length), style: TextStyle(color: KijiColors.muted)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => PlaylistScreen.open(context, pl.id),
              ),
          ];
        }(),
        if (!compact)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Text(tx.listasInteligentesCalculadasEnTuTelefono, style: KijiText.mono(size: 11)),
          ),
        for (final list in compact ? const <SmartList>[] : SmartList.values)
          ListTile(
            leading: Icon(Icons.auto_awesome_rounded, color: KijiColors.cyan),
            title: Text(list.title),
            subtitle: Text(
              '${list.rule.replaceFirst(RegExp(r'\.$'), '')} · ${_count(list.compute(inputs).length)}',
              style: TextStyle(color: KijiColors.muted),
            ),
            onTap: () => SmartListScreen.open(context, list),
          ),
      ],
    );
  }
}

/// Cabecera de una lista: nombre, cantidad, Reproducir y Aleatorio.
class _ListHeader extends ConsumerWidget {
  const _ListHeader({
    required this.title,
    required this.subtitle,
    required this.tracks,
    this.cover,
    this.description,
    this.onMore,
    this.onDownload,
    this.footer,
  });

  final String title;
  final String subtitle;
  final List<Track> tracks;

  /// Foto de la playlist.
  final Widget? cover;
  final String? description;

  /// El ⋯ grande con todas las opciones; null = sin botón.
  final VoidCallback? onMore;

  /// Descargar toda la playlist de un toque (0.9); null = sin botón.
  final VoidCallback? onDownload;

  /// Algo más al pie de la cabecera (las de YouTube Music: estado y «Sincronizar»).
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: GradientBorder(
        fill: KijiColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (cover != null) ...[cover!, const SizedBox(width: 14)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: KijiText.title(size: 24)),
                        const SizedBox(height: 4),
                        Text(subtitle, style: TextStyle(color: KijiColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
              if (description != null) ...[const SizedBox(height: 10), Text(description!)],
              if (footer != null) ...[const SizedBox(height: 8), footer!],
              const SizedBox(height: 12),
              // Flexibles: con la letra del sistema grande, los botones se achican y el texto
              // también, en vez de cortarse o salirse de la tarjeta.
              Row(
                children: [
                  // Los dos ocupan todo lo que dejan los botones redondos (un Spacer les quitaba un tercio).
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14)),
                            onPressed: tracks.isEmpty ? null : () => _play(ref, tracks, from: title),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: FittedBox(fit: BoxFit.scaleDown, child: Text(tx.reproducir, maxLines: 1)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14)),
                            onPressed: tracks.isEmpty ? null : () => _play(ref, tracks, shuffle: true, from: title),
                            icon: const Icon(Icons.shuffle_rounded),
                            label: FittedBox(fit: BoxFit.scaleDown, child: Text(tx.aleatorio, maxLines: 1)),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                  if (onDownload != null)
                    IconButton.filledTonal(
                      key: const Key('playlist-download-all'),
                      tooltip: tx.descargarTodaLaPlaylist,
                      onPressed: onDownload,
                      icon: const Icon(Icons.download_for_offline_outlined),
                    ),
                  if (onMore != null) ...[
                    IconButton.filledTonal(
                      tooltip: tx.masOpciones,
                      iconSize: 28,
                      onPressed: onMore,
                      icon: const Icon(Icons.more_horiz_rounded),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filtros de la playlist por estado de descarga.
enum _TrackFilter { all, downloaded, missing, failed }

/// Una playlist de Kiji: reordenar, quitar (con Deshacer), renombrar, borrar.
class PlaylistScreen extends ConsumerStatefulWidget {
  const PlaylistScreen({super.key, required this.playlistId});

  final String playlistId;

  static Future<void> open(BuildContext context, String id) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PlaylistScreen(playlistId: id)));

  @override
  ConsumerState<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends ConsumerState<PlaylistScreen> {
  _TrackFilter _filter = _TrackFilter.all;

  /// Buscador: título, artista o álbum, sin importar mayúsculas ni tildes.
  final _search = TextEditingController();
  String _query = '';

  /// Selección múltiple: la clave de cada fila es su lugar en la playlist.
  final _selection = TrackSelection();

  @override
  void initState() {
    super.initState();
    _selection.addListener(_onSelection);
  }

  void _onSelection() => setState(() {});

  @override
  void dispose() {
    _selection
      ..removeListener(_onSelection)
      ..dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playlistId = widget.playlistId;
    final playlist = ref.watch(playlistsProvider.select((list) => list.where((pl) => pl.id == playlistId).firstOrNull));
    final notifier = ref.read(playlistsProvider.notifier);
    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(tx.estaPlaylistYaNoExiste)),
      );
    }

    void delete() {
      final messenger = ScaffoldMessenger.of(context);
      final removed = notifier.delete(playlist.id);
      Navigator.of(context).pop();
      if (removed != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(tx.seBorro(playlist.name)),
            duration: const Duration(seconds: 10),
            persist: false,
            action: SnackBarAction(label: tx.deshacer, onPressed: () => notifier.restore(removed.$1, removed.$2)),
          ),
        );
      }
    }

    // Estado de descarga de cada canción: para el "142 de 150" y los filtros.
    // Como texto (un carácter por canción) para que la pantalla solo se redibuje si algo cambió.
    final code = ref.watch(
      downloadsProvider.select(
        (s) => String.fromCharCodes([
          for (final t in playlist.tracks)
            48 + (t.youtubeVideoId == null ? DownloadMark.none : downloadMarkOf(s, t.youtubeVideoId!).$1).index,
        ]),
      ),
    );
    final marks = [for (final c in code.codeUnits) DownloadMark.values[c - 48]];
    final fromYouTube = playlist.tracks.where((t) => t.youtubeVideoId != null).length;
    final downloaded = marks.where((m) => m == DownloadMark.done).length;
    final failed = marks.where((m) => m == DownloadMark.failed).length;
    var filter = _filter;
    if (filter == _TrackFilter.failed && failed == 0) filter = _TrackFilter.all;
    final searching = _query.isNotEmpty;
    bool found(Track t) => normalizeForSearch('${t.title} ${t.artist} ${t.album ?? ''}').contains(_query);
    bool matches(int i) =>
        (!searching || found(playlist.tracks[i])) &&
        switch (filter) {
          _TrackFilter.all => true,
          _TrackFilter.downloaded => marks[i] == DownloadMark.done,
          _TrackFilter.missing => playlist.tracks[i].youtubeVideoId != null && marks[i] != DownloadMark.done,
          _TrackFilter.failed => marks[i] == DownloadMark.failed,
        };
    final visible = [
      for (var i = 0; i < playlist.tracks.length; i++)
        if (matches(i)) i,
    ];

    // PC (1.0): título y artista, álbum y duración en columnas.
    final columns = useTrackColumns(context);
    Widget tile(int index, {required bool reorderable}) {
      final track = playlist.tracks[index];
      final videoId = track.youtubeVideoId;
      final selected = _selection.contains('$index');
      return ListTile(
        key: ValueKey('${track.id}#$index'),
        selected: selected,
        selectedTileColor: KijiSelected.tile,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_selection.active) ...[SelectionCheck(selected: selected), const SizedBox(width: 10)],
            TrackArtwork(track: track, size: columns ? 40 : 44, radius: 8),
          ],
        ),
        dense: columns,
        title: columns
            ? TrackColumnsRow(
                track: track,
                note: marks[index] == DownloadMark.failed
                    ? Text(
                        ref.read(downloadsProvider).active[videoId]?.errorMessage ?? tx.noSePudoDescargar2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: downloadWarningColor),
                      )
                    : null,
              )
            : TrackTitleText(track, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: columns
            ? null
            : marks[index] == DownloadMark.failed
            ? Text(
                ref.read(downloadsProvider).active[videoId]?.errorMessage ?? tx.noSePudoDescargar2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: downloadWarningColor),
              )
            : TrackArtistText(track, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: () {
          // Ctrl/Shift + clic en la PC: elegir sin reproducir.
          if (_selection.tapWithKeys('$index', track, [
            for (final (i, t) in playlist.tracks.indexed) MapEntry('$i', t),
          ])) {
            return;
          }
          _selection.active
              ? _selection.toggle('$index', track)
              : ref.read(playbackProvider.notifier).playQueue(playlist.tracks, startIndex: index, from: playlist.name);
        },
        // Mantener presionada: empieza a elegir (con una sola, "Más" trae el menú de siempre).
        onLongPress: () => _selection.toggle('$index', track),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (marks[index] == DownloadMark.failed && videoId != null)
              IconButton(
                tooltip: tx.porQueNoSeDescargo,
                icon: const Icon(Icons.warning_amber_rounded, color: downloadWarningColor),
                onPressed: () => showDownloadFailureSheet(context, ref, videoId),
              ),
            IconButton(
              tooltip: tx.quitarDeLaPlaylist,
              icon: Icon(Icons.close_rounded, color: KijiColors.muted),
              onPressed: () {
                final removed = notifier.removeTrackAt(playlist.id, index);
                if (removed == null) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(tx.seQuito(removed.title)),
                      duration: const Duration(seconds: 10),
                      persist: false,
                      action: SnackBarAction(
                        label: tx.deshacer,
                        onPressed: () => notifier.insertTrack(playlist.id, index, removed),
                      ),
                    ),
                  );
              },
            ),
            if (reorderable)
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.drag_handle_rounded, semanticLabel: tx.arrastrarParaMover),
                ),
              ),
          ],
        ),
      );
    }

    final header = <Widget>[
      _ListHeader(
        cover: PlaylistCover(playlist: playlist, size: 84, radius: 14),
        description: playlist.description,
        title: playlist.name,
        subtitle: playlist.importedFrom == null
            ? _count(playlist.tracks.length)
            : tx.importadaDe(_count(playlist.tracks.length), playlist.importedFrom),
        // De YouTube Music (0.9): su estado y su propio «Sincronizar».
        footer: playlist.yt == null ? null : YtPlaylistSyncRow(playlist: playlist),
        tracks: playlist.tracks,
        // De un toque: el mismo aviso de antes (cuánto ocupa) y después, la tarjeta con
        // avance, Pausar/Seguir y Cancelar.
        onDownload: !isPlayStore && playlist.tracks.any((t) => t.youtubeVideoId != null)
            ? () => confirmPlaylistDownload(context, ref, playlist)
            : null,
        onMore: () => showPlaylistOptions(
          context,
          ref,
          playlist,
          onPlay: () => _play(ref, playlist.tracks, from: playlist.name),
          onShuffle: () => _play(ref, playlist.tracks, shuffle: true, from: playlist.name),
          onDelete: delete,
        ),
      ),
      PlaylistDownloadCard(playlistId: playlist.id),
      if (fromYouTube > 0 && (downloaded > 0 || failed > 0))
        _DownloadFilterBar(
          downloaded: downloaded,
          total: fromYouTube,
          failed: failed,
          filter: filter,
          onFilter: (f) {
            _selection.clear();
            setState(() => _filter = f);
          },
        ),
      if (playlist.tracks.length > 1)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: tx.buscarEnLaPlaylist,
              suffixIcon: searching
                  ? IconButton(
                      tooltip: tx.borrarBusqueda,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _search.clear();
                        _selection.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
            onChanged: (text) {
              _selection.clear();
              setState(() => _query = normalizeForSearch(text.trim()));
            },
          ),
        ),
      if (columns && visible.isNotEmpty) const TrackColumnsHeader(),
    ];

    return Scaffold(
      appBar: AppBar(),
      // La barra de la selección va encima de la cabecera: la lista no se corre bajo el dedo.
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, box) {
              // Teléfono en horizontal (o ventana baja): la cabecera se desplaza con la lista. Fija, no dejaba verla.
              final short = box.maxHeight < 520;
              void move(int from, int to) {
                // Las claves son lugares: al mover, la selección ya no vale.
                _selection.clear();
                notifier.moveTrack(playlist.id, from, to);
              }

              // Con búsqueda o filtro, la lista no se reordena (los lugares visibles no son los reales).
              final reorderable = filter == _TrackFilter.all && !searching;
              final nothing = Center(
                child: Text(tx.ningunaCancionConEsteFiltro, style: TextStyle(color: KijiColors.muted)),
              );
              if (short) {
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: header),
                    ),
                    if (reorderable)
                      SliverReorderableList(
                        itemCount: playlist.tracks.length,
                        onReorderItem: move,
                        // La fila que se arrastra va suelta sobre la pantalla: necesita su propio Material.
                        proxyDecorator: (child, _, _) => Material(color: KijiColors.surface, child: child),
                        itemBuilder: (context, index) => tile(index, reorderable: true),
                      )
                    else if (visible.isEmpty)
                      SliverToBoxAdapter(child: nothing)
                    else
                      SliverList.builder(
                        itemCount: visible.length,
                        itemBuilder: (context, i) => tile(visible[i], reorderable: false),
                      ),
                    const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
                  ],
                );
              }
              return Column(
                children: [
                  ...header,
                  Expanded(
                    child: reorderable
                        ? ReorderableListView.builder(
                            buildDefaultDragHandles: false,
                            padding: const EdgeInsets.only(bottom: 120),
                            itemCount: playlist.tracks.length,
                            onReorderItem: move,
                            itemBuilder: (context, index) => tile(index, reorderable: true),
                          )
                        : visible.isEmpty
                        ? nothing
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 120),
                            itemCount: visible.length,
                            itemBuilder: (context, i) => tile(visible[i], reorderable: false),
                          ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SelectionBar(
              selection: _selection,
              all: {for (final i in visible) '$i': playlist.tracks[i]},
              remove: SelectionRemoveAction(
                label: tx.quitarDeLaPlaylist,
                icon: Icons.playlist_remove_rounded,
                onRemove: (keys, _) async {
                  final removed = notifier.removeTracksAt(playlist.id, {for (final k in keys) int.parse(k)});
                  if (removed.isEmpty) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(tx.nQuitadasDeLaPlaylist(removed.length)),
                        duration: const Duration(seconds: 10),
                        persist: false,
                        action: SnackBarAction(
                          label: tx.deshacer,
                          onPressed: () => notifier.insertTracks(playlist.id, removed),
                        ),
                      ),
                    );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "142 de 150 descargadas" y los filtros por estado de descarga.
class _DownloadFilterBar extends StatelessWidget {
  const _DownloadFilterBar({
    required this.downloaded,
    required this.total,
    required this.failed,
    required this.filter,
    required this.onFilter,
  });

  final int downloaded;
  final int total;
  final int failed;
  final _TrackFilter filter;
  final ValueChanged<_TrackFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    Widget chip(_TrackFilter value, String label) =>
        ChoiceChip(label: Text(label), selected: filter == value, onSelected: (_) => onFilter(value));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                downloaded == total ? Icons.download_done_rounded : Icons.download_rounded,
                size: 18,
                color: KijiColors.cyan,
              ),
              Text(tx.deDescargadas(downloaded, total), style: KijiText.mono(size: 13, color: KijiColors.text)),
              if (failed > 0) Text(tx.conError(failed), style: KijiText.mono(size: 13, color: downloadWarningColor)),
            ],
          ),
          const SizedBox(height: 6),
          // Si no entran en una línea, bajan a la siguiente (antes el último quedaba cortado).
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              chip(_TrackFilter.all, tx.todas),
              chip(_TrackFilter.downloaded, tx.descargadas),
              chip(_TrackFilter.missing, tx.sinDescargar),
              if (failed > 0) chip(_TrackFilter.failed, tx.conError2),
            ],
          ),
        ],
      ),
    );
  }
}

/// Una lista inteligente: se calcula sola con su regla, siempre visible.
class SmartListScreen extends ConsumerStatefulWidget {
  const SmartListScreen({super.key, required this.list});

  final SmartList list;

  static Future<void> open(BuildContext context, SmartList list) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SmartListScreen(list: list)));

  @override
  ConsumerState<SmartListScreen> createState() => _SmartListScreenState();
}

/// Lista inteligente (Me gusta, Más escuchadas…), con buscador y selección múltiple (0.9).
class _SmartListScreenState extends ConsumerState<SmartListScreen> {
  final _selection = TrackSelection();
  String _query = '';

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

  @override
  Widget build(BuildContext context) {
    final list = widget.list;
    final all = list.compute(ref.watch(smartListInputsProvider));
    final tracks = [
      for (final t in all)
        if (trackMatches(t, _query)) t,
    ];
    return Scaffold(
      appBar: AppBar(),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 120),
            children: [
              _ListHeader(title: list.title, subtitle: tx.regla(list.rule), tracks: all),
              if (all.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  child: ListSearchField(onChanged: (q) => setState(() => _query = q)),
                ),
              if (all.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    tx.porAhoraNoHayCancionesQue,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: KijiColors.muted),
                  ),
                ),
              for (final (index, track) in tracks.indexed)
                ListTile(
                  key: Key('smart-${track.id}'),
                  selected: _selection.contains(track.id),
                  selectedTileColor: KijiSelected.tile,
                  leading: _selection.active
                      ? SelectionCheck(selected: _selection.contains(track.id))
                      : TrackArtwork(track: track, size: 44, radius: 8),
                  title: TrackTitleText(track, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: TrackArtistText(track, maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () {
                    if (_selection.tapWithKeys(track.id, track, [for (final t in tracks) MapEntry(t.id, t)])) return;
                    _selection.active
                        ? _selection.toggle(track.id, track)
                        : ref
                              .read(playbackProvider.notifier)
                              .playQueue(tracks, startIndex: index, from: widget.list.title);
                  },
                  // Mantener presionada: empieza a elegir (con una sola, «Más» trae el menú de siempre).
                  onLongPress: () => _selection.toggle(track.id, track),
                ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SelectionBar(
              selection: _selection,
              all: {for (final t in tracks) t.id: t},
              remove: list == SmartList.liked
                  ? SelectionRemoveAction(
                      label: tx.quitarDeMeGusta,
                      icon: Icons.heart_broken_outlined,
                      onRemove: (keys, _) async => ref.read(favoritesProvider.notifier).removeIds(keys),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Todas las listas inteligentes (Biblioteca 0.9: su propia entrada en «Tu música»).
class SmartListsScreen extends ConsumerWidget {
  const SmartListsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SmartListsScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inputs = ref.watch(smartListInputsProvider);
    return Scaffold(
      appBar: AppBar(title: BarTitle(tx.listasInteligentes)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(tx.listasInteligentesCalculadasEnTuTelefono, style: KijiText.mono(size: 11)),
          ),
          for (final list in SmartList.values)
            ListTile(
              key: Key('smart-list-${list.name}'),
              leading: Icon(Icons.auto_awesome_rounded, color: KijiColors.cyan),
              title: Text(list.title),
              subtitle: Text(
                '${list.rule.replaceFirst(RegExp(r'\.$'), '')} · ${_count(list.compute(inputs).length)}',
                style: TextStyle(color: KijiColors.muted),
              ),
              onTap: () => SmartListScreen.open(context, list),
            ),
        ],
      ),
    );
  }
}

/// En la cabecera de una playlist de YouTube Music (0.9): cómo está respecto de la cuenta
/// (sincronizada, cambios sin subir o sincronizando) y su propio «Sincronizar», que sincroniza
/// solo esta playlist.
class YtPlaylistSyncRow extends ConsumerWidget {
  const YtPlaylistSyncRow({super.key, required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link = playlist.yt!;
    final syncing = ref.watch(ytSyncProvider.select((s) => s.syncing || s.syncingIds.contains(link.id)));
    final status = ytPlaylistSyncStatus(playlist, syncing: syncing);
    final (icon, text) = !link.editable && !syncing
        ? (Icons.lock_outline_rounded, tx.playlistAjenaNota)
        : switch (status) {
            YtPlaylistSyncStatus.synced => (Icons.cloud_done_outlined, tx.ytSincronizada),
            YtPlaylistSyncStatus.pending => (Icons.cloud_upload_outlined, tx.ytCambiosSinSubir),
            YtPlaylistSyncStatus.syncing => (Icons.sync_rounded, tx.ytSincronizando),
          };
    return Row(
      key: Key('yt-playlist-sync-${status.name}'),
      children: [
        Icon(icon, size: 18, color: status == YtPlaylistSyncStatus.pending ? KijiColors.cyan : KijiColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: KijiColors.muted, fontSize: 13)),
        ),
        TextButton.icon(
          key: const Key('yt-playlist-sync-now'),
          onPressed: syncing ? null : () => syncOneYouTubePlaylist(context, ref, link.id),
          icon: syncing
              ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.sync_rounded),
          label: Text(tx.sincronizar),
        ),
      ],
    );
  }
}
