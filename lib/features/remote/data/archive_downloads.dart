// l10n-ignore-file: nombres de archivos y campos de JSON (no se muestran).
//
// Descargas de «Música libre en FLAC»: el FLAC tal cual lo publica el Internet Archive, en
// `<appSupport>/free_music/<identificador>/`, con la licencia y el enlace del disco guardados en el
// índice y en un `LICENCIA.txt` junto a los archivos. Solo se bajan discos con una licencia que lo
// permita (ver `archiveLicense`).
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../models/track.dart';
import '../../../utils/json_file.dart';
import 'internet_archive.dart';

/// Una canción bajada, con la licencia de su disco.
class ArchiveDownload {
  const ArchiveDownload({
    required this.track,
    required this.path,
    required this.licenseUrl,
    required this.licenseCode,
    required this.pageUrl,
  });

  /// La canción como suena (con `thumbnailUrl` apuntando a la portada guardada, si se pudo bajar).
  final Track track;
  final String path;
  final String licenseUrl;

  /// «CC BY 4.0», «CC0 1.0» o vacío (dominio público).
  final String licenseCode;
  final String pageUrl;

  Map<String, dynamic> toJson() => {
    'track': track.toJson(),
    'path': path,
    'licenseUrl': licenseUrl,
    'licenseCode': licenseCode,
    'pageUrl': pageUrl,
  };

  static ArchiveDownload? fromJson(Map<String, dynamic> json) {
    try {
      return ArchiveDownload(
        track: Track.fromJson((json['track'] as Map).cast<String, dynamic>()),
        path: json['path'] as String,
        licenseUrl: json['licenseUrl'] as String? ?? '',
        licenseCode: json['licenseCode'] as String? ?? '',
        pageUrl: json['pageUrl'] as String? ?? '',
      );
    } catch (error) {
      debugPrint('=== MUSICA LIBRE: una descarga guardada no se pudo leer (${error.runtimeType}) ===');
      return null;
    }
  }
}

@immutable
class ArchiveDownloadsState {
  const ArchiveDownloadsState({this.saved = const {}, this.progress = const {}});

  /// Por id de canción.
  final Map<String, ArchiveDownload> saved;

  /// Discos bajándose: identificador → avance (0 a 1).
  final Map<String, double> progress;

  ArchiveDownloadsState copyWith({Map<String, ArchiveDownload>? saved, Map<String, double>? progress}) =>
      ArchiveDownloadsState(saved: saved ?? this.saved, progress: progress ?? this.progress);
}

/// Carpeta base (se cambia en las pruebas).
final freeMusicFolderProvider = Provider<Future<String> Function()>(
  (ref) => () async => p.join((await getApplicationSupportDirectory()).path, 'free_music'),
);

final archiveDioProvider = Provider<Dio>(
  (ref) => Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 60))),
);

/// Nombre de archivo seguro (sin carpetas ni caracteres raros).
String safeFileName(String name) {
  final clean = name.split('/').last.replaceAll(RegExp(r'[<>:"\\|?*\x00-\x1F]'), '_').trim();
  return clean.isEmpty ? 'audio.flac' : clean;
}

/// El texto de `LICENCIA.txt` (bilingüe: el archivo queda en el disco aunque cambie el idioma).
String licenseFileText(ArchiveAlbum album) {
  final license = album.license.publicDomain ? 'Dominio público / Public domain' : album.license.code;
  return [
    album.title,
    if (album.creator.isNotEmpty) album.creator,
    '',
    'Licencia / License: $license',
    album.license.link,
    '',
    'Fuente / Source: Internet Archive',
    album.pageUrl,
    '',
  ].join('\n');
}

class ArchiveDownloadsNotifier extends Notifier<ArchiveDownloadsState> {
  JsonFile? _index;
  Future<void>? _loading;
  final Map<String, CancelToken> _cancel = {};

  @override
  ArchiveDownloadsState build() {
    unawaited(Future.microtask(ready));
    return const ArchiveDownloadsState();
  }

  Future<String> _folder() => ref.read(freeMusicFolderProvider)();

  Future<JsonFile> _jsonFile() async =>
      _index ??= JsonFile(p.join(await _folder(), 'index.json'), logTag: 'MUSICA LIBRE');

  Future<void> ready() => _loading ??= () async {
    try {
      final data = await (await _jsonFile()).read();
      if (data is! List) return;
      final saved = <String, ArchiveDownload>{};
      for (final item in data.whereType<Map>()) {
        final download = ArchiveDownload.fromJson(item.cast<String, dynamic>());
        if (download != null && await File(download.path).exists()) saved[download.track.id] = download;
      }
      state = state.copyWith(saved: saved);
    } catch (error) {
      debugPrint('=== MUSICA LIBRE: no se pudo leer el índice (${error.runtimeType}) ===');
    }
  }();

  Future<void> _save() async => (await _jsonFile()).write([for (final d in state.saved.values) d.toJson()]);

  /// El archivo bajado de [trackId], si existe.
  Future<File?> fileFor(String trackId) async {
    await ready();
    final download = state.saved[trackId];
    if (download == null) return null;
    final file = File(download.path);
    return await file.exists() ? file : null;
  }

  /// Baja las canciones de [detail] que falten. Devuelve cuántas quedaron bajadas.
  Future<int> downloadAlbum(ArchiveAlbumDetail detail) async {
    await ready();
    final album = detail.album;
    if (state.progress.containsKey(album.identifier)) return 0;
    final dio = ref.read(archiveDioProvider);
    final cancel = _cancel[album.identifier] = CancelToken();
    final dir = Directory(p.join(await _folder(), safeFileName(album.identifier)));
    final pending = [for (final t in detail.tracks) if (!state.saved.containsKey(t.id)) t];
    final total = pending.fold<int>(0, (sum, t) => sum + (t.sizeBytes ?? 0));
    var done = 0;
    var count = 0;
    void progress(double value) =>
        state = state.copyWith(progress: {...state.progress, album.identifier: value.clamp(0.0, 1.0)});
    progress(0);
    try {
      await dir.create(recursive: true);
      await File(p.join(dir.path, 'LICENCIA.txt')).writeAsString(licenseFileText(album));
      String? cover;
      try {
        final coverFile = File(p.join(dir.path, 'cover.jpg'));
        if (!await coverFile.exists()) await dio.download(album.coverUrl, coverFile.path, cancelToken: cancel);
        cover = coverFile.path;
      } catch (error) {
        if (cancel.isCancelled) rethrow;
        debugPrint('=== MUSICA LIBRE: sin portada para ${album.identifier} (${error.runtimeType}) ===');
      }
      for (final (i, track) in pending.indexed) {
        final name = track.id.substring(track.id.indexOf('/') + 1);
        final target = File(p.join(dir.path, safeFileName(name)));
        final partial = File('${target.path}.part');
        await dio.download(
          track.audioUrl,
          partial.path,
          cancelToken: cancel,
          onReceiveProgress: (received, size) {
            final whole = total > 0 ? total : (size > 0 ? size * pending.length : 0);
            progress(whole > 0 ? (done + received) / whole : (i / pending.length));
          },
        );
        if (await target.exists()) await target.delete();
        await partial.rename(target.path);
        done += track.sizeBytes ?? await target.length();
        count++;
        final saved = ArchiveDownload(
          track: cover == null ? track : track.copyWith(thumbnailUrl: cover),
          path: target.path,
          licenseUrl: album.license.link,
          licenseCode: album.license.code,
          pageUrl: album.pageUrl,
        );
        state = state.copyWith(saved: {...state.saved, track.id: saved});
        await _save();
      }
      debugPrint('=== MUSICA LIBRE: ${album.identifier} bajado ($count canciones) ===');
    } catch (error) {
      debugPrint('=== MUSICA LIBRE: la descarga de ${album.identifier} se cortó (${error.runtimeType}) ===');
      if (!cancel.isCancelled) rethrow;
    } finally {
      _cancel.remove(album.identifier);
      state = state.copyWith(progress: {...state.progress}..remove(album.identifier));
    }
    return count;
  }

  void cancel(String identifier) => _cancel[identifier]?.cancel();

  /// Borra las canciones bajadas de [identifier] (y su carpeta).
  Future<void> removeAlbum(String identifier) async {
    await ready();
    final dir = Directory(p.join(await _folder(), safeFileName(identifier)));
    state = state.copyWith(
      saved: {
        for (final e in state.saved.entries)
          if (!e.key.startsWith('ia-$identifier/')) e.key: e.value,
      },
    );
    await _save();
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (error) {
      debugPrint('=== MUSICA LIBRE: no se pudo borrar la carpeta de $identifier (${error.runtimeType}) ===');
    }
  }
}

final archiveDownloadsProvider = NotifierProvider<ArchiveDownloadsNotifier, ArchiveDownloadsState>(
  ArchiveDownloadsNotifier.new,
);
