// Inspirado en Echo Music (https://github.com/EchoMusicApp/Echo-Music), GPL-3.0.
// Archivos de referencia: app/src/main/kotlin/.../ui/screens/playlist/LocalPlaylistScreen.kt y
// AutoPlaylistScreen.kt.

import 'dart:async';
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
import '../../selection/track_selection.dart';
import '../../account/presentation/account_screens.dart'
    show syncOneYouTubePlaylist;
import '../../account/data/yt_sync.dart';
import '../data/playlist_looks.dart';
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

/// Borra [playlist] y ofrece deshacerlo.
void deletePlaylist(BuildContext context, WidgetRef ref, Playlist playlist) {
  final notifier = ref.read(playlistsProvider.notifier);
  final removed = notifier.delete(playlist.id);
  if (removed == null) return;
  _undoable(context, tx.seBorro(playlist.name), () => notifier.restore(removed.$1, removed.$2));
}

void _undoable(BuildContext context, String message, VoidCallback undo) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 10),
      persist: false,
      action: SnackBarAction(label: tx.deshacer, onPressed: undo),
    ),
  );

/// El «⋮» de [playlist] en la Biblioteca.
Future<void> openPlaylistMenu(BuildContext context, WidgetRef ref, Playlist playlist) => showPlaylistOptions(
  context,
  ref,
  playlist,
  onPlay: () => playTracks(ref, playlist.tracks, from: playlist.name),
  onShuffle: () => playTracks(ref, playlist.tracks, shuffle: true, from: playlist.name),
  onDelete: () => deletePlaylist(context, ref, playlist),
);

/// Una playlist de Kiji (o vinculada con YouTube Music).
class PlaylistScreen extends ConsumerWidget {
  const PlaylistScreen({super.key, required this.playlistId});

  final String playlistId;

  static Future<void> open(BuildContext context, String id) {
    unawaited(ProviderScope.containerOf(context, listen: false).read(playlistLooksProvider.notifier).opened(id));
    return Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PlaylistScreen(playlistId: id)));
  }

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

    void undoable(String message, VoidCallback undo) => _undoable(context, message, undo);

    void delete() {
      // El aviso se pone antes de cerrar: después, este contexto ya no sirve.
      deletePlaylist(context, ref, playlist);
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
      onMore: (actions) => showSmartListOptions(
        context,
        ref,
        list,
        onPlay: tracks.isEmpty ? null : actions.play,
        onShuffle: tracks.isEmpty ? null : actions.shuffle,
      ),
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
