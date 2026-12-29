// Inspirado en Echo Music (https://github.com/EchoMusicApp/Echo-Music), GPL-3.0.
// Archivos de referencia: app/src/main/kotlin/.../ui/screens/playlist/LocalPlaylistScreen.kt y
// AutoPlaylistScreen.kt.

import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../models/track.dart';
import '../../../providers/downloads_provider.dart';
import '../../../providers/local_library_provider.dart';
import '../../../providers/playback_provider.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/album_cover.dart';
import '../../favorites/favorites.dart';
import '../../history/listening_history.dart';
import '../../moments/data/moments_store.dart';
import '../../moments/presentation/moments_screen.dart';
import '../../selection/track_selection.dart';
import '../../account/data/account_store.dart';
import '../../account/presentation/account_screens.dart'
    show SessionExpiredBanner, YtConnectCard, syncOneYouTubePlaylist, syncWithYouTube;
import '../../account/data/yt_sync.dart';
import '../../local_library/domain/local_groups.dart' show LocalGroup;
import '../../local_library/presentation/local_group_screen.dart';
import '../../settings/data/settings_store.dart';
import '../domain/smart_lists.dart';
import '../playlists_provider.dart';
import '../../customize/data/track_overrides.dart' show coversFolderProvider;
import '../../customize/presentation/customize_sheets.dart';
import '../domain/playlist.dart';
import 'playlist_actions.dart';
import 'track_collection_view.dart';


import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/widgets/nocturne/kiji_sheet.dart';

import '../../../store_flavor.dart';
import '../../../widgets/bar_title.dart';
import '../../../widgets/centered_message.dart';

/// Datos de las listas inteligentes, calculados en el teléfono.
final smartListInputsProvider = Provider<SmartListInputs>(
  (ref) => SmartListInputs(
    now: DateTime.now(),
    liked: ref.watch(favoritesProvider).values.toList(),
    history: ref.watch(listeningHistoryProvider),
    downloaded: [for (final d in ref.watch(downloadsProvider.select((d) => d.completed)).values) d.toTrack()],
    local: ref.watch(localTracksProvider).valueOrNull ?? const [],
  ),
);

/// Reproduce [tracks]; con [shuffle], activa el aleatorio y empieza por una al azar.
void playTracks(WidgetRef ref, List<Track> tracks, {bool shuffle = false, String? from}) {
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

/// Una playlist de Kiji (o vinculada con YouTube Music).
class PlaylistScreen extends ConsumerWidget {
  const PlaylistScreen({super.key, required this.playlistId});

  final String playlistId;

  static Future<void> open(BuildContext context, String id) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PlaylistScreen(playlistId: id)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlist = ref.watch(playlistsProvider.select((list) => list.where((pl) => pl.id == playlistId).firstOrNull));
    final notifier = ref.read(playlistsProvider.notifier);
    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: CenteredMessage(tx.estaPlaylistYaNoExiste),
      );
    }

    void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 10),
          persist: false,
          action: SnackBarAction(label: tx.deshacer, onPressed: undo),
        ),
      );

    void delete() {
      // El aviso se pone antes de cerrar: después, este contexto ya no sirve.
      final removed = notifier.delete(playlist.id);
      if (removed != null) undoable(tx.seBorro(playlist.name), () => notifier.restore(removed.$1, removed.$2));
      Navigator.of(context).pop();
    }

    final folder = ref.watch(coversFolderProvider).valueOrNull;
    return TrackCollectionView(
      id: playlist.id,
      kicker: tx.etiquetaPlaylist,
      title: playlist.name,
      origin: playlist.yt != null
          ? tx.youtubeMusicNombre
          : playlist.importedFrom ?? 'Kiji', // l10n-ignore
      description: playlist.description,
      tracks: playlist.tracks,
      cover: (size, radius) => PlaylistCover(playlist: playlist, size: size, radius: radius),
      image: playlist.coverFile == null || folder == null
          ? null
          : FileImage(File(p.join(folder.path, playlist.coverFile))),
      tint: playlist.colorValue == null ? null : Color(playlist.colorValue!),
      emptyText: tx.playlistVacia,
      // De YouTube Music (0.9): su estado y su propio «Sincronizar».
      footer: playlist.yt == null ? null : YtPlaylistSyncRow(playlist: playlist),
      banner: PlaylistDownloadCard(playlistId: playlist.id),
      downloadId: playlist.id,
      // De un toque: el mismo aviso de antes (cuánto ocupa) y después, la tarjeta con avance, Pausar/Seguir y Cancelar.
      onDownload: !isPlayStore && playlist.tracks.any((t) => t.youtubeVideoId != null)
          ? () => confirmPlaylistDownload(context, ref, playlist)
          : null,
      onShare: playlist.tracks.isEmpty ? null : () => sharePlaylist(playlist),
      onMore: (actions) => showPlaylistOptions(
        context,
        ref,
        playlist,
        onPlay: actions.play,
        onShuffle: actions.shuffle,
        onReorder: actions.reorder,
        onDelete: delete,
      ),
      onMove: (from, to) => notifier.moveTrack(playlist.id, from, to),
      onRemove: (index) {
        final removed = notifier.removeTrackAt(playlist.id, index);
        if (removed == null) return;
        undoable(tx.seQuito(removed.title), () => notifier.insertTrack(playlist.id, index, removed));
      },
      remove: SelectionRemoveAction(
        label: tx.quitarDeLaPlaylist,
        icon: Icons.playlist_remove_rounded,
        onRemove: (keys, _) async {
          final removed = notifier.removeTracksAt(playlist.id, {for (final k in keys) int.parse(k)});
          if (removed.isEmpty) return;
          undoable(tx.nQuitadasDeLaPlaylist(removed.length), () => notifier.insertTracks(playlist.id, removed));
        },
      ),
    );
  }
}

/// Una lista inteligente (Me gusta, Más escuchadas…): se calcula sola con su regla, siempre visible.
class SmartListScreen extends ConsumerWidget {
  const SmartListScreen({super.key, required this.list});

  final SmartList list;

  static Future<void> open(BuildContext context, SmartList list) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SmartListScreen(list: list)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = list.compute(ref.watch(smartListInputsProvider));
    void removeLiked(Iterable<String> ids) => ref.read(favoritesProvider.notifier).removeIds(ids);
    final liked = list == SmartList.liked;
    return TrackCollectionView(
      id: 'smart:${list.name}',
      kicker: liked ? tx.etiquetaPlaylist : tx.etiquetaListaInteligente,
      title: list.title,
      origin: 'Kiji', // l10n-ignore
      description: tx.regla(list.rule),
      tracks: tracks,
      tint: liked ? KijiColors.heart : null,
      cover: (size, radius) => tracks.isEmpty
          ? AlbumCover(color: KijiColors.violet, size: size, borderRadius: radius, iconSize: size * 0.4)
          : TrackArtwork(track: tracks.first, size: size, radius: radius, showDownloadState: false),
      emptyText: tx.porAhoraNoHayCancionesQue,
      // La lista puede cambiar sola mientras se elige: la clave es la canción, no su lugar.
      keyOf: (i) => tracks[i].id,
      rowKeyPrefix: 'smart-',
      onMore: (actions) => showSmartListOptions(context, ref, list, onPlay: actions.play, onShuffle: actions.shuffle),
      onRemove: liked ? (index) => removeLiked([tracks[index].id]) : null,
      remove: !liked
          ? null
          : SelectionRemoveAction(
              label: tx.quitarDeMeGusta,
              icon: Icons.heart_broken_outlined,
              onRemove: (keys, _) async => removeLiked(keys),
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
