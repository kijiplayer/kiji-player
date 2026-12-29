import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/playback_extras/car_mode.dart';

import '../../features/audio_quality/presentation/track_info_screen.dart';
import '../../features/equalizer/presentation/sound_screen.dart';
import '../../features/equalizer/data/equalizer_notifier.dart';
import '../../features/sleep_timer/presentation/timer_waveform.dart';
import '../../features/downloads/presentation/download_button.dart';
import '../../features/favorites/favorites.dart';
import '../../features/customize/presentation/track_style_sheet.dart';
import '../../features/lyrics/presentation/lyrics_fullscreen.dart';
import '../../features/style/presentation/custom_background.dart';
import '../../features/lyrics/presentation/lyrics_screen.dart';
import '../../features/lyrics/presentation/lyrics_views.dart' show ChromeAutoHide, HideWhenIdle;
import '../../features/settings/data/settings_store.dart';
import '../../features/sleep_timer/presentation/sleep_timer_sheet.dart';
import '../../features/sleep_timer/sleep_timer_provider.dart';
import '../../features/theater/presentation/theater_effects.dart';
import '../../features/theater/presentation/theater_stage.dart';
import '../../features/queue/presentation/queue_screen.dart';
import '../../features/yt_music/presentation/extractor_health_screen.dart';
import '../../models/track.dart';
import '../../providers/appearance_provider.dart';
import '../../providers/downloads_provider.dart';
import '../../providers/playback_provider.dart';
import '../../features/style/presentation/vinyl_cover.dart';
import '../../theme/kiji_tokens.dart';
import '../../utils/duration_formatter.dart';
import '../../widgets/album_cover.dart';
import '../../widgets/global_mini_player.dart';
import '../../widgets/mini_player.dart' show coverHeroTag;
import 'immersive_player.dart';
import 'lyrics_swipe.dart';
import 'player_motion.dart';
import 'museum.dart';
import '../../widgets/nocturne/breathing_play_button.dart';
import '../../widgets/nocturne/micro_motion.dart';
import '../../widgets/nocturne/glass.dart';
import '../../widgets/nocturne/loading_ring.dart';
import '../../widgets/nocturne/waveform_progress.dart' show waveformBars;
import '../../features/customize/presentation/track_text.dart';
import '../../features/playlists/presentation/playlist_screens.dart';
import '../../features/moments/presentation/moment_marks.dart';

import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/widgets/nocturne/kiji_sheet.dart';
import '../../widgets/centered_message.dart';

/// De dónde sale la canción, para "REPRODUCIENDO DESDE". Con [origin] (de dónde empezó a sonar),
/// ese manda: si la canción se descarga sola a mitad, sigue diciendo "YouTube Music". Con [from]
/// (la playlist, álbum o artista de donde salió la cola), se muestra su nombre.
String playingFromLabel(Track track, {required bool downloaded, AudioOrigin? origin, String? from}) {
  if (from != null && from.trim().isNotEmpty) return from.trim().toUpperCase();
  if (track.source == TrackSource.local || origin == AudioOrigin.local) return tx.tuBiblioteca;
  if (track.source == TrackSource.remote) {
    return (track.id.startsWith('ia-') ? tx.musicaLibreFlac : tx.servidoresYCarpetasEnRed).toUpperCase(); // l10n-ignore
  }
  if (origin != null) return origin == AudioOrigin.download ? tx.descargadas2 : 'YOUTUBE MUSIC'; // l10n-ignore
  if (downloaded) return tx.descargadas2;
  return 'YOUTUBE MUSIC'; // l10n-ignore
}

/// El menú «Más opciones» del reproductor (también desde el reproductor inmersivo).
/// [tools]: con Sonido, temporizador, momento, playlist y ficha (el inmersivo no los tiene a la vista).
void showPlayerMenu(BuildContext context, WidgetRef ref, Track track, {bool tools = false}) =>
    _TopBar.showMenu(context, ref, track, tools: tools);

/// Reproductor a pantalla completa (Kiji Nocturne).
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: KijiRoutes.player),
        fullscreenDialog: true,
        // La carátula del mini-reproductor se expande hasta la del reproductor.
        transitionDuration: KijiMotion.emphasized,
        reverseTransitionDuration: KijiMotion.normal,
        pageBuilder: (context, animation, secondaryAnimation) => const PlayerScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          if (MediaQuery.disableAnimationsOf(context)) return child;
          // Grafito: sube con un resorte casi sin rebote (si rebotara, se vería el borde de abajo).
          final curve = CurvedAnimation(
            parent: animation,
            curve: KijiLook.museum ? KijiMotion.softSpring : KijiMotion.emphasizedCurve,
          );
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(curve),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Solo canción y play/pausa: la posición la dibuja _Progress por su cuenta.
    final playback = ref.watch(playbackProvider.select((s) => (track: s.track, isPlaying: s.isPlaying)));
    final track = playback.track;
    // Modos: pantalla completa (mientras está abierto) o compacto (se recuerda).
    final full = ref.watch(playerFullscreenProvider);
    final mode = ref.watch(settingsProvider.select((s) => s.playerMode));
    final choseCompact = !full && mode == 'compact';
    // Inmersivo (1.0): en una ventana angosta (teléfono); en pantalla completa, el de siempre.
    final immersive = !full && mode == 'immersive';
    if (track == null) {
      return Scaffold(body: CenteredMessage(tx.eligeUnaCancion));
    }
    final downloaded =
        track.youtubeVideoId != null &&
        ref.watch(downloadsProvider.select((d) => d.completed.containsKey(track.youtubeVideoId)));

    // Sacudir el teléfono tira un tomate (con el reproductor a la vista).
    final screen = TheaterShake(
      child: FullscreenGuard(
        provider: playerFullscreenProvider,
        child: ChromeAutoHide(
          enabled: full,
          child: Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                // Un fondo propio (el de esta canción o el general) reemplaza al del estilo.
                if (ref.watch(playerHasCustomBackgroundProvider))
                  const CustomBackground(player: true)
                else if (immersive)
                  ImmersiveBackground(track: track)
                else
                  PlayerHalo(track: track, playing: playback.isPlaying),
                // Deslizar hacia arriba abre la letra, salvo que el gesto empiece en la zona de gestos
                // del sistema (salir de Kiji desde abajo no debe abrir la letra).
                // Deslizar hacia abajo lo cierra, como en cualquier reproductor.
                LyricsSwipeDetector(
                  onSwipeUp: () => LyricsScreen.open(context),
                  onSwipeDown: () => Navigator.of(context).maybePop(),
                  child: SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (immersive && constraints.maxHeight >= 660) {
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: KijiSizes.playerMaxWidth),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: ImmersivePlayer(
                                  track: track,
                                  topBar: HideWhenIdle(
                                    child: _TopBar(track: track, downloaded: downloaded, menu: false),
                                  ),
                                  controls: const PlaybackControlsRow(playSize: KijiSizes.playButton),
                                ),
                              ),
                            ),
                          );
                        }
                        // Pantalla baja (teléfono en horizontal, ventana chica): compacto, sea cual sea el modo
                        // elegido. Si no, el play quedaba debajo del borde.
                        final compact = choseCompact || (!full && constraints.maxHeight < 680);
                        // Lo que ocupa todo menos la portada: así los botones de abajo quedan a la vista (a 1280×720 se
                        // cortaban).
                        final rest =
                            (KijiLook.museum ? 558.0 : 530.0) + 120 * (MediaQuery.textScalerOf(context).scale(1) - 1);
                        // Pantalla completa: la portada grande. Compacto: chica, al lado del título.
                        // Ventana ancha: todo en una columna centrada (la onda, el título y los controles no
                        // quedan de punta a punta).
                        final width = min(
                          constraints.maxWidth,
                          full ? KijiSizes.playerFullWidth : KijiSizes.playerMaxWidth,
                        );
                        final coverSize = full
                            ? min(640.0, min(width - 48, constraints.maxHeight * 0.58))
                            : compact
                            ? min(132.0, constraints.maxHeight * 0.24)
                            : max(
                                140.0,
                                [
                                  KijiSizes.playerCover,
                                  width - 48,
                                  constraints.maxHeight * 0.38,
                                  constraints.maxHeight - rest,
                                ].reduce(min),
                              );
                        final cover = RepaintBoundary(
                          child: _Cover(track: track, size: coverSize, playing: playback.isPlaying),
                        );
                        // Si el reproductor no entra (teléfono chico, horizontal), la columna se
                        // desplaza y se queda con el gesto: tirar hacia abajo estando arriba de todo
                        // también lo cierra.
                        return PullDownToClose(
                          onClose: () => Navigator.of(context).maybePop(),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Center(
                              child: ConstrainedBox(
                                key: const Key('player-column'),
                                constraints: BoxConstraints(minHeight: constraints.maxHeight, maxWidth: width),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    HideWhenIdle(
                                      child: _TopBar(track: track, downloaded: downloaded),
                                    ),
                                    SizedBox(height: compact ? 8 : 16),
                                    // Capas propias: la sombra grande de la carátula no se vuelve a
                                    // rasterizar con cada avance de la posición.
                                    if (compact)
                                      Row(
                                        children: [
                                          cover,
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: _TitleRow(track: track, downloaded: downloaded, compact: true),
                                          ),
                                        ],
                                      )
                                    else ...[
                                      cover,
                                      SizedBox(height: KijiLook.museum ? 36 : 24),
                                      _TitleRow(track: track, downloaded: downloaded),
                                    ],
                                    SizedBox(height: compact ? 12 : (KijiLook.museum ? 28 : 20)),
                                    const RepaintBoundary(child: _Progress()),
                                    SizedBox(height: compact ? 4 : (KijiLook.museum ? 20 : 12)),
                                    PlaybackControlsRow(playSize: compact ? 60 : KijiSizes.playButton),
                                    SizedBox(height: compact ? 8 : 20),
                                    const HideWhenIdle(child: _BottomActions()),
                                    SizedBox(height: compact ? 8 : 16),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return screen;
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.track, required this.downloaded, this.menu = true});

  final Track track;
  final bool downloaded;

  /// Con el botón «Más opciones» (el inmersivo lo tiene en su columna de la derecha).
  final bool menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.keyboard_arrow_down_rounded,
            tooltip: tx.minimizar,
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Column(
              children: [
                Text(tx.reproduciendoDesde, style: KijiText.mono(size: 10)),
                const SizedBox(height: 2),
                Text(
                  playingFromLabel(
                    track,
                    downloaded: downloaded,
                    origin: ref.watch(audioOriginProvider.select((o) => o?.trackId == track.id ? o!.origin : null)),
                    from: ref.watch(playingFromProvider),
                  ),
                  style: KijiText.title(size: 13, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
          // Pantalla completa: salir (en la PC también con Esc).
          Consumer(
            builder: (context, ref, _) => ref.watch(playerFullscreenProvider)
                ? Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GlassIconButton(
                      key: const Key('player-fullscreen-exit'),
                      icon: Icons.fullscreen_exit_rounded,
                      tooltip: tx.salirDePantallaCompleta,
                      onPressed: () => ref.read(playerFullscreenProvider.notifier).state = false,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          if (menu)
            GlassIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: tx.masOpciones,
              onPressed: () => showMenu(context, ref, track),
            )
          else
            const SizedBox(width: 44),
        ],
      ),
    );
  }

  static void showMenu(BuildContext context, WidgetRef ref, Track track, {bool tools = false}) {
    final navigator = Navigator.of(context);
    // Cierra el menú y abre lo elegido sobre el reproductor, con el [ref] del reproductor: el de la hoja deja de
    // servir al cerrarse.
    Widget tool(String key, IconData icon, String title, void Function(BuildContext context) open) => ListTile(
      key: Key('player-menu-$key'),
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        navigator.pop();
        open(navigator.context);
      },
    );
    showKijiSheet<void>(
      context: context,
      // Con el teléfono en horizontal la hoja tiene poco alto: se desplaza (antes se desbordaba).
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (track.youtubeVideoId != null)
                ListTile(
                  leading: const Icon(Icons.download_for_offline_outlined),
                  title: Text(tx.escucharSinConexion),
                  subtitle: Text(tx.descargarDentroDeKiji),
                  trailing: DownloadButton(track: track),
                )
              else if (track.source == TrackSource.local)
                ListTile(
                  leading: const Icon(Icons.phone_android_rounded),
                  title: Text(tx.cancionGuardadaEnElDispositivo),
                  subtitle: Text(tx.yaSuenaSinConexion),
                ),
              if (tools) ...[
                tool('sound', Icons.graphic_eq_rounded, tx.sonido, SoundScreen.open),
                tool('timer', Icons.bedtime_outlined, tx.temporizador, showSleepTimerSheet),
                tool(
                  'moment',
                  Icons.bookmark_add_outlined,
                  tx.guardarEsteMomento,
                  (context) => showNewMomentSheet(context, ref),
                ),
                tool(
                  'playlist', // l10n-ignore
                  Icons.playlist_add_rounded,
                  tx.agregarAPlaylist,
                  (context) => showAddToPlaylistSheet(context, ref, [track]),
                ),
                tool(
                  'info',
                  Icons.info_outline_rounded,
                  tx.fichaDeLaPista,
                  (context) => TrackInfoScreen.open(context, track),
                ),
              ],
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(tx.estiloDeEstaCancion),
                subtitle: Text(tx.estiloDeEstaCancionNota),
                onTap: () {
                  Navigator.pop(context);
                  showTrackStyleSheet(navigator.context, ref, track);
                },
              ),
              ListTile(
                key: const Key('player-car-mode'),
                leading: const Icon(Icons.directions_car_rounded),
                title: Text(tx.modoAuto),
                subtitle: Text(tx.modoAutoNota),
                onTap: () {
                  Navigator.pop(context);
                  CarModeScreen.open(navigator.context);
                },
              ),
              Consumer(
                builder: (context, ref, _) => SwitchListTile(
                  key: const Key('player-immersive'),
                  secondary: const Icon(Icons.blur_circular_rounded),
                  title: Text(tx.reproductorInmersivo),
                  subtitle: Text(tx.reproductorInmersivoNota),
                  value: ref.watch(settingsProvider.select((s) => s.playerMode)) == 'immersive',
                  onChanged: (on) => ref
                      .read(settingsProvider.notifier)
                      .update((s) => s.copyWith(playerMode: on ? 'immersive' : 'normal')),
                ),
              ),
              Consumer(
                builder: (context, ref, _) => SwitchListTile(
                  secondary: const Icon(Icons.view_compact_alt_outlined),
                  title: Text(tx.modoCompacto),
                  subtitle: Text(tx.modoCompactoNota),
                  value: ref.watch(settingsProvider.select((s) => s.playerMode)) == 'compact',
                  onChanged: (on) => ref
                      .read(settingsProvider.notifier)
                      .update((s) => s.copyWith(playerMode: on ? 'compact' : 'normal')),
                ),
              ),
              Consumer(
                builder: (context, ref, _) => ListTile(
                  key: const Key('player-fullscreen'),
                  leading: const Icon(Icons.fullscreen_rounded),
                  title: Text(tx.pantallaCompleta),
                  subtitle: Text(tx.pantallaCompletaNota),
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(playerFullscreenProvider.notifier).state = true;
                  },
                ),
              ),
              if (track.youtubeVideoId != null)
                ListTile(
                  leading: const Icon(Icons.health_and_safety_outlined),
                  title: Text(tx.saludDelExtractor),
                  subtitle: Text(tx.comoEstaFuncionandoYoutubeHoy2),
                  onTap: () {
                    Navigator.pop(context);
                    navigator.push(MaterialPageRoute<void>(builder: (_) => const ExtractorHealthScreen()));
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Carátula de 320 px, radio 28, borde degradado de 1 px y halo de su color.
class _Cover extends ConsumerWidget {
  const _Cover({required this.track, required this.size, required this.playing});

  final Track track;
  final double size;
  final bool playing;

  /// En pausa la portada se aleja apenas (y vuelve al sonar): responde a la música sin moverse sola.
  static const pausedScale = 0.95;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radius = KijiLook.cover(KijiRadii.cover);
    // Tocadiscos (1.0): la portada es la etiqueta de un vinilo que gira.
    if (KijiLook.vinyl) {
      final disc = CoverMotion(
        trackId: track.id,
        child: Hero(
          tag: coverHeroTag(track),
          child: VinylCover(
            size: size,
            playing: playing,
            still: reduceMotion(context, ref),
            child: TrackArtwork(track: track, size: size * VinylCover.labelRatio, radius: 0),
          ),
        ),
      );
      return TheaterOverlay(trackId: track.id, child: disc);
    }
    final cover = CoverMotion(
      trackId: track.id,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          // El halo del color de la carátula es de Nocturne (Grafito y Papel no tienen brillos).
          boxShadow: KijiLook.nocturne
              ? [BoxShadow(color: track.coverColor.withValues(alpha: 0.45), blurRadius: 60, spreadRadius: 4)]
              : null,
        ),
        child: GradientBorder(
          radius: radius,
          child: Hero(
            tag: coverHeroTag(track),
            // Grafito: la portada vuela del mini-reproductor al reproductor (y vuelve) con un resorte.
            curve: KijiLook.museum ? KijiMotion.spring : Curves.fastOutSlowIn,
            child: TrackArtwork(track: track, size: size - 2, radius: radius - 1),
          ),
        ),
      ),
    );
    // Grafito 0.8: la portada sola, con su borde de vidrio. Sin la luz que respira, el brillo, el
    // reflejo ni la inclinación de la 0.7: menos efectos a la vez.
    // Con "reducir animaciones", la portada queda quieta del tamaño de siempre.
    // Tomates y rosas que caen sobre la portada (sin partículas con "reducir animaciones").
    final staged = TheaterOverlay(trackId: track.id, child: cover);
    if (reduceMotion(context, ref)) return staged;
    return AnimatedScale(
      key: const Key('player-cover-scale'),
      scale: playing ? 1 : pausedScale,
      duration: KijiMotion.normal,
      curve: KijiLook.museum ? KijiMotion.softSpring : Curves.easeOutCubic,
      child: staged,
    );
  }
}

class _TitleRow extends ConsumerWidget {
  const _TitleRow({required this.track, required this.downloaded, this.compact = false});

  final Track track;
  final bool downloaded;

  /// Al lado de la portada chica (modo compacto): el título más chico, para que entre.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liked = ref.watch(favoritesProvider).containsKey(track.id);
    // El título nunca se parte a mitad de palabra: se achica hasta un mínimo legible y, si ni así
    // entra, se desplaza en una línea (antes: «elephan / t cage», «BAILE INoLVI…»).
    final title = MuseumLineIn(
      trackId: track.id,
      line: 0,
      child: TrackTitleText(
        track,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        minFontSize: compact ? 16 : (KijiLook.museum ? 24 : 20),
        // Grafito: grande y fino.
        style: KijiLook.museum
            ? KijiText.title(
                size: compact ? 24 : 38,
                weight: FontWeight.w300,
              ).copyWith(letterSpacing: compact ? -0.5 : -1, height: 1.05)
            : KijiText.title(size: compact ? 20 : 26),
      ),
    );
    final artist = MuseumLineIn(
      trackId: track.id,
      line: 1,
      child: TrackArtistText(
        track,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        // Grafito: el artista como una etiqueta (versalitas espaciadas).
        style: KijiLook.museum
            ? TextStyle(color: KijiColors.muted, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 2.2)
            : TextStyle(color: KijiColors.muted, fontSize: 16),
      ),
    );
    final actions = <Widget>[
      // Reacciones de teatro: 🍅 y 🌹 (en el modo compacto no entran al lado de la portada chica;
      // sacudir el teléfono sigue tirando tomates).
      if (!compact) TheaterButtons(track: track),
      // Descargada: el mismo botón la quita (0.9: «Quitar descarga», con confirmación).
      if (track.youtubeVideoId != null) DownloadButton(track: track),
      // "Agregar a playlist" a un toque.
      IconButton(
        tooltip: tx.agregarAPlaylist,
        onPressed: () => showAddToPlaylistSheet(context, ref, [track]),
        icon: Icon(Icons.playlist_add_rounded, color: KijiLook.museum ? KijiColors.muted : KijiColors.text),
      ),
      IconButton(
        tooltip: liked ? tx.quitarDeMeGusta : tx.meGusta2,
        onPressed: () => ref.read(favoritesProvider.notifier).toggle(track),
        icon: LikeHeart(liked: liked),
      ),
    ];
    if (compact) {
      final names = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, const SizedBox(height: 4), artist],
      );
      return LayoutBuilder(
        builder: (context, box) {
          // Teléfono angosto: al lado de los botones, al título le quedaba lugar para una letra. Van debajo.
          final narrow = box.maxWidth - 48 * actions.length < MediaQuery.textScalerOf(context).scale(110);
          return narrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    names,
                    // Alineados con el título, no con el borde del botón.
                    // En la pantalla más angosta (320) los cuatro no entran por poco: se achican juntos.
                    Transform.translate(
                      offset: const Offset(-12, 0),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(mainAxisSize: MainAxisSize.min, children: actions),
                      ),
                    ),
                  ],
                )
              : Row(children: [Expanded(child: names), ...actions]);
        },
      );
    }
    // El título usa todo el ancho; los botones van en la fila del artista.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        Row(
          children: [
            Expanded(child: artist),
            ...actions,
          ],
        ),
        // Calidad (1.0): «24-bit / 44,1 kHz», «Opus 133 kbps»; abre la ficha de la pista.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: QualityBadge(track: track),
        ),
      ],
    );
  }
}

class _Progress extends ConsumerWidget {
  const _Progress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(playbackProvider.select((s) => (position: s.position, duration: s.duration)));
    return Column(
      children: [
        // Con la luna del temporizador y "Marcar en la onda". Grafito: más baja y fina.
        KijiLook.museum ? const TimerWaveform(height: 26, barWidth: 2) : const TimerWaveform(),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(formatDuration(playback.position), style: KijiText.mono(size: 12)),
            Text(formatDuration(playback.duration), style: KijiText.mono(size: 12)),
          ],
        ),
        const MomentLoopChip(),
      ],
    );
  }
}

/// Aleatorio / anterior / PLAY / siguiente / repetir. Los activos, en cian.
/// [compact] para la barra del reproductor de la PC.
class PlaybackControlsRow extends ConsumerWidget {
  const PlaybackControlsRow({super.key, this.compact = false, this.playSize = KijiSizes.playButton});

  final bool compact;

  /// Tamaño del play con su anillo (el reproductor compacto lo achica).
  final double playSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(
      playbackProvider.select(
        (s) => (repeatMode: s.repeatMode, shuffleEnabled: s.shuffleEnabled, isPlaying: s.isPlaying),
      ),
    );
    final notifier = ref.read(playbackProvider.notifier);
    final iconSize = compact ? 24.0 : 30.0;

    final repeatIcon = switch (playback.repeatMode) {
      PlaybackRepeatMode.one => Icons.repeat_one_rounded,
      _ => Icons.repeat_rounded,
    };
    final repeatTooltip = switch (playback.repeatMode) {
      PlaybackRepeatMode.off => tx.repetirApagado,
      PlaybackRepeatMode.all => tx.repetirTodaLaCola,
      PlaybackRepeatMode.one => tx.repetirEstaCancion,
    };

    return Row(
      mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        PressScale(
          child: IconButton(
            tooltip: playback.shuffleEnabled ? tx.aleatorioActivado : tx.aleatorioApagado,
            onPressed: notifier.toggleShuffle,
            isSelected: playback.shuffleEnabled,
            icon: PopSwitcher(
              child: PlayerModeIcon(
                Icons.shuffle_rounded,
                key: ValueKey(playback.shuffleEnabled),
                on: playback.shuffleEnabled,
                size: iconSize * 0.85,
              ),
            ),
            iconSize: iconSize * 0.85,
            visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
          ),
        ),
        PressScale(
          child: IconButton(
            tooltip: tx.anterior,
            onPressed: notifier.previousTrack,
            icon: const Icon(Icons.skip_previous_rounded),
            iconSize: iconSize * 1.2,
            padding: const EdgeInsets.all(6),
            color: KijiColors.text,
          ),
        ),
        // En una columna muy angosta se achica un poco el play, en vez de salirse la fila.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: compact
                ? LoadingRing(
                    size: 60,
                    child: BreathingPlayButton(
                      isPlaying: playback.isPlaying,
                      onPressed: notifier.togglePlayPause,
                      reduceMotion: reduceMotion(context, ref),
                      size: 52,
                    ),
                  )
                : ProgressPlayButton(isPlaying: playback.isPlaying, onPressed: notifier.togglePlayPause, size: playSize),
          ),
        ),
        PressScale(
          child: IconButton(
            tooltip: tx.siguiente,
            onPressed: notifier.nextTrack,
            icon: const Icon(Icons.skip_next_rounded),
            iconSize: iconSize * 1.2,
            padding: const EdgeInsets.all(6),
            color: KijiColors.text,
          ),
        ),
        PressScale(
          child: IconButton(
            tooltip: repeatTooltip,
            onPressed: notifier.toggleRepeatMode,
            isSelected: playback.repeatMode != PlaybackRepeatMode.off,
            icon: PopSwitcher(
              child: PlayerModeIcon(
                repeatIcon,
                key: ValueKey(playback.repeatMode),
                on: playback.repeatMode != PlaybackRepeatMode.off,
                size: iconSize * 0.85,
              ),
            ),
            iconSize: iconSize * 0.85,
            visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
          ),
        ),
      ],
    );
  }
}

/// Ícono de aleatorio o repetir. Prendido: con el acento, sobre un círculo suave del color del texto
/// y con un punto debajo, para que se note sin depender del color (con un acento gris, o en Grafito
/// y Papel, el acento y el gris de «apagado» se parecen). Apagado: en gris, sin círculo ni punto,
/// con el mismo lugar reservado para que el ícono no salte. Contraste de 3:1 o más en todos los
/// estilos y acentos (test/player_mode_icon_test.dart).
class PlayerModeIcon extends StatelessWidget {
  const PlayerModeIcon(this.icon, {super.key, required this.on, required this.size});

  final IconData icon;
  final bool on;
  final double size;

  static const dotSize = 4.0;
  static const _pad = 6.0;

  static Color colorFor({required bool on}) => on ? KijiColors.cyan : KijiColors.muted;

  /// El círculo detrás del ícono prendido (sobre [background]).
  static Color backdropOn(Color background) => Color.alphaBlend(KijiColors.text.withValues(alpha: 0.12), background);

  @override
  Widget build(BuildContext context) {
    final color = colorFor(on: on);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: dotSize + 2),
        // El círculo se dibuja alrededor sin ocupar lugar: la fila mide lo mismo que antes.
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (on)
              Positioned(
                left: -_pad,
                top: -_pad,
                right: -_pad,
                bottom: -_pad,
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: KijiColors.text.withValues(alpha: 0.12)),
                ),
              ),
            Icon(icon, color: color, size: size),
          ],
        ),
        const SizedBox(height: 2),
        Container(
          key: on ? const Key('player-mode-dot') : null,
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(shape: BoxShape.circle, color: on ? color : Colors.transparent),
        ),
      ],
    );
  }
}

/// Barra de herramientas de abajo: Letra, Cola, Sonido, Temporizador y Momento en una sola fila.
/// De fábrica cada botón lleva su nombre debajo; con "Mostrar nombres de los botones" apagado quedan
/// solo los íconos (el nombre, en el tooltip, al mantener presionado y para los lectores de pantalla).
/// El temporizador activo muestra cuánto falta. Nocturne: una cápsula de vidrio; Grafito: sin
/// cápsula; Papel: una línea fina.
class _BottomActions extends ConsumerWidget {
  const _BottomActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(sleepTimerProvider);
    final soundOn = ref.watch(equalizerProvider.select((e) => e.settings.enabled));
    final labels = ref.watch(settingsProvider.select((s) => s.playerButtonLabels));
    // [short] es el nombre que se ve debajo; [name], el completo (tooltip y lectores de pantalla).
    Widget tool(IconData icon, String name, VoidCallback onTap, {bool active = false, String? short, String? value}) {
      final color = active ? KijiColors.cyan : KijiColors.muted;
      final Widget content;
      if (labels) {
        // Cada botón, del ancho de su nombre (como mínimo 60 px); si la fila no entra, se achica
        // entera (FittedBox de abajo), nunca se corta un nombre.
        content = Container(
          // Con la letra del sistema muy grande crece un poco; la fila entera se achica si no entra.
          constraints: const BoxConstraints(minWidth: 60, minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(
                value ?? short ?? name,
                maxLines: 1,
                softWrap: false,
                style: value != null
                    ? KijiText.mono(size: 11, color: KijiColors.cyan)
                    : TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        );
      } else {
        content = SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: color),
                if (value != null) ...[
                  const SizedBox(width: 6),
                  Text(value, style: KijiText.mono(size: 12, color: KijiColors.cyan)),
                ],
              ],
            ),
          ),
        );
      }
      final button = InkResponse(onTap: onTap, radius: labels ? 34 : 26, child: content);
      return Semantics(
        container: true,
        button: true,
        label: name,
        onTap: onTap,
        excludeSemantics: true,
        // Con los nombres a la vista el tooltip sobra; sin ellos, aparece al pasar el mouse o al
        // mantener presionado.
        child: labels ? button : Tooltip(message: name, child: button),
      );
    }

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        tool(Icons.lyrics_outlined, tx.letra, () => LyricsScreen.open(context)),
        tool(Icons.queue_music_rounded, tx.cola, () => QueueScreen.open(context)),
        tool(Icons.graphic_eq_rounded, tx.sonido, () => SoundScreen.open(context), active: soundOn),
        tool(
          timer == null ? Icons.bedtime_outlined : Icons.bedtime_rounded,
          timer == null ? tx.temporizador : tx.temporizadorActivo(timer.mode.label),
          () => showSleepTimerSheet(context),
          active: timer != null,
          short: tx.temporizador,
          value: timer == null ? null : sleepTimerButtonLabel(timer),
        ),
        // Momentos: guardar este segundo. La lista se abre desde el aviso ("Ver") o desde
        // Biblioteca → Playlists → Momentos.
        tool(
          Icons.bookmark_add_outlined,
          tx.guardarEsteMomento,
          () => showNewMomentSheet(context, ref),
          short: tx.momento,
        ),
      ],
    );
    final decoration = switch (KijiLook.base) {
      KijiStyle.nocturne => BoxDecoration(
        color: KijiColors.glassFill,
        borderRadius: BorderRadius.circular(KijiRadii.pill),
        border: Border.all(color: KijiColors.glassBorder),
      ),
      KijiStyle.paper => BoxDecoration(
        borderRadius: BorderRadius.circular(KijiRadii.pill),
        border: Border.all(color: KijiColors.glassBorder),
      ),
      _ => null,
    };
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: DecoratedBox(
        decoration: decoration ?? const BoxDecoration(),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: row),
      ),
    );
  }
}

/// El play del reproductor, dentro de un anillo que se llena con la canción: el sello de Kiji en los
/// tres estilos. El anillo es **la misma onda de la barra de progreso, en círculo** (las mismas
/// barras de la canción, como marcas radiales): lo que ya sonó se pinta con el acento (Nocturne: su
/// degradado; Grafito: blanco; Papel: su rojo) y lo que falta, apagado. Es la acción principal y, de
/// paso, dice cuánto falta.
class ProgressPlayButton extends ConsumerWidget {
  const ProgressPlayButton({
    super.key,
    required this.isPlaying,
    required this.onPressed,
    this.size = KijiSizes.playButton,
  });

  final bool isPlaying;
  final VoidCallback onPressed;
  final double size;

  /// Marcas del anillo.
  static const ticks = 60;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(
      playbackProvider.select(
        (p) => p.duration.inMilliseconds <= 0
            ? 0.0
            : (p.position.inMilliseconds / p.duration.inMilliseconds).clamp(0.0, 1.0),
      ),
    );
    final seed = ref.watch(playbackProvider.select((p) => p.track?.id ?? ''));
    return SizedBox.square(
      dimension: size * 1.35,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              key: const Key('player-wave-ring'),
              size: Size.square(size * 1.35),
              painter: WaveRingPainter(
                bars: waveformBars(seed, ticks),
                progress: progress,
                rest: KijiColors.waveRest,
                colors: switch (KijiLook.base) {
                  KijiStyle.nocturne => [KijiColors.violet, KijiColors.cyan, KijiColors.violet],
                  KijiStyle.paper => [KijiColors.like, KijiColors.like],
                  // Grafito: blanco; Consola: su verde.
                  _ => [KijiColors.violet, KijiColors.violet],
                },
                // Grafito: marcas más finas y cortas (más serio); Nocturne: las más marcadas.
                width: switch (KijiLook.base) {
                  KijiStyle.nocturne => 2.6,
                  KijiStyle.paper => 2.0,
                  _ => 1.6,
                },
                depth: KijiLook.museum ? 0.7 : 1,
                playSize: size,
              ),
            ),
          ),
          // El anillo de carga va justo entre el play y las marcas.
          LoadingRing(
            size: size * 1.1,
            child: BreathingPlayButton(
              isPlaying: isPlaying,
              onPressed: onPressed,
              reduceMotion: reduceMotion(context, ref),
              size: size,
              breathingRing: false,
            ),
          ),
        ],
      ),
    );
  }
}

/// El anillo de onda alrededor del play: [bars] (0..1, las de la onda de la canción) como marcas
/// radiales que empiezan arriba y van en el sentido del reloj.
class WaveRingPainter extends CustomPainter {
  WaveRingPainter({
    required this.bars,
    required this.progress,
    required this.rest,
    required this.colors,
    required this.width,
    required this.playSize,
    this.depth = 1,
  });

  final List<double> bars;
  final double progress;
  final Color rest;
  final List<Color> colors;
  final double width;

  /// Diámetro del play (las marcas empiezan un poco por fuera).
  final double playSize;

  /// Cuánto se alargan las marcas altas (1 = lo de siempre).
  final double depth;

  /// Marcas que ya sonaron (las de antes de [progress]).
  static int playedCount(int total, double progress) => (total * progress.clamp(0.0, 1.0)).floor();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final inner = playSize * 0.58;
    final room = size.width / 2 - inner - width / 2;
    final played = playedCount(bars.length, progress);
    final shader = SweepGradient(
      endAngle: 2 * pi,
      colors: colors,
      // Empieza arriba, como las marcas.
      transform: const GradientRotation(-pi / 2),
    ).createShader(Offset.zero & size);
    final on = Paint()
      ..shader = shader
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final off = Paint()
      ..color = rest
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < bars.length; i++) {
      final angle = -pi / 2 + 2 * pi * i / bars.length;
      final length = room * (0.3 + 0.7 * bars[i] * depth).clamp(0.2, 1.0);
      final dir = Offset(cos(angle), sin(angle));
      canvas.drawLine(center + dir * inner, center + dir * (inner + length), i < played ? on : off);
    }
  }

  @override
  bool shouldRepaint(WaveRingPainter old) =>
      playedCount(old.bars.length, old.progress) != playedCount(bars.length, progress) ||
      old.bars != bars ||
      old.rest != rest ||
      old.width != width ||
      old.depth != depth ||
      old.playSize != playSize ||
      !listEquals(old.colors, colors);
}
