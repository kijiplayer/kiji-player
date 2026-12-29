import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../migrations/data_migrations.dart';
import '../../style/data/background_store.dart' show BackgroundStore;
import '../domain/backup_manifest.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Archivos de Kiji que van en la copia (relativos a la carpeta de datos).
/// La cola que suena, las cachés y el audio descargado no van.
const backedUpFiles = [
  'settings.json',
  'equalizer.json',
  'playlists.json',
  'favorites.json',
  'history.json',
  'imports.json',
  'library_folders.json',
  // Título, artista y foto personalizados de cada canción.
  'track_overrides.json',
  // Portadas elegidas para álbumes y carpetas de la música del equipo (las fotos van en covers/).
  'group_covers.json',
  // Reacciones de teatro (tomates y rosas de cada canción).
  'theater.json',
  // Rachas (0.9): los días, la mejor racha y los logros.
  'streaks.json',
  // Lo leído de YouTube Music (0.9). Los vínculos de cada playlist van en playlists.json.
  'yt_sync.json',
  // Registro de escucha (1.0): Tu semana, Tu resumen y los logros.
  'listening_stats.json',
  // Servidores y carpetas en red (1.0), sin contraseñas: esas no salen del dispositivo.
  'remote/servers.json',
  // Versión del formato de los datos: al restaurar una copia vieja se ponen al día.
  dataVersionFile,
];

/// Los que las copias anteriores a la 1.0 no traen: si faltan, los de ahora se quedan (que no estén
/// no significa que estuvieran vacíos).
const newerFiles = {'listening_stats.json', 'remote/servers.json'};

/// La lista de descargas va aparte: al restaurar no se pisa el índice (los
/// archivos de audio no están en la copia); se ofrece volver a bajarlas.
const _downloadsIndex = 'downloads/index.json';
const downloadsListEntry = 'downloads_list.json';

/// Carátulas personalizadas: todo lo que haya en esta carpeta.
const coversFolder = 'covers';

/// Carpetas que van enteras en la copia: las fotos propias, los fondos (el general y los de cada
/// canción). Un archivo de más de [maxFolderFileBytes] (un video largo) no entra.
const backedUpFolders = [coversFolder, 'backgrounds', 'backgrounds/canciones'];
const maxFolderFileBytes = 40 * 1024 * 1024;

/// Los videos de fondo solo van en "Exportar a un archivo": la copia diaria (se guardan 7) y la de
/// antes de restaurar quedan chicas.
bool isBackgroundVideo(String path) =>
    BackgroundStore.videoExtensions.contains(p.extension(path).replaceFirst('.', '').toLowerCase());

/// Una canción de la lista de descargas de la copia.
class BackupDownload {
  const BackupDownload({
    required this.videoId,
    required this.title,
    required this.artist,
    this.album,
    this.durationMs = 0,
  });
  final String videoId;
  final String title;
  final String artist;
  final String? album;
  final int durationMs;
}

/// Lo que se ve antes de restaurar.
class BackupPreview {
  const BackupPreview({required this.file, required this.manifest, required this.downloads});
  final File file;
  final BackupManifest manifest;
  final List<BackupDownload> downloads;
}

class BackupException implements Exception {
  const BackupException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Crea, lista, revisa y restaura copias. Sin estado: recibe las carpetas.
class BackupService {
  const BackupService({required this.dataDirectory, this.platform});

  /// Carpeta de datos de Kiji (`getApplicationSupportDirectory`).
  final Future<Directory> Function() dataDirectory;

  /// Para el manifiesto (en los tests, fijo).
  final String? platform;

  /// Hace una copia en [folder] y borra las que sobran (quedan 7). Con [includeVideos] (solo
  /// "Exportar a un archivo") también van los videos de fondo.
  Future<File> create(Directory folder, {String reason = 'manual', DateTime? now, bool includeVideos = false}) async {
    final when = now ?? DateTime.now();
    final data = await dataDirectory();
    final archive = Archive();
    final included = <String>[];

    void add(String name, List<int> bytes) {
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
      included.add(name);
    }

    for (final name in backedUpFiles) {
      final file = File(p.join(data.path, name));
      if (await file.exists()) add(name, await file.readAsBytes());
    }
    final downloads = File(p.join(data.path, _downloadsIndex));
    if (await downloads.exists()) add(downloadsListEntry, await downloads.readAsBytes());
    var coverCount = 0;
    for (final folderName in backedUpFolders) {
      final dir = Directory(p.join(data.path, folderName));
      if (!await dir.exists()) continue;
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        if (!includeVideos && isBackgroundVideo(entity.path)) continue;
        if (await entity.length() > maxFolderFileBytes) {
          debugPrint('=== COPIA: un archivo de $folderName es muy grande y no entra ===');
          continue;
        }
        add('$folderName/${p.basename(entity.path)}', await entity.readAsBytes());
        if (folderName == coversFolder) coverCount++;
      }
    }

    final manifest = BackupManifest(
      createdAt: when,
      platform: platform ?? (kIsWeb ? 'web' : Platform.operatingSystem),
      reason: reason,
      files: List.of(included),
      counts: _count(archive, coverCount),
    );
    final manifestBytes = utf8.encode(const JsonEncoder.withIndent('  ').convert(manifest.toJson()));
    archive.addFile(ArchiveFile('manifest.json', manifestBytes.length, manifestBytes));

    await folder.create(recursive: true);
    final name = backupFileName(when, suffix: reason == 'antes-de-restaurar' ? reason : null);
    final target = File(p.join(folder.path, name));
    final temp = File('${target.path}.tmp');
    // El zip se arma en otro isolate: con fotos y fondos puede pesar varios MB y trabaría la app.
    final zipped = await Isolate.run(() => ZipEncoder().encodeBytes(archive));
    await temp.writeAsBytes(zipped, flush: true);
    if (await target.exists()) await target.delete();
    await temp.rename(target.path);
    debugPrint('=== COPIA: hecha $name (${included.length} archivos, $reason) ===');
    await prune(folder);
    return target;
  }

  /// Borra las copias de Kiji que sobran. No toca ningún otro archivo.
  Future<void> prune(Directory folder) async {
    final names = [
      await for (final entity in folder.list())
        if (entity is File) p.basename(entity.path),
    ];
    for (final name in backupsToDelete(names)) {
      try {
        await File(p.join(folder.path, name)).delete();
        debugPrint('=== COPIA: borrada la copia vieja $name ===');
      } catch (error) {
        debugPrint('=== COPIA: no se pudo borrar $name: $error ===');
      }
    }
  }

  /// Copias de Kiji en [folder], de la más nueva a la más vieja.
  Future<List<File>> list(Directory folder) async {
    if (!await folder.exists()) return const [];
    final files = [
      await for (final entity in folder.list())
        if (entity is File && backupDateFromName(p.basename(entity.path)) != null) entity,
    ]..sort((a, b) => backupDateFromName(p.basename(b.path))!.compareTo(backupDateFromName(p.basename(a.path))!));
    return files;
  }

  /// Lee una copia sin tocar nada.
  Future<BackupPreview> preview(File file) async {
    final archive = await _read(file);
    final manifestFile = archive.findFile('manifest.json');
    final manifest = manifestFile == null ? null : BackupManifest.tryParse(_json(manifestFile.content as List<int>));
    if (manifest == null) throw BackupException(tx.elArchivoNoEsUnaCopia);
    final list = archive.findFile(downloadsListEntry);
    return BackupPreview(
      file: file,
      manifest: manifest,
      downloads: list == null ? const [] : _downloads(_json(list.content as List<int>)),
    );
  }

  /// Restaura [file]: antes guarda una copia de lo que hay ahora en
  /// [safetyFolder] (así se puede volver atrás). Reemplaza solo los datos
  /// que van en las copias; la lista de descargas no se pisa.
  Future<BackupPreview> restore(File file, {required Directory safetyFolder}) async {
    final preview = await this.preview(file);
    await create(safetyFolder, reason: 'antes-de-restaurar');
    final archive = await _read(file);
    final data = await dataDirectory();

    for (final name in backedUpFiles) {
      final entry = archive.findFile(name);
      final target = File(p.join(data.path, name));
      if (entry != null) {
        await _writeAtomically(target, entry.content as List<int>);
      } else if (!newerFiles.contains(name) && await target.exists()) {
        // En la copia no estaba: ese dato estaba de fábrica.
        await target.delete();
      }
    }
    // Carpetas (fotos y fondos): lo que traiga la copia reemplaza lo de ahora. Las de más adentro
    // primero (borrar "backgrounds" se llevaría "backgrounds/canciones" ya restaurada).
    for (final folderName in backedUpFolders.reversed) {
      final dir = Directory(p.join(data.path, folderName));
      final entries = [
        for (final entry in archive.files)
          // Solo los archivos directos de esa carpeta, por su nombre: un zip armado a mano no
          // puede escribir fuera de ella.
          if (entry.isFile && p.posix.dirname(entry.name) == folderName) entry,
      ];
      final incoming = {for (final entry in entries) p.basename(entry.name)};
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          if (entity is! File) continue;
          // Los videos de fondo no van en la copia diaria: uno que la copia no trae se deja (si no,
          // se perdería). Lo mismo un archivo enorme que nunca entra en una copia.
          final name = p.basename(entity.path);
          final keep = !incoming.contains(name) &&
              (isBackgroundVideo(entity.path) || await entity.length() > maxFolderFileBytes);
          if (!keep) await entity.delete();
        }
      }
      for (final entry in entries) {
        final name = p.basename(entry.name);
        if (name.isEmpty || name.startsWith('.')) continue;
        await dir.create(recursive: true);
        await File(p.join(dir.path, name)).writeAsBytes(entry.content as List<int>);
      }
    }
    // Una copia de una versión anterior trae los datos en su formato: se ponen al día
    // (con su copia interna antes, como al actualizar).
    final migrated = await DataMigrator(data).run();
    debugPrint('=== COPIA: restaurada ${p.basename(file.path)} (datos: $migrated) ===');
    return preview;
  }

  Future<Archive> _read(File file) async {
    try {
      return ZipDecoder().decodeBytes(await file.readAsBytes());
    } catch (error) {
      debugPrint('=== COPIA: no se pudo abrir ${file.path}: $error ===');
      throw BackupException(tx.elArchivoEstaDanadoONo);
    }
  }

  static Object? _json(List<int> bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } catch (error) {
      debugPrint('=== COPIA: JSON dañado en la copia: $error ===');
      return null;
    }
  }

  static Future<void> _writeAtomically(File target, List<int> bytes) async {
    await target.parent.create(recursive: true);
    final temp = File('${target.path}.restaurando');
    await temp.writeAsBytes(bytes, flush: true);
    if (await target.exists()) await target.delete();
    await temp.rename(target.path);
  }

  static List<BackupDownload> _downloads(Object? json) {
    final tracks = json is Map ? json['tracks'] : null;
    if (tracks is! List) return const [];
    return [
      for (final t in tracks)
        if (t is Map && t['videoId'] is String)
          BackupDownload(
            videoId: t['videoId'] as String,
            title: '${t['title'] ?? ''}',
            artist: '${t['artist'] ?? ''}',
            album: t['album'] as String?,
            durationMs: t['durationMs'] is int ? t['durationMs'] as int : 0,
          ),
    ];
  }

  static BackupCounts _count(Archive archive, int covers) {
    int lengthOf(String name, {String? key}) {
      final file = archive.findFile(name);
      if (file == null) return 0;
      final json = _json(file.content as List<int>);
      final list = key == null ? json : (json is Map ? json[key] : null);
      return list is List ? list.length : 0;
    }

    return BackupCounts(
      playlists: lengthOf('playlists.json', key: 'playlists'),
      likes: lengthOf('favorites.json'),
      history: lengthOf('history.json'),
      downloads: lengthOf(downloadsListEntry, key: 'tracks'),
      covers: covers,
    );
  }
}
