import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Pone canciones en un [AudioPlayer] sin que quede trabado.
///
/// just_audio (0.10.6, la última) crea el reproductor del sistema con la primera canción. Si otra carga lo interrumpe
/// en ese momento (play apenas se abre Kiji, dos canciones tocadas seguidas), se queda con un reproductor fallido y
/// desde ahí **toda** carga termina en «Loading interrupted», hasta reiniciar la app (24/12/2026; la 0.9.0 también lo
/// tiene). Soltarlo con `stop()` lo arregla.
class PlayerOpener {
  int _calls = 0;

  /// La carga que está creando el reproductor (0: ninguna).
  int _creating = 0;

  bool get creating => _creating != 0;

  static const maxAttempts = 3;

  /// Corre [load], que pone una fuente en [player]. [current]: si Kiji todavía quiere esta canción (false: ya se
  /// eligió otra, y que la interrumpan es lo normal).
  Future<void> open(AudioPlayer player, Future<void> Function() load, {required bool Function() current}) async {
    for (var attempt = 1; ; attempt++) {
      // Otra carga todavía lo está creando: se suelta primero. Así no se traba, ni hay que esperar a que esa termine.
      final wasCreating = creating;
      if (wasCreating) unawaited(player.stop());
      final call = ++_calls;
      _creating = wasCreating || player.processingState == ProcessingState.idle ? call : 0;
      try {
        await load();
        return;
      } on PlayerInterruptedException {
        if (!current() || attempt == maxAttempts) rethrow;
        // Nadie eligió otra canción y aun así dice «interrumpida»: quedó trabado.
        debugPrint('=== REPRODUCCION: el reproductor quedó a medio crear; se suelta y se carga otra vez ===');
        _creating = call;
        await player.stop();
        if (!current()) rethrow;
      } finally {
        if (_creating == call) _creating = 0;
      }
    }
  }
}
