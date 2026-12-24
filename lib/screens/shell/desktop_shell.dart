import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiji_player/features/phone_sync/presentation/phone_sync_screen.dart';
import '../../features/desktop/mini_mode.dart';

import '../../features/style/presentation/custom_background.dart';
import '../../features/equalizer/presentation/sound_screen.dart';
import '../../features/equalizer/data/equalizer_notifier.dart';
import '../../features/sleep_timer/presentation/timer_waveform.dart';
import '../../features/lyrics/presentation/lyrics_screen.dart';
import '../../features/playlists/playlists_provider.dart';
import '../../features/playlists/presentation/playlist_screens.dart';
import '../../features/queue/presentation/queue_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/sleep_timer/presentation/sleep_timer_sheet.dart';
import '../../features/sleep_timer/sleep_timer_provider.dart';
import '../../features/extractor/data/path_health.dart';
import '../../features/yt_music/presentation/extractor_health_screen.dart';
import '../../providers/playback_provider.dart';
import '../../providers/shell_provider.dart';
import '../../theme/kiji_tokens.dart';
import '../../utils/duration_formatter.dart';
import '../../widgets/album_cover.dart';
import '../../widgets/nocturne/glass.dart';
import '../home/home_screen.dart';
import '../home/home_v1_sections.dart' show SonandoCard;
import '../player/immersive_player.dart' show LyricsPreview;
import '../../features/settings/data/settings_store.dart';
import '../player/player_screen.dart';
import 'pill_nav_bar.dart';
import '../../features/customize/presentation/track_text.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// "A continuación" visible en la PC (el botón Cola de la barra lo oculta).
final queuePanelVisibleProvider = StateProvider<bool>((ref) => true);

/// Diseño de PC, desde 1000 px de ancho: barra lateral, contenido al
/// centro con buscador (Ctrl K), panel "A continuación" y barra del
/// reproductor abajo.
class DesktopShell extends ConsumerWidget {
  const DesktopShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showQueue = ref.watch(queuePanelVisibleProvider);
    final hasTrack = ref.watch(playbackProvider.select((p) => p.track != null));

    return Scaffold(
      backgroundColor: ref.watch(hasCustomBackgroundProvider) ? Colors.transparent : null,
      // Tableta en horizontal: el teclado va encima. Achicar todo dejaba la barra, la cola y el buscador sin lugar.
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(width: 240, child: _Sidebar()),
                  VerticalDivider(width: 1, color: KijiColors.glassBorder),
                  const Expanded(
                    child: Column(
                      children: [
                        _SearchBarHint(),
                        Expanded(child: ShellTabContent()),
                      ],
                    ),
                  ),
                  if (showQueue) ...[
                    VerticalDivider(width: 1, color: KijiColors.glassBorder),
                    const SizedBox(width: 320, child: _QueuePanel()),
                  ],
                ],
              ),
            ),
            if (hasTrack) const _PlayerBar(),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(shellTabProvider);
    // Solo las de Kiji: las de YouTube Music tienen su sección en la Biblioteca (0.9).
    final playlists = [
      for (final pl in ref.watch(playlistsProvider))
        if (pl.yt == null) pl,
    ];
    // Una sola lista que se desplaza: en ventanas bajas, lo de abajo (Configuración, Salud) ya no
    // se sale de la ventana. En las altas, SliverFillRemaining lo deja pegado abajo como antes.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: CustomScrollView(
        slivers: [
          SliverList.list(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 24),
                child: GradientText('Kiji', style: KijiText.title(size: 32)), // l10n-ignore
              ),
              for (final destination in ShellDestination.all)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _SidebarItem(
                    destination: destination,
                    selected: destination.tab == current,
                    onTap: () => selectShellTab(ref, destination.tab),
                  ),
                ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 8),
                child: Text(tx.tusListas, style: KijiText.mono(size: 11)),
              ),
              if (playlists.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(tx.tusPlaylistsVanAAparecerAqui, style: TextStyle(color: KijiColors.muted, fontSize: 13)),
                ),
            ],
          ),
          SliverList.builder(
            itemCount: playlists.length,
            itemBuilder: (context, i) => ListTile(
              dense: true,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KijiRadii.tile)),
              leading: Icon(Icons.queue_music_rounded, size: 20, color: KijiColors.violet),
              title: Text(playlists[i].name, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => PlaylistScreen.open(context, playlists[i].id),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                ListTile(
                  // El alto que ListTile dice necesitar no cuenta este margen: con letra grande la columna se desbordaba.
                  minVerticalPadding: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KijiRadii.tile)),
                  leading: Icon(Icons.settings_outlined, color: KijiColors.muted),
                  // En una línea: «Configuración» se partía con letra grande.
                  title: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(tx.settingsTitle, maxLines: 1),
                  ),
                  onTap: () => SettingsScreen.open(context),
                ),
                const SizedBox(height: 8),
                const PhoneSyncIndicator(),
                const _HealthBox(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.destination, required this.selected, required this.onTap});

  final ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(KijiRadii.tile),
      child: Ink(
        decoration: BoxDecoration(
          gradient: selected ? KijiColors.accentGradient : null,
          borderRadius: BorderRadius.circular(KijiRadii.tile),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KijiRadii.tile)),
          selected: selected,
          leading: Icon(destination.icon, color: selected ? KijiColors.onAccent : KijiColors.muted),
          title: Text(
            destination.labelOf(context),
            style: TextStyle(
              color: selected ? KijiColors.onAccent : KijiColors.text,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

/// Cajita "Salud del Extractor" al pie de la barra lateral.
class _HealthBox extends StatelessWidget {
  const _HealthBox();

  @override
  Widget build(BuildContext context) {
    final health = PathHealth.instance;
    return ListenableBuilder(
      listenable: health,
      builder: (context, _) {
        final working = health.all.entries.where((e) => e.value.working).map((e) => e.key);
        final anyUsed = health.all.isNotEmpty;
        final summary = working.isNotEmpty
            ? tx.youtubeFuncionaNFormas(working.length)
            : anyUsed
            ? tx.youtubeConProblemas
            : tx.sinUsarTodavia;
        return Glass(
          blur: false,
          radius: KijiRadii.tile,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => ExtractorHealthScreen.open(context),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 10,
                      color: working.isNotEmpty
                          ? Colors.greenAccent
                          : (anyUsed ? Colors.orangeAccent : KijiColors.muted),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tx.saludDelExtractor2, style: KijiText.mono(size: 9)),
                          const SizedBox(height: 2),
                          Text(summary, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Buscador de arriba: un toque (o Ctrl K) lleva a la pestaña Buscar.
class _SearchBarHint extends ConsumerWidget {
  const _SearchBarHint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(shellTabProvider) == ShellTab.search) return const SizedBox(height: 12);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: GradientBorder(
        radius: KijiRadii.pill,
        fill: KijiColors.surface,
        child: InkWell(
          onTap: () {
            ref.read(shellTabProvider.notifier).state = ShellTab.search;
            WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(searchFocusProvider).requestFocus());
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: KijiColors.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(tx.buscarCancionesArtistas2, style: TextStyle(color: KijiColors.muted)),
                ),
                Text('Ctrl K', style: KijiText.mono(size: 11)), // l10n-ignore
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pestaña elegida del panel derecho (0 Sonando, 1 Letra, 2 Cola). Empieza en la cola, como antes.
final rightPanelTabProvider = StateProvider<int>((ref) => 2);

/// Panel derecho de la PC (1.0): Sonando, Letra y Cola.
class _QueuePanel extends ConsumerWidget {
  const _QueuePanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(rightPanelTabProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: SegmentedButton<int>(
            key: const Key('right-panel-tabs'),
            showSelectedIcon: false,
            segments: [
              // En un solo renglón («Now playing» no entraba): si hace falta, se achica.
              for (final (i, name) in [tx.sonando, tx.letra, tx.cola].indexed)
                ButtonSegment(
                  value: i,
                  label: FittedBox(fit: BoxFit.scaleDown, child: Text(name, softWrap: false)),
                ),
            ],
            selected: {tab},
            onSelectionChanged: (value) => ref.read(rightPanelTabProvider.notifier).state = value.first,
          ),
        ),
        Expanded(
          child: switch (tab) {
            0 => const _NowPlayingTab(),
            1 => const _LyricsTab(),
            _ => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Text(tx.aContinuacion, style: KijiText.title(size: 18)),
                ),
                const Expanded(child: QueueList(padding: EdgeInsets.only(bottom: 16))),
              ],
            ),
          },
        ),
      ],
    );
  }
}

class _NowPlayingTab extends ConsumerWidget {
  const _NowPlayingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(playbackProvider.select((p) => p.track));
    if (track == null) {
      return Center(
        child: Text(tx.eligeUnaCancion, style: TextStyle(color: KijiColors.muted)),
      );
    }
    return LayoutBuilder(
      builder: (context, box) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        children: [
          Center(
            child: TrackArtwork(
              track: track,
              size: box.maxWidth - 40,
              radius: KijiLook.cover(KijiRadii.cover),
              showDownloadState: false,
            ),
          ),
          const SizedBox(height: 16),
          const SonandoCard(),
          if (ref.watch(settingsProvider.select((s) => s.playerLyrics))) ...[
            const SizedBox(height: 16),
            LyricsPreview(track: track, size: 18),
          ],
        ],
      ),
    );
  }
}

/// La letra en el panel: solo si la persona la pidió (la letra nunca se busca sola).
class _LyricsTab extends ConsumerWidget {
  const _LyricsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(playbackProvider.select((p) => p.track));
    if (track == null) {
      return Center(
        child: Text(tx.eligeUnaCancion, style: TextStyle(color: KijiColors.muted)),
      );
    }
    if (!ref.watch(settingsProvider.select((s) => s.playerLyrics))) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lyrics_outlined, size: 40, color: KijiColors.muted),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('right-panel-show-lyrics'),
              onPressed: () => ref.read(settingsProvider.notifier).update((s) => s.copyWith(playerLyrics: true)),
              child: Text(tx.mostrarLaLetraAqui),
            ),
            const SizedBox(height: 8),
            Text(
              tx.mostrarLaLetraAquiNota,
              textAlign: TextAlign.center,
              style: TextStyle(color: KijiColors.muted, fontSize: 12),
            ),
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        LyricsPreview(track: track, size: 22, lines: 6),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => LyricsScreen.open(context),
            icon: const Icon(Icons.open_in_full_rounded, size: 18),
            label: Text(tx.letra),
          ),
        ),
      ],
    );
  }
}

/// Barra del reproductor de la PC: carátula y título, controles con la onda,
/// volumen, Letra y Cola.
class _PlayerBar extends ConsumerWidget {
  const _PlayerBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Solo canción y volumen: los tiempos se redibujan aparte con cada avance.
    final playback = ref.watch(playbackProvider.select((s) => (track: s.track, volume: s.volume)));
    final track = playback.track!;
    final notifier = ref.read(playbackProvider.notifier);
    final showQueue = ref.watch(queuePanelVisibleProvider);

    // Isla (1.0): una cápsula que flota sobre el fondo, con un tinte del color de la portada.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: AnimatedContainer(
        key: const Key('player-island'),
        duration: KijiMotion.normal,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(KijiRadii.pill),
          gradient: LinearGradient(
            colors: [
              Color.alphaBlend(track.coverColor.withValues(alpha: 0.16), KijiColors.surface),
              KijiColors.surface,
            ],
          ),
          border: Border.all(color: KijiColors.glassBorder),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 8)),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
        child: Row(
          children: [
            SizedBox(
              width: 280,
              child: InkWell(
                borderRadius: BorderRadius.circular(KijiRadii.tile),
                onTap: () => PlayerScreen.open(context),
                child: Row(
                  children: [
                    TrackArtwork(track: track, size: 52, radius: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TrackTitleText(
                            track,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TrackArtistText(
                            track,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: KijiColors.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PlaybackControlsRow(compact: true),
                  Consumer(
                    builder: (context, ref, waveform) {
                      final time = ref.watch(
                        playbackProvider.select((s) => (position: s.position, duration: s.duration)),
                      );
                      return Row(
                        children: [
                          Text(formatDuration(time.position), style: KijiText.mono(size: 11)),
                          const SizedBox(width: 10),
                          waveform!,
                          const SizedBox(width: 10),
                          Text(formatDuration(time.duration), style: KijiText.mono(size: 11)),
                        ],
                      );
                    },
                    child: const Expanded(child: TimerWaveform(height: 28, barWidth: 2)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Icon(Icons.volume_up_rounded, color: KijiColors.muted, size: 20),
            SizedBox(
              width: 120,
              child: Slider(
                value: playback.volume,
                onChanged: (value) => notifier.changeVolume(value - playback.volume),
                semanticFormatterCallback: (value) => tx.volumen((value * 100).round()),
              ),
            ),
            IconButton(
              tooltip: tx.letra,
              onPressed: () => LyricsScreen.open(context),
              icon: const Icon(Icons.lyrics_outlined),
              color: KijiColors.muted,
            ),
            IconButton(
              tooltip: tx.sonido,
              onPressed: () => SoundScreen.open(context),
              icon: const Icon(Icons.graphic_eq_rounded),
              color: ref.watch(equalizerProvider.select((e) => e.settings.enabled))
                  ? KijiColors.cyan
                  : KijiColors.muted,
            ),
            IconButton(
              tooltip: ref.watch(sleepTimerProvider) == null ? tx.temporizador : tx.temporizadorActivo2,
              onPressed: () => showSleepTimerSheet(context),
              icon: const Icon(Icons.bedtime_outlined),
              color: ref.watch(sleepTimerProvider) == null ? KijiColors.muted : KijiColors.cyan,
            ),
            IconButton(
              tooltip: showQueue ? tx.ocultarLaCola : tx.mostrarLaCola,
              onPressed: () => ref.read(queuePanelVisibleProvider.notifier).state = !showQueue,
              icon: const Icon(Icons.queue_music_rounded),
              color: showQueue ? KijiColors.cyan : KijiColors.muted,
            ),
            IconButton(
              key: const Key('mini-mode-enter'),
              tooltip: tx.modoMini,
              onPressed: () => ref.read(miniModeProvider.notifier).enter(),
              icon: const Icon(Icons.picture_in_picture_alt_rounded),
              color: KijiColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}
