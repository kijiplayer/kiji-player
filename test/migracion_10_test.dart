// De la 0.9.0 publicada a la 1.0: nada se pierde. `test/fixtures/datos_0.9.0.json` lo escribió el código de
// la etiqueta v0.9.0 (sus propias clases), con datos inventados: cada clave es un archivo de Kiji.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/backup/data/backup_service.dart';
import 'package:kiji_player/features/customize/data/track_overrides.dart';
import 'package:kiji_player/features/downloads/data/downloads_repository.dart';
import 'package:kiji_player/features/equalizer/data/equalizer_notifier.dart';
import 'package:kiji_player/features/favorites/favorites.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/features/migrations/data_migrations.dart';
import 'package:kiji_player/features/moments/data/moments_store.dart';
import 'package:kiji_player/features/phone_sync/data/phone_sync.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/streaks/streaks.dart';
import 'package:kiji_player/features/welcome/data/welcome_store.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getApplicationSupportPath() async => path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  final old = jsonDecode(File('test/fixtures/datos_0.9.0.json').readAsStringSync()) as Map<String, dynamic>;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('kiji_migra10_');
    PathProviderPlatform.instance = _Paths(dir.path);
    for (final e in old.entries) {
      File(p.join(dir.path, e.key))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(jsonEncode(e.value));
    }
    File(p.join(dir.path, 'downloads', 'aaaaaaaaaaa.m4a')).writeAsBytesSync([1, 2, 3, 4]);
    File(p.join(dir.path, 'covers', 'pl-1.png'))
      ..parent.createSync()
      ..writeAsBytesSync([9]);
  });
  tearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows a veces tarda en soltar un archivo: la carpeta temporal se borra sola después.
    }
  });

  Future<void> disk() => Future<void>.delayed(const Duration(milliseconds: 300));

  test('Un usuario de la 0.9.0 conserva todo, y al guardar con la 1.0 tampoco se pierde nada', () async {
    final result = await DataMigrator(dir).run();
    expect(result.outcome, MigrationOutcome.upToDate);
    expect(await WelcomeStore(directory: () async => dir).shouldShow(), isFalse, reason: 'no es una instalación nueva');

    // Dos vueltas: lo leído la primera vez, y lo leído después de que la 1.0 lo guardó con su formato.
    for (final round in ['al abrir', 'después de guardar']) {
      final c = ProviderContainer();
      final s = await c.read(settingsProvider.notifier).loaded;
      final before = old['settings.json'] as Map<String, dynamic>;
      final now = s.toJson();
      for (final key in before.keys.where((k) => k != 'lastSeenVersion')) {
        expect(now[key], before[key], reason: 'ajuste $key, $round');
      }
      expect(s.playerMode, 'compact', reason: 'el inmersivo solo es de fábrica en instalaciones nuevas');

      await c.read(playlistsProvider.notifier).loaded;
      final playlists = c.read(playlistsProvider);
      expect([for (final pl in playlists) (pl.id, pl.name, pl.tracks.length)], [
        ('pl-1', 'Late Night Drive', 2),
        ('pl-2', 'De la Cuenta', 1),
      ], reason: round);
      expect((playlists[0].pinned, playlists[0].coverFile, playlists[0].description), (true, 'pl-1.png', 'Para la noche'));
      expect(playlists[0].tracks[1].audioUrl, '/storage/emulated/0/Music/paper.flac');
      expect(playlists[1].yt!.id, 'PLinventada');

      await c.read(favoritesProvider.notifier).loaded;
      expect(c.read(favoritesProvider).keys, ['yt-aaaaaaaaaaa', 'local-9001'], reason: round);
      await c.read(streaksProvider.notifier).loaded;
      final streaks = c.read(streaksProvider);
      expect((streaks.best, streaks.days.length), (30, 8), reason: round);
      expect(streaks.achievements.keys, unorderedEquals([3, 7, 30]), reason: round);

      c
        ..read(listeningHistoryProvider)
        ..read(momentsProvider)
        ..read(trackOverridesProvider)
        ..read(equalizerProvider);
      await disk();
      expect([for (final h in c.read(listeningHistoryProvider)) h.playCount], [7, 2], reason: round);
      expect(c.read(momentsProvider).single.position, const Duration(seconds: 42), reason: round);
      expect(c.read(trackOverridesProvider)['yt-aaaaaaaaaaa']!.title, 'Glass Harbor (mía)', reason: round);
      expect((c.read(equalizerProvider).settings.enabled, c.read(equalizerProvider).settings.bass), (true, 0.4), reason: round);

      final downloads = DownloadsRepository();
      final saved = (await downloads.all())['aaaaaaaaaaa']!;
      expect((saved.title, saved.album, File(await downloads.pathFor(saved.fileName)).existsSync()), ('Glass Harbor', null, true));
      expect((await downloads.loadSettings()).wifiOnly, isFalse, reason: round);

      // Lo nuevo empieza apagado o vacío: nada se conecta solo.
      await c.read(phoneSyncProvider.notifier).ready;
      expect((c.read(phoneSyncProvider).enabled, c.read(phoneSyncProvider).paired), (false, false));

      // La 1.0 guarda todo con su formato.
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(lastSeenVersion: '1.0.0'));
      final notifier = c.read(playlistsProvider.notifier);
      if (round == 'al abrir') {
        notifier.replaceFromSync([...playlists]);
        c.read(streaksProvider.notifier).replaceFromSync(streaks);
      }
      await notifier.flush();
      await c.read(streaksProvider.notifier).flush();
      await disk();
      c.dispose();
    }
  });

  test('Restaurar una copia de la 0.9.0 no borra las estadísticas ni los servidores de la 1.0', () async {
    final service = BackupService(dataDirectory: () async => dir, platform: 'android');
    final copies = Directory(p.join(dir.path, 'copias'));
    final copy = await service.create(copies);
    final log = const ListeningLog().add('The Velvet Tides', 60, DateTime(2026, 12, 20));
    final stats = File(p.join(dir.path, 'listening_stats.json'))..writeAsStringSync(jsonEncode(log.toJson()));
    final servers = File(p.join(dir.path, 'remote', 'servers.json'))
      ..parent.createSync()
      ..writeAsStringSync('[]');
    await service.restore(copy, safetyFolder: copies);
    expect((stats.existsSync(), servers.existsSync()), (true, true));

    // Y una copia de la 1.0 sí las lleva.
    final other = Directory(p.join(dir.path, 'otro'))..createSync();
    await BackupService(dataDirectory: () async => other, platform: 'android')
        .restore(await service.create(copies, now: DateTime(2030)), safetyFolder: copies);
    expect(File(p.join(other.path, 'listening_stats.json')).readAsStringSync(), contains('The Velvet Tides'));
    expect(File(p.join(other.path, 'remote', 'servers.json')).existsSync(), isTrue);
  });
}
