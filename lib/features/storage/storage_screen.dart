import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../providers/downloads_provider.dart';
import '../../theme/kiji_tokens.dart';
import '../../utils/byte_formatter.dart';
import '../../widgets/nocturne/glass.dart';
import '../downloads/data/storage_info_impl.dart';
import '../downloads/presentation/downloads_screen.dart';
import '../translation/presentation/lyrics_settings_screens.dart';

import 'package:kiji_player/l10n/l10n.dart';
import '../../widgets/bar_title.dart';
import '../../widgets/centered_message.dart';

/// Cuánto ocupa cada cosa de Kiji en el dispositivo.
class StorageUsage {
  const StorageUsage({
    required this.downloads,
    required this.audioCache,
    required this.covers,
    required this.temporary,
    required this.free,
    this.translation = 0,
  });

  final int downloads;
  final int audioCache;
  final int covers;
  final int temporary;

  /// Los idiomas bajados para traducir letras en el dispositivo (decenas de MB cada uno).
  final int translation;
  final int? free;

  int get total => downloads + audioCache + covers + translation + temporary;
}

/// Mide y limpia lo que se puede limpiar. Las carpetas se pueden cambiar en las pruebas.
class StorageCleaner {
  StorageCleaner({
    Future<Directory> Function()? cache,
    Future<Directory> Function()? support,
    Future<Directory> Function()? temporary,
  }) : _cache = cache ?? getApplicationCacheDirectory,
       _support = support ?? getApplicationSupportDirectory,
       _temporary = temporary ?? getTemporaryDirectory;

  final Future<Directory> Function() _cache;
  final Future<Directory> Function() _support;
  final Future<Directory> Function() _temporary;

  /// Lo que suena de YouTube se guarda aquí mientras tanto (se rehace solo).
  Future<Directory> audioCache() async => Directory(p.join((await _cache()).path, 'stream_cache'));

  /// Portadas guardadas (las bajadas y las leídas de tu música). Solo se mide: borrarlas dejaría
  /// la música local sin portada hasta volver a escanear.
  Future<Directory> covers() async => Directory(p.join((await _support()).path, 'artwork'));

  /// Idiomas para traducir. Solo se mide: se borran desde Traducción de letras.
  Future<Directory> translation() async => Directory(p.join((await _support()).path, 'translation'));

  static Future<int> sizeOf(Directory dir) async {
    var total = 0;
    try {
      if (!await dir.exists()) return 0;
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          try {
            total += await entity.length();
          } on FileSystemException catch (error) {
            debugPrint('=== ALMACENAMIENTO: no se pudo medir ${entity.path}: $error ===');
          }
        }
      }
    } on FileSystemException catch (error) {
      debugPrint('=== ALMACENAMIENTO: no se pudo leer ${dir.path}: $error ===');
    }
    return total;
  }

  Future<StorageUsage> measure({required int downloads, required Future<int?> Function(String path) free}) async {
    final support = await _support();
    final audio = await sizeOf(await audioCache());
    // En Android la carpeta temporal y la de la caché son la misma: sin restar, la caché se contaba dos veces.
    final temporary = await _temporary();
    final shared = p.isWithin(temporary.path, (await audioCache()).path) ? audio : 0;
    return StorageUsage(
      downloads: downloads,
      audioCache: audio,
      covers: await sizeOf(await covers()),
      translation: await sizeOf(await translation()),
      temporary: await sizeOf(temporary) - shared,
      free: await free(support.path),
    );
  }

  /// Borra lo que hay dentro de [dir] (no la carpeta), menos [keep]. Devuelve los bytes liberados.
  static Future<int> empty(Directory dir, {String? keep}) async {
    var freed = 0;
    if (!await dir.exists()) return 0;
    await for (final entity in dir.list(followLinks: false)) {
      if (keep != null && p.equals(entity.path, keep)) continue;
      try {
        final size = entity is File ? await entity.length() : await sizeOf(Directory(entity.path));
        await entity.delete(recursive: true);
        freed += size;
      } on FileSystemException catch (error) {
        // Un archivo en uso (lo que suena ahora) queda: se borra la próxima vez.
        debugPrint('=== ALMACENAMIENTO: no se pudo borrar ${entity.path}: $error ===');
      }
    }
    return freed;
  }

  Future<int> clearAudioCache() async => empty(await audioCache());

  Future<int> clearTemporary() async => empty(await _temporary(), keep: (await audioCache()).path);
}

final storageCleanerProvider = Provider<StorageCleaner>((ref) => StorageCleaner());

final storageUsageProvider = FutureProvider.autoDispose<StorageUsage>((ref) {
  final downloads = ref.watch(downloadsProvider.select((d) => d.usedBytes));
  return ref.watch(storageCleanerProvider).measure(downloads: downloads, free: createStorageInfo().freeBytes);
});

/// «Almacenamiento»: cuánto ocupan las descargas, la caché de audio, las portadas y los temporales,
/// con botones para limpiar lo que se rehace solo. Las descargas nunca se borran desde aquí: se
/// abren en su pantalla, que pide confirmación.
class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StorageScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usage = ref.watch(storageUsageProvider);
    return Scaffold(
      appBar: AppBar(title: BarTitle(tx.almacenamiento)),
      body: usage.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => CenteredMessage(tx.noSePudoMedirElEspacio),
        data: (u) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            Glass(
              blur: false,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tx.kijiOcupa(formatBytes(u.total)), style: KijiText.title(size: 22)),
                  const SizedBox(height: 4),
                  Text(
                    u.free == null ? tx.espacioLibreDesconocido : tx.espacioLibre(formatBytes(u.free!)),
                    style: KijiText.mono(size: 12, color: KijiColors.muted),
                  ),
                  const SizedBox(height: 14),
                  _UsageBar(usage: u),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Row(
              key: const Key('storage-downloads'),
              color: KijiColors.violet,
              icon: Icons.download_done_rounded,
              title: tx.descargas,
              note: tx.descargasNotaAlmacenamiento,
              bytes: u.downloads,
              action: TextButton(onPressed: () => DownloadsScreen.open(context), child: Text(tx.ver)),
            ),
            _Row(
              key: const Key('storage-audio-cache'),
              color: KijiColors.cyan,
              icon: Icons.graphic_eq_rounded,
              title: tx.cacheDeAudio,
              note: tx.cacheDeAudioNota,
              bytes: u.audioCache,
              action: _ClearButton(
                key: const Key('storage-clear-audio'),
                enabled: u.audioCache > 0,
                onClear: () => ref.read(storageCleanerProvider).clearAudioCache(),
              ),
            ),
            _Row(
              key: const Key('storage-covers'),
              color: KijiColors.like,
              icon: Icons.image_outlined,
              title: tx.portadasGuardadas,
              note: tx.portadasGuardadasNota,
              bytes: u.covers,
            ),
            if (u.translation > 0)
              _Row(
                key: const Key('storage-translation'),
                color: KijiColors.text,
                icon: Icons.translate_rounded,
                title: tx.idiomasDeTraduccion,
                note: tx.idiomasDeTraduccionNota,
                bytes: u.translation,
                action: TextButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute<void>(builder: (_) => const TranslationSettingsScreen())),
                  child: Text(tx.ver),
                ),
              ),
            _Row(
              key: const Key('storage-temporary'),
              color: KijiColors.muted,
              icon: Icons.cleaning_services_outlined,
              title: tx.archivosTemporales,
              note: tx.archivosTemporalesNota,
              bytes: u.temporary,
              action: _ClearButton(
                key: const Key('storage-clear-temporary'),
                enabled: u.temporary > 0,
                onClear: () => ref.read(storageCleanerProvider).clearTemporary(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UsageBar extends StatelessWidget {
  const _UsageBar({required this.usage});

  final StorageUsage usage;

  @override
  Widget build(BuildContext context) {
    final parts = [
      (usage.downloads, KijiColors.violet),
      (usage.audioCache, KijiColors.cyan),
      (usage.covers, KijiColors.like),
      (usage.translation, KijiColors.text),
      (usage.temporary, KijiColors.muted),
    ].where((part) => part.$1 > 0).toList();
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 10,
        child: parts.isEmpty
            ? ColoredBox(color: KijiColors.glassBorder)
            : Row(
                children: [
                  for (final (bytes, color) in parts)
                    Expanded(
                      flex: max(1, (bytes * 1000 / usage.total).round()),
                      child: ColoredBox(color: color),
                    ),
                ],
              ),
      ),
    );
  }

  static int max(int a, int b) => a > b ? a : b;
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.note,
    required this.bytes,
    this.action,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String note;
  final int bytes;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: Icon(icon, color: color),
      title: Text('$title · ${formatBytes(bytes)}'),
      subtitle: Text(note),
      trailing: action,
    );
  }
}

/// «Limpiar»: pregunta antes y avisa cuánto se liberó.
class _ClearButton extends ConsumerWidget {
  const _ClearButton({super.key, required this.enabled, required this.onClear});

  final bool enabled;
  final Future<int> Function() onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton(
      onPressed: !enabled
          ? null
          : () async {
              final messenger = ScaffoldMessenger.of(context);
              final sure = await showDialog<bool>(
                context: context,
                builder: (dialog) => AlertDialog(
                  title: Text(tx.limpiarEstoPregunta),
                  content: Text(tx.limpiarEstoNota),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tx.cancelar)),
                    FilledButton(
                      key: const Key('storage-clear-confirm'),
                      onPressed: () => Navigator.pop(dialog, true),
                      child: Text(tx.limpiar),
                    ),
                  ],
                ),
              );
              if (sure != true) return;
              final freed = await onClear();
              ref.invalidate(storageUsageProvider);
              messenger.showSnackBar(SnackBar(content: Text(tx.seLibero(formatBytes(freed)))));
            },
      child: Text(tx.limpiar),
    );
  }
}
