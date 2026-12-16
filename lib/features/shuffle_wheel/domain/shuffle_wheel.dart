import 'dart:math';

import '../../../models/track.dart';

/// De dónde sale una canción de la ruleta «Aleatorio».
enum WheelSource { library, youtube }

class WheelItem {
  const WheelItem(this.track, this.source);

  final Track track;
  final WheelSource source;
}

/// Una vuelta: las portadas del anillo (como mucho [ShuffleWheelLogic.slots]) y cuál gana.
class WheelSpin {
  const WheelSpin(this.items, this.winnerIndex);

  final List<WheelItem> items;
  final int winnerIndex;

  WheelItem get winner => items[winnerIndex];
}

/// La ruleta «Aleatorio» de Inicio (1.0). Completamente al azar: todas las canciones posibles
/// (biblioteca y, con conexión, YouTube) tienen la misma chance, sin pesos. Nunca gana la misma
/// canción dos veces seguidas. Todo se calcula en el dispositivo.
abstract final class ShuffleWheelLogic {
  /// Portadas sobre el anillo.
  static const slots = 12;

  /// Junta las candidatas: primero la biblioteca (una canción descargada o guardada cuenta como
  /// tuya) y, si hay conexión, las de YouTube que no estén ya en ella. Sin repetidas.
  static List<WheelItem> pool({required Iterable<Track> library, Iterable<Track> youtube = const [], required bool online}) {
    final seen = <String>{};
    return [
      for (final t in library)
        if (seen.add(t.id)) WheelItem(t, WheelSource.library),
      if (online)
        for (final t in youtube)
          if (seen.add(t.id)) WheelItem(t, WheelSource.youtube),
    ];
  }

  /// Elige la ganadora al azar entre [pool] (sin repetir [lastWinnerId] si hay otra opción) y
  /// arma el anillo: la ganadora y hasta 11 más, también al azar, en lugares al azar.
  /// Null si no hay ninguna canción.
  static WheelSpin? spin(List<WheelItem> pool, {String? lastWinnerId, required Random random}) {
    if (pool.isEmpty) return null;
    final allowed = pool.length > 1 ? [for (final i in pool) if (i.track.id != lastWinnerId) i] : pool;
    final candidates = allowed.isEmpty ? pool : allowed;
    final winner = candidates[random.nextInt(candidates.length)];
    final rest = [for (final i in pool) if (i.track.id != winner.track.id) i]..shuffle(random);
    final ring = rest.take(slots - 1).toList();
    final winnerIndex = random.nextInt(ring.length + 1);
    ring.insert(winnerIndex, winner);
    return WheelSpin(ring, winnerIndex);
  }

  /// Giro (en vueltas, 1 = 360°) para dejar [index] de [count] bajo el punto de arriba, desde
  /// [from], con al menos [turns] vueltas completas. El índice 0 está arriba con giro 0; el anillo
  /// gira en sentido horario.
  static double targetTurns({required double from, required int index, required int count, int turns = 3}) {
    // Con el anillo girado r vueltas, la portada i queda en i/count + r: arriba cuando eso es entero.
    final wanted = (-index / count) % 1.0;
    final base = from.floorToDouble() + turns;
    var target = base + wanted;
    if (target - from < turns) target += 1;
    return target;
  }

  /// Cuántas portadas pasaron por el punto de arriba entre [from] y [to] (para la vibración leve).
  static int ticksBetween(double from, double to, int count) => ((to * count).floor() - (from * count).floor()).abs();
}
