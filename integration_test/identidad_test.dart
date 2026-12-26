// Identidad (etapa 6 de la 1.0) en la app real de Windows (solo en la PC):
//   flutter test integration_test/identidad_test.dart -d windows [--dart-define=KIJI_CAPTURAS=<carpeta>]
// Los siete estilos con el reproductor (Tocadiscos con su vinilo), el tema en vivo y la tienda de
// estilos contra un catálogo local servido desde la carpeta `themes/` del repo. Datos temporales
// (nunca los de Kiji de la PC) y una canción inventada (ruido rosa hecho con ffmpeg).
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
import 'package:kiji_player/features/app_icon/presentation/app_icon_picker.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/style/data/theme_catalog.dart';
import 'package:kiji_player/features/style/presentation/theme_store_screen.dart';
import 'package:kiji_player/features/style/presentation/vinyl_cover.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';
import 'package:kiji_player/theme/kiji_tokens.dart';
import 'package:kiji_player/version.dart';
import 'package:kiji_player/widgets/global_mini_player.dart' show kijiNavigatorKey;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

const _captures = String.fromEnvironment('KIJI_CAPTURAS');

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

/// Sirve la carpeta `themes/` del repo como si fuera el catálogo oficial.
Future<HttpServer> _serveThemes(Directory themes) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    final name = request.uri.pathSegments.isEmpty ? '' : request.uri.pathSegments.last;
    final file = File('${themes.path}/$name');
    if (name.contains('..') || !file.existsSync()) {
      request.response.statusCode = 404;
    } else {
      request.response.add(file.readAsBytesSync());
    }
    await request.response.close();
  });
  return server;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  testWidgets('Siete estilos, tema en vivo y tienda de estilos', (tester) async {
    final root = Directory('${Directory.systemTemp.path}/kiji_identidad');
    if (root.existsSync()) root.deleteSync(recursive: true);
    root.createSync(recursive: true);
    // Se borra al empezar la próxima vez (al terminar, el reproductor todavía tiene abierto el audio).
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

    // Una canción inventada en el dispositivo (así el tema en vivo sigue su volumen real).
    final song = File('${root.path}/marea-baja.flac');
    await tester.runAsync(() async {
      final result = await Process.run('ffmpeg', [
        '-hide_banner', '-loglevel', 'error', '-y', '-f', 'lavfi', //
        '-i', 'anoisesrc=d=60:c=pink:r=44100:a=0.3', '-af', 'volume=0.6:eval=frame,apulsator=hz=1.2', //
        '-ac', '2', '-c:a', 'flac', song.path,
      ]);
      if (result.exitCode != 0) throw StateError('ffmpeg: ${result.stderr}');
    });
    final track = Track(
      id: 'local-marea-baja',
      title: 'Marea baja',
      artist: 'Glass Harbor',
      album: 'Faro de vidrio',
      coverColor: const Color(0xFF2EE6D0),
      audioUrl: song.path,
      source: TrackSource.local,
      durationMs: 60000,
    );

    final themes = Directory('themes');
    expect(themes.existsSync(), isTrue, reason: 'se corre desde la carpeta del repo');
    final server = (await tester.runAsync(() => _serveThemes(themes)))!;
    addTearDown(() => server.close(force: true));
    final catalog = ThemeCatalog(baseUrl: 'http://127.0.0.1:${server.port}/');

    tester.view.physicalSize = const Size(1100, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [themeCatalogProvider.overrideWithValue(catalog)]);
    addTearDown(container.dispose);
    final shotKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: UncontrolledProviderScope(container: container, child: const KijiApp()),
      ),
    );

    Future<void> settle([int frames = 10]) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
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

    Future<void> setStyle(KijiStyle style) async {
      await tester.runAsync(
        () => container.read(settingsProvider.notifier).update((s) => s.copyWith(style: style.name)),
      );
      await settle(8);
      expect(KijiLook.style, style);
    }

    await settle(20);
    final playback = container.read(playbackProvider.notifier);
    await tester.runAsync(() async {
      await playback.changeVolume(-container.read(playbackProvider).volume);
      await playback.playQueue([track], from: 'Prueba');
    });
    await settle(10);
    PlayerScreen.open(kijiNavigatorKey.currentContext!).ignore();
    await settle(15);

    // Los siete estilos en el reproductor.
    for (final style in KijiStyle.values) {
      await setStyle(style);
      await settle(10);
      expect(find.byType(VinylCover).evaluate().isNotEmpty, style == KijiStyle.tocadiscos, reason: style.name);
      await shot('estilo-${style.name}');
    }

    // Tocadiscos: el disco gira mientras suena.
    final spin = find.descendant(of: find.byType(VinylCover), matching: find.byType(RotationTransition));
    final before = tester.widget<RotationTransition>(spin.first).turns.value;
    await settle(10);
    expect(tester.widget<RotationTransition>(spin.first).turns.value, isNot(before), reason: 'el vinilo gira');

    // Tema en vivo en Marea: la aurora late (se nota en el log del análisis y no rompe nada).
    await setStyle(KijiStyle.marea);
    await tester.runAsync(
      () => container.read(settingsProvider.notifier).update((s) => s.copyWith(liveTheme: true)),
    );
    await settle(30);
    await shot('tema-en-vivo-marea');
    expect(tester.takeException(), isNull);
    Navigator.of(kijiNavigatorKey.currentContext!).pop();
    await settle(10);

    // La tienda: baja el catálogo local, muestra los temas y aplica uno (que se puede deshacer).
    ThemeStoreScreen.open(kijiNavigatorKey.currentContext!).ignore();
    for (var i = 0; i < 60 && find.byKey(const Key('store-install-lavanda')).evaluate().isEmpty; i++) {
      await settle(3);
    }
    expect(find.byKey(const Key('store-theme-atardecer')), findsOneWidget);
    expect(find.byKey(const Key('store-theme-bosque')), findsOneWidget);
    await shot('tienda-catalogo');
    await tester.tap(find.byKey(const Key('store-install-lavanda')));
    await settle(10);
    final applied = container.read(settingsProvider);
    expect(applied.style, 'marea');
    expect(applied.themeColors?.name, 'Lavanda');
    expect(KijiColors.background, const Color(0xFF120F1E));
    expect(find.byKey(const Key('store-active')), findsOneWidget);
    await shot('tienda-lavanda-aplicado');
    // Quitarlo vuelve a los colores del estilo.
    await tester.tap(find.byKey(const Key('store-remove')));
    await settle(8);
    expect(container.read(settingsProvider).themeColors, isNull);
    expect(KijiColors.background, KijiPalette.marea.background);

    Navigator.of(kijiNavigatorKey.currentContext!).pop();
    await settle(8);

    // Paquetes de íconos: el ícono de la ventana cambia al momento (Windows).
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) logs.add(message);
      original(message, wrapWidth: wrapWidth);
    };
    addTearDown(() => debugPrint = original);
    showAppIconPicker(kijiNavigatorKey.currentContext!).ignore();
    await settle(10);
    await shot('iconos-paquetes');
    await tester.ensureVisible(find.byKey(const Key('app-icon-neon')));
    await tester.tap(find.byKey(const Key('app-icon-neon')));
    await settle(10);
    expect(container.read(settingsProvider).appIcon, 'neon');
    expect(logs.any((l) => l.contains('ICONO: neon puesto')), isTrue, reason: 'Windows cambió el ícono de la ventana');
    await tester.ensureVisible(find.byKey(const Key('app-icon-default')));
    await tester.tap(find.byKey(const Key('app-icon-default')));
    await settle(8);
    expect(logs.any((l) => l.contains('ICONO: default puesto')), isTrue);

    await tester.runAsync(playback.togglePlayPause);
  }, timeout: const Timeout(Duration(minutes: 6)));
}
