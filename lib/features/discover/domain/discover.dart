import 'package:kiji_player/l10n/l10n.dart';

import '../../yt_music/data/ytm_browse_parser.dart';

/// Los seis accesos por ánimo de Buscar (1.0).
enum KijiMood {
  happy,
  calm,
  energetic,
  melancholic,
  focused,
  romantic;

  String get label => switch (this) {
    KijiMood.happy => tx.animoFeliz,
    KijiMood.calm => tx.animoTranquilo,
    KijiMood.energetic => tx.animoConEnergia,
    KijiMood.melancholic => tx.animoMelancolico,
    KijiMood.focused => tx.animoConcentrado,
    KijiMood.romantic => tx.animoRomantico,
  };

  /// Cómo se llama en YouTube Music (en español y en inglés).
  List<String> get _names => switch (this) {
    KijiMood.happy => const ['sentirse bien', 'feel good', 'feel-good', 'feliz', 'happy'], // l10n-ignore
    KijiMood.calm => const ['calma', 'chill', 'relaja', 'relax'],
    KijiMood.energetic => const ['energía', 'energi', 'energy', 'ejercicio', 'workout'], // l10n-ignore
    KijiMood.melancholic => const ['trist', 'sad'],
    KijiMood.focused => const ['concentra', 'focus'],
    KijiMood.romantic => const ['romance', 'románt', 'romantic'], // l10n-ignore
  }; // l10n-ignore

  /// El ánimo de YouTube Music que le corresponde; null si no lo tiene (o todavía no llegó).
  YtMood? among(List<YtMood> moods) {
    for (final name in _names) {
      for (final mood in moods) {
        if (!mood.isGenre && mood.title.toLowerCase().contains(name)) return mood;
      }
    }
    return null;
  }

  /// «Según tu momento»: la hora del dispositivo, y nada más.
  static KijiMood forMoment(DateTime now) => switch (now.hour) {
    >= 6 && < 11 => KijiMood.happy,
    >= 11 && < 14 => KijiMood.energetic,
    >= 14 && < 18 => now.weekday >= DateTime.saturday ? KijiMood.happy : KijiMood.focused,
    >= 18 && < 22 => now.weekday >= DateTime.friday ? KijiMood.energetic : KijiMood.happy,
    _ => KijiMood.calm,
  };
}

/// Los géneros que se ven primero en «Explora por género», si YouTube los manda.
const _featured = ['pop', 'rock', 'hip', 'latin', 'electr', 'clásica', 'classical', 'jazz', 'r&b']; // l10n-ignore

/// [genres] con los más conocidos adelante y sin dos muy parecidos («Pop» y «Pop japonés») entre los primeros.
List<YtMood> featuredFirst(List<YtMood> genres) {
  final first = <YtMood>[];
  for (final word in _featured) {
    // El nombre más corto es el general: «Rock» y no «Rock en español».
    final match = genres.where((g) => !first.contains(g) && g.title.toLowerCase().contains(word)).toList()
      ..sort((a, b) => a.title.length.compareTo(b.title.length));
    if (match.isNotEmpty) first.add(match.first);
  }
  return [...first, ...genres.where((g) => !first.contains(g))];
}

/// Las décadas de «Sorpréndeme».
const decades = ['60', '70', '80', '90', '2000', '2010', '2020'];

/// Los países e idiomas de «Sorpréndeme», con el nombre con que se guardan.
const musicPlaceCodes = [
  'latin', 'spain', 'mexico', 'colombia', 'argentina', 'brazil', 'usa', 'uk', //
  'france', 'italy', 'germany', 'japan', 'korea', 'india', 'arabic', 'africa',
];

/// Cómo se llama uno de [musicPlaceCodes] en el idioma de la app.
String musicPlaceLabel(String code) => switch (code) {
  'latin' => tx.paisLatino,
  'spain' => tx.paisEspana,
  'mexico' => tx.paisMexico,
  'colombia' => tx.paisColombia,
  'argentina' => tx.paisArgentina,
  'brazil' => tx.paisBrasil,
  'usa' => tx.paisEstadosUnidos,
  'uk' => tx.paisReinoUnido,
  'france' => tx.paisFrancia,
  'italy' => tx.paisItalia,
  'germany' => tx.paisAlemania,
  'japan' => tx.paisJapon,
  'korea' => tx.paisCorea,
  'india' => tx.paisIndia,
  'arabic' => tx.paisArabe,
  _ => tx.paisAfrica,
};
