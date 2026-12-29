import 'dart:async';

import 'package:flutter/widgets.dart';

/// La primera imagen espera a [ready] (como mucho, [limit]); mientras tanto sigue la pantalla de arranque del sistema.
///
/// Kiji la usa con los ajustes: si no, aparecía con el estilo de fábrica antes de pasar al elegido. Era un instante, pero
/// un segundo entero la primera vez después de actualizar en Android.
void holdFirstFrameFor(Future<void> ready, {Duration limit = const Duration(seconds: 1)}) {
  final binding = WidgetsBinding.instance..deferFirstFrame();
  unawaited(
    ready
        .then<void>((_) {})
        .timeout(limit, onTimeout: () {})
        .catchError((Object error) => debugPrint('=== INICIO: los ajustes fallaron al abrir: $error ==='))
        .whenComplete(binding.allowFirstFrame),
  );
}
