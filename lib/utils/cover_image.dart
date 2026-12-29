import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Una portada decodificada a lo justo para LLENAR un cuadro de [side] px reales, sea cuadrada, apaisada o vertical:
/// el lado corto queda en [side]. Con [ResizeImage] solo se puede fijar un lado: una vertical quedaba más angosta que
/// el cuadro y se veía borrosa. Nunca agranda la foto al decodificarla.
@immutable
class CoverImage extends ImageProvider<CoverImageKey> {
  const CoverImage(this.image, {required this.side});

  final ImageProvider image;
  final int side;

  /// A qué tamaño se decodifica una foto de [width] × [height].
  static ui.TargetImageSize targetFor(int width, int height, int side) {
    final short = width < height ? width : height;
    if (short <= side) return ui.TargetImageSize(width: width, height: height);
    return width < height ? ui.TargetImageSize(width: side) : ui.TargetImageSize(height: side);
  }

  @override
  ImageStreamCompleter loadImage(CoverImageKey key, ImageDecoderCallback decode) {
    final completer = image.loadImage(
      key.image,
      (buffer, {getTargetSize}) =>
          decode(buffer, getTargetSize: (width, height) => targetFor(width, height, key.side)),
    );
    // Como ResizeImage: si falla, que no quede guardada la falla.
    completer.addEphemeralErrorListener((_, _) {
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
    });
    return completer;
  }

  @override
  Future<CoverImageKey> obtainKey(ImageConfiguration configuration) {
    // Si la clave de adentro se sabe ya (archivo, internet), la de esta también: así una portada que está en memoria
    // se ve en el primer cuadro.
    final inner = image.obtainKey(configuration);
    CoverImageKey? now;
    final later = Completer<CoverImageKey>();
    inner.then((key) {
      now = CoverImageKey(key, side);
      later.complete(now);
    }, onError: later.completeError);
    return now != null ? SynchronousFuture(now!) : later.future;
  }

  @override
  bool operator ==(Object other) => other is CoverImage && other.image == image && other.side == side;

  @override
  int get hashCode => Object.hash(image, side);
}

/// Clave en la caché de imágenes de [CoverImage].
@immutable
class CoverImageKey {
  const CoverImageKey(this.image, this.side);

  final Object image;
  final int side;

  @override
  bool operator ==(Object other) => other is CoverImageKey && other.image == image && other.side == side;

  @override
  int get hashCode => Object.hash(image, side);
}
