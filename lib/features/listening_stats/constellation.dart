import '../../models/track.dart';
import '../history/listening_history.dart';
import 'listening_stats.dart' show isKnownArtist;

/// Un artista de la constelación de Inicio (1.0).
class ConstellationStar {
  const ConstellationStar({required this.artist, required this.tracks, required this.weight, required this.isNew});

  final String artist;

  /// Sus canciones (la primera da la foto); las de un artista nuevo, las que trajo YouTube.
  final List<Track> tracks;

  /// 0–1: cuánto lo escuchas comparado con el que más (los nuevos, chicos).
  final double weight;

  /// Parecido a lo que escuchas, pero todavía no lo escuchaste.
  final bool isNew;
}

/// Los artistas que más escuchas (por reproducciones, en el dispositivo) y algunos nuevos de las
/// recomendaciones de YouTube que ya trajo Inicio.
List<ConstellationStar> constellationFor(
  List<HistoryEntry> history,
  List<Track> recommended, {
  int top = 7,
  int fresh = 3,
}) {
  final plays = <String, int>{};
  final tracks = <String, List<HistoryEntry>>{};
  for (final e in history) {
    final name = e.track.artist.trim();
    if (!isKnownArtist(name)) continue;
    plays[name] = (plays[name] ?? 0) + e.playCount;
    (tracks[name] ??= []).add(e);
  }
  final ranked = plays.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final best = ranked.isEmpty ? 1 : ranked.first.value;
  final known = {for (final name in plays.keys) name.toLowerCase()};
  final stars = <ConstellationStar>[
    for (final e in ranked.take(top))
      ConstellationStar(
        artist: e.key,
        tracks: [for (final h in tracks[e.key]!..sort((a, b) => b.playCount.compareTo(a.playCount))) h.track],
        weight: e.value / best,
        isNew: false,
      ),
  ];
  final added = <String>{};
  for (final t in recommended) {
    final name = t.artist.trim();
    if (!isKnownArtist(name) || known.contains(name.toLowerCase()) || !added.add(name.toLowerCase())) continue;
    stars.add(ConstellationStar(
      artist: name,
      tracks: [for (final r in recommended) if (r.artist.trim() == name) r],
      weight: 0,
      isNew: true,
    ));
    if (added.length >= fresh) break;
  }
  return stars;
}
