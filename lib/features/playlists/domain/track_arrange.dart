import '../../../models/track.dart';
import '../../settings/domain/setting_search.dart' show normalizeForSearch;

/// Qué canciones de una lista se ven.
enum TrackFilter { all, recent, downloaded, missing, failed, liked }

/// Los lugares (en [tracks]) de lo que se ve, en el orden en que se ve. La lista guardada nunca cambia: ordenar es solo
/// una forma de mirarla.
///
/// [sort]: 'playlist' (el orden propio), 'recent' (lo último agregado, primero), 'title', 'artist' o 'duration'. Con
/// [TrackFilter.recent] mandan las escuchas: lo último que sonó, primero.
List<int> arrangeTracks(
  List<Track> tracks, {
  required TrackFilter filter,
  required String sort,
  String? artist,
  required bool Function(int index) isDownloaded,
  required bool Function(int index) isFailed,
  required bool Function(int index) isLiked,
  Map<String, DateTime> lastPlayed = const {},
}) {
  final wanted = artist == null ? null : normalizeForSearch(artist);
  final list = [
    for (var i = 0; i < tracks.length; i++)
      if ((wanted == null || normalizeForSearch(tracks[i].artist) == wanted) &&
          switch (filter) {
            TrackFilter.all => true,
            TrackFilter.recent => lastPlayed.containsKey(tracks[i].id),
            TrackFilter.downloaded => isDownloaded(i),
            TrackFilter.missing => tracks[i].youtubeVideoId != null && !isDownloaded(i),
            TrackFilter.failed => isFailed(i),
            TrackFilter.liked => isLiked(i),
          })
        i,
  ];
  if (filter == TrackFilter.recent) {
    return list..sort((a, b) => lastPlayed[tracks[b].id]!.compareTo(lastPlayed[tracks[a].id]!));
  }
  if (sort == 'recent') return list.reversed.toList();
  if (sort == 'duration') {
    return list..sort((a, b) {
      final by = tracks[a].durationMs.compareTo(tracks[b].durationMs);
      return by != 0 ? by : a.compareTo(b);
    });
  }
  if (sort != 'title' && sort != 'artist') return list;
  final names = {
    for (final i in list) i: normalizeForSearch(sort == 'title' ? tracks[i].title : tracks[i].artist),
  };
  return list..sort((a, b) {
    final by = names[a]!.compareTo(names[b]!);
    return by != 0 ? by : a.compareTo(b);
  });
}

/// Los artistas de [tracks], por nombre, con sus canciones.
List<(String, List<Track>)> artistsOf(List<Track> tracks) {
  final groups = <String, (String, List<Track>)>{};
  for (final t in tracks) {
    groups.putIfAbsent(normalizeForSearch(t.artist), () => (t.artist, <Track>[])).$2.add(t);
  }
  final keys = groups.keys.toList()..sort();
  return [for (final k in keys) groups[k]!];
}
