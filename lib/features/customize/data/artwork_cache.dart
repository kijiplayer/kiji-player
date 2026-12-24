import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../system_media/data/cover_art.dart';
import '../../../utils/cover_trim.dart';

/// Nombre de archivo estable para una URL (FNV-1a de 64 bits en hex).
String artworkCacheName(String url) {
  var hash = 0xcbf29ce484222325;
  for (final byte in utf8.encode(url)) {
    hash ^= byte;
    hash = (hash * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
  }
  return '${hash.toUnsigned(64).toRadixString(16).padLeft(16, '0')}.img';
}

/// Carátulas guardadas en el dispositivo: las de lo importado se
/// bajan una vez y después se ven sin internet. Es caché: se puede borrar y
/// no va en la copia de seguridad.
class ArtworkCache {
  ArtworkCache({Future<Directory> Function()? directory, Dio? dio})
      : _directory = directory ?? getApplicationSupportDirectory,
        _dio = dio ?? Dio(BaseOptions(receiveTimeout: const Duration(seconds: 20)));

  final Future<Directory> Function() _directory;
  final Dio _dio;

  Future<Directory> folder() async => Directory(p.join((await _directory()).path, 'artwork'));

  /// Clave de la carátula incluida en un archivo de música local.
  static String fileKey(String path) => 'file:$path';

  /// Guarda una carátula ya en memoria (por ejemplo, la incluida en un
  /// archivo de música) bajo [key].
  Future<void> saveBytes(String key, List<int> bytes) async {
    final dir = await folder();
    await dir.create(recursive: true);
    final target = File(p.join(dir.path, artworkCacheName(key)));
    final temp = File('${target.path}.part');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(target.path);
  }

  /// Las que Kiji recortó de más antes de la 1.0 (portadas cuadradas con fondo liso): se bajan otra vez, enteras. Una
  /// sola vez; si no hay internet, la próxima. [urls]: las de las canciones guardadas.
  Future<int> restoreTrimmed(Iterable<String> urls) async {
    final dir = await folder();
    if (!await dir.exists()) return 0;
    final mark = File(p.join(dir.path, 'encuadre.txt'));
    if (await mark.exists()) return 0;
    var done = 0, failed = 0;
    for (final url in urls.map(fullThumbnailUrl).toSet()) {
      final file = File(p.join(dir.path, artworkCacheName(url)));
      if (!await file.exists()) continue;
      final size = await coverFileSize(file.path);
      if (size == null || isSquareCover(size.$1, size.$2)) continue;
      // Se reemplaza recién con la nueva en la mano: mientras tanto se sigue viendo la que hay.
      await _fetch(url, file) ? done++ : failed++;
      if (failed >= 3) break;
    }
    if (failed == 0) await mark.writeAsString('1', flush: true);
    if (done > 0) debugPrint('=== CARATULAS: $done recuperadas enteras ===');
    return done;
  }

  /// Baja [url] a [target]. false si no se pudo (queda como estaba).
  Future<bool> _fetch(String url, File target) async {
    try {
      final response = await _dio.get<List<int>>(url, options: Options(responseType: ResponseType.bytes));
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) return false;
      final temp = File('${target.path}.part');
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(target.path);
      // Sin las franjas negras (o lisas) de las miniaturas de video (0.9). Las cuadradas no se tocan.
      await trimCoverFile(target.path);
      return true;
    } catch (error) {
      debugPrint('=== CARATULAS: no se pudo bajar una carátula: ${error.runtimeType} ===');
      return false;
    }
  }

  /// Baja las que falten, de a [concurrency] a la vez, siempre en alta calidad (las de YouTube
  /// Music vienen chicas en la URL; se guardan a [fullCoverPixels]). Devuelve cuántas bajó.
  Future<int> download(Iterable<String> urls, {int concurrency = 4}) async {
    final dir = await folder();
    await dir.create(recursive: true);
    final pending = [
      for (final url in urls.map(fullThumbnailUrl).toSet())
        if (url.startsWith('http') && !File(p.join(dir.path, artworkCacheName(url))).existsSync()) url,
    ];
    var done = 0;
    var next = 0;
    Future<void> worker() async {
      while (next < pending.length) {
        final url = pending[next++];
        if (await _fetch(url, File(p.join(dir.path, artworkCacheName(url))))) done++;
      }
    }

    await Future.wait([for (var i = 0; i < concurrency; i++) worker()]);
    if (pending.isNotEmpty) debugPrint('=== CARATULAS: guardadas $done de ${pending.length} ===');
    return done;
  }
}

final artworkCacheProvider = Provider<ArtworkCache>((ref) => ArtworkCache());

final artworkFolderProvider = FutureProvider<Directory>((ref) => ref.read(artworkCacheProvider).folder());
