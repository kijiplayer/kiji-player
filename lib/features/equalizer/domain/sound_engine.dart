import 'dart:math' as math;

import 'package:kiji_player/l10n/l10n.dart';

/// Las bandas reales del ecualizador del dispositivo.
class EqBands {
  const EqBands({required this.centers, required this.minDb, required this.maxDb});
  final List<double> centers;
  final double minDb;
  final double maxDb;
}

/// Refuerzo de bajos al máximo, en dB (igual en la PC y en Android: `BASS_DB` en SoundEffects.kt).
const maxBassDb = 10.0;

/// Cuánto pueden subir el ecualizador y los bajos sin bajar el volumen (la música ya trae algo de
/// margen). Lo que pase de esto se compensa (ver [headroomGain]).
const safeBoostDb = 3.0;

/// Margen de seguridad: el volumen (de 0 a 1) que evita que la música sature cuando el
/// ecualizador o el refuerzo de bajos suben mucho. Ni Windows (su libavfilter no trae limitador) ni
/// el ecualizador de Android cuidan eso. Se baja solo lo que pase de [safeBoostDb] en la banda que
/// más sube (con los bajos sumados en las graves): el cambio es parejo y casi no se nota.
double headroomGain({required List<double> centers, required List<double> gains, double bass = 0}) {
  final bassDb = bass.clamp(0, 1) * maxBassDb;
  var peak = gains.isEmpty ? bassDb : 0.0;
  for (var i = 0; i < gains.length && i < centers.length; i++) {
    final boost = gains[i] + (centers[i] <= 160 ? bassDb : 0);
    if (boost > peak) peak = boost;
  }
  final cut = peak - safeBoostDb;
  return cut <= 0 ? 1 : math.pow(10, -cut / 20).toDouble();
}

/// Reverb: pocos modos claros.
enum ReverbMode {
  off,
  room,
  stadium;

  String get label => switch (this) {
    ReverbMode.off => tx.reverbApagado,
    ReverbMode.room => tx.reverbSala,
    ReverbMode.stadium => tx.reverbEstadio,
  };
}

/// Qué efectos hay en este dispositivo. Los que no hay no se muestran.
class SoundCapabilities {
  const SoundCapabilities({this.bass = false, this.reverb = false, this.spatial = false});
  final bool bass;
  final bool reverb;

  /// Sonido 8D (Android 9+, con DynamicsProcessing; Windows, con el volumen de cada oído).
  final bool spatial;
}

/// Lo que tiene que sonar ahora (ya resuelto el perfil y la salida).
class SoundMix {
  const SoundMix({
    required this.enabled,
    required this.gains,
    this.bass = 0,
    this.reverb = ReverbMode.off,
    this.spatial = false,
    this.headroom = 1,
  });

  /// El interruptor "Efectos": apagado, nada se aplica.
  final bool enabled;

  /// dB por banda (las de [SoundEngine.bands]).
  final List<double> gains;

  /// Refuerzo de bajos, 0–1.
  final double bass;
  final ReverbMode reverb;

  /// Sonido 8D: la música gira alrededor de la cabeza.
  final bool spatial;

  /// Margen de seguridad (ver [headroomGain]), para el motor que lo aplica él mismo ([SoundEngine.ownsHeadroom]).
  final double headroom;
}

/// Los efectos de sonido del sistema, detrás de una interfaz: en Android, los efectos de audio
/// del sistema (ecualizador, BassBoost, PresetReverb); en la PC, filtros de mpv.
abstract class SoundEngine {
  /// Hay ecualizador en este dispositivo.
  bool get isSupported;

  /// Las bandas; en Android se completa cuando el reproductor ya cargó algo. null sin ecualizador.
  Future<EqBands?> bands();

  Future<SoundCapabilities> capabilities();

  /// La sesión de audio del reproductor (solo Android: los efectos nativos se le enganchan).
  void setAudioSession(int? id) {}

  Future<void> apply(SoundMix mix);

  /// Si el ecualizador anda ahora (Android: puede no poder crearse un rato si el sistema se quedó
  /// sin efectos). false: la música suena igual, sin él, y Sonido lo avisa suave.
  Stream<bool> get availability => const Stream.empty();

  /// Si el motor aplica él mismo el margen ([SoundMix.headroom]), antes de sus efectos. Mientras no lo diga, el margen va
  /// en el volumen del reproductor. En Android el volumen se aplica DESPUÉS del ecualizador de 10 bandas y su
  /// limitador: ahí el margen no evitaba nada y la música bajaba dos veces.
  Stream<bool> get ownsHeadroom => const Stream.empty();

  /// Suelta lo que tenga tomado (efectos del sistema).
  Future<void> dispose() async {}
}
