// Inspirado en Echo Music (https://github.com/EchoMusicApp/Echo-Music), GPL-3.0.
// Archivos de referencia: app/src/main/kotlin/.../ui/screens/settings/ (secciones) y
// SearchableSettings.kt (buscador de opciones).

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kiji_player/features/phone_sync/presentation/phone_sync_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_icon/domain/app_icon.dart';
import '../../app_icon/presentation/app_icon_picker.dart';
import '../../app_icon/data/app_icon_channel.dart';
import '../../../features/history/listening_history.dart';
import '../../../providers/downloads_provider.dart';
import '../../../providers/playback_provider.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../utils/byte_formatter.dart';
import '../../../utils/clock_format.dart';
import '../../../widgets/kiji_logo.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../backup/data/backup_notifier.dart';
import '../../desktop/desktop_hotkeys.dart';
import '../../desktop/desktop_settings.dart';
import '../../desktop/desktop_window.dart';
import '../../dev_tools/dev_build.dart';
import '../../performance/high_performance_tile.dart';
import '../../dev_tools/dev_tools_screen.dart';
import '../../backup/presentation/backup_screen.dart';
import '../../downloads/data/auto_downloads.dart';
import '../../downloads/domain/download_settings.dart';
import '../../favorites/favorites.dart';
import '../../downloads/presentation/downloads_screen.dart';
import '../../equalizer/data/equalizer_notifier.dart';
import '../../equalizer/presentation/sound_screen.dart';
import '../../import/presentation/import_screen.dart';
import '../../local_library/presentation/excluded_folders_screen.dart';
import '../../local_library/presentation/music_folders_screen.dart';
import '../../lyrics/presentation/lyrics_menu_sheet.dart';
import '../../lyrics/presentation/lyrics_views.dart' show lyricsPanelLabel;
import '../../reports/presentation/reports_screen.dart';
import '../../recommendations/data/search_history.dart';
import '../../updates/update_checker.dart';
import '../../updates/updates_screen.dart';
import '../../updates/whats_new_screen.dart';
import '../../translation/domain/languages.dart';
import '../../translation/presentation/lyrics_settings_screens.dart';
import '../../yt_music/presentation/extractor_health_screen.dart';
import '../data/settings_store.dart';
import '../domain/app_settings.dart';
import '../domain/setting_search.dart';
import 'credits_screen.dart';
import '../../../l10n/l10n.dart';
import '../../account/presentation/account_screens.dart';
import '../../../version_label.dart';
import '../../welcome/presentation/welcome_screen.dart';
import '../../playback_extras/data/battery_optimization.dart';
import '../../../widgets/nocturne/kiji_sheet.dart';
import '../../../widgets/nocturne/real_glass.dart';
import '../../../widgets/nocturne/liquid_glass_pro.dart';
import '../../style/data/background_store.dart';
import '../../style/presentation/accent_picker.dart';
import '../../style/presentation/custom_background.dart';
import '../../style/presentation/personalize_screen.dart';
import '../../style/presentation/theme_files.dart';
import '../../style/presentation/style_parts.dart';
import '../../local_library/presentation/library_home.dart' show showLibraryEntriesSheet;
import '../../sponsorblock/sponsorblock.dart' show SkipCategory;
import '../../scrobble/lastfm_tile.dart';
import '../../scrobble/listenbrainz_tile.dart';
import '../../storage/storage_screen.dart';
import '../../../store_flavor.dart';
import '../../../utils/webview_host.dart' show hasWebView;
import '../../../widgets/bar_title.dart';

/// Secciones de Configuración, en el orden en que se muestran, cada una con su ícono y una
/// descripción corta.
enum SettingsSection {
  appearance(Icons.palette_outlined),
  account(Icons.account_circle_outlined),
  player(Icons.play_circle_outline_rounded),
  lyrics(Icons.lyrics_outlined),
  storage(Icons.sd_storage_outlined),
  desktop(Icons.desktop_windows_outlined),
  privacy(Icons.shield_outlined),
  about(Icons.info_outline_rounded),
  developer(Icons.developer_mode_rounded);

  const SettingsSection(this.icon);
  String get label => switch (this) {
    SettingsSection.appearance => tx.apariencia,
    SettingsSection.account => tx.seccionCuenta,
    SettingsSection.player => tx.reproductorYAudio,
    SettingsSection.lyrics => tx.letras2,
    SettingsSection.storage => tx.descargasYAlmacenamiento,
    SettingsSection.desktop => tx.seccionPc,
    SettingsSection.privacy => tx.privacidadYDatos,
    SettingsSection.about => tx.acercaDe,
    SettingsSection.developer => tx.kijiDev,
  };

  String get description => switch (this) {
    SettingsSection.appearance => tx.seccionAparienciaDescripcion,
    SettingsSection.account => tx.seccionCuentaDescripcion,
    SettingsSection.player => tx.seccionReproductorDescripcion,
    SettingsSection.lyrics => tx.seccionLetrasDescripcion,
    SettingsSection.storage => tx.seccionDescargasDescripcion,
    SettingsSection.desktop => tx.seccionPcDescripcion,
    SettingsSection.privacy => tx.seccionPrivacidadDescripcion,
    SettingsSection.about => tx.seccionAcercaDescripcion,
    SettingsSection.developer => tx.seccionDevDescripcion,
  };

  final IconData icon;
}

/// Lo que solo existe en el teléfono (vibrar, el volumen y el Bluetooth del sistema): en la PC no haría nada.
bool get _isPhone =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Una opción de Configuración: lo que se busca y cómo se dibuja.
class SettingOption {
  const SettingOption({
    required this.section,
    required this.title,
    this.subtitle = '',
    this.keywords = const [],
    required this.builder,
  });

  final SettingsSection section;
  final String title;
  final String subtitle;
  final List<String> keywords;
  final Widget Function(BuildContext context, WidgetRef ref) builder;

  bool matches(String query) =>
      settingMatches(query, title: title, subtitle: subtitle, section: section.label, keywords: keywords);
}

/// Pantalla de Configuración: el buscador arriba y las secciones en tarjetas. Buscar muestra los
/// ajustes que coinciden (por nombre, descripción o palabras relacionadas, en los dos idiomas);
/// tocar uno abre su sección y lo resalta un momento. En la PC (ventana ancha), las secciones a la
/// izquierda y la elegida a la derecha.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _query = TextEditingController();

  /// Sección abierta en el panel derecho (PC) y el ajuste a resaltar.
  SettingsSection _selected = SettingsSection.appearance;
  String? _highlight;
  int _highlightRun = 0;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool _wide(BuildContext context) => MediaQuery.sizeOf(context).width >= KijiSizes.desktopBreakpoint;

  void _open(BuildContext context, SettingsSection section, {String? highlight}) {
    if (_wide(context)) {
      setState(() {
        _selected = section;
        _highlight = highlight;
        _highlightRun++;
      });
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsSectionScreen(section: section, options: _options, highlight: highlight),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = _options();
    final query = _query.text.trim();
    final results = query.isEmpty ? const <SettingOption>[] : options.where((o) => o.matches(query)).toList();
    final sections = [
      for (final section in SettingsSection.values)
        if (options.any((o) => o.section == section)) section,
    ];
    final wide = _wide(context);

    final search = GradientBorder(
      radius: KijiRadii.pill,
      fill: KijiColors.surface,
      child: TextField(
        controller: _query,
        onChanged: (_) => setState(() {}),
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: tr(context).settingsSearchHint,
          prefixIcon: Icon(Icons.search_rounded, color: KijiColors.muted),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  tooltip: tx.borrarLaBusqueda,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(_query.clear),
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        ),
      ),
    );

    final list = ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      children: [
        search,
        const SizedBox(height: 14),
        if (query.isEmpty)
          for (final section in sections)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SectionCard(
                section: section,
                selected: wide && section == _selected,
                onTap: () => _open(context, section),
              ),
            )
        else if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              tx.noHayNingunaOpcionConEse,
              textAlign: TextAlign.center,
              style: TextStyle(color: KijiColors.muted),
            ),
          )
        else
          Glass(
            blur: false,
            radius: KijiRadii.tile,
            child: Column(
              children: [
                for (final option in results)
                  ListTile(
                    key: ValueKey('resultado-${option.title}'),
                    leading: Icon(option.section.icon, color: KijiColors.cyan),
                    title: Text(option.title),
                    subtitle: Text(
                      option.subtitle.isEmpty ? option.section.label : '${option.section.label} · ${option.subtitle}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _open(context, option.section, highlight: option.title),
                  ),
              ],
            ),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: BarTitle(tr(context).settingsTitle)),
      body: !wide
          ? list
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: 380, child: list),
                VerticalDivider(width: 1, color: KijiColors.glassBorder),
                Expanded(
                  child: SettingsSectionView(
                    key: ValueKey('$_selected-$_highlightRun'),
                    section: _selected,
                    options: _options,
                    highlight: _highlight,
                    showTitle: true,
                  ),
                ),
              ],
            ),
    );
  }

  /// En el sabor «play» (Google Play) no aparecen la cuenta de YouTube, el actualizador propio ni lo
  /// que lleva a la Kiji completa (la página, sus novedades).
  List<SettingOption> _options() {
    var all = _allOptions();
    // Linux no lleva WebView: lo que depende de ella no se ofrece.
    if (!hasWebView) {
      final hidden = {tx.sincronizarConYoutube, tx.actualizarElDescifrador};
      all = [for (final o in all) if (!hidden.contains(o.title)) o];
    }
    if (!isPlayStore) return all;
    final hidden = {tx.buscarActualizaciones, tx.canalDeActualizaciones, tx.paginaOficial, tx.queHayDeNuevo};
    return [
      for (final o in all)
        if (o.section != SettingsSection.account && !hidden.contains(o.title)) o,
    ];
  }

  List<SettingOption> _allOptions() {
    return [
      // Reproductor y audio
      SettingOption(
        section: SettingsSection.player,
        title: tx.recordarLaColaAlCerrar,
        subtitle: tx.alAbrirKijiVolverALa,
        keywords: ['memoria', 'reanudar', 'continuar', tx.guardarCola],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.recordarLaColaAlCerrar),
          subtitle: Text(tx.alAbrirKijiVuelveALa),
          value: ref.watch(settingsProvider).rememberQueue,
          onChanged: (value) async {
            await ref.read(settingsProvider.notifier).update((s) => s.copyWith(rememberQueue: value));
            // Apagarlo borra la cola guardada: no queda nada a escondidas.
            if (!value) await ref.read(playbackProvider.notifier).forgetSavedQueue();
          },
        ),
      ),
      // Saltar las partes sin música (SponsorBlock, 0.9): apagado de fábrica y explicado.
      SettingOption(
        section: SettingsSection.player,
        title: tx.saltarSinMusica,
        subtitle: tx.saltarSinMusicaNota,
        keywords: const ['sponsorblock', 'intro', 'saltar', 'skip', 'outro', 'dialogo', 'videos'], // l10n-ignore
        builder: (context, ref) {
          final on = ref.watch(settingsProvider.select((s) => s.sponsorBlock));
          final chosen = ref.watch(settingsProvider.select((s) => s.sponsorBlockCategories));
          final notifier = ref.read(settingsProvider.notifier);
          return Column(
            children: [
              SwitchListTile(
                key: const Key('settings-sponsorblock'),
                secondary: const Icon(Icons.fast_forward_outlined),
                title: Text(tx.saltarSinMusica),
                subtitle: Text(tx.saltarSinMusicaNota),
                isThreeLine: true,
                value: on,
                onChanged: (v) => notifier.update((s) => s.copyWith(sponsorBlock: v)),
              ),
              if (on)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final c in SkipCategory.values)
                          FilterChip(
                            key: Key('sponsorblock-${c.apiName}'),
                            label: Text(c.label),
                            selected: chosen.contains(c.apiName),
                            onSelected: (v) => notifier.update(
                              (s) => s.copyWith(
                                sponsorBlockCategories: [
                                  for (final k in SkipCategory.values)
                                    if (k == c ? v : s.sponsorBlockCategories.contains(k.apiName)) k.apiName,
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      // Tipo de reproductor (1.0): el clásico siempre se puede elegir desde aquí.
      SettingOption(
        section: SettingsSection.player,
        title: tx.tipoDeReproductor,
        subtitle: tx.tipoDeReproductorNota,
        keywords: const ['inmersivo', 'immersive', 'clasico', 'classic', 'compacto', 'compact', 'modo'], // l10n-ignore
        builder: (context, ref) {
          final mode = ref.watch(settingsProvider.select((s) => s.playerMode));
          return ListTile(
            key: const Key('setting-player-mode'),
            title: Text(tx.tipoDeReproductor),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'normal', label: Text(tx.reproductorClasico)),
                  ButtonSegment(value: 'compact', label: Text(tx.reproductorCompacto)),
                  ButtonSegment(value: 'immersive', label: Text(tx.reproductorInmersivoCorto)),
                ],
                selected: {mode},
                onSelectionChanged: (s) =>
                    ref.read(settingsProvider.notifier).update((old) => old.copyWith(playerMode: s.first)),
              ),
            ),
          );
        },
      ),
      SettingOption(
        section: SettingsSection.player,
        title: tx.mostrarNombresDeLosBotones,
        subtitle: tx.mostrarNombresDeLosBotonesNota,
        keywords: const ['nombres', 'etiquetas', 'labels', 'iconos', 'botones', 'buttons'],
        builder: (context, ref) => SwitchListTile(
          key: const Key('setting-player-button-labels'),
          title: Text(tx.mostrarNombresDeLosBotones),
          subtitle: Text(tx.mostrarNombresDeLosBotonesNota),
          value: ref.watch(settingsProvider.select((s) => s.playerButtonLabels)),
          onChanged: (value) =>
              ref.read(settingsProvider.notifier).update((s) => s.copyWith(playerButtonLabels: value)),
        ),
      ),
      // «Liquid Glass real» (0.9): liquid_glass_widgets en la barra, el mini-reproductor y los
      // botones flotantes. Apagado de fábrica; si el equipo no puede, apagado con el motivo.
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.liquidGlassReal,
        subtitle: tx.liquidGlassRealNota,
        keywords: const ['liquid', 'glass', 'vidrio', 'liquido', 'ios', 'apple', 'barra', 'gama alta'], // l10n-ignore
        builder: (context, ref) {
          final block = LiquidGlassPro.block;
          return SwitchListTile(
            key: const Key('settings-liquid-glass-pro'),
            secondary: const Icon(Icons.water_drop_outlined),
            title: Text(tx.liquidGlassReal),
            subtitle: Text(switch (block) {
              LiquidGlassProBlock.none => tx.liquidGlassRealNota,
              LiquidGlassProBlock.noShaders => tx.liquidGlassRealSinShaders,
              LiquidGlassProBlock.arm32 => tx.liquidGlassReal32Bits,
            }),
            value: block == LiquidGlassProBlock.none && ref.watch(settingsProvider.select((s) => s.liquidGlassPro)),
            onChanged: block != LiquidGlassProBlock.none
                ? null
                : (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(liquidGlassPro: v)),
          );
        },
      ),
      // Vidrio líquido real (0.9): refracción del fondo en el borde (shader propio).
      if (RealGlass.platformCanTry)
        SettingOption(
          section: SettingsSection.appearance,
          title: tx.vidrioReal,
          subtitle: tx.vidrioRealNota,
          keywords: const ['vidrio', 'glass', 'liquid', 'liquido', 'refraccion', 'gpu', 'rendimiento', 'bateria'], // l10n-ignore
          builder: (context, ref) => SwitchListTile(
            key: const Key('settings-real-glass'),
            secondary: const Icon(Icons.blur_on_rounded),
            title: Text(tx.vidrioReal),
            subtitle: Text(tx.vidrioRealNota),
            value: ref.watch(settingsProvider.select((s) => s.realGlass)),
            onChanged: (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(realGlass: v)),
          ),
        ),
      // Tema en vivo (1.0): el fondo late con la música.
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.temaEnVivo,
        subtitle: tx.temaEnVivoNota,
        keywords: const ['vivo', 'live', 'fondo', 'aurora', 'musica', 'ritmo', 'latido'], // l10n-ignore
        builder: (context, ref) {
          final withAurora = KijiStyle.parse(ref.watch(settingsProvider.select((s) => s.style))).base == KijiStyle.nocturne;
          return SwitchListTile(
            key: const Key('settings-live-theme'),
            secondary: const Icon(Icons.graphic_eq_rounded),
            title: Text(tx.temaEnVivo),
            subtitle: Text(withAurora ? tx.temaEnVivoNota : tx.temaEnVivoSoloAurora),
            value: ref.watch(settingsProvider.select((s) => s.liveTheme)),
            onChanged: withAurora ? (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(liveTheme: v)) : null,
          );
        },
      ),
      // Tarjeta de racha en Inicio (0.9).
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.rachaTarjetaAjuste,
        subtitle: tx.rachaTarjetaAjusteNota,
        keywords: const ['racha', 'streak', 'fuego', 'dias', 'logros', 'inicio'], // l10n-ignore
        builder: (context, ref) => SwitchListTile(
          key: const Key('settings-streak-card'),
          secondary: const Icon(Icons.local_fire_department_outlined),
          title: Text(tx.rachaTarjetaAjuste),
          subtitle: Text(tx.rachaTarjetaAjusteNota),
          value: ref.watch(settingsProvider.select((s) => s.streakCard)),
          onChanged: (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(streakCard: v)),
        ),
      ),
      // Frase del día en Inicio (0.9): de dominio público, elegida en el dispositivo.
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.frasesDelDia,
        subtitle: tx.frasesDelDiaNota,
        keywords: const ['frase', 'cita', 'quote', 'inicio', 'home', 'poeta', 'escritor'],
        builder: (context, ref) => SwitchListTile(
          key: const Key('settings-daily-quotes'),
          secondary: const Icon(Icons.format_quote_rounded),
          title: Text(tx.frasesDelDia),
          subtitle: Text(tx.frasesDelDiaNota),
          value: ref.watch(settingsProvider.select((s) => s.dailyQuotes)),
          onChanged: (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(dailyQuotes: v)),
        ),
      ),
      SettingOption(
        section: SettingsSection.player,
        title: tx.reaccionesDeTeatro,
        subtitle: tx.reaccionesDeTeatroNota,
        keywords: const ['tomate', 'tomato', 'rosa', 'rose', 'teatro', 'theater', 'abucheo', 'aplausos', 'sacudir'],
        builder: (context, ref) => SwitchListTile(
          key: const Key('setting-theater'),
          title: Text(tx.reaccionesDeTeatro),
          subtitle: Text(tx.reaccionesDeTeatroNota),
          value: ref.watch(settingsProvider.select((s) => s.theaterReactions)),
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(theaterReactions: value)),
        ),
      ),
      if (_isPhone) SettingOption(
        section: SettingsSection.player,
        title: tx.vibracionDelTeatro,
        subtitle: tx.vibracionDelTeatroNota,
        keywords: const ['vibrar', 'vibrate', 'vibración', 'vibration', 'tomate', 'tomato', 'háptica', 'haptic'], // l10n-ignore
        builder: (context, ref) => SwitchListTile(
          key: const Key('setting-theater-vibration'),
          title: Text(tx.vibracionDelTeatro),
          subtitle: Text(tx.vibracionDelTeatroNota),
          value: ref.watch(settingsProvider.select((s) => s.theaterVibration)),
          onChanged: ref.watch(settingsProvider.select((s) => s.theaterReactions))
              ? (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(theaterVibration: value))
              : null,
        ),
      ),
      SettingOption(
        section: SettingsSection.player,
        title: tx.sonido,
        subtitle: tx.sonidoNota,
        // l10n-ignore
        keywords: const ['eq', 'ecualizador', 'equalizer', 'graves', 'agudos', 'bajos', 'bass', 'auriculares', 'bluetooth', 'velocidad', 'speed', 'tono', 'pitch', 'reverb', 'efectos', 'effects', 'preset'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.equalizer_rounded),
          title: Text(tx.sonido),
          subtitle: Text(
            ref.watch(equalizerProvider.select((e) => e.settings.enabled))
                ? tx.efectosEncendidos(ref.watch(equalizerProvider.select((e) => e.activeProfile.label)))
                : tx.efectosApagados,
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => SoundScreen.open(context),
        ),
      ),
      SettingOption(
        section: SettingsSection.player,
        title: tx.transicionSuaveEntreCanciones,
        subtitle: tx.elFinalDeUnaCancionY,
        keywords: const ['crossfade', 'fundido', 'mezcla', 'fade', 'transicion'],
        builder: (context, ref) {
          final seconds = ref.watch(settingsProvider.select((s) => s.crossfadeSeconds));
          return ListTile(
            leading: const Icon(Icons.swap_horiz_rounded),
            title: Text(tx.transicionSuaveEntreCanciones),
            subtitle: Text(seconds == 0 ? tx.apagada : tx.sElFinalDeUnaCancion(seconds)),
            trailing: Text(seconds == 0 ? tx.no : '$seconds s', style: KijiText.mono(size: 13)),
            // Toda la fila abre Sonido: ahí se elige de 0 a 12 s con un control deslizante.
            onTap: () => SoundScreen.open(context),
          );
        },
      ),
      if (_isPhone) SettingOption(
        section: SettingsSection.player,
        title: tx.pausarAlSilenciar,
        subtitle: tx.siBajasElVolumenACero,
        keywords: ['mute', 'silencio', tx.volumenCero, 'pausa'],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.pausarAlSilenciar),
          subtitle: Text(tx.siBajasElVolumenDelTelefono),
          value: ref.watch(settingsProvider).pauseOnMute,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(pauseOnMute: value)),
        ),
      ),
      if (_isPhone) SettingOption(
        section: SettingsSection.player,
        title: tx.retomarAlConectarElBluetooth,
        subtitle: tx.alConectarAuricularesOUnParlante,
        keywords: const ['auriculares', 'bluetooth', 'reanudar', 'auto', 'coche'],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.retomarAlConectarElBluetooth),
          subtitle: Text(tx.alConectarAuricularesOUnParlante2),
          value: ref.watch(settingsProvider).resumeOnBluetooth,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(resumeOnBluetooth: value)),
        ),
      ),
      if (BatteryOptimization.applies)
        SettingOption(
          section: SettingsSection.player,
          title: tx.bateriaTitulo,
          subtitle: tx.bateriaPendiente,
          keywords: const ['batería', 'battery', 'segundo plano', 'background', 'optimización', 'se corta', 'motorola'], // l10n-ignore
          builder: (context, ref) => const BatteryOptimizationTile(),
        ),
      // En la PC (bandeja, atajos globales, controles de Windows)
      if (DesktopWindow.isDesktop) ...[
        // Iniciar con Windows (0.9): apagado de fábrica; en la bandeja, sin sonar.
        if (defaultTargetPlatform == TargetPlatform.windows)
          SettingOption(
            section: SettingsSection.desktop,
            title: tx.iniciarConLaPc,
            subtitle: tx.iniciarConLaPcNota,
            keywords: const ['inicio', 'startup', 'arrancar', 'encender', 'windows', 'boot', 'bandeja'],
            builder: (context, ref) => const StartWithWindowsTile(),
          ),
        SettingOption(
          section: SettingsSection.desktop,
          title: tx.alCerrarLaVentana,
          subtitle: tx.alCerrarDescripcion,
          keywords: const ['bandeja', 'tray', 'minimizar', 'cerrar', 'fondo', 'background', 'salir', 'quit'],
          builder: (context, ref) => const CloseActionTile(),
        ),
        SettingOption(
          section: SettingsSection.desktop,
          title: tx.atajosGlobales,
          subtitle: tx.atajosGlobalesDescripcion,
          keywords: const ['teclado', 'keyboard', 'hotkey', 'shortcut', 'atajo', 'tecla', 'global'],
          builder: (context, ref) => Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.keyboard_rounded),
                title: Text(tx.atajosGlobales),
                subtitle: Text(tx.atajosGlobalesDescripcion),
                value: ref.watch(settingsProvider.select((s) => s.globalHotkeys)),
                onChanged: (value) =>
                    ref.read(settingsProvider.notifier).update((s) => s.copyWith(globalHotkeys: value)),
              ),
              for (final action in HotkeyAction.values) HotkeyTile(action: action),
              if (ref.watch(settingsProvider.select((s) => s.hotkeys.isNotEmpty)))
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => ref.read(settingsProvider.notifier).update((s) => s.copyWith(hotkeys: const {})),
                    child: Text(tx.atajosDeFabrica),
                  ),
                ),
            ],
          ),
        ),
        if (Platform.isWindows)
          SettingOption(
            section: SettingsSection.desktop,
            title: tx.controlesDeWindows,
            subtitle: tx.controlesDeWindowsDescripcion,
            keywords: const ['smtc', 'multimedia', 'media', 'teclas', 'keys', 'bloqueo', 'lock', 'volumen'],
            builder: (context, ref) => ListTile(
              leading: const Icon(Icons.music_video_outlined),
              title: Text(tx.controlesDeWindows),
              subtitle: Text(tx.controlesDeWindowsDescripcion),
            ),
          ),
      ],
      // Contenido
      // Sincronizar teléfono y PC por la red local (1.0).
      SettingOption(
        section: SettingsSection.storage,
        title: DesktopWindow.isDesktop ? tx.sincTituloPc : tx.sincTituloTelefono,
        subtitle: tx.sincResumen,
        keywords: const ['sincronizar', 'sync', 'telefono', 'phone', 'pc', 'wifi', 'qr', 'emparejar', 'pair'], // l10n-ignore
        builder: (context, ref) => ListTile(
          key: const Key('settings-phone-sync'),
          leading: const Icon(Icons.sync_rounded),
          title: Text(DesktopWindow.isDesktop ? tx.sincTituloPc : tx.sincTituloTelefono),
          subtitle: Text(tx.sincResumen),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => PhoneSyncScreen.open(context),
        ),
      ),
      // 0.9: la música del dispositivo es opcional (se pregunta la primera vez en la Biblioteca).
      SettingOption(
        section: SettingsSection.storage,
        title: tx.almacenamiento,
        subtitle: tx.almacenamientoNota,
        keywords: const ['espacio', 'cache', 'limpiar', 'storage', 'space', 'clear', 'temporales'],
        builder: (context, ref) => ListTile(
          key: const Key('settings-storage'),
          leading: const Icon(Icons.storage_rounded),
          title: Text(tx.almacenamiento),
          subtitle: Text(tx.almacenamientoNota),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => StorageScreen.open(context),
        ),
      ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.musicaDelDispositivo,
        subtitle: tx.musicaDelDispositivoNota,
        keywords: const ['biblioteca', 'musica', 'telefono', 'local', 'library', 'phone', 'device', 'carpetas'],
        builder: (context, ref) => SwitchListTile(
          key: const Key('settings-phone-music'),
          secondary: const Icon(Icons.smartphone_rounded),
          title: Text(tx.musicaDelDispositivo),
          subtitle: Text(tx.musicaDelDispositivoNota),
          value: ref.watch(settingsProvider.select((s) => s.showsPhoneMusic)),
          onChanged: (on) =>
              ref.read(settingsProvider.notifier).update((s) => s.copyWith(phoneMusic: on ? 'on' : 'off')),
        ),
      ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.queVerEnLaBiblioteca,
        subtitle: tx.queVerEnLaBibliotecaNota,
        keywords: const ['biblioteca', 'pestañas', 'artistas', 'albumes', 'library', 'tabs', 'artists', 'albums'], // l10n-ignore
        builder: (context, ref) => ListTile(
          key: const Key('settings-library-entries'),
          leading: const Icon(Icons.tune_rounded),
          title: Text(tx.queVerEnLaBiblioteca),
          subtitle: Text(tx.queVerEnLaBibliotecaNota),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showLibraryEntriesSheet(context),
        ),
      ),
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        SettingOption(
          section: SettingsSection.storage,
          title: tx.carpetasDeMusica,
          subtitle: tx.carpetasDeMusicaDescripcion,
          keywords: const ['biblioteca', 'carpetas', 'musica', 'library', 'folders', 'ocultar', 'descargas'],
          builder: (context, ref) => ListTile(
            key: const Key('settings-music-folders'),
            leading: const Icon(Icons.folder_special_outlined),
            title: Text(tx.carpetasDeMusica),
            subtitle: Text(tx.carpetasDeMusicaDescripcion),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => MusicFoldersScreen.open(context),
          ),
        ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.carpetasExcluidas,
        subtitle: tx.carpetasExcluidasDescripcion,
        keywords: const ['whatsapp', 'telegram', 'notas de voz', 'grabadora', 'voice notes', 'recorder', 'ocultar'], // l10n-ignore
        builder: (context, ref) => ListTile(
          key: const Key('settings-excluded-folders'),
          leading: const Icon(Icons.folder_off_outlined),
          title: Text(tx.carpetasExcluidas),
          subtitle: Text(tx.carpetasExcluidasDescripcion),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => ExcludedFoldersScreen.open(context),
        ),
      ),
      // En Android, lo de menos de 30 s ya queda afuera siempre (ver `filterMusic`).
      if (kIsWeb || defaultTargetPlatform != TargetPlatform.android)
        SettingOption(
          section: SettingsSection.storage,
          title: tx.ocultarAudiosCortos,
          subtitle: tx.noMostrarEnLaBibliotecaLos,
          keywords: const ['sonidos', 'notificaciones', 'juegos', 'tonos', 'filtrar'],
          builder: (context, ref) => SwitchListTile(
            title: Text(tx.ocultarAudiosCortos),
            subtitle: Text(tx.noMuestraEnLaBibliotecaLos),
            value: ref.watch(settingsProvider).hideShortAudios,
            onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(hideShortAudios: value)),
          ),
        ),
      // Letras
      SettingOption(
        section: SettingsSection.lyrics,
        title: tx.tamanoDeLasLetras,
        subtitle: tx.tamanoDeLasLetrasDescripcion,
        keywords: const ['grande', 'chica', 'leer', 'accesibilidad'],
        builder: (context, ref) => choiceTile<String>(
          context,
          icon: Icons.format_size_rounded,
          title: tx.tamanoDeLasLetras,
          value: ref.watch(settingsProvider.select((s) => s.lyricsSize)),
          options: AppSettings.lyricsSizes,
          label: lyricsSizeLabel,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(lyricsSize: value)),
        ),
      ),
      SettingOption(
        section: SettingsSection.lyrics,
        title: tx.disenoDeLaLetra,
        subtitle: tx.disenoDeLaLetraDescripcion,
        keywords: const ['columnas', 'horizontal', 'panel', 'pc'],
        builder: (context, ref) => choiceTile<String>(
          context,
          icon: Icons.vertical_split_outlined,
          title: tx.disenoDeLaLetra,
          value: ref.watch(settingsProvider.select((s) => s.lyricsLayout)),
          options: AppSettings.lyricsLayouts,
          label: lyricsLayoutLabel,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(lyricsLayout: value)),
        ),
      ),
      SettingOption(
        section: SettingsSection.lyrics,
        title: tx.modoDelPanel,
        subtitle: tx.modoDelPanelDescripcion,
        keywords: const ['completo', 'simple', 'escaparate', 'showcase', 'grabar', 'compartir'],
        builder: (context, ref) => choiceTile<String>(
          context,
          icon: Icons.auto_awesome_rounded,
          title: tx.modoDelPanel,
          value: ref.watch(settingsProvider.select((s) => s.lyricsPanel)),
          options: AppSettings.lyricsPanels,
          label: lyricsPanelLabel,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(lyricsPanel: value)),
        ),
      ),
      SettingOption(
        section: SettingsSection.lyrics,
        title: tx.mostrarMarcaKiji,
        subtitle: tx.mostrarMarcaKijiDescripcion,
        keywords: const ['logo', 'escaparate', 'marca'],
        builder: (context, ref) => SwitchListTile(
          secondary: const Icon(Icons.branding_watermark_outlined),
          title: Text(tx.mostrarMarcaKiji),
          subtitle: Text(tx.mostrarMarcaKijiDescripcion),
          value: ref.watch(settingsProvider.select((s) => s.showcaseMark)),
          onChanged: (on) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(showcaseMark: on)),
        ),
      ),
      SettingOption(
        section: SettingsSection.lyrics,
        title: tx.fuentesDeLetras,
        subtitle: tx.dondeBuscaKijiLasLetrasCada,
        keywords: const ['letra', 'lrclib', 'kugou', 'karaoke', 'sincronizada'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.travel_explore_rounded),
          title: Text(tx.fuentesDeLetras),
          subtitle: Text(
            ref.watch(settingsProvider).disabledLyricsSources.isEmpty
                ? tx.todasPrendidas
                : tx.nApagadas(ref.watch(settingsProvider).disabledLyricsSources.length),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => LyricsSourcesScreen.open(context),
        ),
      ),
      SettingOption(
        section: SettingsSection.lyrics,
        title: tx.traduccionDeLetras,
        subtitle: tx.enTuTelefonoAnonimaOCon,
        keywords: const ['traducir', 'idioma', 'gemini', 'ia', 'ingles'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.translate_rounded),
          title: Text(tx.traduccionDeLetras),
          subtitle: Text(
            tx.al(
              kijiLanguage == 'es'
                  ? languageName(ref.watch(settingsProvider).translationTarget).toLowerCase()
                  : languageName(ref.watch(settingsProvider).translationTarget),
              ref.watch(settingsProvider).useGemini && ref.watch(settingsProvider).geminiEnabled
                  ? tx.conGemini
                  : tx.enTuTelefono,
            ),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => TranslationSettingsScreen.open(context),
        ),
      ),
      // Apariencia
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.idioma,
        subtitle: tx.idiomaDescripcion,
        keywords: const ['idioma', 'language', 'english', 'español', 'ingles', 'espanol'], // l10n-ignore
        builder: (context, ref) {
          final language = ref.watch(settingsProvider.select((s) => s.language));
          String name(String option) => switch (option) {
            'es' => 'Español', // l10n-ignore
            'en' => 'English', // l10n-ignore
            _ => tx.idiomaDelSistema,
          };
          return ListTile(
            leading: const Icon(Icons.language_rounded),
            title: Text(tx.idioma),
            subtitle: Text(name(language)),
            onTap: () async {
              final value = await showDialog<String>(
                context: context,
                builder: (context) => SimpleDialog(
                  title: Text(tx.idioma),
                  children: [
                    RadioGroup<String>(
                      groupValue: language,
                      onChanged: (value) => Navigator.pop(context, value),
                      child: Column(
                        children: [
                          for (final option in AppSettings.languages)
                            RadioListTile<String>(value: option, title: Text(name(option))),
                        ],
                      ),
                    ),
                  ],
                ),
              );
              if (value != null) {
                await ref.read(settingsProvider.notifier).update((s) => s.copyWith(language: value));
              }
            },
          );
        },
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.personalizaKiji,
        subtitle: tx.personalizaKijiDescripcion,
        keywords: const ['asistente', 'personalizar', 'desde cero', 'wizard', 'customize'], // l10n-ignore
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.auto_fix_high_rounded),
          title: Text(tx.personalizaKiji),
          subtitle: Text(tx.personalizaKijiDescripcion),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => PersonalizeScreen.open(context, ref),
        ),
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.estilo,
        subtitle: tx.estiloDescripcion,
        keywords: const ['nocturne', 'grafito', 'graphite', 'papel', 'paper', 'look', 'aspecto', 'diseño'], // l10n-ignore
        builder: (context, ref) {
          final style = KijiStyle.parse(ref.watch(settingsProvider.select((s) => s.style)));
          return ListTile(
            leading: const Icon(Icons.style_outlined),
            title: Text(tx.estilo),
            subtitle: Text(styleName(style)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => PersonalizeScreen.open(context, ref),
          );
        },
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.iconoAJuegoConElEstilo,
        subtitle: tx.iconoAJuegoConElEstiloNota,
        keywords: const ['ícono', 'icono', 'icon', 'logo', 'lanzador', 'launcher', 'color'], // l10n-ignore
        builder: (context, ref) {
          final changer = ref.watch(appIconChangerProvider);
          if (!changer.supported) return const SizedBox.shrink();
          return SwitchListTile(
            key: const Key('settings-match-icon'),
            secondary: const Icon(Icons.app_shortcut_outlined),
            title: Text(tx.iconoAJuegoConElEstilo),
            subtitle: Text(tx.iconoAJuegoConElEstiloNota),
            value: ref.watch(settingsProvider.select((s) => s.matchIconToStyle)),
            onChanged: (on) async {
              // Android: un aviso honesto antes de prenderlo (el lanzador puede cerrar la app un
              // momento y el acceso directo puede tener que volver a ponerse).
              if (on && changer.appliesOnExit) {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (dialog) => AlertDialog(
                    title: Text(tx.iconoAvisoTitulo),
                    content: Text(tx.iconoAviso),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tx.cancelar)),
                      FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(tx.iconoActivar)),
                    ],
                  ),
                );
                if (ok != true) return;
              }
              await ref.read(settingsProvider.notifier).update((s) => s.copyWith(matchIconToStyle: on, appIcon: ''));
            },
          );
        },
      ),
      // Paquetes de íconos (1.0).
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.iconoDeLaApp,
        subtitle: tx.iconoDeLaAppDescripcion,
        keywords: const ['ícono', 'icono', 'icon', 'paquete', 'pack', 'neon', 'minimal', 'pastel', 'lanzador'], // l10n-ignore
        builder: (context, ref) {
          if (!ref.watch(appIconChangerProvider).supported) return const SizedBox.shrink();
          final s = ref.watch(settingsProvider);
          final shown = desiredAppIcon(
            chosen: s.appIcon,
            matchStyle: s.matchIconToStyle,
            style: KijiStyle.parse(s.style),
            accent: s.accent,
            customAccent: s.customAccent,
          );
          return ListTile(
            key: const Key('settings-app-icon'),
            leading: AppIconPreview(variant: shown, size: 32),
            title: Text(tx.iconoDeLaApp),
            subtitle: Text(tx.iconoDeLaAppDescripcion),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showAppIconPicker(context),
          );
        },
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.tema,
        subtitle: tx.temaDescripcion,
        keywords: const ['modo', 'fondo', 'oled', 'negro', 'blanco'],
        builder: (context, ref) =>
            _onlyInNocturne(ref, Icons.contrast_rounded, tx.tema) ??
            choiceTile<String>(
              context,
              icon: Icons.contrast_rounded,
              title: tx.tema,
              value: ref.watch(settingsProvider.select((s) => s.theme)),
              options: AppSettings.themes,
              label: (t) => switch (t) {
                'darker' => tx.temaMasOscuro,
                'light' => tx.temaClaro,
                _ => tx.temaOscuro,
              },
              onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(theme: value)),
            ),
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.colorDeAcento,
        subtitle: tx.colorDeAcentoDescripcion,
        keywords: const ['degradado', 'violeta', 'naranja', 'verde', 'azul'],
        builder: (context, ref) {
          // En los tres estilos: los de Kiji (Nocturne), el del estilo o un color propio.
          final accent = ref.watch(settingsProvider.select((s) => s.accent));
          final custom = ref.watch(settingsProvider.select((s) => s.customAccentColor));
          return ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(tx.colorDeAcento),
            subtitle: Text(
              custom != null
                  ? '${tx.acentoPropio} · ${colorHex(custom)}'
                  : (KijiLook.nocturne ? accentName(accent) : tx.acentoDelEstilo),
            ),
            trailing: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: KijiColors.accentGradient),
            ),
            onTap: () => showAccentPicker(context, ref),
          );
        },
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.fondo,
        subtitle: BackgroundStore.videoSupported ? tx.fondoDescripcion : tx.fondoDescripcionPc,
        keywords: const ['fondo', 'imagen', 'foto', 'gif', 'video', 'wallpaper', 'background', 'desenfoque'], // l10n-ignore
        builder: (context, ref) {
          final s = ref.watch(settingsProvider.select((s) => (file: s.backgroundFile, kind: s.backgroundKind)));
          return ListTile(
            leading: const Icon(Icons.wallpaper_rounded),
            title: Text(tx.fondo),
            subtitle: Text(s.file == null ? tx.fondoNinguno : (s.kind == 'video' ? tx.fondoVideo : tx.fondoImagen)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showKijiSheet<void>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              // Con la vista previa la hoja es alta: se desplaza (en horizontal, o en teléfonos chicos).
              builder: (_) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx.fondo, style: KijiText.title(size: 20)),
                    const SizedBox(height: 14),
                    const BackgroundOptions(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.temas,
        subtitle: tx.temasDescripcion,
        keywords: const ['tema', 'kiji', 'compartir', 'exportar', 'importar', 'theme', 'share'], // l10n-ignore
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.style_outlined),
          title: Text(tx.temas),
          subtitle: Text(tx.temasDescripcion),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showKijiSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: SingleChildScrollView(child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tx.temas, style: KijiText.title(size: 20)),
                  const SizedBox(height: 14),
                  const ThemeFileOptions(),
                ],
              )),
            ),
          ),
        ),
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.tipografia,
        subtitle: tx.tipografiaDescripcion,
        keywords: const ['letra', 'fuente', 'space grotesk', 'jetbrains', 'inter', 'newsreader', 'font'], // l10n-ignore
        builder: (context, ref) => choiceTile<String>(
          context,
          icon: Icons.font_download_outlined,
          title: tx.tipografia,
          value: ref.watch(settingsProvider.select((s) => s.font)),
          options: AppSettings.fonts,
          label: fontLabel,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(font: value)),
        ),
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.densidad,
        subtitle: tx.densidadNota,
        keywords: const ['compacta', 'comoda', 'density', 'compact', 'comfortable', 'espacio'],
        builder: (context, ref) => choiceTile<String>(
          context,
          icon: Icons.density_medium_rounded,
          title: tx.densidad,
          value: ref.watch(settingsProvider.select((s) => s.density)),
          options: AppSettings.densities,
          label: (option) => option == 'compact' ? tx.densidadCompacta : tx.densidadComoda,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(density: value)),
        ),
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.islaDeMusica,
        subtitle: _isPhone ? tx.islaDeMusicaNotaTelefono : tx.islaDeMusicaNota,
        keywords: const ['isla', 'island', 'dinamica', 'dynamic', 'aviso', 'cancion nueva', 'capsula'], // l10n-ignore
        builder: (context, ref) => SwitchListTile(
          key: const Key('setting-music-island'),
          secondary: const Icon(Icons.horizontal_rule_rounded),
          title: Text(tx.islaDeMusica),
          subtitle: Text(_isPhone ? tx.islaDeMusicaNotaTelefono : tx.islaDeMusicaNota),
          value: ref.watch(settingsProvider.select((s) => s.musicIsland)),
          onChanged: (on) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(musicIsland: on)),
        ),
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.formatoDeHora,
        subtitle: tx.formatoDeHoraDescripcion,
        keywords: const ['reloj', 'am', 'pm', '12', '24', 'horas'], // l10n-ignore
        builder: (context, ref) {
          final example = DateTime(2026, 1, 1, 21, 10);
          // La del sistema sale del teléfono o la PC, no de la app (que ya aplica el ajuste).
          final system = View.of(context).platformDispatcher.alwaysUse24HourFormat;
          String name(String option) => switch (option) {
            '12' => tx.hora12(formatClock(example, use24Hour: false)),
            '24' => tx.hora24(formatClock(example, use24Hour: true)),
            _ => tx.horaDelSistema(formatClock(example, use24Hour: system)),
          };
          return choiceTile<String>(
            context,
            icon: Icons.schedule_rounded,
            title: tx.formatoDeHora,
            value: ref.watch(settingsProvider.select((s) => s.timeFormat)),
            options: AppSettings.timeFormats,
            label: name,
            onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(timeFormat: value)),
          );
        },
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.reducirAnimaciones,
        subtitle: tx.sinAnimacionesDecorativasComoElAnillo,
        keywords: const ['movimiento', 'accesibilidad', 'mareo', 'animacion'],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.reducirAnimaciones),
          subtitle: Text(tx.sinAnimacionesDecorativasPorEjemploEl),
          value: ref.watch(settingsProvider).reduceMotion,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(reduceMotion: value)),
        ),
      ),
      SettingOption(
        section: SettingsSection.appearance,
        title: tx.modoAltoRendimiento,
        subtitle: tx.modoAltoRendimientoDescripcion,
        keywords: const [
          'rendimiento',
          'performance',
          'fps',
          'hz',
          '120',
          'fluido',
          'smooth',
          'blur',
          'efectos',
          'aurora',
        ],
        builder: (context, ref) => const HighPerformanceTile(),
      ),
      // Almacenamiento
      SettingOption(
        section: SettingsSection.storage,
        title: tx.descargarSoloConWifi,
        subtitle: tx.noUsaLosDatosMovilesPara,
        keywords: const ['datos', 'movil', 'descargas'],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.descargarSoloConWifi),
          subtitle: Text(tx.noUsaLosDatosMovilesPara),
          value: ref.watch(downloadsProvider).settings.wifiOnly,
          onChanged: ref.read(downloadsProvider.notifier).setWifiOnly,
        ),
      ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.bajarLaLetraConLasDescargas,
        subtitle: tx.bajarLaLetraConLasDescargasNota,
        keywords: const ['letra', 'lyrics', 'sin conexion', 'offline', 'descargas'], // l10n-ignore
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.bajarLaLetraConLasDescargas),
          subtitle: Text(tx.bajarLaLetraConLasDescargasNota),
          value: ref.watch(settingsProvider.select((s) => s.downloadLyrics)),
          onChanged: (on) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(downloadLyrics: on)),
        ),
      ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.descargarLoQueMeGusta,
        subtitle: tx.descargarLoQueMeGustaDescripcion,
        keywords: const ['me gusta', 'favoritas', 'automatico', 'sin conexion', 'like', 'offline'], // l10n-ignore
        builder: (context, ref) {
          final auto = ref.watch(autoDownloadsProvider);
          final waiting = auto.pending.length;
          return SwitchListTile(
            secondary: const Icon(Icons.favorite_border_rounded),
            title: Text(tx.descargarLoQueMeGusta),
            subtitle: Text(switch (auto.waitingReason) {
              final reason? when waiting > 0 => tx.nEsperandoParaBajarse(waiting, reason),
              _ when waiting > 0 => tx.nBajandoseSolas(waiting),
              _ => tx.descargarLoQueMeGustaDescripcion,
            }),
            value: ref.watch(settingsProvider.select((s) => s.downloadLiked)),
            onChanged: (value) => _setDownloadLiked(context, ref, value),
          );
        },
      ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.limiteDeEspacioParaDescargas,
        keywords: const ['descargas', 'espacio', 'gb'],
        builder: (context, ref) {
          final downloads = ref.watch(downloadsProvider);
          return ListTile(
            title: Text(tx.limiteDeEspacioParaDescargas),
            subtitle: Text(tx.usado(formatBytes(downloads.usedBytes))),
            trailing: DropdownButton<int?>(
              value: downloads.settings.limitBytes,
              underline: const SizedBox.shrink(),
              items: [
                for (final option in DownloadSettings.limitOptions)
                  DropdownMenuItem(value: option, child: Text(option == null ? tx.sinLimite : formatBytes(option))),
              ],
              onChanged: ref.read(downloadsProvider.notifier).setLimit,
            ),
          );
        },
      ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.limiteDeLaCache,
        subtitle: tx.loQueYaEscuchasteSeGuarda,
        keywords: const ['cache', 'espacio', 'escuchado', 'streaming'],
        builder: (context, ref) => ListTile(
          title: Text(tx.limiteDeLaCache),
          subtitle: Text(tx.loYaEscuchadoSeGuardaPara),
          trailing: DropdownButton<int>(
            value: ref.watch(settingsProvider).streamCacheLimitBytes,
            underline: const SizedBox.shrink(),
            items: [
              for (final option in AppSettings.cacheLimitOptions)
                DropdownMenuItem(value: option, child: Text(formatBytes(option))),
            ],
            onChanged: (value) {
              if (value == null) return;
              ref.read(settingsProvider.notifier).update((s) => s.copyWith(streamCacheLimitBytes: value));
            },
          ),
        ),
      ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.vaciarLaCache,
        subtitle: tx.liberaEspacioLasDescargasNoSe,
        keywords: const ['cache', 'borrar', 'liberar', 'espacio'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.cleaning_services_outlined),
          title: Text(tx.vaciarLaCache),
          subtitle: Text(tx.liberaEspacioLasDescargasNoSe),
          onTap: () => _confirm(
            context,
            title: tx.vaciarLaCache2,
            message: tx.lasCancionesQueYaEscuchasteSe,
            action: tx.vaciar,
            onConfirm: () async {
              await ref.read(playbackProvider.notifier).clearStreamCache();
              if (context.mounted) _done(context, tx.cacheVaciada);
            },
          ),
        ),
      ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.ahorroDeDatos,
        subtitle: tx.conDatosMovilesYoutubeSuenaEn,
        keywords: const ['datos', 'movil', 'calidad', 'consumo', 'megas'],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.ahorroDeDatos),
          subtitle: Text(tx.conDatosMovilesYoutubeSuenaEn2),
          value: ref.watch(settingsProvider).dataSaver,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(dataSaver: value)),
        ),
      ),
      SettingOption(
        section: SettingsSection.storage,
        title: tx.verYBorrarDescargas,
        keywords: ['descargadas', 'borrar', tx.sinConexion3],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.download_for_offline_outlined),
          title: Text(tx.verYBorrarDescargas),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => DownloadsScreen.open(context),
        ),
      ),
      // Privacidad
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.queGuardaKiji,
        subtitle: tx.sinCuentasSinAnunciosYSin,
        keywords: const ['datos', 'telemetria', 'cuenta', 'transparencia'],
        builder: (context, ref) => ListTile(
          leading: Icon(Icons.verified_user_outlined, color: KijiColors.cyan),
          title: Text(tx.queGuardaKiji),
          subtitle: Text(tx.sinCuentasSinAnunciosYSin2),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.guardarBusquedasRecientes,
        subtitle: tx.guardarBusquedasRecientesNota,
        keywords: const ['busqueda', 'historial', 'recientes', 'search', 'history'],
        builder: (context, ref) => SwitchListTile(
          key: const Key('settings-search-history'),
          secondary: const Icon(Icons.history_rounded),
          title: Text(tx.guardarBusquedasRecientes),
          subtitle: Text(tx.guardarBusquedasRecientesNota),
          value: ref.watch(settingsProvider.select((s) => s.searchHistoryOn)),
          onChanged: (on) => setSearchHistoryOn(ref, on),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.letrasYTraduccion,
        subtitle: tx.queSeEnviaAlBuscarO,
        keywords: const ['letras', 'traduccion', 'gemini', 'clave'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.lyrics_outlined),
          title: Text(tx.letrasYTraduccion),
          subtitle: Text(tx.alAbrirUnaLetraCadaFuente),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.actualizacionesYGithub,
        subtitle: tx.queVeGithubCuandoKijiBusca,
        keywords: const ['github', 'actualizaciones', 'version'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.system_update_alt_rounded),
          title: Text(tx.actualizacionesYGithub),
          subtitle: Text(tx.privacidadActualizaciones),
        ),
      ),
      // Descifrador actualizable (0.9.1): prendido de fábrica, se puede apagar.
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.actualizarElDescifrador,
        subtitle: tx.actualizarElDescifradorNota,
        keywords: const ['solver', 'descifrador', 'decoder', 'github', 'firma', 'youtube'], // l10n-ignore
        builder: (context, ref) => SwitchListTile(
          key: const Key('settings-solver-updates'),
          secondary: const Icon(Icons.key_outlined),
          title: Text(tx.actualizarElDescifrador),
          subtitle: Text(tx.actualizarElDescifradorNota),
          isThreeLine: true,
          value: ref.watch(settingsProvider.select((s) => s.solverUpdates)),
          onChanged: (on) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(solverUpdates: on)),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.recomendacionesDeInicio,
        subtitle: tx.queSeLePideAYoutube,
        keywords: const ['recomendaciones', 'descubri', 'mezcla', 'relacionadas', 'youtube'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.auto_awesome_outlined),
          title: Text(tx.recomendacionesDeInicio),
          subtitle: Text(tx.tuGustoSeCalculaEnEste),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.borrarLasBusquedasRecientes,
        subtitle: tx.lasQueAparecenEnBuscarAntes,
        keywords: const ['busquedas', 'recientes', 'borrar', 'buscar'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.manage_search_rounded),
          title: Text(tx.borrarLasBusquedasRecientes),
          subtitle: Text(tx.guardadasEnEsteDispositivo(ref.watch(searchHistoryProvider).length)),
          onTap: () {
            ref.read(searchHistoryProvider.notifier).clear();
            _done(context, tx.busquedasBorradas);
          },
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.borrarElHistorialDeEscucha,
        subtitle: tx.vaciaEscuchadoRecientementeYParaTi,
        keywords: const ['historial', 'recientes', 'borrar'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.history_toggle_off_rounded),
          title: Text(tx.borrarElHistorialDeEscucha),
          subtitle: Text(tx.cancionesRecordadas(ref.watch(listeningHistoryProvider).length)),
          onTap: () => _confirm(
            context,
            title: tx.borrarElHistorial,
            message: tx.inicioDejaDeMostrarEscuchadoRecientement,
            action: tx.borrar,
            onConfirm: () async {
              await ref.read(listeningHistoryProvider.notifier).clear();
              if (context.mounted) _done(context, tx.historialBorrado);
            },
          ),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.datosDelReproductorDeYoutubeGithub,
        subtitle: tx.queSeConsultaParaPoderDescifrar,
        keywords: const ['github', 'zemer', 'cipher', 'reproductor', 'extractor'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.memory_rounded),
          title: Text(tx.datosDelReproductorDeYoutubeGithub),
          subtitle: Text(tx.youtubeCambiaSuReproductorCadaPocos),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.pruebasAutomaticasDelExtractor,
        subtitle: tx.cada12HPruebaLasFormas,
        keywords: const ['extractor', 'salud', 'pruebas', 'youtube', 'automatico'],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.pruebasAutomaticasDelExtractor),
          subtitle: Text(tx.alAbrirKijiSiPasaron12),
          value: ref.watch(settingsProvider).autoExtractorTests,
          onChanged: (value) =>
              ref.read(settingsProvider.notifier).update((s) => s.copyWith(autoExtractorTests: value)),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.saludDelExtractor,
        subtitle: tx.comoEstaFuncionandoYoutubeHoy,
        keywords: const ['youtube', 'extractor', 'diagnostico'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.health_and_safety_outlined),
          title: Text(tx.saludDelExtractor),
          subtitle: Text(tx.comoEstaFuncionandoYoutubeHoy),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => ExtractorHealthScreen.open(context),
        ),
      ),
      // Cuenta de YouTube Music (opcional): su propia sección, clara.
      SettingOption(
        section: SettingsSection.account,
        title: tx.cuentaYoutubeMusic,
        subtitle: tx.cuentaOpcionalNota,
        keywords: ['cuenta', 'account', 'google', 'youtube', 'login', tx.iniciarSesion2, tx.cerrarSesion, 'edad'], // l10n-ignore
        builder: (context, ref) => const AccountStatusTile(),
      ),
      // Scrobbling a ListenBrainz (0.9): opcional, con el token del usuario.
      SettingOption(
        section: SettingsSection.account,
        title: tx.scrobblingListenBrainz,
        subtitle: tx.scrobblingListenBrainzNota,
        keywords: const ['scrobble', 'scrobbling', 'listenbrainz', 'lastfm', 'historial', 'history'], // l10n-ignore
        builder: (context, ref) => const ListenBrainzTile(),
      ),
      // Scrobbling a Last.fm (1.0): opcional, apagado de fábrica, con aviso de qué se manda.
      SettingOption(
        section: SettingsSection.account,
        title: tx.scrobblingLastFm,
        subtitle: tx.scrobblingLastFmNota,
        keywords: const ['scrobble', 'scrobbling', 'lastfm', 'last.fm', 'audioscrobbler'], // l10n-ignore
        builder: (context, ref) => const LastFmTile(),
      ),
      SettingOption(
        section: SettingsSection.account,
        title: tx.sincronizarConYoutube,
        subtitle: tx.sincronizarConYoutubeNota,
        keywords: const ['sincronizar', 'sync', 'me gusta', 'likes', 'playlists', 'youtube music'], // l10n-ignore
        builder: (context, ref) => const SyncSwitchTile(),
      ),
      SettingOption(
        section: SettingsSection.account,
        title: tx.sincronizarAhora,
        subtitle: tx.todaviaNoSeSincronizo,
        keywords: const ['sincronizar ahora', 'sync now', 'última', 'last'], // l10n-ignore
        builder: (context, ref) => const SyncNowTile(),
      ),
      // Registros e informes.
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.guardarUnRegistroEnEsteDispositivo,
        subtitle: tx.ayudaAEntenderUnaFallaSin,
        keywords: const ['registro', 'log', 'errores', 'fallas', 'informe'],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.guardarUnRegistroEnEsteDispositivo),
          subtitle: Text(tx.ayudaAEntenderUnaFallaSin),
          value: ref.watch(settingsProvider.select((s) => s.saveLogs)),
          onChanged: (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(saveLogs: v)),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.ofrecerUnInformeCuandoAlgoFalla,
        subtitle: tx.kijiPreguntaSiQuieresAvisarAl,
        keywords: const ['error', 'informe', 'github', 'reportar', 'fallas'],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.ofrecerUnInformeCuandoAlgoFalla),
          subtitle: Text(tx.kijiPreguntaSiQuieresAvisarAl),
          value: ref.watch(settingsProvider.select((s) => s.offerErrorReports)),
          onChanged: (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(offerErrorReports: v)),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.verElRegistroYLosInformes,
        subtitle: tx.leerElRegistroDescargarUnInforme,
        keywords: const ['registro', 'log', 'informe', 'txt', 'github', 'issue'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.description_outlined),
          title: Text(tx.verElRegistroYLosInformes),
          subtitle: Text(tx.leerElRegistroDescargarUnInforme),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => ReportsScreen.open(context),
        ),
      ),
      // Herramientas de desarrollo: solo en Kiji Dev.
      if (isDevBuild)
        SettingOption(
          section: SettingsSection.developer,
          title: tx.herramientasDeDesarrollo,
          subtitle: tx.registroEnVivoExtractorCacheY,
          keywords: const ['dev', 'registro', 'log', 'diagnostico', 'cache'],
          builder: (context, ref) => ListTile(
            leading: const Icon(Icons.terminal_rounded),
            title: Text(tx.herramientasDeDesarrollo),
            subtitle: Text(tx.registroEnVivoExtractorCacheY),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => DevToolsScreen.open(context),
          ),
        ),
      // Actualizaciones
      SettingOption(
        section: SettingsSection.about,
        title: tx.buscarActualizaciones,
        subtitle: tx.unaVezPorDiaPreguntaA,
        keywords: const ['version', 'nueva', 'github', 'novedades', 'actualizar'],
        builder: (context, ref) => SwitchListTile(
          title: Text(tx.buscarActualizaciones),
          subtitle: Text(tx.unaVezPorDiaPreguntaA2),
          value: ref.watch(settingsProvider).checkUpdates,
          onChanged: (value) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(checkUpdates: value)),
        ),
      ),
      SettingOption(
        section: SettingsSection.about,
        title: tx.canalDeActualizaciones,
        subtitle: tx.canalNota,
        keywords: const ['canal', 'channel', 'beta', 'estable', 'stable', 'prueba', 'pre-release'], // l10n-ignore
        builder: (context, ref) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            choiceTile<String>(
              context,
              icon: Icons.alt_route_rounded,
              title: tx.canalDeActualizaciones,
              value: ref.watch(settingsProvider.select((s) => s.updateChannel)),
              options: AppSettings.updateChannels,
              label: (option) => option == 'beta' ? tx.canalBeta : tx.canalEstable,
              onChanged: (value) => unawaited(ref.read(updateProvider.notifier).setChannel(value)),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(56, 0, 16, 10),
              child: Text(tx.canalNota, style: TextStyle(color: KijiColors.muted, fontSize: 13, height: 1.4)),
            ),
          ],
        ),
      ),
      SettingOption(
        section: SettingsSection.about,
        title: tx.versionDeKiji,
        subtitle: tx.buscarAhoraYVerLasNovedades,
        keywords: ['version', tx.buscarAhora, 'novedades'],
        builder: (context, ref) => const UpdateStatusTile(),
      ),
      // Copia de seguridad
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.importarDesdeOtraApp,
        subtitle: tx.echoMetrolistInnertuneOutertuneM3uExport,
        keywords: const ['backup', 'respaldo', 'importar', 'exportar', 'spotify', 'csv', 'm3u', 'metrolist', 'echo'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.download_rounded),
          title: Text(tx.importarDesdeOtraApp),
          subtitle: Text(tx.playlistsMeGustaEHistorialDe),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => ImportScreen.open(context),
        ),
      ),
      SettingOption(
        section: SettingsSection.privacy,
        title: tx.copiaDeSeguridadDeKiji,
        subtitle: tx.copiaDiariaAutomaticaEnDocumentosKiji,
        keywords: const ['backup', 'respaldo', 'copia', 'restaurar', 'recuperar'],
        builder: (context, ref) {
          final last = ref.watch(backupProvider.select((b) => b.lastBackup));
          final auto = ref.watch(settingsProvider.select((s) => s.autoBackup));
          return ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: Text(tx.copiaDeSeguridadDeKiji),
            subtitle: Text(
              [
                auto ? tx.copiaAutomaticaDiaria : tx.copiaAutomaticaApagada,
                last == null ? tx.todaviaSinCopias : tx.ultima(describeDate(last, DateTime.now())),
              ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => BackupScreen.open(context),
          );
        },
      ),
      // Acerca de
      SettingOption(
        section: SettingsSection.about,
        title: 'Kiji Player', // l10n-ignore
        subtitle: tx.softwareLibreGpl30,
        keywords: const ['version', 'licencia', 'gpl'],
        builder: (context, ref) => ListTile(
          leading: const KijiLogo(size: 40),
          title: Text('${isDevBuild ? 'Kiji Dev' : 'Kiji Player'} $kijiVersionLabel'), // l10n-ignore
          subtitle: Text(tx.canalCompiladaElSoftwareLibreGpl(kijiChannel, kijiBuildDateLabel)),
          isThreeLine: true,
        ),
      ),
      SettingOption(
        section: SettingsSection.about,
        title: tx.paginaOficial,
        subtitle: tx.paginaOficialDescripcion,
        keywords: const ['web', 'pagina', 'sitio', 'descargar', 'website', 'page'],
        builder: (context, ref) => ListTile(
          key: const Key('settings-official-page'),
          leading: const Icon(Icons.public_rounded),
          title: Text(tx.paginaOficial),
          subtitle: Text(tx.paginaOficialDescripcion),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: openOfficialPage,
        ),
      ),
      // La política de privacidad (en la página, en el idioma de la app). Solo abre el enlace.
      SettingOption(
        section: SettingsSection.about,
        title: tx.politicaDePrivacidad,
        subtitle: tx.politicaDePrivacidadDescripcion,
        keywords: const ['privacidad', 'privacy', 'datos', 'data', 'politica', 'policy'],
        builder: (context, ref) => ListTile(
          key: const Key('settings-privacy-policy'),
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(tx.politicaDePrivacidad),
          subtitle: Text(tx.politicaDePrivacidadDescripcion),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: openPrivacyPolicy,
        ),
      ),
      SettingOption(
        section: SettingsSection.about,
        title: tx.queHayDeNuevo,
        subtitle: tx.queHayDeNuevoDescripcion,
        keywords: const ['changelog', 'novedades', 'cambios', 'version', 'whats new', 'nuevo', 'new'], // l10n-ignore
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.auto_awesome_outlined),
          title: Text(tx.queHayDeNuevo),
          subtitle: Text(tx.queHayDeNuevoDescripcion),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => WhatsNewScreen.open(context),
        ),
      ),
      SettingOption(
        section: SettingsSection.about,
        title: tx.verBienvenidaOtraVez,
        subtitle: tx.verBienvenidaOtraVezTexto,
        keywords: const ['bienvenida', 'welcome', 'inicio', 'tutorial'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.waving_hand_outlined),
          title: Text(tx.verBienvenidaOtraVez),
          subtitle: Text(tx.verBienvenidaOtraVezTexto),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => WelcomeScreen.open(context),
        ),
      ),
      SettingOption(
        section: SettingsSection.about,
        title: tx.creditos,
        subtitle: tx.losProyectosLibresEnLosQue,
        keywords: const ['echo', 'metrolist', 'licencias', 'agradecimientos'],
        builder: (context, ref) => ListTile(
          leading: const Icon(Icons.favorite_outline_rounded),
          title: Text(tx.creditos),
          subtitle: Text(tx.losProyectosLibresEnLosQue),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => CreditsScreen.open(context),
        ),
      ),
    ];
  }

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
    required Future<void> Function() onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tx.cancelar)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    );
    if (confirmed == true) await onConfirm();
  }

  /// Al prender "Descargar lo que me gusta" se pregunta por las que ya tenían me gusta: de
  /// fábrica solo se bajan las nuevas (nada de cientos de descargas de golpe sin avisar).
  Future<void> _setDownloadLiked(BuildContext context, WidgetRef ref, bool value) async {
    await ref.read(settingsProvider.notifier).update((s) => s.copyWith(downloadLiked: value));
    if (!value) return;
    final downloads = ref.read(downloadsProvider);
    final missing = [
      for (final track in ref.read(favoritesProvider).values)
        if (track.youtubeVideoId case final id?)
          if (!downloads.completed.containsKey(id) && !downloads.active.containsKey(id)) track,
    ];
    if (missing.isEmpty || !context.mounted) return;
    final all = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(tx.tambienLasQueYaTeGustan),
        content: Text(tx.tambienLasQueYaTeGustanTexto(missing.length)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tx.soloLasNuevas)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(tx.tambienEsasN(missing.length))),
        ],
      ),
    );
    if (all == true) ref.read(autoDownloadsProvider.notifier).enqueue(missing);
  }

  void _done(BuildContext context, String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Tema y acento solo cambian Nocturne: en Grafito y Papel la opción se ve apagada y dice por qué.
/// null en Nocturne.
Widget? _onlyInNocturne(WidgetRef ref, IconData icon, String title) {
  if (ref.watch(settingsProvider.select((s) => s.style)) == KijiStyle.nocturne.name) return null;
  return ListTile(enabled: false, leading: Icon(icon), title: Text(title), subtitle: Text(tx.soloEnNocturne));
}

/// Una opción con varias alternativas (formato de hora, tema, acento…): muestra la elegida y,
/// al tocarla, una lista para cambiarla.
Widget choiceTile<T>(
  BuildContext context, {
  required IconData icon,
  required String title,
  required T value,
  required List<T> options,
  required String Function(T option) label,
  required void Function(T value) onChanged,
}) {
  return ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(label(value)),
    onTap: () async {
      final picked = await showDialog<T>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(title),
          children: [
            RadioGroup<T>(
              groupValue: value,
              onChanged: (value) => Navigator.pop(context, value),
              child: Column(
                children: [for (final option in options) RadioListTile<T>(value: option, title: Text(label(option)))],
              ),
            ),
          ],
        ),
      );
      if (picked != null && picked != value) onChanged(picked);
    },
  );
}

/// Tarjeta de una sección: ícono, nombre y descripción corta.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.onTap, this.selected = false});

  final SettingsSection section;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Glass(
      blur: false,
      radius: KijiRadii.tile,
      child: ListTile(
        key: ValueKey('seccion-${section.name}'),
        selected: selected,
        selectedTileColor: KijiColors.violet.withValues(alpha: 0.14),
        selectedColor: KijiColors.text,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Icon(section.icon, color: KijiColors.cyan),
        title: Text(section.label, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(section.description, style: TextStyle(color: KijiColors.muted)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

/// Una sección de Configuración en su propia pantalla (teléfono).
class SettingsSectionScreen extends StatelessWidget {
  const SettingsSectionScreen({super.key, required this.section, required this.options, this.highlight});

  final SettingsSection section;
  final List<SettingOption> Function() options;
  final String? highlight;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: BarTitle(section.label)),
    body: SettingsSectionView(section: section, options: options, highlight: highlight),
  );
}

/// Los ajustes de una sección. Si viene de una búsqueda, va hasta [highlight] y lo resalta un
/// momento.
class SettingsSectionView extends ConsumerStatefulWidget {
  const SettingsSectionView({
    super.key,
    required this.section,
    required this.options,
    this.highlight,
    this.showTitle = false,
  });

  final SettingsSection section;
  final List<SettingOption> Function() options;
  final String? highlight;

  /// En la PC, el nombre y la descripción de la sección arriba (en el teléfono van en la barra).
  final bool showTitle;

  @override
  ConsumerState<SettingsSectionView> createState() => _SettingsSectionViewState();
}

class _SettingsSectionViewState extends ConsumerState<SettingsSectionView> {
  final _target = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.highlight == null) return;
    // Espera a que la pantalla termine de entrar y lleva el ajuste a la vista.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final target = _target.currentContext;
      if (target == null || !target.mounted) return;
      await Scrollable.ensureVisible(
        target,
        alignment: 0.3,
        duration: KijiEffects.still(target) ? Duration.zero : KijiMotion.emphasized,
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.options().where((o) => o.section == widget.section).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      children: [
        if (widget.showTitle) ...[
          Row(
            children: [
              Icon(widget.section.icon, color: KijiColors.cyan),
              const SizedBox(width: 10),
              Expanded(child: Text(widget.section.label, style: KijiText.title(size: 22))),
            ],
          ),
          const SizedBox(height: 4),
          Text(widget.section.description, style: TextStyle(color: KijiColors.muted)),
          const SizedBox(height: 14),
        ],
        Glass(
          blur: false,
          radius: KijiRadii.tile,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                for (final option in options)
                  option.title == widget.highlight
                      ? SettingHighlight(key: _target, child: option.builder(context, ref))
                      : option.builder(context, ref),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Resalta un ajuste un momento (el que se tocó en la búsqueda): un fondo del acento que se
/// desvanece. Con "Reducir animaciones", se ve fijo un instante y se va sin fundido.
class SettingHighlight extends StatefulWidget {
  const SettingHighlight({super.key, required this.child});

  static const duration = Duration(milliseconds: 2200);

  final Widget child;

  @override
  State<SettingHighlight> createState() => _SettingHighlightState();
}

class _SettingHighlightState extends State<SettingHighlight> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: SettingHighlight.duration)..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = KijiEffects.still(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        // Fijo los primeros 2/3 y después se desvanece (o se corta, sin animaciones).
        final t = _c.value;
        final strength = t < 0.66 ? 1.0 : (still ? 0.0 : 1 - (t - 0.66) / 0.34);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: KijiColors.violet.withValues(alpha: 0.16 * strength),
            border: Border(
              left: BorderSide(color: KijiColors.violet.withValues(alpha: strength), width: 3),
            ),
          ),
          child: child,
        );
      },
      // Material propio: el efecto al tocar y los interruptores se pintan encima del resaltado.
      child: Material(type: MaterialType.transparency, child: widget.child),
    );
  }
}
