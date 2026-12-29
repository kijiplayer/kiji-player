// Apoyo de las pruebas de QA de la 1.0 (integration_test/qa_test.dart): la app real con datos inventados y todo lo
// que sale de Kiji (navegador, archivos, compartir, registro de Windows) simulado, para no tocar la PC.
// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/screens/shell/pill_nav_bar.dart';
import 'package:kiji_player/widgets/mini_player.dart';
import 'package:kiji_player/app.dart';
import 'package:kiji_player/features/account/presentation/account_screens.dart';
import 'package:kiji_player/features/backup/presentation/backup_screen.dart';
import 'package:kiji_player/features/customize/presentation/customize_sheets.dart';
import 'package:kiji_player/features/customize/presentation/track_style_sheet.dart';
import 'package:kiji_player/features/desktop/desktop_settings.dart';
import 'package:kiji_player/features/desktop/startup_entry.dart';
import 'package:kiji_player/features/downloads/presentation/downloads_screen.dart';
import 'package:kiji_player/features/equalizer/presentation/sound_screen.dart';
import 'package:kiji_player/features/import/presentation/import_screen.dart';
import 'package:kiji_player/features/listening_stats/wrapped_screen.dart';
import 'package:kiji_player/features/local_library/presentation/excluded_folders_screen.dart';
import 'package:kiji_player/features/discover/presentation/discover_sections.dart';
import 'package:kiji_player/features/local_library/presentation/library_home.dart';
import 'package:kiji_player/features/local_library/presentation/local_library_screen.dart';
import 'package:kiji_player/features/local_library/presentation/tag_editor_sheet.dart';
import 'package:kiji_player/features/playlists/presentation/header_sheet.dart';
import 'package:kiji_player/features/lyrics/data/screen_mode_impl.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_fullscreen.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_screen.dart';
import 'package:kiji_player/features/moments/presentation/moment_marks.dart';
import 'package:kiji_player/features/moments/presentation/moments_screen.dart';
import 'package:kiji_player/features/phone_sync/presentation/phone_sync_screen.dart';
import 'package:kiji_player/features/playback_extras/car_mode.dart';
import 'package:kiji_player/features/audio_quality/presentation/track_info_screen.dart';
import 'package:kiji_player/features/playlists/domain/smart_lists.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/playlists/presentation/playlist_actions.dart';
import 'package:kiji_player/features/playlists/presentation/playlist_screens.dart';
import 'package:kiji_player/features/queue/presentation/queue_screen.dart';
import 'package:kiji_player/features/queue/presentation/track_actions.dart';
import 'package:kiji_player/features/remote/presentation/free_music_screen.dart';
import 'package:kiji_player/features/remote/presentation/servers_screen.dart';
import 'package:kiji_player/features/reports/data/error_reporter.dart';
import 'package:kiji_player/features/reports/presentation/reports_screen.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/settings/presentation/credits_screen.dart';
import 'package:kiji_player/features/settings/presentation/settings_screen.dart';
import 'package:kiji_player/features/share_cards/now_playing_card.dart';
import 'package:kiji_player/features/sleep_timer/presentation/sleep_timer_sheet.dart';
import 'package:kiji_player/features/storage/storage_screen.dart';
import 'package:kiji_player/features/streaks/streak_widgets.dart';
import 'package:kiji_player/features/style/presentation/accent_picker.dart';
import 'package:kiji_player/features/style/presentation/personalize_screen.dart';
import 'package:kiji_player/features/style/presentation/theme_store_screen.dart';
import 'package:kiji_player/features/theater/presentation/theater_screen.dart';
import 'package:kiji_player/features/translation/presentation/lyrics_settings_screens.dart';
import 'package:kiji_player/features/translation/presentation/translate_sheet.dart';
import 'package:kiji_player/features/updates/whats_new_screen.dart';
import 'package:kiji_player/features/welcome/presentation/welcome_screen.dart';
import 'package:kiji_player/features/yt_music/presentation/extractor_health_screen.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/local_library_provider.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/shell_provider.dart';
import 'package:kiji_player/screens/home/home_screen.dart';
import 'package:kiji_player/screens/home/home_v1_sections.dart';
import 'package:kiji_player/screens/player/player_screen.dart';
import 'package:kiji_player/utils/share_image.dart';
import 'package:kiji_player/version.dart';
import 'package:kiji_player/widgets/global_mini_player.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'demo_app.dart';

/// Lo que Kiji quiso hacer fuera de la app (abrir un enlace, guardar un archivo, compartir…).
final outside = <String>[];

class _Links extends UrlLauncherPlatform {
  @override
  LinkDelegate? get linkDelegate => null;
  @override
  Future<bool> canLaunch(String url) async => true;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    outside.add('enlace ${Uri.parse(url).host}');
    return true;
  }
}

class _Share extends SharePlatform {
  @override
  Future<ShareResult> share(ShareParams params) async {
    outside.add('compartir ${(params.files ?? const []).isEmpty ? 'texto' : 'imagen'}');
    return const ShareResult('ok', ShareResultStatus.success);
  }
}

/// El selector de archivos: guardar escribe en la carpeta temporal; elegir devuelve [next] (o nada).
class DemoFilePicker extends FilePickerPlatform {
  final saved = <File>[];
  String? nextFolder;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    outside.add('elegir archivo');
    return null;
  }

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    outside.add('elegir archivo');
    return const [];
  }

  @override
  Future<String?> getDirectoryPath({
    String? dialogTitle,
    String? initialDirectory,
    AndroidOptions androidOptions = const AndroidOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    outside.add('elegir carpeta');
    return nextFolder;
  }

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    String mimeType = 'application/octet-stream',
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    final file = File('${Directory.systemTemp.path}/guardado_$fileName')..writeAsBytesSync(bytes);
    saved.add(file);
    outside.add('guardar archivo (${bytes.length} bytes)');
    return file.uri;
  }
}

/// «Iniciar con Windows» sin tocar el registro de la PC.
class _Startup implements StartupEntry {
  bool on = false;
  @override
  Future<bool> isEnabled() async => on;
  @override
  Future<bool> enable() async => on = true;
  @override
  Future<bool> disable() async {
    on = false;
    return true;
  }
}

final filePicker = DemoFilePicker();

void fakeOutside() {
  UrlLauncherPlatform.instance = _Links();
  SharePlatform.instance = _Share();
  FilePickerPlatform.instance = filePicker;
  KijiShare.share = (params) => SharePlatform.instance.share(params);
}

BuildContext get qaContext => kijiNavigatorKey.currentContext!;

/// Una app abierta con datos propios.
class QaApp {
  QaApp(this.tester, this.container, this.support, this.tracks);
  final WidgetTester tester;
  final ProviderContainer container;
  final Directory support;
  final List<Track> tracks;
  final errors = <String>[];
  String where = 'inicio';

  WidgetRef get ref => tester.element(find.byType(HomeScreen, skipOffstage: false)) as WidgetRef;
  AppSettings get settings => container.read(settingsProvider);
  PlaybackNotifier get player => container.read(playbackProvider.notifier);

  static Future<QaApp> start(
    WidgetTester tester,
    String tag, {
    required Size size,
    double textScale = 1,
    EdgeInsets padding = EdgeInsets.zero,
    bool online = false,
    AppSettings Function(AppSettings)? settings,
    void Function(Directory support, List<Track> tracks)? prepare,
    bool seed = true,
    bool keepData = false,
    List<Track>? library,
  }) async {
    final data = Directory('${demoRoot.path}/$tag');
    if (!keepData && data.existsSync()) data.deleteSync(recursive: true);
    data.createSync(recursive: true);
    PathProviderPlatform.instance = DemoPaths(data);
    final support = Directory('${data.path}/support')..createSync(recursive: true);
    var tracks = <Track>[];
    if (seed && !keepData) tracks = (await tester.runAsync(() => seedDemo(support, language: 'es')))!;
    if (!seed && !keepData) {
      File('${support.path}/welcome.json').writeAsStringSync(jsonEncode({'seen': true}));
      final empty = const AppSettings(checkUpdates: false, autoExtractorTests: false)
          .copyWith(language: 'es', styleChosen: true, personalized: true, lastSeenVersion: kijiVersion);
      File('${support.path}/settings.json').writeAsStringSync(jsonEncode(empty.toJson()));
    }
    if (settings != null) {
      final file = File('${support.path}/settings.json');
      final base = AppSettings.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
      file.writeAsStringSync(jsonEncode(settings(base).toJson()));
    }
    prepare?.call(support, tracks);
    if (library != null) tracks = library;
    HttpOverrides.global = online ? null : OfflineHttp();
    addTearDown(() => HttpOverrides.global = null);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    final bars = FakeViewPadding(left: padding.left, top: padding.top, right: padding.right, bottom: padding.bottom);
    tester.view
      ..padding = bars
      ..viewPadding = bars;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    fakeOutside();
    ErrorReporter.instance.reset();
    final container = ProviderContainer(
      overrides: [
        screenModeProvider.overrideWithValue(NoScreenMode()),
        startupEntryProvider.overrideWithValue(_Startup()),
        if (tracks.isNotEmpty) localLibrarySourceProvider.overrideWithValue(DemoSource(tracks)),
      ],
    );
    final app = QaApp(tester, container, support, tracks);
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      // Lo que corta la prueba (un `expect` que falla, un error sin atrapar) lo muestra flutter_test.
      if (details.library?.toLowerCase() == 'flutter test framework') return previous?.call(details);
      final culprit = RegExp(r'lib[\\/][\w\\/]+\.dart:\d+').firstMatch(details.toString())?.group(0);
      final frame =
          culprit ?? '${details.stack}'.split('\n').where((l) => l.contains('package:kiji_player/')).firstOrNull;
      app.errors.add('[${app.where}] ${details.exceptionAsString().split('\n').first} · ${frame?.trim() ?? 'sin pila'}');
    };
    app._restoreErrors = () => FlutterError.onError = previous;
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const KijiApp()));
    await app.settle(15);
    // Sin sonido: las pruebas corren mientras se usa la PC.
    await tester.runAsync(() => app.player.changeVolume(-1));
    return app;
  }

  void Function() _restoreErrors = () {};

  /// Cierra la app y devuelve los errores (de Flutter, capturados y del registro).
  Future<List<String>> close() async {
    await tester.runAsync(player.pause);
    await settle(4);
    await tester.pumpWidget(const SizedBox());
    await settle(4);
    container.dispose();
    _restoreErrors();
    final log = File('${support.path}/logs/kiji.log');
    final text = log.existsSync() ? log.readAsStringSync() : '';
    return [
      ...errors,
      for (final r in ErrorReporter.instance.recent) 'capturado: ${r.summary}: ${r.detail}',
      for (final line in const LineSplitter().convert(text))
        if (RegExp(r'NO CAPTURADO|EXCEPTION CAUGHT|error de dibujo').hasMatch(line)) 'registro: $line',
    ];
  }

  Future<void> settle([int frames = 8]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> home([ShellTab tab = ShellTab.home]) async {
    final navigator = kijiNavigatorKey.currentState!;
    navigator.popUntil((r) => r.isFirst);
    ScaffoldMessenger.of(qaContext).clearSnackBars();
    container.read(shellTabProvider.notifier).state = tab;
    container.read(lyricsFullscreenProvider.notifier).state = false;
    container.read(playerFullscreenProvider.notifier).state = false;
    await settle(5);
  }

  /// Abre [screen]. Las secciones de Configuración se esperan (tocan su tarjeta); una pantalla o una hoja, no: su
  /// futuro recién termina al cerrarla.
  Future<void> open(QaScreen screen) async {
    final opening = Future.sync(() => screen.open(this));
    // Las que antes cambian un ajuste también se esperan: con la PC cargada, el guardado se cruzaba con lo siguiente.
    final setsFirst = {
      for (final mode in AppSettings.playerModes) 'reproductor-$mode',
      'letra-simple',
      'letra-showcase',
      'biblioteca',
      'biblioteca-estanteria',
      'biblioteca-buscar',
      'buscar-escribiendo',
    };
    if (screen.name.startsWith('configuracion-') || setsFirst.contains(screen.name)) {
      await opening;
    } else {
      unawaited(opening);
    }
  }

  Future<void> setSettings(AppSettings Function(AppSettings) change) =>
      tester.runAsync(() => container.read(settingsProvider.notifier).update(change));

  Route<dynamic> get topRoute {
    late Route<dynamic> top;
    kijiNavigatorKey.currentState!.popUntil((r) {
      top = r;
      return true;
    });
    return top;
  }

  Future<void> shot(String folder, String name, {double scale = 1}) async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize, pixelRatio: scale);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File('$folder/$name.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  }
}

typedef QaOpen = FutureOr<void> Function(QaApp app);

/// Una pantalla (o una hoja) y cómo se abre. [online]: necesita internet para tener contenido.
class QaScreen {
  const QaScreen(this.name, this.open, {this.tab = ShellTab.home, this.online = false});
  final String name;
  final QaOpen open;
  final ShellTab tab;
  final bool online;
}

Track _first(QaApp a) => a.tracks.first;

/// Todas las pantallas, hojas y secciones a las que se llega en la PC.
final qaScreens = <QaScreen>[
  QaScreen('inicio', (_) {}, online: true),
  QaScreen('buscar', (_) {}, tab: ShellTab.search, online: true),
  QaScreen('buscar-escribiendo', (a) async {
    await a.tester.enterText(find.byType(TextField).first, 'mar');
    await a.settle(12);
  }, tab: ShellTab.search, online: true),
  QaScreen('generos', (_) => GenresScreen.open(qaContext), online: true),
  // Cada una deja puesta su vista de la Biblioteca.
  QaScreen('biblioteca', (a) => a.setSettings((s) => s.copyWith(libraryStyle: 'carousel')), tab: ShellTab.library),
  QaScreen('biblioteca-estanteria', (a) => a.setSettings((s) => s.copyWith(libraryStyle: 'shelves')),
      tab: ShellTab.library),
  QaScreen('biblioteca-mas', (_) => showLibraryMoreSheet(qaContext)),
  QaScreen('biblioteca-buscar', (a) async {
    await a.setSettings((s) => s.copyWith(libraryStyle: 'shelves'));
    await a.settle(4);
    // Si ya estaba buscando (al volver a la pestaña), el botón no está.
    final open = find.byKey(const Key('library-search'));
    if (open.evaluate().isNotEmpty) await a.tester.tap(open);
    await a.settle(4);
    await a.tester.enterText(find.byKey(const Key('list-search')), 'a');
    await a.settle(4);
  }, tab: ShellTab.library),
  for (final tab in LibraryTab.values)
    QaScreen('biblioteca-${tab.name}', (_) => LocalLibraryScreen.openSection(qaContext, tab)),
  QaScreen('biblioteca-que-ver', (_) => showLibraryEntriesSheet(qaContext)),
  QaScreen('listas-inteligentes', (_) => SmartListsScreen.open(qaContext)),
  for (final list in SmartList.values) QaScreen('lista-${list.name}', (_) => SmartListScreen.open(qaContext, list)),
  QaScreen('playlist', (_) => PlaylistScreen.open(qaContext, 'pl-demo0')),
  QaScreen('playlist-cabecera', (_) => showHeaderSheet(qaContext, 'pl-demo0')),
  QaScreen('playlist-opciones', (a) {
    final list = a.container.read(playlistsProvider).firstWhere((p) => p.id == 'pl-demo0');
    return showPlaylistOptions(qaContext, a.ref, list, onPlay: () {}, onShuffle: () {}, onDelete: () {});
  }),
  QaScreen('playlist-personalizar', (a) {
    final list = a.container.read(playlistsProvider).firstWhere((p) => p.id == 'pl-demo0');
    return showCustomizePlaylistSheet(qaContext, a.ref, list);
  }),
  for (final mode in AppSettings.playerModes)
    QaScreen('reproductor-$mode', (a) async {
      await a.setSettings((s) => s.copyWith(playerMode: mode));
      unawaited(PlayerScreen.open(qaContext));
    }),
  QaScreen('reproductor-pantalla-completa', (a) {
    a.container.read(playerFullscreenProvider.notifier).state = true;
    return PlayerScreen.open(qaContext);
  }),
  QaScreen('reproductor-menu', (a) => showPlayerMenu(qaContext, a.ref, _first(a), tools: true)),
  QaScreen('cola', (_) => QueueScreen.open(qaContext)),
  QaScreen('letra', (_) => LyricsScreen.open(qaContext)),
  for (final panel in ['simple', 'showcase'])
    QaScreen('letra-$panel', (a) async {
      await a.setSettings((s) => s.copyWith(lyricsPanel: panel));
      unawaited(LyricsScreen.open(qaContext));
    }),
  QaScreen('letra-pantalla-completa', (a) {
    a.container.read(lyricsFullscreenProvider.notifier).state = true;
    return LyricsScreen.open(qaContext);
  }),
  QaScreen('letra-traducir', (a) => showTranslateSheet(qaContext, a.ref)),
  QaScreen('cancion-menu', (a) => showTrackActions(qaContext, a.ref, _first(a))),
  QaScreen('cancion-personalizar', (a) => showCustomizeTrackSheet(qaContext, a.ref, _first(a))),
  QaScreen('cancion-estilo', (a) => showTrackStyleSheet(qaContext, a.ref, _first(a))),
  QaScreen('cancion-etiquetas', (a) => showTagEditorSheet(qaContext, a.ref, _first(a))),
  QaScreen('cancion-ficha', (a) => TrackInfoScreen.open(qaContext, _first(a))),
  QaScreen('cancion-tarjeta', (a) => showShareCardScreen(qaContext, _first(a))),
  QaScreen('agregar-a-playlist', (a) => showAddToPlaylistSheet(qaContext, a.ref, [_first(a)])),
  QaScreen('momentos', (_) => MomentsScreen.open(qaContext)),
  QaScreen('momento-nuevo', (a) => showNewMomentSheet(qaContext, a.ref)),
  QaScreen('temporizador', (_) => showSleepTimerSheet(qaContext)),
  QaScreen('sonido', (_) => SoundScreen.open(qaContext)),
  QaScreen('modo-auto', (_) => CarModeScreen.open(qaContext)),
  QaScreen('estadisticas', (_) => StatsScreen.open(qaContext)),
  QaScreen('resumen', (_) => WrappedScreen.open(qaContext)),
  QaScreen('racha', (_) => StreakScreen.open(qaContext)),
  QaScreen('racha-compartir', (_) => StreakShareScreen.open(qaContext, current: 7, best: 12)),
  QaScreen('teatro', (_) => TheaterScreen.open(qaContext)),
  QaScreen('descargas', (_) => DownloadsScreen.open(qaContext)),
  QaScreen('almacenamiento', (_) => StorageScreen.open(qaContext)),
  QaScreen('musica-libre', (_) => FreeMusicScreen.open(qaContext), online: true),
  QaScreen('servidores', (_) => ServersScreen.open(qaContext)),
  QaScreen('servidor-agregar', (a) => showServerDialog(qaContext, a.ref)),
  QaScreen('importar', (_) => ImportScreen.open(qaContext)),
  QaScreen('copias', (_) => BackupScreen.open(qaContext)),
  QaScreen('sincronizar', (_) => PhoneSyncScreen.open(qaContext)),
  QaScreen('cuenta', (_) => AccountScreen.open(qaContext)),
  QaScreen('fuentes-de-letras', (_) => LyricsSourcesScreen.open(qaContext)),
  QaScreen('traduccion', (_) => TranslationSettingsScreen.open(qaContext)),
  QaScreen('carpetas-excluidas', (_) => ExcludedFoldersScreen.open(qaContext)),
  QaScreen('salud-del-extractor', (_) => ExtractorHealthScreen.open(qaContext), online: true),
  QaScreen('registros', (_) => ReportsScreen.open(qaContext)),
  QaScreen('creditos', (_) => CreditsScreen.open(qaContext)),
  QaScreen('novedades', (_) => WhatsNewScreen.open(qaContext)),
  QaScreen('tienda-de-estilos', (_) => ThemeStoreScreen.open(qaContext), online: true),
  QaScreen('acento', (a) => showAccentPicker(qaContext, a.ref)),
  QaScreen('personaliza', (a) => PersonalizeScreen.open(qaContext, a.ref)),
  QaScreen('bienvenida', (_) => WelcomeScreen.open(qaContext, instant: true)),
  QaScreen('configuracion', (_) => SettingsScreen.open(qaContext)),
  for (final section in SettingsSection.values)
    QaScreen('configuracion-${section.name}', (a) async {
      unawaited(SettingsScreen.open(qaContext));
      await a.settle(8);
      // En una ventana chica la lista se arma al desplazar.
      final card = find.byKey(ValueKey('seccion-${section.name}'));
      final list = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable));
      for (var i = 0; i < 12 && card.evaluate().isEmpty; i++) {
        await a.tester.drag(list.first, const Offset(0, -250), warnIfMissed: false);
        await a.settle(1);
      }
      // Las secciones de otra plataforma no existen en esta.
      if (card.evaluate().isEmpty) return;
      await a.tester.ensureVisible(card);
      await a.settle(2);
      await a.tester.tap(card);
    }),
];

/// Un control que se puede tocar, según lo que ve un lector de pantalla.
class QaControl {
  QaControl(this.id, this.label, this.role, this.rect, this.enabled, this.data, this.occurrence);
  final int id;
  final String label;
  final String role;
  final Rect rect;
  final bool enabled;
  final SemanticsData data;
  final int occurrence;
  String get key => '$role|$label|$occurrence';
}

SemanticsOwner semanticsOwner(WidgetTester tester) => tester.binding.renderViews.first.owner!.semanticsOwner!;

void _walk(SemanticsNode node, Matrix4 parent, void Function(SemanticsNode, SemanticsData, Rect) visit) {
  final transform = node.transform == null ? parent : parent.multiplied(node.transform!);
  final data = node.getSemanticsData();
  if (!node.isInvisible && !data.flagsCollection.isHidden) {
    visit(node, data, MatrixUtils.transformRect(transform, node.rect));
  }
  if (node.mergeAllDescendantsIntoThisNode) return;
  node.visitChildren((child) {
    if (!child.isMergedIntoParent) _walk(child, transform, visit);
    return true;
  });
}

String _clean(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

List<QaControl> controlsOf(WidgetTester tester) {
  final counts = <String, int>{};
  final found = <QaControl>[];
  final root = semanticsOwner(tester).rootSemanticsNode;
  if (root == null) return found;
  final screen = Offset.zero & tester.view.physicalSize;
  _walk(root, Matrix4.identity(), (node, data, rect) {
    final f = data.flagsCollection;
    final slider = data.hasAction(SemanticsAction.increase) || data.hasAction(SemanticsAction.decrease);
    final tap = data.hasAction(SemanticsAction.tap);
    final long = data.hasAction(SemanticsAction.longPress);
    final toggle = f.isToggled != ui.Tristate.none || f.isChecked != ui.CheckedState.none;
    if (!tap && !long && !slider && !f.isTextField && !f.isButton) return;
    if (!screen.overlaps(rect) || rect.isEmpty) return;
    final role = f.isTextField
        ? 'campo'
        : slider
        ? 'deslizador'
        : toggle
        ? 'interruptor'
        : f.isButton
        ? 'botón'
        : 'fila';
    var label = _clean([data.label, if (data.label.isEmpty) data.tooltip, if (data.label.isEmpty) data.value].join(' '));
    if (label.isEmpty) label = _clean(data.hint);
    if (label.length > 90) label = '${label.substring(0, 90)}…';
    final n = counts.update('$role|$label', (v) => v + 1, ifAbsent: () => 0);
    found.add(QaControl(node.id, label, role, rect, f.isEnabled != ui.Tristate.isFalse, data, n));
  });
  return found;
}

/// Todo lo que se lee en la pantalla, con el estado de cada control (para comparar antes y después).
Set<String> screenText(WidgetTester tester) {
  final lines = <String>{};
  final root = semanticsOwner(tester).rootSemanticsNode;
  if (root == null) return lines;
  _walk(root, Matrix4.identity(), (node, data, rect) {
    final f = data.flagsCollection;
    final text = _clean('${data.label} ${data.value} ${data.tooltip}');
    lines.add('$text|${f.isSelected}|${f.isToggled}|${f.isChecked}|${f.isExpanded}|${f.isEnabled}|${rect.top.round()}');
  });
  return lines;
}

/// Problemas que se ven en la pantalla actual: texto cortado, fuera de la ventana o encimado.
List<String> visualProblems(WidgetTester tester, Set<String> userTexts) {
  final problems = <String>[];
  final size = tester.view.physicalSize;
  final screen = Offset.zero & size;
  final texts = <(String, Rect, bool)>[];
  // El mini reproductor y la barra de abajo flotan sobre las listas a propósito: no cuentan como encimados.
  final floating = {
    for (final type in [MiniPlayer, PillNavBar])
      for (final e in find.byType(type).evaluate()) ?e.findRenderObject(),
  };
  void visit(RenderObject object, bool horizontal, Rect clip, bool floats) {
    if (object is RenderOffstage && object.offstage) return;
    if (object is RenderOpacity && object.opacity == 0) return;
    if (object is RenderAnimatedOpacity && object.opacity.value == 0) return;
    if (object is RenderViewportBase && object.axis == Axis.horizontal) horizontal = true;
    // De una lista solo se ve lo que está dentro de su marco.
    if (object is RenderBox && object is RenderAbstractViewport && object.hasSize) {
      clip = clip.intersect(MatrixUtils.transformRect(object.getTransformTo(null), Offset.zero & object.size));
    }
    floats = floats || floating.contains(object);
    if (object is RenderParagraph && object.hasSize) {
      final text = _clean(object.text.toPlainText(includePlaceholders: false));
      final icon = text.runes.every((r) => r >= 0xE000 && r <= 0xF8FF || r >= 0xF0000);
      if (text.isNotEmpty && !icon) {
        final rect = MatrixUtils.transformRect(object.getTransformTo(null), Offset.zero & object.size);
        if (clip.overlaps(rect)) {
          final own = !userTexts.any(text.contains);
          if (own && object.didExceedMaxLines) problems.add('cortado: "$text"');
          if (rect.top < tester.view.padding.top - 1 && rect.bottom > 0) problems.add('bajo la barra de estado: "$text"');
          if (!horizontal && (rect.right > size.width + 1 || rect.left < -1)) problems.add('fuera de la ventana: "$text"');
          texts.add((text, rect.intersect(clip), floats));
        }
      }
    }
    object.visitChildrenForSemantics((child) => visit(child, horizontal, clip, floats));
  }

  // Solo la pantalla de arriba: lo que está tapado no se ve.
  Element? top;
  final navigator = kijiNavigatorKey.currentState;
  navigator?.popUntil((r) {
    top = r is ModalRoute ? r.subtreeContext as Element? : null;
    return true;
  });
  final render = top?.findRenderObject();
  if (render != null) visit(render, false, screen, false);
  for (var i = 0; i < texts.length; i++) {
    for (var j = i + 1; j < texts.length; j++) {
      final (a, ra, fa) = texts[i];
      final (b, rb, fb) = texts[j];
      final cross = ra.intersect(rb);
      if (a == b || fa != fb || cross.width <= 2 || cross.height <= 2) continue;
      final smaller = [ra.width * ra.height, rb.width * rb.height].reduce((x, y) => x < y ? x : y);
      if (cross.width * cross.height > smaller * 0.3) problems.add('encimados: "$a" y "$b"');
    }
  }
  return problems;
}

/// Manda teclas de verdad (como un teclado).
Future<void> chord(WidgetTester tester, LogicalKeyboardKey key, {bool control = false}) async {
  if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump(const Duration(milliseconds: 100));
}
