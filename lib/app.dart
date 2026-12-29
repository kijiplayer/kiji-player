import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:kiji_player/features/phone_sync/data/phone_sync.dart';
import 'package:kiji_player/features/phone_sync/presentation/sync_links.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/audio_quality/data/yt_audio_info_store.dart';
import 'features/app_icon/presentation/app_icon_sync.dart';
import 'features/backup/data/backup_notifier.dart';
import 'features/bit_perfect/bit_perfect.dart';
import 'features/playback_extras/data/battery_optimization.dart';
import 'features/customize/data/track_overrides.dart';
import 'features/style/presentation/personalize_screen.dart';
import 'features/style/presentation/custom_background.dart' show hasCustomBackgroundProvider;
import 'features/system_media/data/home_widgets.dart';
import 'features/desktop/desktop_integration.dart';
import 'features/desktop/desktop_window.dart';
import 'features/desktop/mini_mode.dart';
import 'widgets/music_island.dart';
import 'features/downloads/data/auto_downloads.dart';
import 'features/equalizer/data/equalizer_engine.dart';
import 'features/playback_extras/data/playback_automation.dart';
import 'features/extractor/data/auto_tests.dart';
import 'features/performance/device_performance.dart';
import 'features/reports/data/error_reporter.dart';
import 'l10n/l10n.dart';
import 'features/reports/data/kiji_logs.dart';
import 'features/reports/presentation/error_report_dialog.dart';
import 'features/settings/data/settings_store.dart';
import 'features/settings/domain/app_settings.dart';
import 'providers/playback_provider.dart';
import 'features/updates/update_checker.dart';
import 'features/updates/whats_new.dart';
import 'features/updates/whats_new_screen.dart';
import 'providers/appearance_provider.dart';
import 'screens/home/home_screen.dart';
import 'theme/app_theme.dart';
import 'theme/kiji_tokens.dart';
import 'widgets/global_mini_player.dart';
import 'widgets/keyboard_focus.dart';
import 'utils/clock_format.dart';
import 'widgets/playback_shortcuts.dart';
import 'widgets/nocturne/real_glass.dart';
import 'features/moments/presentation/moment_marks.dart';
import 'features/sponsorblock/sponsorblock_watch.dart';
import 'features/scrobble/scrobble_provider.dart';
import 'features/streaks/streaks.dart';
import 'store_flavor.dart';
import 'features/account/data/account_store.dart';
import 'features/account/presentation/account_screens.dart';
import 'features/welcome/data/welcome_store.dart';
import 'features/yt_music/data/solver_updates.dart';
import 'features/listening_stats/listening_stats.dart';
import 'features/welcome/presentation/welcome_screen.dart';
import 'widgets/nocturne/liquid_glass_pro.dart';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show LiquidGlassWidgets;

class KijiApp extends ConsumerStatefulWidget {
  const KijiApp({super.key});

  @override
  ConsumerState<KijiApp> createState() => _KijiAppState();
}

class _KijiAppState extends ConsumerState<KijiApp> with WidgetsBindingObserver {
  final _routes = MiniPlayerRouteObserver();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // PC: al cerrar la ventana, guardar la cola antes de salir (ver DesktopWindow).
    DesktopWindow.instance.beforeExit = () async {
      await ref.read(playbackProvider.notifier).saveNow();
      await ref.read(listeningStatsProvider.notifier).flush();
      await YtAudioInfoStore.instance.flush();
      // Sonido 8D: los dos oídos quedan parejos (Windows recuerda el volumen de cada uno).
      await ref.read(equalizerEngineProvider).dispose();
    };
    // PC: bandeja del sistema y atajos globales.
    watchDesktop(ref);
    // Vidrio líquido real (0.9): el ajuste de Configuración, y el shader se carga después del
    // primer cuadro (no demora el arranque). Si no carga o falla: el de siempre.
    ref.listenManual(
      settingsProvider.select((s) => s.realGlass),
      (_, on) => RealGlass.userOn.value = on,
      fireImmediately: true,
    );
    // «Liquid Glass real» (opcional): si está prendido y el equipo puede.
    ref.listenManual(
      settingsProvider.select((s) => s.liquidGlassPro),
      (_, on) => LiquidGlassPro.setOn(on),
      fireImmediately: true,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(RealGlass.start()));
    // Salida bit-perfect por DAC USB (experimental): sigue a la canción y a lo que esté conectado.
    ref.listenManual(bitPerfectProvider, (_, _) {});
    // Modo alto rendimiento: la pantalla a su frecuencia más alta (Android).
    ref.listenManual(settingsProvider.select((s) => s.highPerformance), (before, on) {
      // Al abrir con el modo apagado no hace falta pedir nada.
      if (before != null || on) applyHighRefreshRate(on);
    }, fireImmediately: true);
    // Android: la primera vez que suena música, explicar por qué conviene quitar la optimización de batería.
    ref.listenManual(playbackProvider.select((s) => s.isPlaying), (_, playing) {
      final context = kijiNavigatorKey.currentContext;
      if (playing && context != null && context.mounted) unawaited(offerBatteryExemptionOnce(context, ref));
    });
    // Actualizaciones: como mucho una consulta por día, si está prendido.
    Future.microtask(() => ref.read(updateProvider.notifier).checkIfDue());
    // Salud del Extractor: pruebas automáticas con canciones de control.
    Future.microtask(() => ref.read(extractorAutoTestsProvider).start());
    // Descargas que esperaban (sin WiFi o al cerrar Kiji): siguen solas.
    Future.microtask(() => ref.read(autoDownloadsProvider));
    // Registros e informes.
    ref.listenManual(
      settingsProvider.select((s) => s.saveLogs),
      (_, on) => KijiLogs.setEnabled(on),
      fireImmediately: true,
    );
    ErrorReporter.instance.pending.addListener(_offerReport);
    // Descifrador actualizable (0.9.1): sigue el ajuste de Privacidad.
    ref.listenManual(
      settingsProvider.select((s) => s.solverUpdates),
      (_, on) => SolverUpdates.instance.enabled = on,
      fireImmediately: true,
    );
    // Repetir un tramo (Momentos): vuelve al principio al llegar al final.
    watchMomentLoop(ref);
    // Saltar las partes sin música (SponsorBlock): solo si se prendió.
    watchSponsorBlock(ref);
    // Scrobbling a ListenBrainz: solo si el usuario conectó su cuenta.
    watchScrobble(ref);
    // Rachas: el día queda anotado cuando suena algo (solo en el dispositivo).
    watchStreaks(ref);
    // Minutos escuchados por día y por artista (Tu semana, Estadísticas): solo en el dispositivo.
    watchListeningStats(ref);
    // Cuenta opcional: se carga la sesión guardada (si hay) y se ofrece cuando una canción la necesita.
    ref.read(accountProvider);
    ref.listenManual(accountOfferProvider, (_, offer) {
      if (offer == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final context = kijiNavigatorKey.currentContext;
        ref.read(accountOfferProvider.notifier).state = null;
        if (context == null || !context.mounted) return;
        final signedIn = await showAccountOfferDialog(context, ref, offer);
        if (signedIn) await ref.read(playbackProvider.notifier).playTrack(offer.track);
      });
    });
    // Sincronización teléfono–PC (1.0): apagada hasta emparejar.
    ref.listenManual(phoneAutoSyncProvider, (_, _) {}, fireImmediately: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => watchSyncLinks());
    // Bienvenida (solo a quien recién instala, una única vez).
    _maybeWelcome();
    // Nunca mientras suena música: si llegó un aviso sonando, se ofrece al pausar.
    ref.listenManual(playbackProvider.select((s) => s.isPlaying), (_, playing) {
      if (!playing) _offerReport();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ErrorReporter.instance.pending.removeListener(_offerReport);
    _veil.dispose();
    _veilShot.value?.dispose();
    _veilShot.dispose();
    super.dispose();
  }

  /// Al abrir, en orden ([startupScreens]): la bienvenida a quien recién instala; la elección de
  /// estilo si nunca se eligió; y, después de actualizar, una sola vez "Qué hay de nuevo". Cada una
  /// espera a que se cierre la anterior.
  Future<void> _maybeWelcome() async {
    final fresh = await WelcomeStore().shouldShow();
    final settings = await ref.read(settingsProvider.notifier).loaded;
    final screens = startupScreens(
      freshInstall: fresh,
      personalized: settings.personalized,
      lastSeenVersion: settings.lastSeenVersion,
    );
    Future<void> markSeen() async {
      if (ref.read(settingsProvider).lastSeenVersion == kijiVersion) return;
      await ref.read(settingsProvider.notifier).update((s) => s.copyWith(lastSeenVersion: kijiVersion));
    }

    // Instalación nueva: se anota al cerrar la bienvenida (si Kiji se cierra a mitad, vuelve).
    // Actualización: se anota ya, así "Qué hay de nuevo" no se repite aunque se cierre Kiji.
    if (!fresh) await markSeen();
    if (screens.isEmpty) return;
    debugPrint('=== INICIO: se muestran ${screens.map((s) => s.name).join(' → ')} ===');
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final screen in screens) {
        final context = kijiNavigatorKey.currentContext;
        if (context == null || !context.mounted) return;
        switch (screen) {
          case StartupScreen.welcome:
            await WelcomeScreen.open(context, instant: true);
            await markSeen();
          case StartupScreen.style:
            if (!ref.read(settingsProvider).personalized) await PersonalizeScreen.open(context, ref);
          case StartupScreen.whatsNew:
            // De 0.8.0 a 0.8.2: las líneas cortas de esta versión. De una versión grande anterior:
            // las tarjetas de lo nuevo.
            final notes = isPatchUpdate(settings.lastSeenVersion)
                ? await loadBundledWhatsNew(Localizations.localeOf(context).languageCode)
                : null;
            if (!context.mounted) return;
            if (notes != null) {
              await showWhatsNewSheet(context, notes);
            } else {
              await WhatsNewScreen.open(context);
            }
        }
      }
    });
  }

  bool _offering = false;

  /// Algo falló: se pregunta si se quiere mandar un informe (una vez por tipo de error).
  void _offerReport() {
    final report = ErrorReporter.instance.pending.value;
    if (report == null || _offering) return;
    if (!ref.read(settingsProvider).offerErrorReports) {
      ErrorReporter.instance.dismiss();
      return;
    }
    if (ref.read(playbackProvider).isPlaying) return;
    _offering = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final context = kijiNavigatorKey.currentContext;
      try {
        if (context != null && context.mounted) await showErrorReportDialog(context, report);
      } finally {
        _offering = false;
        ErrorReporter.instance.dismiss();
      }
    });
  }

  /// El idioma del teléfono cambió (importa si Kiji sigue al del sistema).
  @override
  void didChangeLocales(List<Locale>? locales) => setState(() {});

  /// Si Kiji arrancó sin pantalla (desde los auriculares), la frecuencia se pide al aparecer la ventana.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && ref.read(settingsProvider).highPerformance) {
      applyHighRefreshRate(true);
    }
    // Google Play (sabor «play»): YouTube no suena en segundo plano. La música local, sí.
    if (isPlayStore && (state == AppLifecycleState.hidden || state == AppLifecycleState.paused)) {
      final playback = ref.read(playbackProvider);
      if (playback.isPlaying && playback.track?.youtubeVideoId != null) {
        unawaited(ref.read(playbackProvider.notifier).togglePlayPause());
      }
    }
  }

  /// Idioma de la app (Configuración → Idioma): se aplica sin reiniciar. Los textos salen de
  /// [tx], así que después de cambiarlo se vuelve a dibujar todo.
  Locale _applyLanguage() {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final locale = resolveKijiLocale(language, WidgetsBinding.instance.platformDispatcher.locale);
    if (locale.languageCode != kijiLanguage) {
      setKijiLocale(locale);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        void rebuild(Element element) {
          element.markNeedsBuild();
          element.visitChildren(rebuild);
        }

        (context as Element).visitChildren(rebuild);
      });
    }
    return locale;
  }

  /// Tema, acento y tipografía (Configuración → Apariencia). Los colores salen de una paleta
  /// global ([KijiColors.palette]): al cambiarla se redibuja todo, como con el idioma.
  void _applyAppearance() {
    final (styleName, theme, accent, font, rich, calm, custom) = ref.watch(
      settingsProvider.select(
        (s) => (s.style, s.theme, s.accent, s.font, s.highPerformance, s.reduceMotion, s.customAccentColor),
      ),
    );
    final community = ref.watch(settingsProvider.select((s) => s.themeColors));
    final style = KijiStyle.parse(styleName);
    // Estilo por canción: mientras suena, su color de acento manda sobre el general.
    final songAccent = ref.watch(currentTrackStyleProvider.select((s) => s?.accent));
    // Un tema de la comunidad (1.0) manda mientras el estilo sea el suyo.
    final themed = community != null && community.style == styleName
        ? KijiPalette.fromColors(KijiPalette.forStyle(style), community.colors)
        : null;
    final base = themed == null
        ? KijiPalette.forStyle(style, theme: theme, accent: accent, custom: songAccent != null ? Color(songAccent) : custom)
        : (songAccent == null ? themed : themed.withAccent(Color(songAccent), Color(songAccent)));
    // Con un fondo propio, el gris secundario más claro: la foto se ve con menos capa encima.
    final palette = ref.watch(hasCustomBackgroundProvider) ? base.withBackgroundPhoto() : base;
    final systemFont = font == 'system';
    final family = KijiText.familyFor(font);
    if (style == KijiLook.style &&
        palette == KijiColors.palette &&
        systemFont == KijiText.useSystemFont &&
        family == KijiText.chosenFamily &&
        rich == KijiEffects.rich &&
        calm == KijiEffects.calm) {
      return;
    }
    final styleChanged = style != KijiLook.style || palette.isLight != KijiColors.palette.isLight;
    KijiLook.style = style;
    KijiColors.palette = palette;
    KijiText.useSystemFont = systemFont;
    KijiText.chosenFamily = family;
    KijiEffects.rich = rich;
    KijiEffects.calm = calm;
    // La primera vez (al abrir) no hace falta: todavía no se dibujó nada.
    if (!_appearanceReady) return;
    debugPrint(
      '=== APARIENCIA: estilo ${style.name}, tema $theme, acento $accent, letra $font, alto rendimiento $rich ===',
    );
    // Otro estilo: redibujar todo tarda (~0,7 s en el teléfono). Una foto de la pantalla de antes la
    // tapa mientras tanto y se desvanece: un fundido del estilo viejo al nuevo, sin el cuadro negro
    // que dejaba el velo del color de fondo. Si la foto no se puede sacar, queda ese velo. Con
    // "reducir animaciones", sin velo.
    if (styleChanged && !calm) {
      _takeVeilShot();
      _veil.value = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rebuildAll();
      if (_veil.value) WidgetsBinding.instance.addPostFrameCallback((_) => _veil.value = false);
    });
  }

  /// El velo del cambio de estilo (ver [_applyAppearance]).
  final _veil = ValueNotifier<bool>(false);

  /// La foto de la pantalla de antes del cambio de estilo (el fundido); null: el velo de color.
  final _veilShot = ValueNotifier<ui.Image?>(null);
  final _screenKey = GlobalKey();

  void _takeVeilShot() {
    try {
      final boundary = _screenKey.currentContext?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) return;
      final ratio = WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
      _veilShot.value?.dispose();
      _veilShot.value = boundary.toImageSync(pixelRatio: ratio);
    } catch (error) {
      debugPrint('=== APARIENCIA: sin foto para el fundido (${error.runtimeType}); velo de color ===');
      _veilShot.value = null;
    }
  }

  /// Terminó de desvanecerse: la foto ya no hace falta.
  void _dropVeilShot() {
    if (_veil.value) return;
    final shot = _veilShot.value;
    _veilShot.value = null;
    shot?.dispose();
  }

  bool _appearanceReady = false;

  void _rebuildAll() {
    if (!mounted) return;
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    _applyAppearance();
    _appearanceReady = true;
    final locale = _applyLanguage();
    // Pausar al silenciar y retomar con el Bluetooth. Vive aquí y no
    // en el reproductor porque escucha al reproductor.
    ref.watch(playbackAutomationProvider);
    // Copia de seguridad diaria: se revisa al abrir Kiji.
    ref.watch(backupProvider);
    // Widgets de Android (canción, controles y colores del estilo).
    ref.watch(homeWidgetsProvider);
    // El ícono de la app a juego con el estilo (si se eligió; 0.8.3).
    ref.watch(appIconSyncProvider);
    // Densidad (1.0): Cómoda o Compacta.
    final density = ref.watch(settingsProvider.select((s) => s.density));
    return MaterialApp(
      title: 'Kiji Player', // l10n-ignore
      debugShowCheckedModeBanner: false,
      // Textos en ARB (español e inglés); los de Material siguen el mismo idioma.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      theme: withDensity(AppTheme.darkWith(reduceMotion: ref.watch(reduceMotionSettingProvider)), density),
      darkTheme: withDensity(AppTheme.darkWith(reduceMotion: ref.watch(reduceMotionSettingProvider)), density),
      themeMode: KijiColors.palette.isLight ? ThemeMode.light : ThemeMode.dark,
      // Atajos de teclado en todas las pantallas (PC y teclados físicos).
      // El mini-reproductor se ve en todas las pantallas.
      navigatorKey: kijiNavigatorKey,
      navigatorObservers: [_routes],
      builder: (context, child) {
        // Hora de 12 o 24 horas (Configuración → Apariencia); "Sistema" deja la del teléfono.
        kijiUse24Hour = use24HourClock(
          ref.watch(settingsProvider.select((s) => s.timeFormat)),
          system: MediaQuery.alwaysUse24HourFormatOf(context),
        );
        return LiquidGlassWidgets.wrap(
          brightnessResolver: Theme.maybeBrightnessOf,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: kijiUse24Hour),
            child: BackdropGroup(
              child: Stack(
                children: [
                  RepaintBoundary(
                    key: _screenKey,
                    child: PlaybackShortcuts(
                      child: MiniModeHost(
                        child: IslandSpace(
                          observer: _routes,
                          child: GlobalMiniPlayer(
                            observer: _routes,
                            child: KeyboardFocus(child: child ?? const SizedBox.shrink()),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Isla de música (1.0): arriba, sobre todas las pantallas (no en el modo mini).
                  if (!ref.watch(miniModeProvider))
                    // Overlay propio (fuera del Navigator; los botones tienen tooltips).
                    Positioned.fill(
                      child: Overlay(initialEntries: [OverlayEntry(builder: (_) => MusicIsland(observer: _routes))]),
                    ),
                  // El velo del cambio de estilo: la pantalla de antes, que se desvanece en 300 ms
                  // (o, sin foto, el color de fondo).
                  ValueListenableBuilder<bool>(
                    valueListenable: _veil,
                    builder: (context, on, _) => IgnorePointer(
                      child: AnimatedOpacity(
                        key: const Key('style-veil'),
                        opacity: on ? 1 : 0,
                        duration: on ? Duration.zero : const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        onEnd: _dropVeilShot,
                        child: ValueListenableBuilder<ui.Image?>(
                          valueListenable: _veilShot,
                          builder: (context, shot, _) => shot == null
                              ? (on
                                    ? ColoredBox(color: KijiColors.background, child: const SizedBox.expand())
                                    : const SizedBox.expand())
                              : RawImage(key: const Key('style-veil-shot'), image: shot, fit: BoxFit.fill),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      home: const HomeScreen(),
    );
  }
}

/// Con densidad «Compacta», filas y botones más juntos (VisualDensity.compact).
ThemeData withDensity(ThemeData theme, String density) =>
    density == 'compact' ? theme.copyWith(visualDensity: VisualDensity.compact) : theme;
