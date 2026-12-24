import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../utils/cover_trim.dart';
import '../domain/downloaded_track.dart';
import 'download_service.dart';

/// Las descargas de antes de la 0.8.0 guardaron la portada chica de la búsqueda (120 px). Con
/// internet, en segundo plano y de a una, se baja la misma portada en alta calidad y se reemplaza
/// la guardada. El audio no se toca.
///
/// También las que Kiji recortó de más (0.9 y Kiji Dev): a una portada cuadrada con fondo liso le sacaba el fondo, y al
/// llenar el cuadro se veía borrosa y con otro encuadre. Se reconocen porque no son cuadradas ([sizeOf]).
class CoverUpgrade {
  CoverUpgrade({
    required this.coverUrlFor,
    required this.download,
    required this.replace,
    this.sizeOf,
    this.pause = const Duration(seconds: 1),
  });

  /// La portada de la canción en YouTube Music (null si no se pudo saber).
  final Future<String?> Function(String videoId) coverUrlFor;

  /// Baja la portada en alta calidad; devuelve el nombre del archivo nuevo (null si falló).
  final Future<String?> Function(String videoId, String url) download;

  /// Anota el archivo nuevo en el índice y borra el viejo.
  final Future<void> Function(String videoId, String fileName) replace;

  /// Ancho y alto de una portada ya guardada (null si no se sabe).
  final Future<(int, int)?> Function(String fileName)? sizeOf;

  /// Entre una y otra, para no competir con lo que suena.
  final Duration pause;

  /// Las que todavía tienen la portada vieja (o ninguna).
  static bool needsUpgrade(DownloadedTrack track) =>
      !(track.thumbnailFileName?.endsWith(DownloadService.hqThumbnailSuffix) ?? false);

  /// ¿Quedó recortada? Las de ahora ([DownloadService.fullThumbnailSuffix]) nunca.
  Future<bool> _wasTrimmed(DownloadedTrack track) async {
    final name = track.thumbnailFileName;
    if (name == null || sizeOf == null || name.endsWith(DownloadService.fullThumbnailSuffix)) return false;
    final size = await sizeOf!(name);
    return size != null && !isSquareCover(size.$1, size.$2);
  }

  /// Mejora las que hagan falta. Si fallan 3 seguidas (sin internet, YouTube no responde), deja
  /// el resto para la próxima vez que se abra Kiji. Devuelve cuántas se mejoraron.
  Future<int> run(Iterable<DownloadedTrack> tracks, {void Function(String videoId, String fileName)? onDone}) async {
    final pending = [
      for (final track in tracks)
        if (needsUpgrade(track) || await _wasTrimmed(track)) track,
    ];
    if (pending.isEmpty) return 0;
    debugPrint('=== DESCARGAS: ${pending.length} portadas para mejorar en segundo plano ===');
    var done = 0, failures = 0;
    for (final track in pending) {
      if (failures >= 3) {
        debugPrint('=== DESCARGAS: portadas, se sigue la próxima vez ($done mejoradas) ===');
        break;
      }
      try {
        final url = await coverUrlFor(track.videoId);
        final fileName = url == null ? null : await download(track.videoId, url);
        if (fileName == null) {
          failures++;
          continue;
        }
        failures = 0;
        await replace(track.videoId, fileName);
        onDone?.call(track.videoId, fileName);
        done++;
      } catch (error) {
        failures++;
        debugPrint('=== DESCARGAS: no se pudo mejorar la portada de ${track.videoId}: $error ===');
      }
      await Future<void>.delayed(pause);
    }
    if (done > 0) debugPrint('=== DESCARGAS: $done portadas mejoradas a alta calidad ===');
    return done;
  }
}
