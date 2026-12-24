// Una Kiji de la PC de prueba para sincronizar con un teléfono de verdad: la app real, con datos inventados en una
// carpeta temporal (nunca los de la persona) y sin tocarla con el mouse.
//   flutter build windows --debug -t tool/sincronizar_main.dart
//   $env:KIJI_PRUEBAS=1; $env:KIJI_SYNC='C:\carpeta\temporal'; kiji_player.exe
// En esa carpeta deja `estado.json` (cada segundo; incluye el enlace del QR) y lee `orden.txt`, una orden por línea:
//   encender | apagar | desemparejar | nueva <nombre> | agregar <playlist> | renombrar <playlist>|<nombre> |
//   gustar <n> | grupo <appearance|playback> | mezcla <segundos> | cerrar
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiji_player/features/desktop/desktop_window.dart';
import 'package:kiji_player/features/favorites/favorites.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/features/phone_sync/data/phone_sync.dart';
import 'package:kiji_player/features/phone_sync/presentation/phone_sync_screen.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/streaks/streaks.dart';
import 'package:kiji_player/main.dart' as app;
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/version.dart';
import 'package:kiji_player/widgets/global_mini_player.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

final _root = Directory(Platform.environment['KIJI_SYNC'] ?? (throw StateError('Falta KIJI_SYNC')));

class _Paths extends PathProviderPlatform {
  String _sub(String name) => (Directory('${_root.path}/$name')..createSync(recursive: true)).path;
  @override
  Future<String?> getApplicationSupportPath() async => _sub('support');
  @override
  Future<String?> getApplicationDocumentsPath() async => _sub('documents');
  @override
  Future<String?> getApplicationCachePath() async => _sub('cache');
  @override
  Future<String?> getTemporaryPath() async => _sub('tmp');
  @override
  Future<String?> getDownloadsPath() async => _sub('downloads');
}

Track _song(int i) => Track(
  id: 'yt-kijiprueba$i',
  title: 'Canción de prueba $i',
  artist: 'Los Faroles',
  coverColor: const Color(0xFF7C5CFF),
  audioUrl: '',
  source: TrackSource.youtube,
  durationMs: 180000,
);

void _seed() {
  final support = Directory('${_root.path}/support')..createSync(recursive: true);
  if (File('${support.path}/settings.json').existsSync()) return;
  void write(String name, Object json) => File('${support.path}/$name').writeAsStringSync(jsonEncode(json));
  write('welcome.json', {'seen': true});
  write(
    'settings.json',
    const AppSettings(checkUpdates: false, autoExtractorTests: false)
        .copyWith(language: 'es', styleChosen: true, personalized: true, lastSeenVersion: kijiVersion)
        .toJson(),
  );
}

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _Paths();
  _seed();
  await app.main(args);
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  final ref = ProviderScope.containerOf(kijiNavigatorKey.currentContext!);
  final sync = ref.read(phoneSyncProvider.notifier);
  await sync.ready;
  final lists = ref.read(playlistsProvider.notifier);
  await lists.loaded;
  unawaited(PhoneSyncScreen.open(kijiNavigatorKey.currentContext!));

  Future<void> run(String line) async {
    final cut = line.indexOf(' ');
    final order = cut < 0 ? line : line.substring(0, cut);
    final arg = cut < 0 ? '' : line.substring(cut + 1).trim();
    String idOf(String name) => ref.read(playlistsProvider).firstWhere((p) => p.name == name).id;
    switch (order) {
      case 'encender':
        await sync.setEnabled(true);
      case 'apagar':
        await sync.setEnabled(false);
      case 'desemparejar':
        await sync.unpair();
      case 'nueva':
        lists.addTracks(lists.create(arg).id, [_song(1), _song(2)]);
      case 'agregar':
        lists.addTracks(idOf(arg), [_song(3 + DateTime.now().second)]);
      case 'renombrar':
        final [from, to] = arg.split('|');
        lists.rename(idOf(from), to);
      case 'gustar':
        ref.read(favoritesProvider.notifier).toggle(_song(int.parse(arg)));
      case 'grupo':
        await sync.setGroup(arg, true);
      case 'mezcla':
        await ref.read(settingsProvider.notifier).update((s) => s.copyWith(crossfadeSeconds: int.parse(arg)));
      case 'cerrar':
        await DesktopWindow.instance.exit(); // Como la app (con `exit(0)` aborta el controlador de video).
    }
  }

  final orders = File('${_root.path}/orden.txt');
  final seen = <String>[];
  Timer.periodic(const Duration(seconds: 1), (_) async {
    if (orders.existsSync()) {
      final lines = orders.readAsLinesSync().where((l) => l.trim().isNotEmpty).toList();
      orders.deleteSync();
      for (final line in lines) {
        try {
          await run(line.trim());
          seen.add(line);
        } catch (error) {
          seen.add('$line → $error');
        }
      }
    }
    final s = ref.read(phoneSyncProvider);
    File('${_root.path}/estado.json').writeAsStringSync(
      jsonEncode({
        'hechas': seen,
        'enlace': s.offer?.toUri(),
        'encendida': s.enabled,
        'emparejada': s.peer?.name,
        'estado': s.status.name,
        'cambios': s.lastChanges,
        'ultima': s.lastSync?.toIso8601String(),
        'playlists': {for (final p in ref.read(playlistsProvider)) p.name: p.tracks.length},
        'me_gusta': ref.read(favoritesProvider).length,
        'racha': ref.read(streaksProvider).days.length,
        'dias_escucha': ref.read(listeningStatsProvider).toJson().toString().length,
        'mezcla': ref.read(settingsProvider).crossfadeSeconds,
        'estilo': ref.read(settingsProvider).style,
      }),
    );
  });
}
