import '../../settings/domain/setting_search.dart' show normalizeForSearch;
import 'playlist.dart';

/// Qué playlists se ven en la Biblioteca. Las tuyas y las de YouTube Music van juntas.
enum PlaylistFilter { all, mine, youtube, downloaded, pinned }

/// Todas, sin repetidas: una sola por cada playlist de YouTube Music, y sin la copia de Kiji (por ejemplo, importada por
/// enlace) que tiene el mismo nombre y exactamente las mismas canciones que la vinculada. Si algo cambia, se ven las dos.
List<Playlist> withoutRepeated(List<Playlist> playlists) {
  final links = <String>{};
  final linked = <String, List<Set<String>>>{};
  String name(Playlist pl) => normalizeForSearch(pl.name.trim());
  for (final pl in playlists) {
    if (pl.yt != null) (linked[name(pl)] ??= []).add({for (final t in pl.tracks) t.id});
  }
  bool copied(Playlist pl) {
    final ids = {for (final t in pl.tracks) t.id};
    return ids.isNotEmpty &&
        (linked[name(pl)] ?? const []).any((other) => other.length == ids.length && other.containsAll(ids));
  }

  return [
    for (final pl in playlists)
      if (pl.yt != null ? links.add(pl.yt!.id) : !copied(pl)) pl,
  ];
}

/// ¿Se puede escuchar entera sin internet? (todas las que vienen de YouTube, bajadas).
bool playlistDownloaded(Playlist playlist, bool Function(String videoId) downloaded) {
  var any = false;
  for (final t in playlist.tracks) {
    final id = t.youtubeVideoId;
    if (id == null) continue;
    if (!downloaded(id)) return false;
    any = true;
  }
  return any;
}

/// Las de [filter], ordenadas por [sort] ('recent', 'name' o 'count'); las fijadas, siempre primero. «Recientes» es la
/// última vez que se abrió ([opened], por id) o que cambió.
List<Playlist> arrangePlaylists(
  List<Playlist> playlists, {
  String sort = 'recent', // l10n-ignore
  PlaylistFilter filter = PlaylistFilter.all,
  Map<String, DateTime> opened = const {},
  bool Function(String videoId)? downloaded,
}) {
  DateTime used(Playlist pl) {
    final at = opened[pl.id];
    return at != null && at.isAfter(pl.updatedAt) ? at : pl.updatedAt;
  }

  int byName(Playlist a, Playlist b) => normalizeForSearch(a.name).compareTo(normalizeForSearch(b.name));
  final list = [
    for (final pl in withoutRepeated(playlists))
      if (switch (filter) {
        PlaylistFilter.all => true,
        PlaylistFilter.mine => pl.yt == null,
        PlaylistFilter.youtube => pl.yt != null,
        PlaylistFilter.downloaded => playlistDownloaded(pl, downloaded ?? (_) => false),
        PlaylistFilter.pinned => pl.pinned,
      })
        pl,
  ]..sort((a, b) {
    final order = switch (sort) {
      'name' => 0,
      'count' => b.tracks.length.compareTo(a.tracks.length),
      _ => used(b).compareTo(used(a)),
    };
    return order != 0 ? order : byName(a, b);
  });
  return PlaylistOps.pinnedFirst(list);
}
