import 'package:flutter/foundation.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../../models/track.dart';
import '../../yt_music/data/ytm_browse_parser.dart';
import 'discover.dart';

/// Lo que se le pide a «Sorpréndeme» (1.0): los filtros guardados, un atajo o los dos juntos.
@immutable
class SurpriseFilters {
  const SurpriseFilters({this.genre, this.mood, this.decade, this.place, this.unheard = false, this.downloaded = false});

  /// Un género o un ánimo de YouTube Music, cada uno a su lugar.
  SurpriseFilters.of(YtMood value)
    : genre = value.isGenre ? value : null,
      mood = value.isGenre ? null : value,
      decade = null,
      place = null,
      unheard = false,
      downloaded = false;

  final YtMood? genre;
  final YtMood? mood;

  /// Una de [decades].
  final String? decade;

  /// Uno de [musicPlaceCodes].
  final String? place;

  /// Solo lo que nunca sonó en este dispositivo.
  final bool unheard;

  /// Solo lo que suena sin conexión: descargas y música del dispositivo.
  final bool downloaded;

  /// Cuántos hay puestos.
  int get count => [genre, mood, decade, place].nonNulls.length + (unheard ? 1 : 0) + (downloaded ? 1 : 0);
  bool get isEmpty => count == 0;

  /// Lo que se busca en YouTube Music (lo demás se revisa canción por canción).
  bool get searches => genre != null || mood != null || decade != null || place != null;

  /// Estos filtros y, encima, lo que se acaba de elegir en un atajo.
  SurpriseFilters merge(SurpriseFilters chosen) => SurpriseFilters(
    genre: chosen.genre ?? genre,
    mood: chosen.mood ?? mood,
    decade: chosen.decade ?? decade,
    place: chosen.place ?? place,
    unheard: chosen.unheard || unheard,
    downloaded: chosen.downloaded || downloaded,
  );

  SurpriseFilters copyWith({
    YtMood? Function()? genre,
    YtMood? Function()? mood,
    String? Function()? decade,
    String? Function()? place,
    bool? unheard,
    bool? downloaded,
  }) => SurpriseFilters(
    genre: genre == null ? this.genre : genre(),
    mood: mood == null ? this.mood : mood(),
    decade: decade == null ? this.decade : decade(),
    place: place == null ? this.place : place(),
    unheard: unheard ?? this.unheard,
    downloaded: downloaded ?? this.downloaded,
  );

  /// «Rock · Años 80 · Japonesa», para «Reproduciendo desde».
  String get label => [
    genre?.title,
    mood?.title,
    if (decade != null) tx.anosDecada(decade!),
    if (place != null) musicPlaceLabel(place!),
    if (unheard) tx.sorprendemeNunca,
    if (downloaded) tx.filtroDescargadas,
  ].nonNulls.join(' · ');

  /// Lo que se escribe en el buscador de YouTube Music: «lo mejor de la música japonesa rock años 80».
  String get query {
    final d = decade, p = place;
    if (d != null && p == null && genre == null && mood == null) return tx.buscaExitosDecada(d);
    return [
      if (p != null) tx.buscaMusicaDe(musicPlaceLabel(p).toLowerCase()),
      genre?.title,
      if (d != null) tx.anosDecada(d).toLowerCase(),
      mood?.title,
    ].nonNulls.join(' ');
  }

  /// Si [track] cumple lo que se puede saber de un archivo: su género y su año. Sin ese dato, no cumple.
  bool matchesTags(Track track) {
    final d = decade, year = track.year;
    if (d != null) {
      final start = d.length == 2 ? 1900 + int.parse(d) : int.parse(d);
      if (year == null || year < start || year > start + 9) return false;
    }
    final g = genre;
    return g == null || matchesGenre(g.title, track.genre);
  }

  Map<String, Object?> toJson() => {
    for (final (key, value) in [('genre', genre), ('mood', mood)])
      if (value != null) key: {'title': value.title, 'params': value.params},
    'decade': ?decade,
    'place': ?place,
    if (unheard) 'unheard': true,
    if (downloaded) 'downloaded': true,
  };

  /// Lo que no se entiende se ignora.
  factory SurpriseFilters.fromJson(Map<String, Object?> json) {
    YtMood? mood(String key, {required bool genre}) => switch (json[key]) {
      {'title': final String title, 'params': final String params} => YtMood(
        title: title,
        params: params,
        isGenre: genre,
      ),
      _ => null,
    };
    return SurpriseFilters(
      genre: mood('genre', genre: true),
      mood: mood('mood', genre: false),
      decade: decades.contains(json['decade']) ? json['decade'] as String : null,
      place: musicPlaceCodes.contains(json['place']) ? json['place'] as String : null,
      unheard: json['unheard'] == true,
      downloaded: json['downloaded'] == true,
    );
  }
}

const _accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'}; // l10n-ignore

List<String> _words(String text) => text
    .toLowerCase()
    .replaceAllMapped(RegExp('[áéíóúüñ]'), (m) => _accents[m[0]]!) // l10n-ignore
    .replaceAll(RegExp(r'r\s*(&|and|y|n)\s*b'), 'rnb')
    .replaceAllMapped(RegExp(r'([a-z])\1'), (m) => m[1]!) // «classical» y «clásica» // l10n-ignore
    .split(RegExp('[^a-z0-9]+'))
    .where((w) => w.length > 1)
    .toList();

/// Si la etiqueta [tag] de un archivo («Classical», «Alternative Rock») es del género [title] de YouTube Music
/// («Clásica», «Rock»). Las palabras largas valen con el mismo comienzo: así coinciden los dos idiomas.
bool matchesGenre(String title, String? tag) {
  final has = _words(tag ?? '');
  bool found(String word) => has.any((other) {
    if (word == other) return true;
    if (word.length < 5 || other.length < 5) return false;
    var same = 0;
    while (same < word.length && same < other.length && word[same] == other[same]) {
      same++;
    }
    return same >= 5;
  });
  // «R&B y soul» es cualquiera de los dos; «Pop japonés», las dos palabras.
  return title.replaceAll(RegExp('r&b', caseSensitive: false), 'rnb').split(RegExp(r'\s+(?:y|and|&)\s+|[/,]')).any((part) {
    final words = _words(part);
    return words.isNotEmpty && words.every(found);
  });
}
