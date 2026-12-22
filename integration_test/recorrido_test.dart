// Recorrido de toda la app en la PC, SOLO EN PC:
//   $env:KIJI_PRUEBAS=1; flutter test integration_test/recorrido_test.dart -d windows
// (KIJI_PRUEBAS: para que no choque con una Kiji abierta, ver windows/runner/main.cpp).
// Usa una carpeta de datos temporal (nunca la de Kiji de la PC) con canciones, artistas,
// portadas y letra inventadas. Pasa por cada pantalla en ventana chica y grande, con y sin
// internet, y falla si aparece algún error de Flutter, un error no capturado o una línea de
// error nueva en kiji.log. Deja capturas en <temp>/kiji_recorrido/capturas para revisarlas.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/features/local_library/domain/local_exclusions.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/account/presentation/account_screens.dart';
import 'package:kiji_player/features/backup/presentation/backup_screen.dart';
import 'package:kiji_player/features/customize/data/track_overrides.dart';
import 'package:kiji_player/features/downloads/presentation/downloads_screen.dart';
import 'package:kiji_player/features/downloads/presentation/download_button.dart';
import 'package:kiji_player/features/local_library/domain/local_library_source.dart';
import 'package:kiji_player/providers/local_library_provider.dart';
import 'package:kiji_player/features/equalizer/presentation/sound_screen.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/import/presentation/import_screen.dart';
import 'package:kiji_player/features/lyrics/domain/lyrics.dart';
import 'package:kiji_player/features/lyrics/data/screen_mode_impl.dart';
import 'package:kiji_player/features/lyrics/domain/screen_mode.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_fullscreen.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_screen.dart';
import 'package:kiji_player/features/moments/presentation/moments_screen.dart';
import 'package:kiji_player/features/playback_memory/domain/playback_snapshot.dart';
import 'package:kiji_player/features/playlists/domain/playlist.dart';
import 'package:kiji_player/features/playlists/presentation/playlist_screens.dart';
import 'package:kiji_player/features/queue/presentation/queue_screen.dart';
import 'package:kiji_player/features/reports/data/error_reporter.dart';
import 'package:kiji_player/features/reports/presentation/reports_screen.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/settings/presentation/credits_screen.dart';
import 'package:kiji_player/features/settings/presentation/settings_screen.dart';
import 'package:kiji_player/features/sleep_timer/presentation/sleep_timer_sheet.dart';
import 'package:kiji_player/features/translation/presentation/lyrics_settings_screens.dart';
import 'package:kiji_player/features/updates/whats_new_screen.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/features/style/presentation/personalize_screen.dart';
import 'package:kiji_player/features/welcome/presentation/welcome_screen.dart';
import 'package:kiji_player/features/yt_music/presentation/extractor_health_screen.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/version.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/features/audio_quality/presentation/track_info_screen.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/features/listening_stats/wrapped_screen.dart';
import 'package:kiji_player/features/phone_sync/presentation/phone_sync_screen.dart';
import 'package:kiji_player/features/playback_extras/car_mode.dart';
import 'package:kiji_player/features/remote/presentation/free_music_screen.dart';
import 'package:kiji_player/features/remote/presentation/servers_screen.dart';
import 'package:kiji_player/features/storage/storage_screen.dart';
import 'package:kiji_player/features/style/presentation/theme_store_screen.dart';
import 'package:kiji_player/screens/player/player_screen.dart';
import 'package:kiji_player/theme/kiji_tokens.dart';
import 'package:kiji_player/widgets/global_mini_player.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

final _root = Directory('${Directory.systemTemp.path}/kiji_recorrido');
final _shots = Directory('${_root.path}/capturas');

/// Capturas oficiales (canciones y portadas inventadas), a mano y sin internet:
///   flutter test integration_test/recorrido_test.dart -d windows --name Lanzamiento --dart-define=KIJI_LANZAMIENTO=CARPETA
const _launch = String.fromEnvironment('KIJI_LANZAMIENTO');

/// Todas las carpetas de path_provider apuntan a [dir].
class _TempPaths extends PathProviderPlatform {
  _TempPaths(this.dir);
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
class _Offline extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => super.createHttpClient(context)
    ..connectionFactory = (uri, proxyHost, proxyPort) =>
        Future.error(const SocketException('Sin conexión (recorrido)', osError: OSError('offline', 10051)));
}

// --- Datos inventados -------------------------------------------------------------------------

const _songs = [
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
const _launchSongs = [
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

Uint8List _tone(int seconds, double hz, {int rate = 8000}) {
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
Future<List<Track>> _seed(
  Directory support, {
  required String language,
  String theme = 'dark',
  String accent = 'nocturne',
  String style = 'nocturne',
  bool launch = false,
  String playerMode = 'normal',
}) async {
  final songs = launch ? _launchSongs : _songs;
  void write(String name, Object json) {
    final f = File('${support.path}/$name')..parent.createSync(recursive: true);
    f.writeAsStringSync(jsonEncode(json));
  }

  final tones = Directory('${_root.path}/tonos')..createSync(recursive: true);
  final tracks = <Track>[];
  final overrides = <String, dynamic>{};
  for (var i = 0; i < songs.length; i++) {
    final s = songs[i];
    final seconds = launch ? 158 + i * 9 : 24;
    final file = File('${tones.path}/${launch ? 'lanzamiento' : 'tono'}_$i.wav');
    if (!file.existsSync()) file.writeAsBytesSync(_tone(seconds, 220.0 + i * 55, rate: launch ? 44100 : 8000));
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
        colorValue: 0xFF7C5CFF,
        pinned: true,
      ).toJson(),
      Playlist(id: 'pl-demo1', name: 'Sunday Morning', tracks: [tracks[4], tracks[2]], createdAt: now, updatedAt: now)
          .toJson(),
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

// --- Recorrido --------------------------------------------------------------------------------

final _problems = <String>[];
final _visited = <String>[];

/// La pantalla en la que está el recorrido (para saber dónde saltó un error).
var _where = 'inicio';

Future<void> _settle(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Música del equipo inventada (las canciones sembradas).
class _DemoSource implements LocalLibrarySource {
  _DemoSource(this.tracks);
  final List<Track> tracks;
  @override
  bool get usesFolders => true;
  @override
  Future<List<String>> folders() async => [_root.path];
  @override
  Future<bool> hasAccess() async => true;
  @override
  Future<bool> requestAccess() async => true;
  @override
  Future<void> removeFolder(String folder) async {}
  @override
  Future<List<Track>> loadTracks({bool force = false, LocalExclusions exclusions = LocalExclusions.defaults}) async => tracks;
}

class _NoScreenMode implements ScreenMode {
  @override
  Future<void> setFullScreen(bool on) async {}
}

Future<void> _shot(WidgetTester tester, String name) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final ratio = tester.view.devicePixelRatio;
  final image = await layer.toImage(Offset.zero & (view.size * ratio));
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  _shots.createSync(recursive: true);
  File('${_launch.isEmpty ? _shots.path : _launch}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

BuildContext get _ctx => kijiNavigatorKey.currentContext!;

/// Abre una pantalla, espera, toma la captura y vuelve. Un fallo se anota y el recorrido sigue.
Future<void> _visit(WidgetTester tester, String name, FutureOr<void> Function() open, {bool scroll = false}) async {
  _where = name;
  try {
    unawaited(Future.sync(open));
    await _settle(tester);
    if (scroll) {
      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isNotEmpty) {
        for (var i = 0; i < 25; i++) {
          await tester.drag(scrollables.first, const Offset(0, -400), warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 60));
        }
      }
    }
    await _shot(tester, name);
    _visited.add(name);
  } catch (error, stack) {
    _problems.add('$name: $error\n$stack');
  }
  await kijiNavigatorKey.currentState?.maybePop();
  await _settle(tester, 6);
}

Future<void> _tab(WidgetTester tester, IconData icon, String name) async {
  _where = name;
  final finder = find.byIcon(icon);
  if (finder.evaluate().isEmpty) {
    _problems.add('$name: no se encontró la pestaña');
    return;
  }
  await tester.tap(finder.last, warnIfMissed: false);
  await _settle(tester);
  await _shot(tester, name);
  _visited.add(name);
}

/// Un paso con varias acciones (tocar, mantener presionado…): un fallo se anota y el recorrido
/// sigue. Al final vuelve atrás hasta la pantalla principal.
Future<void> _step(WidgetTester tester, String name, Future<void> Function() body, {int pops = 1}) async {
  _where = name;
  try {
    await body();
    _visited.add(name);
  } catch (error, stack) {
    _problems.add('$name: $error\n$stack');
  }
  for (var i = 0; i < pops; i++) {
    await kijiNavigatorKey.currentState?.maybePop();
    await _settle(tester, 6);
  }
}

/// Selección múltiple: mantener presionada la primera fila, captura, "todas", captura y cerrar.
Future<void> _selection(WidgetTester tester, String name, {Finder? only}) async {
  final rows = only ?? find.byType(ListTile);
  if (rows.evaluate().isEmpty) throw StateError('no hay filas para elegir');
  // En una ventana baja (teléfono girado) la primera fila queda debajo del mini-reproductor: se sube
  // la lista primero, como haría una persona.
  final list = find.ancestor(of: rows.first, matching: find.byType(Scrollable));
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final row = tester.getRect(rows.first);
  if (list.evaluate().isNotEmpty && row.bottom > height - 120) {
    await tester.drag(list.first, Offset(0, -(row.bottom - (height - 160))), warnIfMissed: false);
    await _settle(tester, 6);
  }
  await tester.longPress(rows.first, warnIfMissed: false);
  await _settle(tester, 6);
  await _shot(tester, name);
  final all = find.byTooltip(tx.seleccionarTodas);
  if (all.evaluate().isEmpty) throw StateError('no apareció la barra de selección');
  await tester.tap(all.first);
  await _settle(tester, 6);
  await _shot(tester, '$name-todas');
  await tester.tap(find.byTooltip(tx.quitarSeleccion).first);
  await _settle(tester, 6);
  if (find.byTooltip(tx.quitarSeleccion).evaluate().isNotEmpty) throw StateError('la selección no se cerró');
}

Future<void> _walk(WidgetTester tester, String tag, ProviderContainer container, List<Track> tracks,
    {required bool online, String style = 'nocturne'}) async {
  await _tab(tester, Icons.home_rounded, '$tag-inicio');
  final scroll = find.byType(Scrollable);
  if (scroll.evaluate().isNotEmpty) {
    await tester.drag(scroll.first, const Offset(0, -900), warnIfMissed: false);
    await _settle(tester, 6);
    await _shot(tester, '$tag-inicio-abajo');
  }

  // Buscar: con internet una búsqueda real; sin internet tiene que avisar sin romper.
  await _tab(tester, Icons.search_rounded, '$tag-buscar');
  final field = find.byType(TextField);
  if (field.evaluate().isNotEmpty) {
    await tester.enterText(field.first, online ? 'lofi piano' : 'paper');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    await _shot(tester, '$tag-buscar-resultados');
    // Selección múltiple en los resultados (solo en las canciones: las que tienen el botón de bajar).
    if (online) {
      await _step(
        tester,
        '$tag-buscar-seleccion',
        () => _selection(
          tester,
          '$tag-buscar-seleccion',
          only: find.ancestor(of: find.byType(DownloadButton), matching: find.byType(ListTile)),
        ),
        pops: 0,
      );
    }
  }

  await _tab(tester, Icons.library_music_rounded, '$tag-biblioteca');
  // Biblioteca → Canciones, en lista y en cuadrícula (y de vuelta a la lista, la de fábrica).
  await _step(tester, '$tag-biblioteca-canciones', () async {
    final songsTab = find.byKey(const Key('library-tab-songs'));
    if (songsTab.evaluate().isEmpty) return;
    await tester.tap(songsTab.first, warnIfMissed: false);
    await _settle(tester);
    await _shot(tester, '$tag-biblioteca-canciones');
    final toggle = find.byKey(const Key('library-view-toggle'));
    if (toggle.evaluate().isEmpty) return;
    await tester.tap(toggle.first, warnIfMissed: false);
    await _settle(tester);
    await _shot(tester, '$tag-biblioteca-cuadricula');
    await tester.tap(find.byKey(const Key('library-view-toggle')).first, warnIfMissed: false);
    await _settle(tester);
  }, pops: 0);

  // Reproducir dos canciones inventadas (locales) y pasar por el reproductor.
  final player = container.read(playbackProvider.notifier);
  await tester.runAsync(() => player.playQueue(tracks, startIndex: 0));
  await _settle(tester, 20);
  await _visit(tester, '$tag-reproductor', () => PlayerScreen.open(_ctx));
  await _visit(tester, '$tag-cola', () => QueueScreen.open(_ctx));
  await _visit(tester, '$tag-letra', () => LyricsScreen.open(_ctx));
  await _step(tester, '$tag-letra-menu', () async {
    unawaited(LyricsScreen.open(_ctx));
    await _settle(tester);
    await tester.tap(find.byTooltip(tx.opcionesDeLaLetra).first);
    await _settle(tester);
    await _shot(tester, '$tag-letra-menu');
    // Se cierra deslizando hacia abajo desde la hoja (desde su primer título: con una letra más
    // ancha, como Inter en Grafito, los de más abajo quedan fuera de una ventana baja).
    await tester.timedDrag(find.text(tx.menuLetraLeer.toUpperCase()), const Offset(0, 260),
        const Duration(milliseconds: 500));
    await _settle(tester);
    if (find.text(tx.menuLetraLeer.toUpperCase()).evaluate().isNotEmpty) {
      throw StateError('la hoja no se cerró deslizando desde la mitad');
    }
  });
  // Las otras dos vistas de la letra (Simple y Escaparate) y de vuelta a Completo.
  for (final panel in ['simple', 'showcase']) {
    await tester.runAsync(
      () => container.read(settingsProvider.notifier).update((s) => s.copyWith(lyricsPanel: panel)),
    );
    await _visit(tester, '$tag-letra-$panel', () => LyricsScreen.open(_ctx));
  }
  await tester.runAsync(
    () => container.read(settingsProvider.notifier).update((s) => s.copyWith(lyricsPanel: 'full')),
  );
  // La letra a pantalla completa (solo la letra, con el fondo que sigue la música).
  container.read(lyricsFullscreenProvider.notifier).state = true;
  await _visit(tester, '$tag-letra-pantalla-completa', () => LyricsScreen.open(_ctx));
  await _visit(tester, '$tag-momentos', () => MomentsScreen.open(_ctx));
  await _visit(tester, '$tag-temporizador', () => showSleepTimerSheet(_ctx));
  await tester.runAsync(player.nextTrack);
  await _settle(tester, 10);
  await tester.runAsync(player.pause);

  await _visit(tester, '$tag-playlist', () => PlaylistScreen.open(_ctx, 'pl-demo0'));
  await _step(tester, '$tag-playlist-seleccion', () async {
    unawaited(PlaylistScreen.open(_ctx, 'pl-demo0'));
    await _settle(tester);
    await _selection(tester, '$tag-playlist-seleccion');
  });
  await _visit(tester, '$tag-novedades', () => WhatsNewScreen.open(_ctx), scroll: true);
  await _step(tester, '$tag-apariencia', () async {
    unawaited(SettingsScreen.open(_ctx));
    await _settle(tester);
    await tester.enterText(find.byType(TextField).first, tx.apariencia);
    await _settle(tester, 6);
    await _shot(tester, '$tag-apariencia');
  });
  await _visit(tester, '$tag-descargas', () => DownloadsScreen.open(_ctx));
  await _visit(tester, '$tag-sonido', () => SoundScreen.open(_ctx));
  await _visit(tester, '$tag-copias', () => BackupScreen.open(_ctx), scroll: true);
  await _visit(tester, '$tag-importar', () => ImportScreen.open(_ctx));
  await _visit(tester, '$tag-cuenta', () => AccountScreen.open(_ctx));
  await _visit(tester, '$tag-fuentes-letras', () => LyricsSourcesScreen.open(_ctx));
  await _visit(tester, '$tag-traduccion', () => TranslationSettingsScreen.open(_ctx));
  await _visit(tester, '$tag-salud', () => ExtractorHealthScreen.open(_ctx), scroll: true);
  await _visit(tester, '$tag-registros', () => ReportsScreen.open(_ctx));
  await _visit(tester, '$tag-creditos', () => CreditsScreen.open(_ctx), scroll: true);
  await _visit(tester, '$tag-configuracion', () => SettingsScreen.open(_ctx), scroll: true);
  // Cada sección de Configuración (en la PC se abre al costado; en el teléfono, en su pantalla).
  await _step(tester, '$tag-config-secciones', () async {
    unawaited(SettingsScreen.open(_ctx));
    await _settle(tester);
    for (final section in SettingsSection.values) {
      final card = find.byKey(ValueKey('seccion-${section.name}'));
      if (card.evaluate().isEmpty) continue;
      await tester.ensureVisible(card);
      await _settle(tester, 4);
      await tester.tap(card);
      await _settle(tester, 6);
      final page = find.byType(SettingsSectionScreen);
      final list = find.descendant(
        of: page.evaluate().isEmpty ? find.byType(SettingsSectionView) : page,
        matching: find.byType(Scrollable),
      );
      for (var i = 0; i < 12 && list.evaluate().isNotEmpty; i++) {
        await tester.drag(list.first, const Offset(0, -400), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 60));
      }
      await _shot(tester, '$tag-config-${section.name}');
      if (page.evaluate().isNotEmpty) {
        await kijiNavigatorKey.currentState?.maybePop();
        await _settle(tester, 6);
      }
    }
    // Un resultado de la búsqueda abre su sección con el ajuste resaltado.
    if (find.byType(SettingsScreen).evaluate().isEmpty) {
      debugPrint('=== RECORRIDO: Configuración ya no estaba abierta; se vuelve a abrir ===');
      unawaited(SettingsScreen.open(_ctx));
      await _settle(tester);
    }
    // La lista quedó abajo (en la última sección) y el buscador, arriba, ya no existe: se sube.
    final home = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable));
    for (var i = 0; i < 8 && home.evaluate().isNotEmpty; i++) {
      await tester.drag(home.first, const Offset(0, 600), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 60));
    }
    await _settle(tester, 4);
    final field = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(TextField));
    await tester.enterText(field.first, tx.tema);
    await _settle(tester, 4);
    await tester.tap(find.byKey(ValueKey('resultado-${tx.tema}')));
    await _settle(tester, 4);
    if (find.byType(SettingHighlight).evaluate().isEmpty) throw StateError('no se resaltó el ajuste buscado');
    await _shot(tester, '$tag-config-resaltado');
    if (find.byType(SettingsSectionScreen).evaluate().isNotEmpty) {
      await kijiNavigatorKey.currentState?.maybePop();
      await _settle(tester, 6);
    }
  });
  // Lo nuevo de la 1.0.
  await _visit(tester, '$tag-resumen', () => WrappedScreen.open(_ctx), scroll: true);
  await _visit(tester, '$tag-almacenamiento', () => StorageScreen.open(_ctx), scroll: true);
  await _visit(tester, '$tag-musica-libre', () => FreeMusicScreen.open(_ctx));
  await _visit(tester, '$tag-servidores', () => ServersScreen.open(_ctx));
  await _visit(tester, '$tag-tienda-estilos', () => ThemeStoreScreen.open(_ctx), scroll: true);
  await _visit(tester, '$tag-ficha', () => TrackInfoScreen.open(_ctx, tracks.first), scroll: true);
  await _visit(tester, '$tag-sincronizar', () => PhoneSyncScreen.open(_ctx), scroll: true);
  await _visit(tester, '$tag-modo-auto', () => CarModeScreen.open(_ctx));
  for (final mode in ['compact', 'immersive']) {
    await tester.runAsync(() => container.read(settingsProvider.notifier).update((s) => s.copyWith(playerMode: mode)));
    await _visit(tester, '$tag-reproductor-$mode', () => PlayerScreen.open(_ctx));
  }
  await tester.runAsync(() => container.read(settingsProvider.notifier).update((s) => s.copyWith(playerMode: 'normal')));
  // Los estilos nuevos, en Inicio y en el reproductor (sin nada abierto por encima de las pestañas).
  kijiNavigatorKey.currentState?.popUntil((route) => route.isFirst);
  await _settle(tester, 8);
  for (final look in KijiStyle.values.map((v) => v.name).where((v) => v != style)) {
    await tester.runAsync(() => container.read(settingsProvider.notifier).update((s) => s.copyWith(style: look)));
    await _settle(tester, 8);
    await _tab(tester, Icons.home_rounded, '$tag-estilo-$look-inicio');
    await _visit(tester, '$tag-estilo-$look-reproductor', () => PlayerScreen.open(_ctx));
  }
  await tester.runAsync(() => container.read(settingsProvider.notifier).update((s) => s.copyWith(style: style)));
  await _settle(tester, 8);
  await _visit(tester, '$tag-bienvenida', () => WelcomeScreen.open(_ctx, instant: true));
  await _visit(
    tester,
    '$tag-estilo',
    () => Navigator.of(_ctx).push(MaterialPageRoute<void>(
        settings: const RouteSettings(name: KijiRoutes.style), builder: (_) => const PersonalizeScreen())),
    scroll: true,
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  setUpAll(() {
    if (_root.existsSync()) _root.deleteSync(recursive: true);
    _root.createSync(recursive: true);
  });

  Future<void> run(WidgetTester tester, String tag,
      {required Size window, required bool online, required bool fresh, String language = 'es',
      String theme = 'dark', String accent = 'nocturne', String style = 'nocturne'}) async {
    // Cada pasada cuenta solo sus problemas (antes un problema se repetía en las siguientes).
    _problems.clear();
    final data = Directory('${_root.path}/$tag')..createSync(recursive: true);
    PathProviderPlatform.instance = _TempPaths(data);
    final support = Directory('${data.path}/support')..createSync(recursive: true);
    final tracks = fresh ? <Track>[] : await tester.runAsync(() => _seed(support, language: language, theme: theme, accent: accent, style: style)) ?? [];
    HttpOverrides.global = online ? null : _Offline();
    addTearDown(() => HttpOverrides.global = null);

    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final flutterErrors = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      // En los desbordes, Flutter dice qué widget fue ("…/lib/x.dart:12:3"): eso sirve más que la pila.
      final culprit = RegExp(r'lib[\\/][\w\\/]+\.dart:\d+').firstMatch(details.toString())?.group(0);
      final frame =
          culprit ?? details.stack.toString().split('\n').where((l) => l.contains('package:kiji_player/')).firstOrNull;
      flutterErrors.add('[$_where] ${details.exceptionAsString().split('\n').first} · ${frame?.trim() ?? 'sin pila de Kiji'}');
    };
    ErrorReporter.instance.reset();

    // La pantalla completa de la letra no cambia la ventana de verdad (no tapa el escritorio).
    // Con datos, la "música del equipo" son las canciones inventadas (la PC de prueba no tiene una
    // carpeta elegida).
    final container = ProviderContainer(
      overrides: [
        screenModeProvider.overrideWithValue(_NoScreenMode()),
        if (tracks.isNotEmpty) localLibrarySourceProvider.overrideWithValue(_DemoSource(tracks)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const KijiApp()));
    await _settle(tester, 30);

    if (fresh) {
      // Usuario nuevo: la bienvenida aparece sola; se recorre entera y se empieza.
      await _shot(tester, '$tag-bienvenida-1');
      for (var page = 2; page <= 6; page++) {
        final next = find.textContaining(RegExp(r'^(Siguiente|Next)$'));
        if (next.evaluate().isEmpty) {
          _problems.add('$tag: la bienvenida no apareció sola o le falta "Siguiente" (página $page)');
          break;
        }
        await tester.tap(next.last);
        await _settle(tester);
        await _shot(tester, '$tag-bienvenida-$page');
      }
      final start = find.textContaining(RegExp(r'^(Empezar|Start)$'));
      if (start.evaluate().isNotEmpty) {
        await tester.tap(start.last);
        await _settle(tester);
      }
      // Después de la bienvenida, una sola vez: "Personaliza Kiji" (4 pasos).
      for (var step = 1; step <= 4; step++) {
        await _shot(tester, '$tag-personaliza-$step');
        final next = find.byKey(const Key('personalize-next'));
        if (next.evaluate().isEmpty) {
          _problems.add('$tag: no apareció "Personaliza Kiji" después de la bienvenida (paso $step)');
          break;
        }
        await tester.tap(next);
        await _settle(tester);
      }
      // Usuario nuevo sin nada: Inicio, Buscar y Biblioteca vacíos.
      await _tab(tester, Icons.home_rounded, '$tag-inicio-vacio');
      await _tab(tester, Icons.library_music_rounded, '$tag-biblioteca-vacia');
      await _visit(tester, '$tag-configuracion', () => SettingsScreen.open(_ctx), scroll: true);
    } else {
      await _walk(tester, tag, container, tracks, online: online, style: style);
    }

    // Que todo lo pendiente termine antes de mirar el registro.
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await _settle(tester, 10);

    final log = File('${support.path}/logs/kiji.log');
    final logText = log.existsSync() ? log.readAsStringSync() : '';
    final logErrors = [
      for (final line in const LineSplitter().convert(logText))
        if (RegExp(r'ERROR|Exception|excepción|no capturado', caseSensitive: false).hasMatch(line)) line,
    ];
    File('${_root.path}/$tag-kiji.log').writeAsStringSync(logText);
    File('${_root.path}/$tag-resumen.txt').writeAsStringSync([
      'Pantallas: ${_visited.where((v) => v.startsWith('$tag-')).join(', ')}',
      'Errores de Flutter: ${flutterErrors.length}',
      ...flutterErrors,
      'Errores capturados: ${ErrorReporter.instance.recent.length}',
      for (final r in ErrorReporter.instance.recent) '${r.summary}: ${r.detail}',
      'Líneas de error en kiji.log: ${logErrors.length}',
      ...logErrors,
      'Problemas del recorrido: ${_problems.length}',
      ..._problems,
    ].join('\n'));

    await tester.pumpWidget(const SizedBox());
    await _settle(tester, 4);
    FlutterError.onError = previous;
    expect(flutterErrors, isEmpty, reason: 'errores de Flutter en $tag');
    expect(_problems, isEmpty, reason: 'pasos del recorrido que fallaron en $tag');
    expect(logErrors, isEmpty, reason: 'líneas de error en kiji.log ($tag)');
    expect(ErrorReporter.instance.recent, isEmpty, reason: 'errores capturados en $tag');
  }

  if (_launch.isNotEmpty) {
    for (final language in ['es', 'en']) {
      for (final pc in [false, true]) {
        testWidgets('Lanzamiento, ${pc ? 'PC' : 'teléfono'}, $language', (tester) async {
          _problems.clear();
          final data = Directory('${_root.path}/lanzamiento-$language-$pc')..createSync(recursive: true);
          PathProviderPlatform.instance = _TempPaths(data);
          final support = Directory('${data.path}/support')..createSync(recursive: true);
          Directory(_launch).createSync(recursive: true);
          final tracks = (await tester.runAsync(() => _seed(support, language: language, launch: true)))!;
          HttpOverrides.global = _Offline();
          addTearDown(() => HttpOverrides.global = null);
          // Teléfono: 1080 × 2400. PC: 1920 × 1080 con la pantalla al 125 %.
          tester.view.physicalSize = pc ? const Size(1920, 1080) : const Size(1080, 2400);
          tester.view.devicePixelRatio = pc ? 1.25 : 2.625;
          if (!pc) tester.view.padding = const FakeViewPadding(top: 84);
          addTearDown(tester.view.reset);
          final container = ProviderContainer(
            overrides: [
              screenModeProvider.overrideWithValue(_NoScreenMode()),
              localLibrarySourceProvider.overrideWithValue(_DemoSource(tracks)),
            ],
          );
          addTearDown(container.dispose);
          await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const KijiApp()));
          await _settle(tester, 40);
          final where = pc ? 'pc' : 'telefono';
          Future<void> look(String style, String mode, {bool lyrics = false}) async {
            await tester.runAsync(() => container
                .read(settingsProvider.notifier)
                .update((s) => s.copyWith(style: style, playerMode: mode, playerLyrics: lyrics)));
            await _settle(tester, 10);
          }

          Future<void> page(String name, FutureOr<void> Function() open) => _visit(tester, '$where-$language-$name', open);
          await _shot(tester, '$where-$language-01-inicio');
          await container.read(playbackProvider.notifier).playQueue(tracks);
          await _settle(tester, 20);
          if (pc) {
            await tester.tap(find.text(tx.letra).first, warnIfMissed: false);
            await _settle(tester);
            await tester.tap(find.text(tx.mostrarLaLetraAqui).first, warnIfMissed: false);
            await _settle(tester);
            await _shot(tester, '$where-$language-02-letra');
            await page('03-playlist', () => PlaylistScreen.open(_ctx, 'pl-demo0'));
            await page('04-resumen', () => WrappedScreen.open(_ctx));
            await page('05-sonido', () => SoundScreen.open(_ctx));
            await look('tocadiscos', 'normal');
            await page('06-tocadiscos', () => PlayerScreen.open(_ctx));
            await look('consola', 'normal');
            await _shot(tester, '$where-$language-07-consola');
          } else {
            await look('nocturne', 'immersive');
            await page('02-inmersivo', () => PlayerScreen.open(_ctx));
            await page('03-letra', () => LyricsScreen.open(_ctx));
            unawaited(WrappedScreen.open(_ctx));
            await _settle(tester);
            await tester.tap(find.byKey(const Key('wrapped-next')));
            await _settle(tester);
            await _shot(tester, '$where-$language-04-resumen');
            await kijiNavigatorKey.currentState?.maybePop();
            await _settle(tester);
            await _tab(tester, Icons.library_music_rounded, '$where-$language-05-biblioteca');
            for (final (n, style) in [('06', 'tocadiscos'), ('07', 'marea'), ('08', 'consola'), ('09', 'paper')]) {
              await look(style, 'normal');
              await page('$n-$style', () => PlayerScreen.open(_ctx));
            }
          }
          await container.read(playbackProvider.notifier).pause();
          await tester.pumpWidget(const SizedBox());
          await _settle(tester, 4);
          expect(_problems, isEmpty);
        });
      }
    }
    return;
  }

  testWidgets('Usuario nuevo, ventana chica: bienvenida y pantallas vacías', (tester) async {
    await run(tester, 'nuevo-chica', window: const Size(420, 860), online: true, fresh: true);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('Con datos, ventana chica, con internet', (tester) async {
    await run(tester, 'datos-chica', window: const Size(420, 860), online: true, fresh: false);
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Con datos, ventana grande, en inglés', (tester) async {
    await run(tester, 'datos-grande-en', window: const Size(1440, 900), online: true, fresh: false, language: 'en');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Tema claro con acento Brasa, ventana chica', (tester) async {
    await run(tester, 'claro-chica', window: const Size(420, 860), online: true, fresh: false, theme: 'light',
        accent: 'ember');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Tema más oscuro con acento Aurora, ventana grande', (tester) async {
    await run(tester, 'oscuro-grande', window: const Size(1440, 900), online: true, fresh: false, theme: 'darker',
        accent: 'aurora');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Ventana mínima (360 × 560), en inglés', (tester) async {
    await run(tester, 'minima-en', window: const Size(360, 560), online: false, fresh: false, language: 'en');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Ventana ancha y baja (1000 × 560), tema claro', (tester) async {
    await run(tester, 'ancha-baja', window: const Size(1000, 560), online: false, fresh: false, theme: 'light');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Usuario nuevo en ventana mínima', (tester) async {
    await run(tester, 'nuevo-minima', window: const Size(360, 560), online: false, fresh: true);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('Grafito, ventana chica, con internet', (tester) async {
    await run(tester, 'grafito-chica', window: const Size(420, 860), online: true, fresh: false, style: 'graphite');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Grafito, teléfono en horizontal (915 × 412)', (tester) async {
    await run(tester, 'grafito-horizontal', window: const Size(915, 412), online: false, fresh: false,
        style: 'graphite');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Grafito, ventana mínima (360 × 560), en inglés', (tester) async {
    await run(tester, 'grafito-minima-en', window: const Size(360, 560), online: false, fresh: false,
        language: 'en', style: 'graphite');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Papel, ventana grande, en inglés', (tester) async {
    await run(tester, 'papel-grande-en', window: const Size(1440, 900), online: true, fresh: false,
        language: 'en', style: 'paper');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Papel, ventana mínima (360 × 560)', (tester) async {
    await run(tester, 'papel-minima', window: const Size(360, 560), online: false, fresh: false, style: 'paper');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Papel, ventana ancha y baja (1000 × 560)', (tester) async {
    await run(tester, 'papel-ancha-baja', window: const Size(1000, 560), online: false, fresh: false,
        style: 'paper');
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Con datos, sin internet', (tester) async {
    await run(tester, 'sin-internet', window: const Size(1100, 800), online: false, fresh: false);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
