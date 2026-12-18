import 'package:flutter/painting.dart';

import '../../../theme/kiji_tokens.dart';

/// "Ícono a juego con el estilo" (0.8.3): qué ícono le toca a cada estilo. Nocturne, uno por
/// acento (con un acento propio, el de los cinco que más se le parezca: Android no puede dibujar
/// íconos nuevos, solo elegir entre los que trae la app); Grafito y Papel, el suyo.
const appIconVariants = [
  'nocturne', 'aurora', 'ember', 'mint', 'ocean', 'graphite', 'paper', //
  'marea', 'recorte', 'consola', 'tocadiscos', //
  'neon', 'neon_lima', 'minimal', 'minimal_dark', 'pastel', 'pastel_lila',
];

/// Paquetes de íconos (1.0, Apariencia → Ícono de la app): las variantes agrupadas. Todas son el
/// mismo logo de onda con otros colores (Android no puede dibujar íconos nuevos: cada una es un
/// alias del lanzador que ya viene en la app; ver `tool/make_style_icons.py`).
const appIconPacks = <String, List<String>>{
  'kiji': ['nocturne', 'aurora', 'ember', 'mint', 'ocean'],
  'styles': ['graphite', 'paper', 'marea', 'recorte', 'consola', 'tocadiscos'],
  'neon': ['neon', 'neon_lima'],
  'minimal': ['minimal', 'minimal_dark'],
  'pastel': ['pastel', 'pastel_lila'],
};

/// Los colores de cada variante (fondo, primera barra, última), los mismos de
/// `tool/make_style_icons.py` (lo comprueba `test/app_icon_test.dart`): para dibujar la vista previa.
const appIconColors = <String, (int, int, int)>{
  'nocturne': (0xFF0B0B14, 0xFF7C5CFF, 0xFF3DF5FF),
  'aurora': (0xFF0B0B14, 0xFF3DFFA8, 0xFF7C5CFF),
  'ember': (0xFF0B0B14, 0xFFFF7A45, 0xFFFF3D8B),
  'mint': (0xFF0B0B14, 0xFF2EE6A6, 0xFF3DB8FF),
  'ocean': (0xFF0B0B14, 0xFF3D7BFF, 0xFF3DF5FF),
  'graphite': (0xFF0F0F10, 0xFFFFFFFF, 0xFF8E8E93),
  'paper': (0xFFF3F1EC, 0xFF1C1A17, 0xFFB4462B),
  'marea': (0xFF041218, 0xFF2EE6D0, 0xFF3D8BFF),
  'recorte': (0xFFF6EFE2, 0xFF141414, 0xFFC8102E),
  'consola': (0xFF050805, 0xFF39FF7A, 0xFF39FF7A),
  'tocadiscos': (0xFF140D08, 0xFFFFB347, 0xFFE8704A),
  'neon': (0xFF0A0014, 0xFFFF3DF5, 0xFF3DF5FF),
  'neon_lima': (0xFF0A0F00, 0xFFC6FF3D, 0xFF3DFFA8),
  'minimal': (0xFFFFFFFF, 0xFF111111, 0xFF111111),
  'minimal_dark': (0xFF000000, 0xFFFFFFFF, 0xFFFFFFFF),
  'pastel': (0xFFFFF4E8, 0xFFF28DB2, 0xFF6CC4DD),
  'pastel_lila': (0xFFFBF7FF, 0xFF9C84E8, 0xFFE58FC0),
};

/// El ícono que toca: el elegido a mano ([chosen], una de [appIconVariants] o [defaultAppIcon]);
/// si no hay uno elegido, el del estilo con "Ícono a juego con el estilo"; si no, el de siempre.
String desiredAppIcon({required String chosen, required bool matchStyle, required KijiStyle style, required String accent, int? customAccent}) {
  if (chosen == defaultAppIcon || appIconVariants.contains(chosen)) return chosen;
  if (!matchStyle) return defaultAppIcon;
  return appIconFor(style: style, accent: accent, customAccent: customAccent);
}

/// El ícono de siempre (opción apagada).
const defaultAppIcon = 'default';

String appIconFor({required KijiStyle style, required String accent, int? customAccent}) {
  switch (style) {
    case KijiStyle.marea:
      return 'marea';
    case KijiStyle.tocadiscos:
      return 'tocadiscos';
    case KijiStyle.consola:
      return 'consola';
    case KijiStyle.recorte:
      return 'recorte';
    case KijiStyle.graphite:
      return 'graphite';
    case KijiStyle.paper:
      return 'paper';
    case KijiStyle.nocturne:
      if (KijiPalette.accents.containsKey(accent)) return accent;
      if (customAccent == null) return 'nocturne';
      return nearestAccent(Color(customAccent));
  }
}

/// El acento de Kiji más parecido a [color] (por el tono; sin saturación, el de siempre).
String nearestAccent(Color color) {
  final hsv = HSVColor.fromColor(color);
  if (hsv.saturation < 0.15) return 'nocturne';
  var best = 'nocturne';
  var bestDistance = double.infinity;
  for (final MapEntry(key: name, value: (first, _)) in KijiPalette.accents.entries) {
    final hue = HSVColor.fromColor(first).hue;
    final raw = (hue - hsv.hue).abs();
    final distance = raw > 180 ? 360 - raw : raw;
    if (distance < bestDistance) {
      bestDistance = distance;
      best = name;
    }
  }
  return best;
}

/// Cambia el ícono de la app (Android: alias del lanzador; Windows: ícono de la ventana).
abstract class AppIconChanger {
  const AppIconChanger();

  /// Hay íconos por estilo en esta plataforma.
  bool get supported;

  /// Android: el cambio puede cerrar la app un momento en algunos lanzadores, así que se aplica
  /// al salir de Kiji y sin música. Windows: al momento.
  bool get appliesOnExit;

  /// El ícono que tiene ahora ([defaultAppIcon] si es el de siempre).
  Future<String> current();

  /// Pone [variant] (una de [appIconVariants] o [defaultAppIcon]). false si no se pudo.
  Future<bool> apply(String variant);
}
