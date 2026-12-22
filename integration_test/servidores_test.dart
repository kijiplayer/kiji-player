// Música libre en FLAC y servidores en la app real de Windows (solo en la PC, a mano):
//   flutter test integration_test/servidores_test.dart -d windows \
//     --dart-define=KIJI_ND=http://127.0.0.1:4533 --dart-define=KIJI_DAV=http://127.0.0.1:8088 \
//     --dart-define=KIJI_DAV_MUSICA=<carpeta local de /musica> --dart-define=KIJI_SRV_USER=prueba --dart-define=KIJI_ND_PASS=... --dart-define=KIJI_DAV_PASS=... \
//     [--dart-define=KIJI_CAPTURAS=<carpeta>]
// Necesita un Navidrome y un WebDAV locales de prueba (ver docs/ESTADO.md): en el WebDAV, `/musica` con música
// del usuario (copias temporales, nunca en el repo) e `/inventada` con tonos de nombres inventados. Usa datos
// temporales (nunca los de Kiji de la PC). Las capturas solo muestran lo inventado.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/remote/data/archive_downloads.dart';
import 'package:kiji_player/features/remote/data/internet_archive.dart';
import 'package:kiji_player/features/remote/data/server_store.dart';
import 'package:kiji_player/features/remote/data/subsonic_client.dart';
import 'package:kiji_player/features/remote/domain/media_server.dart';
import 'package:kiji_player/features/remote/presentation/free_music_screen.dart';
import 'package:kiji_player/features/remote/presentation/servers_screen.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/version.dart';
import 'package:kiji_player/widgets/global_mini_player.dart' show kijiNavigatorKey;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

const _captures = String.fromEnvironment('KIJI_CAPTURAS');
const _nd = String.fromEnvironment('KIJI_ND');
const _dav = String.fromEnvironment('KIJI_DAV');
const _user = String.fromEnvironment('KIJI_SRV_USER');
const _ndPass = String.fromEnvironment('KIJI_ND_PASS');
const _davPass = String.fromEnvironment('KIJI_DAV_PASS');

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

/// El Internet Archive de las capturas: discos inventados (la prueba de verdad usa el real, sin capturas).
class _InventedArchive extends InternetArchiveClient {
  static final _license = archiveLicense('http://creativecommons.org/licenses/by/4.0/')!;
  static final _albums = [
    ArchiveAlbum(identifier: 'faro', title: 'Faro de vidrio', creator: 'Glass Harbor', license: _license, year: '2021'),
    ArchiveAlbum(
      identifier: 'mareas',
      title: 'Mareas',
      creator: 'The Velvet Tides',
      license: archiveLicense('https://creativecommons.org/publicdomain/zero/1.0/')!,
    ),
    ArchiveAlbum(
      identifier: 'linternas',
      title: 'Linternas',
      creator: 'Paper Lanterns',
      license: archiveLicense('http://creativecommons.org/publicdomain/mark/1.0/')!,
    ),
  ];

  @override
  Future<List<ArchiveAlbum>> search(String text, {int rows = 40}) async => _albums;

  @override
  Future<ArchiveAlbumDetail?> album(String identifier) async => ArchiveAlbumDetail(
    album: _albums.first,
    bitDepth24: true,
    tracks: [
      for (final (i, title) in ['Marea baja', 'Linternas', 'Terciopelo'].indexed)
        Track(
          id: 'ia-faro/0${i + 1}.flac',
          title: title,
          artist: 'Glass Harbor',
          album: 'Faro de vidrio',
          coverColor: const Color(0xFF7C5CFF),
          audioUrl: 'https://archive.org/download/faro/0${i + 1}.flac',
          source: TrackSource.remote,
          durationMs: 200000 + i * 17000,
          sizeBytes: 31000000,
          trackNumber: i + 1,
        ),
    ],
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  testWidgets('Servidores, Música libre en FLAC, sin silencios y mezcla', (tester) async {
    if (_nd.isEmpty || _dav.isEmpty) {
      markTestSkipped('Sin servidores de prueba (KIJI_ND / KIJI_DAV)');
      return;
    }
    final root = Directory('${Directory.systemTemp.path}/kiji_servidores_app');
    if (root.existsSync()) root.deleteSync(recursive: true);
    root.createSync(recursive: true);
    PathProviderPlatform.instance = _TempPaths(root);
    final support = Directory('${root.path}/support')..createSync(recursive: true);
    File('${support.path}/settings.json').writeAsStringSync(
      jsonEncode(
        const AppSettings(checkUpdates: false, autoExtractorTests: false)
            .copyWith(language: 'es', styleChosen: true, personalized: true, lastSeenVersion: kijiVersion, phoneMusic: 'off')
            .toJson(),
      ),
    );
    File('${support.path}/welcome.json').writeAsStringSync(jsonEncode({'seen': true}));

    // Los mensajes de Kiji, para comprobar «sin silencios» y la mezcla.
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) logs.add(message);
      original(message, wrapWidth: wrapWidth);
    };
    addTearDown(() => debugPrint = original);

    tester.view.physicalSize = const Size(1100, 1300);
    tester.view.devicePixelRatio = 1;
    final container = ProviderContainer(overrides: [internetArchiveProvider.overrideWithValue(_InventedArchive())]);
    addTearDown(container.dispose);
    final shotKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: UncontrolledProviderScope(container: container, child: const KijiApp()),
      ),
    );

    Future<void> wait(Duration time) async {
      final end = DateTime.now().add(time);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      }
    }

    Future<void> until(bool Function() done, {Duration limit = const Duration(seconds: 20), String? what}) async {
      final end = DateTime.now().add(limit);
      while (!done()) {
        if (DateTime.now().isAfter(end)) fail('No pasó a tiempo: ${what ?? '?'}');
        await wait(const Duration(milliseconds: 200));
      }
    }

    Future<void> shot(String name) async {
      if (_captures.isEmpty) return;
      await tester.runAsync(() async {
        final boundary = shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory(_captures).createSync(recursive: true);
        File('$_captures/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    debugPrint('=== PRUEBA: contraseñas de ${_ndPass.length} y ${_davPass.length} ===');
    await wait(const Duration(seconds: 2));
    final playback = container.read(playbackProvider.notifier);
    await tester.runAsync(() => playback.changeVolume(0.05 - container.read(playbackProvider).volume));

    Future<void> addServer(String kind, String name, String url, String user, String password) async {
      await tester.tap(find.byKey(const Key('servers-add')));
      await wait(const Duration(milliseconds: 600));
      await tester.tap(find.byKey(const Key('server-kind')));
      await wait(const Duration(milliseconds: 400));
      await tester.tap(find.text(kind).last);
      await wait(const Duration(milliseconds: 400));
      await tester.enterText(find.byKey(const Key('server-name')), name);
      await tester.enterText(find.byKey(const Key('server-url')), url);
      await tester.enterText(find.byKey(const Key('server-user')), user);
      await tester.enterText(find.byKey(const Key('server-password')), password);
      await wait(const Duration(milliseconds: 300));
    }

    // 1. Servidores: agregar con prueba de conexión (una contraseña mala no se guarda).
    ServersScreen.open(kijiNavigatorKey.currentContext!).ignore();
    await wait(const Duration(seconds: 1));
    await shot('srv-1-vacio');
    await addServer('Subsonic / Navidrome', 'Navidrome de prueba', _nd, _user, 'mala');
    await tester.tap(find.byKey(const Key('server-save')));
    await until(() => find.byKey(const Key('server-problem')).evaluate().isNotEmpty, what: 'aviso de contraseña mala');
    expect(find.text('Usuario o contraseña incorrectos.'), findsOneWidget);
    await shot('srv-2-contrasena-mala');
    // (En la prueba, el campo no se deja reescribir una segunda vez: se cancela y se vuelve a agregar.)
    await tester.tap(find.text('Cancelar'));
    await wait(const Duration(milliseconds: 500));
    expect(container.read(serversProvider), isEmpty, reason: 'con la contraseña mala no se guarda');
    await addServer('Subsonic / Navidrome', 'Navidrome de prueba', _nd, _user, _ndPass);
    await tester.tap(find.byKey(const Key('server-save')));
    await until(() => find.byKey(const Key('server-save')).evaluate().isEmpty, what: 'guardar Navidrome');
    await addServer('WebDAV', 'Carpeta inventada', '$_dav/inventada', _user, _davPass);
    await tester.tap(find.byKey(const Key('server-save')));
    await until(() => find.byKey(const Key('server-save')).evaluate().isEmpty, what: 'guardar WebDAV');
    await addServer('WebDAV', 'Mi música (WebDAV)', '$_dav/musica', _user, _davPass);
    await tester.tap(find.byKey(const Key('server-save')));
    await until(() => find.byKey(const Key('server-save')).evaluate().isEmpty, what: 'guardar WebDAV 2');
    // SMB: el aviso de experimental.
    await tester.tap(find.byKey(const Key('servers-add')));
    await wait(const Duration(milliseconds: 600));
    await tester.tap(find.byKey(const Key('server-kind')));
    await wait(const Duration(milliseconds: 400));
    await tester.tap(find.text('Carpeta SMB (experimental)').last);
    await wait(const Duration(milliseconds: 400));
    expect(find.textContaining('Experimental: todavía no se probó'), findsOneWidget);
    await shot('srv-3-smb-experimental');
    await tester.tap(find.text('Cancelar'));
    await wait(const Duration(milliseconds: 500));
    await shot('srv-4-lista');

    final servers = container.read(serversProvider);
    expect(servers.map((s) => s.kind), [ServerKind.subsonic, ServerKind.webdav, ServerKind.webdav]);
    final listFile = File('${support.path}/remote/servers.json').readAsStringSync();
    expect(listFile, isNot(contains(_ndPass)));
    expect(listFile, isNot(contains(_davPass)));
    final secrets = Directory('${support.path}/secrets').listSync().whereType<File>().toList();
    expect(secrets.length, 3, reason: 'una contraseña cifrada (DPAPI) por servidor');
    for (final file in secrets) {
      final bytes = file.readAsBytesSync();
      expect(latin1.decode(bytes, allowInvalid: true).contains(_ndPass), isFalse);
      expect(latin1.decode(bytes, allowInvalid: true).contains(_davPass), isFalse);
    }

    // 2. WebDAV inventado: recorrer y sonar (capturas).
    await tester.tap(find.text('Carpeta inventada'));
    await wait(const Duration(seconds: 2));
    await shot('srv-5-webdav-raiz');
    await tester.tap(find.text('Glass Harbor'));
    await wait(const Duration(seconds: 2));
    await tester.tap(find.text('Faro de vidrio'));
    await wait(const Duration(seconds: 2));
    await shot('srv-6-webdav-canciones');
    await tester.tap(find.byKey(const Key('server-play-all')));
    await until(
      () => container.read(playbackProvider).isPlaying && container.read(playbackProvider).position > const Duration(seconds: 1),
      what: 'suena el WebDAV inventado',
    );
    expect(container.read(playbackProvider).track!.title, 'Marea baja');
    await shot('srv-7-webdav-sonando');
    // Sin silencios con WebDAV: cerca del final entra la siguiente sin recargar.
    logs.clear();
    await tester.runAsync(() => playback.seekTo(const Duration(seconds: 15)));
    await until(() => container.read(playbackProvider).track?.title == 'Linternas', what: 'pasa a la segunda (WebDAV)');
    expect(logs.any((l) => l.contains('SIN SILENCIOS') && l.contains('entró sin corte')), isTrue, reason: logs.join('\n'));
    for (var i = 0; i < 3; i++) {
      Navigator.of(kijiNavigatorKey.currentContext!).maybePop().ignore();
      await wait(const Duration(milliseconds: 500));
    }

    // 3. Navidrome real: canciones de dos discos; suena, sin silencios y, después, con mezcla.
    final nd = servers.first;
    final password = await tester.runAsync(() => container.read(serversProvider.notifier).password(nd));
    final client = SubsonicClient(nd, password!);
    final albums = (await tester.runAsync(client.recentAlbums))!;
    expect(albums.length, greaterThanOrEqualTo(2));
    final songs = <Track>[
      for (final album in albums.take(3)) ...(await tester.runAsync(() => client.album(album.path.substring(6))))!,
    ];
    debugPrint('=== PRUEBA: ${songs.length} canciones de Navidrome ===');
    await tester.runAsync(() => playback.playQueue(songs, from: 'Navidrome de prueba'));
    await until(
      () => container.read(playbackProvider).isPlaying && container.read(playbackProvider).position > const Duration(seconds: 2),
      what: 'suena Navidrome',
    );
    expect(container.read(playbackProvider).track!.id, songs.first.id);
    logs.clear();
    await tester.runAsync(() => playback.seekTo(container.read(playbackProvider).duration - const Duration(seconds: 14)));
    await until(() => container.read(playbackProvider).track?.id == songs[1].id, limit: const Duration(seconds: 30), what: 'Navidrome: sin silencios');
    expect(logs.any((l) => l.contains('entró sin corte')), isTrue, reason: logs.join('\n'));
    await until(() => container.read(playbackProvider).position > const Duration(seconds: 2), what: 'la segunda suena');

    await tester.runAsync(
      () => container.read(settingsProvider.notifier).update((s) => s.copyWith(gapless: false, crossfadeSeconds: 5)),
    );
    logs.clear();
    await tester.runAsync(() => playback.seekTo(container.read(playbackProvider).duration - const Duration(seconds: 12)));
    await until(() => container.read(playbackProvider).track?.id == songs[2].id, limit: const Duration(seconds: 30), what: 'Navidrome: mezcla');
    expect(logs.any((l) => l.contains('MEZCLA: empieza')), isTrue, reason: logs.join('\n'));
    expect(logs.any((l) => l.contains('MEZCLA: cola lista')), isTrue, reason: 'la cola de la mezcla sale del servidor');
    await tester.runAsync(
      () => container.read(settingsProvider.notifier).update((s) => s.copyWith(gapless: true, crossfadeSeconds: 0)),
    );

    // 4. WebDAV con música real: suena (sin capturas).
    final davMusic = servers.last;
    final davTrack = Track(
      id: serverTrackId(ServerKind.webdav, davMusic.id, _firstFlac(const String.fromEnvironment('KIJI_DAV_MUSICA'))),
      title: 'WebDAV',
      artist: '',
      coverColor: const Color(0xFF22D3EE),
      audioUrl: '',
      source: TrackSource.remote,
    );
    await tester.runAsync(() => playback.playQueue([davTrack]));
    await until(
      () => container.read(playbackProvider).isPlaying && container.read(playbackProvider).position > const Duration(seconds: 2),
      what: 'suena la música real por WebDAV',
    );

    // 5. Música libre (pantalla con discos inventados, para las capturas).
    await tester.runAsync(playback.togglePlayPause);
    FreeMusicScreen.open(kijiNavigatorKey.currentContext!).ignore();
    await wait(const Duration(seconds: 2));
    expect(find.text('Faro de vidrio'), findsOneWidget);
    await shot('libre-1-lista');
    await tester.tap(find.text('Faro de vidrio'));
    await wait(const Duration(seconds: 2));
    expect(find.byKey(const Key('free-album-license')), findsOneWidget);
    expect(find.text('Licencia: CC BY 4.0'), findsOneWidget);
    await shot('libre-2-disco');
    for (var i = 0; i < 2; i++) {
      Navigator.of(kijiNavigatorKey.currentContext!).maybePop().ignore();
      await wait(const Duration(milliseconds: 500));
    }

    // 6. Internet Archive de verdad: un disco libre chico, suena por internet, se baja con su licencia y
    // después suena desde el dispositivo.
    final archive = InternetArchiveClient();
    final found = (await tester.runAsync(() => archive.search('piano')))!;
    expect(found, isNotEmpty);
    ArchiveAlbumDetail? small;
    for (final album in found.take(15)) {
      final detail = await tester.runAsync(() => archive.album(album.identifier));
      final size = detail?.tracks.fold<int>(0, (sum, t) => sum + (t.sizeBytes ?? 1 << 30)) ?? 1 << 30;
      // Algunos nodos del archivo no responden desde algunas redes: se elige uno que sí.
      final reachable = detail != null && detail.tracks.isNotEmpty && await tester.runAsync(() => _reachable(detail.tracks.first.audioUrl)) == true;
      if (reachable && size < 80 * 1024 * 1024) {
        small = detail;
        break;
      }
    }
    expect(small, isNotNull, reason: 'un disco libre de menos de 80 MB');
    debugPrint('=== PRUEBA: disco ${small!.album.identifier}, ${small.tracks.length} FLAC, ${small.album.license.code} ===');
    await tester.runAsync(() => playback.playQueue(small!.tracks, from: small.album.title));
    await until(
      () => container.read(playbackProvider).isPlaying && container.read(playbackProvider).position > const Duration(seconds: 2),
      limit: const Duration(seconds: 40),
      what: 'suena un FLAC del Internet Archive',
    );
    await tester.runAsync(playback.togglePlayPause);
    final count = await tester.runAsync(() => container.read(archiveDownloadsProvider.notifier).downloadAlbum(small!));
    expect(count, small.tracks.length);
    final saved = container.read(archiveDownloadsProvider).saved[small.tracks.first.id]!;
    expect(saved.licenseUrl, startsWith('https://'));
    expect(saved.pageUrl, 'https://archive.org/details/${small.album.identifier}');
    final licenseFile = File('${File(saved.path).parent.path}/LICENCIA.txt').readAsStringSync();
    expect(licenseFile, contains(small.album.license.link));
    expect(await File(saved.path).length(), greaterThan(10000));
    await tester.runAsync(() => playback.playQueue([small!.tracks.first]));
    await until(
      () => container.read(playbackProvider).isPlaying && container.read(playbackProvider).position > const Duration(seconds: 1),
      what: 'suena el FLAC bajado',
    );
    debugPrint('=== PRUEBA: listo ===');
    await tester.runAsync(playback.togglePlayPause);
    await wait(const Duration(seconds: 1));
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// La ruta WebDAV (relativa a `/musica`) del primer FLAC de [folder].
String _firstFlac(String folder) {
  final file = Directory(folder).listSync(recursive: true).whereType<File>().firstWhere((f) => f.path.endsWith('.flac'));
  final relative = file.path.substring(Directory(folder).path.length).replaceAll(r'\', '/');
  return relative.startsWith('/') ? relative : '/$relative';
}

/// Si el primer pedazo de [url] llega en 10 s.
Future<bool> _reachable(String url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(Uri.parse(url)).timeout(const Duration(seconds: 10));
    request.headers.set(HttpHeaders.rangeHeader, 'bytes=0-1023');
    final response = await request.close().timeout(const Duration(seconds: 10));
    await response.drain<void>().timeout(const Duration(seconds: 10));
    return response.statusCode == 206 || response.statusCode == 200;
  } catch (error) {
    debugPrint('=== PRUEBA: nodo sin respuesta (${error.runtimeType}) ===');
    return false;
  } finally {
    client.close(force: true);
  }
}
