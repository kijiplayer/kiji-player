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
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/account/presentation/account_screens.dart';
import 'package:kiji_player/features/backup/presentation/backup_screen.dart';
import 'package:kiji_player/features/downloads/presentation/downloads_screen.dart';
import 'package:kiji_player/features/downloads/presentation/download_button.dart';
import 'package:kiji_player/features/local_library/presentation/local_library_screen.dart';
import 'package:kiji_player/providers/local_library_provider.dart';
import 'package:kiji_player/features/equalizer/presentation/sound_screen.dart';
import 'package:kiji_player/features/import/presentation/import_screen.dart';
import 'package:kiji_player/features/lyrics/data/screen_mode_impl.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_fullscreen.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_screen.dart';
import 'package:kiji_player/features/moments/presentation/moments_screen.dart';
import 'package:kiji_player/features/playlists/presentation/playlist_screens.dart';
import 'package:kiji_player/features/queue/presentation/queue_screen.dart';
import 'package:kiji_player/features/reports/data/error_reporter.dart';
import 'package:kiji_player/features/reports/presentation/reports_screen.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/presentation/credits_screen.dart';
import 'package:kiji_player/features/settings/presentation/settings_screen.dart';
import 'package:kiji_player/features/sleep_timer/presentation/sleep_timer_sheet.dart';
import 'package:kiji_player/features/translation/presentation/lyrics_settings_screens.dart';
import 'package:kiji_player/features/updates/whats_new_screen.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/features/style/presentation/personalize_screen.dart';
import 'package:kiji_player/features/welcome/presentation/welcome_screen.dart';
import 'package:kiji_player/features/recommendations/data/home_feed_provider.dart';
import 'package:kiji_player/features/yt_music/data/ytm_browse_parser.dart';
import 'package:kiji_player/features/yt_music/presentation/extractor_health_screen.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/features/audio_quality/presentation/track_info_screen.dart';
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

import 'support/demo_app.dart';
import 'support/qa_env.dart';

final _shots = Directory('${demoRoot.path}/capturas');

/// Capturas oficiales (canciones y portadas inventadas), a mano y sin internet:
///   flutter test integration_test/recorrido_test.dart -d windows --name Lanzamiento --dart-define=KIJI_LANZAMIENTO=CARPETA
const _launch = String.fromEnvironment('KIJI_LANZAMIENTO');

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
  // En una ventana baja la barra lateral se desplaza y la pestaña puede haber quedado arriba.
  final hidden = find.byIcon(icon, skipOffstage: false);
  if (finder.evaluate().isEmpty && hidden.evaluate().isNotEmpty) {
    await tester.ensureVisible(hidden.first);
    await _settle(tester, 4);
  }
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
  // Con el teléfono girado, el encabezado ocupa toda la ventana y las filas todavía no existen: se baja hasta verlas.
  for (var i = 0; i < 6 && rows.evaluate().isEmpty; i++) {
    final page = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    if (page.evaluate().isEmpty) break;
    await tester.drag(page.last, const Offset(0, -120), warnIfMissed: false);
    await _settle(tester, 6);
  }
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
    unawaited(LocalLibraryScreen.openSection(_ctx, LibraryTab.songs));
    await _settle(tester);
    await _shot(tester, '$tag-biblioteca-canciones');
    final toggle = find.byKey(const Key('library-view-toggle'));
    if (toggle.evaluate().isEmpty) return;
    await tester.tap(toggle.first, warnIfMissed: false);
    await _settle(tester);
    await _shot(tester, '$tag-biblioteca-cuadricula');
    await tester.tap(find.byKey(const Key('library-view-toggle')).first, warnIfMissed: false);
    await _settle(tester);
  });
  // La otra vista de la Biblioteca (y de vuelta a la de fábrica).
  await _step(tester, '$tag-biblioteca-estanteria', () async {
    final settings = container.read(settingsProvider.notifier);
    await tester.runAsync(() => settings.update((s) => s.copyWith(libraryStyle: 'shelves')));
    await _settle(tester);
    await _shot(tester, '$tag-biblioteca-estanteria');
    await tester.runAsync(() => settings.update((s) => s.copyWith(libraryStyle: 'carousel')));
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
    if (home.evaluate().isNotEmpty) tester.state<ScrollableState>(home.first).position.jumpTo(0);
    await _settle(tester, 4);
    final field = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(TextField));
    await tester.enterText(field.first, tx.tema);
    final result = find.byKey(ValueKey('resultado-${tx.tema}'));
    for (var i = 0; i < 30 && result.evaluate().isEmpty; i++) {
      await _settle(tester, 2); // un emulador tarda más
    }
    await tester.tap(result);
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

/// Géneros y ánimos de muestra para las capturas del lanzamiento.
List<YtMood> _sampleMoods(String language) {
  final es = language == 'es';
  final moods = es
      ? ['Feliz', 'Relajación', 'Energía', 'Tristeza', 'Concentración', 'Romance'] // l10n-ignore
      : ['Feel good', 'Chill', 'Energize', 'Sad', 'Focus', 'Romance'];
  final genres = es
      ? ['Pop', 'Rock', 'Hip-hop', 'Latino', 'Electrónica', 'Clásica', 'Jazz', 'R&B y soul'] // l10n-ignore
      : ['Pop', 'Rock', 'Hip-hop', 'Latin', 'Dance & electronic', 'Classical', 'Jazz', 'R&B & soul'];
  return [
    for (final m in moods) YtMood(title: m, params: m, isGenre: false),
    for (final g in genres) YtMood(title: g, params: g, isGenre: true),
  ];
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);

  setUpAll(() {
    if (demoRoot.existsSync()) demoRoot.deleteSync(recursive: true);
    demoRoot.createSync(recursive: true);
  });

  Future<void> run(WidgetTester tester, String tag,
      {required Size window, required bool online, required bool fresh, String language = 'es',
      String theme = 'dark', String accent = 'nocturne', String style = 'nocturne'}) async {
    // Cada pasada cuenta solo sus problemas (antes un problema se repetía en las siguientes).
    _problems.clear();
    final data = Directory('${demoRoot.path}/$tag')..createSync(recursive: true);
    PathProviderPlatform.instance = DemoPaths(data);
    final support = Directory('${data.path}/support')..createSync(recursive: true);
    final tracks = fresh ? <Track>[] : await tester.runAsync(() => seedDemo(support, language: language, theme: theme, accent: accent, style: style)) ?? [];
    HttpOverrides.global = online ? null : OfflineHttp();
    addTearDown(() => HttpOverrides.global = null);

    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    if (Platform.isAndroid) {
      // Las barras del emulador llegan en píxeles de su pantalla: con densidad 1 ocuparían un tercio.
      const bars = FakeViewPadding(top: 28, bottom: 24);
      tester.view
        ..padding = bars
        ..viewPadding = bars
        ..systemGestureInsets = bars;
      // El teclado de verdad del emulador borra lo que escribe la prueba.
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);
    }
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
        screenModeProvider.overrideWithValue(NoScreenMode()),
        if (tracks.isNotEmpty) localLibrarySourceProvider.overrideWithValue(DemoSource(tracks)),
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
      final start = find.textContaining(RegExp(r'^(Empezar|Get started)$'));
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
    File('${demoRoot.path}/$tag-kiji.log').writeAsStringSync(logText);
    File('${demoRoot.path}/$tag-resumen.txt').writeAsStringSync([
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
          final data = Directory('${demoRoot.path}/lanzamiento-$language-$pc')..createSync(recursive: true);
          PathProviderPlatform.instance = DemoPaths(data);
          final support = Directory('${data.path}/support')..createSync(recursive: true);
          Directory(_launch).createSync(recursive: true);
          final tracks = (await tester.runAsync(() => seedDemo(support, language: language, launch: true)))!;
          HttpOverrides.global = OfflineHttp();
          addTearDown(() => HttpOverrides.global = null);
          // Teléfono: 1080 × 2400. PC: 1920 × 1080 con la pantalla al 125 %.
          tester.view.physicalSize = pc ? const Size(1920, 1080) : const Size(1080, 2400);
          tester.view.devicePixelRatio = pc ? 1.25 : 2.625;
          if (!pc) tester.view.padding = const FakeViewPadding(top: 84);
          addTearDown(tester.view.reset);
          final container = ProviderContainer(
            overrides: [
              screenModeProvider.overrideWithValue(NoScreenMode()),
              localLibrarySourceProvider.overrideWithValue(DemoSource(tracks)),
              // Sin red en las capturas: los géneros y ánimos son nombres comunes, de muestra.
              moodsProvider.overrideWith((ref) async => _sampleMoods(language)),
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
            await look('nocturne', 'normal');
            await _tab(tester, Icons.library_music_rounded, '$where-$language-08-biblioteca');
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
            await look('nocturne', 'normal');
            await _tab(tester, Icons.library_music_rounded, '$where-$language-05-biblioteca');
            Future<void> library(String style) async {
              final settings = container.read(settingsProvider.notifier);
              await tester.runAsync(() => settings.update((s) => s.copyWith(libraryStyle: style)));
              await _settle(tester);
            }

            await library('shelves');
            await _shot(tester, '$where-$language-10-estanteria');
            await library('carousel');
            await page('11-playlist', () => PlaylistScreen.open(_ctx, 'pl-demo0'));
            await _tab(tester, Icons.search_rounded, '$where-$language-12-buscar');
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

  // Con `QA_PARTE=i/n` corre solo su parte: `tool/qa_windows.dart` las lanza a la vez.
  final part = (qaEnv['QA_PARTE'] ?? '0/1').split('/').map(int.parse).toList();
  var index = 0;
  void scenario(String name, WidgetTesterCallback body, {Timeout? timeout}) {
    if (index++ % part[1] == part[0]) testWidgets(name, body, timeout: timeout);
  }

  scenario('Usuario nuevo, ventana chica: bienvenida y pantallas vacías', (tester) async {
    await run(tester, 'nuevo-chica', window: const Size(420, 860), online: true, fresh: true);
  }, timeout: const Timeout(Duration(minutes: 5)));

  scenario('Con datos, ventana chica, con internet', (tester) async {
    await run(tester, 'datos-chica', window: const Size(420, 860), online: true, fresh: false);
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Con datos, ventana grande, en inglés', (tester) async {
    await run(tester, 'datos-grande-en', window: const Size(1440, 900), online: true, fresh: false, language: 'en');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Tema claro con acento Brasa, ventana chica', (tester) async {
    await run(tester, 'claro-chica', window: const Size(420, 860), online: true, fresh: false, theme: 'light',
        accent: 'ember');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Tema más oscuro con acento Aurora, ventana grande', (tester) async {
    await run(tester, 'oscuro-grande', window: const Size(1440, 900), online: true, fresh: false, theme: 'darker',
        accent: 'aurora');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Ventana mínima (360 × 560), en inglés', (tester) async {
    await run(tester, 'minima-en', window: const Size(360, 560), online: false, fresh: false, language: 'en');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Ventana ancha y baja (1000 × 560), tema claro', (tester) async {
    await run(tester, 'ancha-baja', window: const Size(1000, 560), online: false, fresh: false, theme: 'light');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Usuario nuevo en ventana mínima', (tester) async {
    await run(tester, 'nuevo-minima', window: const Size(360, 560), online: false, fresh: true);
  }, timeout: const Timeout(Duration(minutes: 5)));

  scenario('Grafito, ventana chica, con internet', (tester) async {
    await run(tester, 'grafito-chica', window: const Size(420, 860), online: true, fresh: false, style: 'graphite');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Grafito, teléfono en horizontal (915 × 412)', (tester) async {
    await run(tester, 'grafito-horizontal', window: const Size(915, 412), online: false, fresh: false,
        style: 'graphite');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Grafito, ventana mínima (360 × 560), en inglés', (tester) async {
    await run(tester, 'grafito-minima-en', window: const Size(360, 560), online: false, fresh: false,
        language: 'en', style: 'graphite');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Papel, ventana grande, en inglés', (tester) async {
    await run(tester, 'papel-grande-en', window: const Size(1440, 900), online: true, fresh: false,
        language: 'en', style: 'paper');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Papel, ventana mínima (360 × 560)', (tester) async {
    await run(tester, 'papel-minima', window: const Size(360, 560), online: false, fresh: false, style: 'paper');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Papel, ventana ancha y baja (1000 × 560)', (tester) async {
    await run(tester, 'papel-ancha-baja', window: const Size(1000, 560), online: false, fresh: false,
        style: 'paper');
  }, timeout: const Timeout(Duration(minutes: 10)));

  scenario('Con datos, sin internet', (tester) async {
    await run(tester, 'sin-internet', window: const Size(1100, 800), online: false, fresh: false);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
