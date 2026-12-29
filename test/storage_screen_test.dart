// Almacenamiento (1.0): mide cada cosa y limpia solo lo que se rehace solo.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/storage/storage_screen.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late StorageCleaner cleaner;

  File write(String path, int bytes) => File(p.join(root.path, path))
    ..createSync(recursive: true)
    ..writeAsBytesSync(List.filled(bytes, 1));

  setUp(() {
    root = Directory.systemTemp.createTempSync('kiji_storage_');
    cleaner = StorageCleaner(
      cache: () async => Directory(p.join(root.path, 'cache')),
      support: () async => Directory(p.join(root.path, 'support')),
      temporary: () async => Directory(p.join(root.path, 'tmp')),
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('Mide la caché de audio, las portadas y los temporales', () async {
    write('cache/stream_cache/a.webm', 3000);
    write('cache/stream_cache/b.m4a.part', 500);
    write('support/artwork/x.img', 200);
    write('support/translation/en-es/modelo.bin', 700);
    write('tmp/algo/y.bin', 100);
    final usage = await cleaner.measure(downloads: 9000, free: (_) async => 123);
    expect(usage.audioCache, 3500);
    expect(usage.covers, 200);
    expect(usage.translation, 700, reason: 'QA 1.0 en Android: no se contaba');
    expect(usage.temporary, 100);
    expect(usage.downloads, 9000);
    expect(usage.total, 13500);
    expect(usage.free, 123);
  });

  test('Limpiar borra solo la caché de audio y los temporales: nunca descargas ni portadas', () async {
    write('cache/stream_cache/a.webm', 3000);
    write('tmp/algo/y.bin', 100);
    final cover = write('support/artwork/x.img', 200);
    final download = write('support/downloads/cancion.m4a', 4000);
    expect(await cleaner.clearAudioCache(), 3000);
    expect(await cleaner.clearTemporary(), 100);
    expect(cover.existsSync(), isTrue);
    expect(download.existsSync(), isTrue);
    expect(Directory(p.join(root.path, 'cache', 'stream_cache')).existsSync(), isTrue, reason: 'la carpeta queda');
    expect((await cleaner.measure(downloads: 0, free: (_) async => null)).audioCache, 0);
  });

  test('Android: la caché y los temporales comparten carpeta; ni se cuenta dos veces ni se borra de paso', () async {
    Future<Directory> shared() async => Directory(p.join(root.path, 'cache'));
    final android = StorageCleaner(
      cache: shared,
      support: () async => Directory(p.join(root.path, 'support')),
      temporary: shared,
    );
    final song = write('cache/stream_cache/a.webm', 3000);
    write('cache/file_picker/z.bin', 50);
    final usage = await android.measure(downloads: 0, free: (_) async => null);
    expect((usage.audioCache, usage.temporary, usage.total), (3000, 50, 3050));
    expect(await android.clearTemporary(), 50);
    expect(song.existsSync(), isTrue);
    expect(await android.clearAudioCache(), 3000);
  });

  test('Sin carpetas todavía: cero, sin errores', () async {
    final usage = await cleaner.measure(downloads: 0, free: (_) async => null);
    expect(usage.total, 0);
    expect(await cleaner.clearAudioCache(), 0);
  });
}
