// Medir Kiji en la PC con una biblioteca grande e inventada y datos temporales (nunca los de la persona).
//   flutter build windows --profile -t tool/medir_main.dart
//   $env:KIJI_PRUEBAS=1; $env:KIJI_MEDIR='C:\carpeta\temporal'; kiji_player.exe
// Hace siempre lo mismo (quieta, deslizar Inicio, deslizar una lista de 3000, sonar) y deja en la carpeta
// `medir.log`: una línea por fase con los cuadros. La memoria y la CPU se miran desde afuera, por fase.
// Cada carpeta sirve para una medición «en frío»; con la misma carpeta otra vez, se mide el segundo arranque.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiji_player/features/desktop/desktop_window.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/playlists/domain/playlist.dart';
import 'package:kiji_player/features/playlists/presentation/playlist_screens.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/main.dart' as app;
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/version.dart';
import 'package:kiji_player/widgets/global_mini_player.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

final _root = Directory(Platform.environment['KIJI_MEDIR'] ?? (throw StateError('Falta KIJI_MEDIR')));
final _log = File('${_root.path}/medir.log');
final _clock = Stopwatch()..start();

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

/// Un minuto y medio de silencio en WAV.
Uint8List _silence() {
  const rate = 8000, bytes = rate * 2 * 90;
  final d = ByteData(44 + bytes);
  void ascii(int at, String s) => [for (var i = 0; i < s.length; i++) d.setUint8(at + i, s.codeUnitAt(i))];
  ascii(0, 'RIFF');
  d.setUint32(4, 36 + bytes, Endian.little);
  ascii(8, 'WAVEfmt ');
  d
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  d.setUint32(40, bytes, Endian.little);
  return d.buffer.asUint8List();
}

void _seed() {
  final support = Directory('${_root.path}/support')..createSync(recursive: true);
  if (File('${support.path}/playlists.json').existsSync()) return;
  void write(String name, Object json) => File('${support.path}/$name').writeAsStringSync(jsonEncode(json));
  final audio = File('${_root.path}/silencio.wav')..writeAsBytesSync(_silence());
  final tracks = [
    for (var i = 0; i < 3000; i++)
      Track(
        id: 'local-${10000 + i}',
        title: 'Canción inventada $i',
        artist: 'Artista ${i % 180}',
        album: 'Disco ${i % 420}',
        coverColor: Color(0xFF000000 | (i * 7919 * 131) & 0xFFFFFF),
        audioUrl: audio.path,
        source: TrackSource.local,
        durationMs: 90000,
      ),
  ];
  final now = DateTime.now();
  write('playlists.json', {
    'version': 1,
    'playlists': [
      Playlist(id: 'grande', name: 'Grande', tracks: tracks, createdAt: now, updatedAt: now).toJson(),
      for (var p = 0; p < 40; p++)
        Playlist(id: 'pl$p', name: 'Playlist $p', tracks: tracks.sublist(p * 50, p * 50 + 50), createdAt: now, updatedAt: now)
            .toJson(),
    ],
  });
  write('favorites.json', [for (final t in tracks.take(1000)) t.toJson()]);
  write('history.json', [
    for (var i = 0; i < 500; i++)
      HistoryEntry(track: tracks[i], lastPlayed: now.subtract(Duration(minutes: 7 * i)), playCount: 1 + i % 9).toJson(),
  ]);
  write(
    'settings.json',
    const AppSettings(checkUpdates: false, autoExtractorTests: false)
        .copyWith(language: 'es', styleChosen: true, personalized: true, lastSeenVersion: kijiVersion)
        .toJson(),
  );
  write('welcome.json', {'seen': true, 'at': now.toIso8601String()});
}

final _build = <int>[], _raster = <int>[];

String _stats(List<int> us) {
  if (us.isEmpty) return '-';
  final s = [...us]..sort();
  String ms(int v) => (v / 1000).toStringAsFixed(1);
  return '${ms(s[s.length ~/ 2])}/${ms(s[(s.length * 0.9).floor()])}/${ms(s.last)}';
}

Future<void> _phase(String name, Future<void> Function() body) async {
  _build.clear();
  _raster.clear();
  final from = DateTime.now().toIso8601String();
  await body();
  await Future<void>.delayed(const Duration(milliseconds: 1200)); // los últimos cuadros llegan en tandas
  var slow = 0;
  for (var i = 0; i < _build.length; i++) {
    if (_build[i] + _raster[i] > 16000) slow++;
  }
  _log.writeAsStringSync(
    '$name|$from|${DateTime.now().toIso8601String()}|cuadros=${_build.length} armado ${_stats(_build)} dibujo ${_stats(_raster)} >16ms=$slow\n',
    mode: FileMode.append,
    flush: true,
  );
}

/// La rueda del mouse en el centro de la ventana: baja y vuelve a subir.
Future<void> _wheel(Duration time) async {
  final view = PlatformDispatcherView.size;
  final end = DateTime.now().add(time);
  var n = 0;
  while (DateTime.now().isBefore(end)) {
    GestureBinding.instance.handlePointerEvent(
      PointerScrollEvent(position: Offset(view.width * 0.45, view.height * 0.5), scrollDelta: Offset(0, (n++ ~/ 60).isEven ? 60 : -60)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 16));
  }
}

abstract final class PlatformDispatcherView {
  static Size get size {
    final v = WidgetsBinding.instance.platformDispatcher.views.first;
    return v.physicalSize / v.devicePixelRatio;
  }
}

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _Paths();
  _seed();
  final seeded = _clock.elapsedMilliseconds;
  SchedulerBinding.instance.addTimingsCallback((timings) {
    for (final t in timings) {
      _build.add(t.buildDuration.inMicroseconds);
      _raster.add(t.rasterDuration.inMicroseconds);
    }
  });
  await app.main(args);
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  _log.writeAsStringSync('primer-cuadro|${_clock.elapsedMilliseconds - seeded} ms\n', mode: FileMode.append, flush: true);
  await Future<void>.delayed(const Duration(seconds: 6));
  final container = ProviderScope.containerOf(kijiNavigatorKey.currentContext!);
  await _phase('quieta', () => Future<void>.delayed(const Duration(seconds: 8)));
  await _phase('inicio-deslizando', () => _wheel(const Duration(seconds: 6)));
  unawaited(PlaylistScreen.open(kijiNavigatorKey.currentContext!, 'grande'));
  await Future<void>.delayed(const Duration(seconds: 2));
  await _phase('lista-3000-deslizando', () => _wheel(const Duration(seconds: 6)));
  kijiNavigatorKey.currentState!.pop();
  final tracks = container.read(playbackProvider.notifier);
  final demo = (jsonDecode(File('${_root.path}/support/favorites.json').readAsStringSync()) as List)
      .take(20)
      .map((j) => Track.fromJson(j as Map<String, dynamic>))
      .toList();
  await tracks.playQueue(demo);
  await Future<void>.delayed(const Duration(seconds: 2));
  await _phase('sonando', () => Future<void>.delayed(const Duration(seconds: 10)));
  await tracks.pause();
  _log.writeAsStringSync('fin\n', mode: FileMode.append, flush: true);
  // Como la app: `exit(0)` corre los destructores y el controlador de video aborta (0xC0000409 en el Visor de eventos).
  await DesktopWindow.instance.exit();
}
