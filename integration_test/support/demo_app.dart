// Datos inventados y carpetas temporales para las pruebas de la app real (recorrido y QA). Nunca datos de Kiji de la PC.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:kiji_player/features/customize/data/track_overrides.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/features/local_library/domain/local_exclusions.dart';
import 'package:kiji_player/features/local_library/domain/local_library_source.dart';
import 'package:kiji_player/features/lyrics/domain/lyrics.dart';
import 'package:kiji_player/features/lyrics/domain/screen_mode.dart';
import 'package:kiji_player/features/playback_memory/domain/playback_snapshot.dart';
import 'package:kiji_player/features/playlists/domain/playlist.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/version.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// La carpeta temporal de la prueba (cada proceso puede tener la suya con TEMP).
Directory demoRoot = Directory('${Directory.systemTemp.path}/kiji_recorrido');

/// Todas las carpetas de path_provider apuntan a [dir].
class DemoPaths extends PathProviderPlatform {
  DemoPaths(this.dir);
  final Directory dir;
  String _sub(String name) => (Directory('${dir.path}/$name')..createSync(recursive: true)).path;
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

/// Sin internet: toda conexión de dart:io falla como cuando no hay red.
class OfflineHttp extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => super.createHttpClient(context)
    ..connectionFactory = (uri, proxyHost, proxyPort) =>
        Future.error(const SocketException('Sin conexión (recorrido)', osError: OSError('offline', 10051)));
}

// --- Datos inventados -------------------------------------------------------------------------

const demoSongs = [
  ('Paper Lanterns', 'Mira Solenne', 'Night Orchard', 0xFF7C5CFF, 0xFF3DF5FF),
  ('Glass Harbor', 'The Velvet Tides', 'Low Tide Hymns', 0xFFFF6B9A, 0xFFFFC46B),
  ('Slow Comet', 'Aurelio Fen', 'Slow Comet', 0xFF2E86FF, 0xFF7CFFB2),
  ('Neon Rainfall', 'Kaiyo & the Lanterns', 'Wet Asphalt', 0xFFB15CFF, 0xFFFF5C8A),
  ('Lemon Static', 'June Arbor', 'Lemon Static', 0xFFFFD25C, 0xFFFF7A3D),
  ('Orbit of You', 'Lumen Drive', 'Satellites', 0xFF3DF5FF, 0xFF2E5CFF),
];

const _lyricLines = [
  'The sun is warm today',
  'We walk along the river',
  'Paper lanterns in the trees',
  'Counting stars we cannot see',
  'Hold the light a little longer',
  'Every street becomes a song',
];

/// Las de las capturas oficiales: más discos y con títulos en los dos idiomas.
const launchSongs = [
  ('Paper Lanterns', 'Mira Solenne', 'Night Orchard', 0xFF3B2A8C, 0xFFFF8A7A),
  ('Low Tide', 'The Velvet Tides', 'Glass Harbor', 0xFF0E4D64, 0xFFF6C177),
  ('Slow Comet', 'Aurelio Fen', 'Slow Comet', 0xFF14213D, 0xFFFCA311),
  ('Neon Rainfall', 'Kaiyo & the Lanterns', 'Wet Asphalt', 0xFF5A189A, 0xFFFF4D8D),
  ('Lemon Static', 'June Arbor', 'Lemon Static', 0xFFF4A300, 0xFFFFF1B8),
  ('Orbit of You', 'Lumen Drive', 'Satellites', 0xFF1D3557, 0xFF7FE7DC),
  ('Cedar & Smoke', 'North Pines', 'Cabin Letters', 0xFF283618, 0xFFDDA15E),
  ('Marea Alta', 'Coral Nuevo', 'Marea Alta', 0xFF006D77, 0xFFFFDDD2),
  ('Velvet Static', 'Moss Radio', 'Signal Garden', 0xFF6A040F, 0xFFFFBA08),
  ('Ciudad de Papel', 'Los Faroles', 'Ciudad de Papel', 0xFF2B2D42, 0xFFEF8354),
  ('Quiet Machines', 'Neon Orchard', 'Quiet Machines', 0xFF22223B, 0xFFC9ADA7),
  ('Sunroom', 'Paloma West', 'Sunroom', 0xFFBC4749, 0xFFF2E8CF),
];

/// Portada inventada: una de seis composiciones simples (sol, ondas, arcos, bloques, luna, montañas).
Future<Uint8List> _launchCover(int i, Color a, Color b) async {
  const size = 900.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..clipRect(const Rect.fromLTWH(0, 0, size, size));
  Color mix(double t) => Color.lerp(a, b, t)!;
  void band(double top, Color color, double Function(double x) wave) {
    final path = Path()..moveTo(0, size);
    for (var x = 0.0; x <= size; x += 6) {
      path.lineTo(x, top + wave(x));
    }
    canvas.drawPath(path..lineTo(size, size)..close(), Paint()..color = color);
  }

  canvas.drawRect(
    const Rect.fromLTWH(0, 0, size, size),
    Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, size), [a, mix(0.35)]),
  );
  switch (i % 6) {
    case 0:
      canvas.drawCircle(const Offset(450, 400), 210, Paint()..color = b);
      for (var k = 0; k < 7; k++) {
        band(480.0 + k * 62, mix(0.55 - k * 0.09), (x) => sin(x / 90 + k) * 16);
      }
    case 1:
      for (var k = 0; k < 9; k++) {
        band(150.0 + k * 90, mix(k / 9), (x) => sin(x / 130 + k * 0.9) * 46);
      }
    case 2:
      for (var k = 9; k >= 1; k--) {
        canvas.drawCircle(const Offset(180, 720), k * 88.0, Paint()..color = mix(k.isEven ? 0.15 : 1 - k * 0.08));
      }
    case 3:
      for (var x = 0; x < 6; x++) {
        final h = [420.0, 640.0, 300.0, 760.0, 520.0, 380.0][x];
        canvas.drawRect(Rect.fromLTWH(x * 150.0, size - h, 150, h), Paint()..color = mix(0.25 + x * 0.14));
      }
    case 4:
      canvas.drawCircle(const Offset(450, 450), 300, Paint()..color = b);
      canvas.drawCircle(const Offset(570, 380), 270, Paint()..color = mix(0.12));
    default:
      canvas.drawCircle(const Offset(640, 270), 110, Paint()..color = b);
      for (var k = 0; k < 4; k++) {
        band(430.0 + k * 120, mix(0.5 - k * 0.14), (x) => (x / (150 + k * 40) + k * 0.7) % 1 > 0.5
            ? 160 * ((x / (150 + k * 40) + k * 0.7) % 1 - 0.5)
            : 160 * (0.5 - (x / (150 + k * 40) + k * 0.7) % 1));
      }
  }
  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
}

/// Un tono inventado, como archivo .wav.
Uint8List demoTone(int seconds, double hz, {int rate = 8000}) {
  final samples = rate * seconds;
  final data = ByteData(44 + samples * 2);
  void ascii(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  data.setUint32(4, 36 + samples * 2, Endian.little);
  ascii(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  data.setUint32(40, samples * 2, Endian.little);
  for (var n = 0; n < samples; n++) {
    data.setInt16(44 + n * 2, (sin(2 * pi * hz * n / rate) * 3000).round(), Endian.little);
  }
  return data.buffer.asUint8List();
}

Future<Uint8List> _cover(int seed, Color a, Color b) async {
  const size = 400.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      const Rect.fromLTWH(0, 0, size, size),
      Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(size, size), [a, b]),
    );
  final rnd = Random(seed);
  for (var k = 1; k <= 6; k++) {
    canvas.drawCircle(
      Offset(size * (0.3 + rnd.nextDouble() * 0.4), size * (0.3 + rnd.nextDouble() * 0.4)),
      k * 26.0,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.25),
    );
  }
  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}

/// Escribe en [support] la biblioteca inventada y devuelve sus canciones.
Future<List<Track>> seedDemo(
  Directory support, {
  required String language,
  String theme = 'dark',
  String accent = 'nocturne',
  String style = 'nocturne',
  bool launch = false,
  String playerMode = 'normal',
}) async {
  final songs = launch ? launchSongs : demoSongs;
  void write(String name, Object json) {
    final f = File('${support.path}/$name')..parent.createSync(recursive: true);
    f.writeAsStringSync(jsonEncode(json));
  }

  final tones = Directory('${demoRoot.path}/tonos')..createSync(recursive: true);
  final tracks = <Track>[];
  final overrides = <String, dynamic>{};
  for (var i = 0; i < songs.length; i++) {
    final s = songs[i];
    final seconds = launch ? 158 + i * 9 : 24;
    final file = File('${tones.path}/${launch ? 'lanzamiento' : 'tono'}_$i.wav');
    if (!file.existsSync()) file.writeAsBytesSync(demoTone(seconds, 220.0 + i * 55, rate: launch ? 44100 : 8000));
    final track = Track(
      id: 'local-${9001 + i}',
      title: s.$1,
      artist: s.$2,
      album: s.$3,
      coverColor: Color(s.$4),
      audioUrl: file.path,
      source: TrackSource.local,
      durationMs: seconds * 1000,
      sizeBytes: file.lengthSync(),
    );
    tracks.add(track);
    final cover = 'demo-${9001 + i}.png';
    File('${support.path}/covers/$cover')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(await (launch ? _launchCover : _cover)(i, Color(s.$4), Color(s.$5)));
    overrides[track.id] = TrackOverride(coverFile: cover).toJson();
  }
  final now = DateTime.now();
  write('track_overrides.json', overrides);
  write('playlists.json', {
    'version': 1,
    'playlists': [
      Playlist(
        id: 'pl-demo0',
        name: 'Late Night Drive',
        tracks: launch ? tracks : [tracks[0], tracks[3], tracks[5], tracks[1]],
        createdAt: now,
        updatedAt: now,
        colorValue: launch ? null : 0xFF7C5CFF,
        pinned: true,
      ).toJson(),
      Playlist(id: 'pl-demo1', name: 'Sunday Morning', tracks: [tracks[4], tracks[2]], createdAt: now, updatedAt: now)
          .toJson(),
      // En las capturas oficiales la Biblioteca tiene varias, dos de ellas de YouTube Music.
      if (launch)
        for (final (i, (es, en, first)) in const [
          ('Para el viaje', 'Road trip', 5),
          ('Mareas', 'Tides', 1),
          ('Concentración', 'Deep focus', 10),
          ('Fiesta en casa', 'House party', 3),
          ('Otoño', 'Autumn', 6),
          ('Clásicos de siempre', 'All-time favorites', 8),
          ('Atardeceres', 'Sunsets', 11),
        ].indexed)
          Playlist(
            id: 'pl-launch$i',
            name: language == 'es' ? es : en,
            tracks: [for (var k = 0; k < 5 + i; k++) tracks[(first + k) % tracks.length]],
            createdAt: now,
            updatedAt: now.subtract(Duration(days: i + 1)),
            yt: i == 1 || i == 3 ? YtLink(id: 'inventada$i', base: const []) : null,
          ).toJson(),
    ],
  });
  write('history.json', [
    for (var i = 0; i < tracks.length; i++)
      HistoryEntry(track: tracks[i], lastPlayed: now.subtract(Duration(hours: i)), playCount: songs.length - i).toJson(),
  ]);
  write('favorites.json', [tracks[0].toJson(), tracks[2].toJson()]);
  write('playback_state.json', PlaybackSnapshot(
    queue: tracks,
    currentIndex: 0,
    positionMs: 4000,
    repeatMode: 'all',
    shuffleEnabled: false,
  ).toJson());
  write('lyrics/${tracks[0].id}.json', {
    'savedAt': now.millisecondsSinceEpoch,
    'lyrics': Lyrics(synced: [
      for (var i = 0; i < _lyricLines.length; i++) LyricLine(Duration(seconds: 1 + i * 3), _lyricLines[i]),
    ]).toJson(),
  });
  write('moments.json', []);
  if (launch) {
    var log = const ListeningLog();
    for (var d = 27; d >= 0; d--) {
      for (var k = 0; k < tracks.length; k++) {
        if ((d + k) % 3 == 0 || k < 2) {
          final at = DateTime(now.year, now.month, now.day, 9 + (k * 5 + d) % 13).subtract(Duration(days: d));
          log = log.add(tracks[k].artist, 420 + (tracks.length - k) * 95, at, track: tracks[k]);
        }
      }
    }
    write('listening_stats.json', log.toJson());
  }
  write(
    'settings.json',
    const AppSettings(checkUpdates: false, autoExtractorTests: false)
        .copyWith(
          language: language,
          theme: theme,
          accent: accent,
          style: style,
          styleChosen: true,
          personalized: true,
          lastSeenVersion: kijiVersion,
          playerMode: playerMode,
          phoneMusic: launch ? 'on' : 'ask',
        )
        .toJson(),
  );
  write('welcome.json', {'seen': true, 'at': now.toIso8601String()});
  return tracks;
}

/// Música del equipo inventada (las canciones sembradas).
class DemoSource implements LocalLibrarySource {
  DemoSource(this.tracks);
  final List<Track> tracks;
  final _folders = [demoRoot.path];
  @override
  bool get usesFolders => true;
  @override
  Future<List<String>> folders() async => [..._folders];
  @override
  Future<bool> hasAccess() async => true;
  @override
  Future<bool> requestAccess() async {
    _folders.add('${demoRoot.path}/tonos');
    return true;
  }
  @override
  Future<void> removeFolder(String folder) async => _folders.remove(folder);
  @override
  Future<List<Track>> loadTracks({bool force = false, LocalExclusions exclusions = LocalExclusions.defaults}) async => tracks;
}

class NoScreenMode implements ScreenMode {
  @override
  Future<void> setFullScreen(bool on) async {}
}

