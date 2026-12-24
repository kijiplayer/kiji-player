import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/style/presentation/custom_background.dart';
import '../../features/recommendations/data/home_feed_provider.dart';
import '../../features/recommendations/domain/home_feed.dart';
import '../../features/recommendations/presentation/home_sections.dart';
import '../../features/history/listening_history.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../models/track.dart';
import '../../providers/playback_provider.dart';
import '../../providers/shell_provider.dart';
import '../../utils/clock_format.dart';
import '../../providers/appearance_provider.dart';
import '../../features/style/presentation/music_pulse.dart';
import '../../theme/kiji_tokens.dart';
import '../../widgets/nocturne/aurora_background.dart';
import '../player/player_motion.dart';
import '../../widgets/album_cover.dart';
import '../../widgets/kiji_logo.dart';
import '../../widgets/nocturne/staggered.dart';
import '../../widgets/scroll_to_top_on_reselect.dart';
import '../../widgets/nocturne/glass.dart';
import '../../features/customize/presentation/track_text.dart';

import 'home_v1_sections.dart';
import '../../features/shuffle_wheel/presentation/shuffle_wheel_card.dart';
import '../../features/streaks/streaks.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../features/quotes/quote_card.dart';
import '../../features/quotes/quotes.dart';
import '../../features/streaks/streak_widgets.dart';
import '../../features/settings/data/settings_store.dart';
import '../../widgets/nocturne/loading_ring.dart';

/// Saludo según la hora (5–12 mañana, 12–20 tarde, resto noche).
String greetingFor(DateTime now) {
  if (now.hour >= 5 && now.hour < 12) return tx.buenosDias;
  if (now.hour >= 12 && now.hour < 20) return tx.buenasTardes;
  return tx.buenasNoches;
}

/// Pestaña Inicio: saludo, "Sigue donde quedaste", tus playlists,
/// escuchado recientemente y "Para ti", todo calculado en el teléfono.
class InicioTab extends ConsumerWidget {
  const InicioTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Racha (0.9): un logro recién ganado se festeja una vez (sin sonido ni notificaciones).
    ref.listen(streaksProvider.select((s) => s.celebrate), (_, days) {
      if (days == null) return;
      ref.read(streaksProvider.notifier).celebrated();
      unawaited(showStreakCelebration(context, days, calm: reduceMotion(context, ref)));
    });
    // Solo canción y play/pausa: la posición cambia varias veces por segundo y no hace falta
    // redibujar todo Inicio por eso.
    final playback = ref.watch(playbackProvider.select((s) => (track: s.track, isPlaying: s.isPlaying)));
    final history = ref.watch(listeningHistoryProvider);
    final recent = HistoryLogic.recent(history);
    final isNew = history.isEmpty;

    // Arriba, la aurora con los colores de lo que suena (o los de Kiji), más tenue que en el
    // reproductor y desvanecida hacia abajo.
    // Llega hasta los bordes de la pantalla: dentro del área segura se veía cortada bajo la barra de
    // estado y, en horizontal, al lado de la cámara.
    final view = View.of(context);
    final edges = EdgeInsets.fromViewPadding(view.padding, view.devicePixelRatio);
    final aurora = Positioned(
      top: -edges.top,
      left: -edges.left,
      right: -edges.right,
      height: 380 + edges.top,
      child: IgnorePointer(
        child: MusicPulse(
          builder: (context, pulse) => AuroraBackground(
            colors: playback.track == null ? [KijiColors.violet, KijiColors.cyan] : auroraColorsFor(playback.track!),
            moving: playback.isPlaying && !reduceMotion(context, ref),
            intensity: 0.6,
            fadeOut: true,
            glassLayer: true,
            pulse: pulse,
          ),
        ),
      ),
    );

    // Orden de Inicio: nunca se ve vacío. Con un fondo propio, sin la aurora encima.
    return Stack(
      clipBehavior: Clip.none,
      children: [if (!ref.watch(hasCustomBackgroundProvider)) aurora, _feed(context, ref, playback, recent, isNew)],
    );
  }

  Widget _feed(
    BuildContext context,
    WidgetRef ref,
    ({Track? track, bool isPlaying}) playback,
    List<Track> recent,
    bool isNew,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        refreshHomeFeed(ref);
        if (isNew) ref.invalidate(moodsProvider);
        await ref.read(homeFeedProvider.future).catchError((Object error) {
          debugPrint('=== INICIO: no se pudo actualizar (${error.runtimeType}) ===');
          return const HomeFeed();
        });
      },
      child: StaggerScope(
        // Tocar «Inicio» estando en Inicio sube al principio.
        child: ScrollToTopOnReselect(
          tab: ShellTab.home,
          builder: (context, controller) => LayoutBuilder(
            builder: (context, box) {
              // PC (ventana ancha): la ruleta grande a la izquierda; a la derecha, lo que suena, tu
              // semana y los accesos rápidos.
              final wide = box.maxWidth >= 780 && MediaQuery.sizeOf(context).width >= 1000;
              return ListView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(wide ? 32 : 20, 12, wide ? 32 : 20, 160),
                // Las secciones entran escalonadas.
                // Inicio 1.0, de arriba abajo y con mucho aire: saludo, la ruleta «Aleatorio»,
                // continuar escuchando, tus artistas, accesos rápidos, «Para ti» y tu semana.
                children: staggered([
                  const _Greeting(),
                  const SizedBox(height: 18),
                  if (wide) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(flex: 3, child: ShuffleWheelCard(large: true)),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (playback.track != null) ...[const SonandoCard(), const SizedBox(height: 16)],
                              const YourWeekCard(),
                              const SizedBox(height: 16),
                              const QuickTiles(),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const StreakAndQuote(wide: true),
                    TrackShelf(title: tx.escuchadoRecientemente, tracks: recent),
                    const ArtistConstellation(height: 320),
                    const SizedBox(height: 28),
                    if (isNew) const StartHereSection() else const RecommendationSections(),
                  ] else ...[
                    const ShuffleWheelCard(),
                    const SizedBox(height: 28),
                    if (playback.track != null) ...[
                      _ContinueCard(track: playback.track!, isPlaying: playback.isPlaying),
                      const SizedBox(height: 16),
                    ],
                    if (isNew && playback.track == null) ...[
                      _EmptyHome(onSearch: () => ref.read(shellTabProvider.notifier).state = ShellTab.search),
                      const SizedBox(height: 28),
                    ],
                    TrackShelf(title: tx.escuchadoRecientemente, tracks: recent),
                    const ArtistConstellation(),
                    const SizedBox(height: 28),
                    const QuickTiles(),
                    const SizedBox(height: 32),
                    const StreakAndQuote(),
                    if (isNew) const StartHereSection() else const RecommendationSections(),
                    const YourWeekCard(),
                  ],
                ]),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// La tarjeta de la racha y la frase del día (0.9), cada una con su interruptor en Ajustes. En la PC,
/// lado a lado; si solo hay una, ocupa todo el ancho.
class StreakAndQuote extends ConsumerWidget {
  const StreakAndQuote({super.key, this.wide = false});

  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = <Widget>[
      if (ref.watch(settingsProvider.select((s) => s.streakCard))) const StreakCard(),
      if (ref.watch(currentQuoteProvider) != null) const DailyQuoteCard(),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, card) in cards.indexed) ...[
                  if (i > 0) const SizedBox(width: 24),
                  Expanded(child: card),
                ],
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, card) in cards.indexed) ...[if (i > 0) const SizedBox(height: 14), card],
              ],
            ),
    );
  }
}

class _Greeting extends StatefulWidget {
  const _Greeting();

  @override
  State<_Greeting> createState() => _GreetingState();
}

class _GreetingState extends State<_Greeting> {
  late DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // La hora se actualiza sola (una vez por minuto alcanza).
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time = formatClock(_now, use24Hour: MediaQuery.alwaysUse24HourFormatOf(context));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Con la letra muy grande, la racha baja a otro renglón.
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const KijiLogo(size: 22),
                  const SizedBox(width: 8),
                  Text(time, style: KijiText.mono(size: 13, color: KijiColors.cyan)),
                  // Racha (0.9): discreta, desde 2 días seguidos. Sin avisos ni notificaciones.
                  const _StreakBadge(),
                ],
              ),
              const SizedBox(height: 4),
              Text(greetingFor(_now), style: KijiText.display(size: 30)),
            ],
          ),
        ),
        GlassIconButton(
          icon: Icons.settings_outlined,
          tooltip: tx.settingsTitle,
          onPressed: () => SettingsScreen.open(context),
        ),
      ],
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({required this.track, required this.isPlaying});

  final Track track;
  final bool isPlaying;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GradientBorder(
      radius: KijiRadii.card,
      fill: KijiColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            TrackArtwork(track: track, size: 64, radius: 14),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tx.sigueDondeQuedaste, style: KijiText.mono(size: 10)),
                  const SizedBox(height: 6),
                  TrackTitleText(track, maxLines: 1, overflow: TextOverflow.ellipsis, style: KijiText.title(size: 17)),
                  TrackArtistText(
                    track,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: KijiColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            LoadingRing(
              size: 56,
              child: Material(
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                color: Colors.transparent,
                child: Ink(
                  width: 48,
                  height: 48,
                  // Grafito: un aro fino (como el play del reproductor).
                  decoration: KijiLook.museum
                      ? BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: KijiColors.text.withValues(alpha: 0.85), width: 1.2),
                        )
                      : BoxDecoration(shape: BoxShape.circle, gradient: KijiColors.accentGradientDiagonal),
                  child: InkWell(
                    onTap: () => ref.read(playbackProvider.notifier).togglePlayPause(),
                    child: Tooltip(
                      message: isPlaying ? tx.pausar : tx.reproducir,
                      child: Icon(
                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: KijiLook.museum ? KijiColors.text : KijiColors.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHome extends StatelessWidget {
  const _EmptyHome({required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Glass(
      blur: false,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tx.eligeUnaCancion, style: KijiText.title(size: 20)),
          const SizedBox(height: 6),
          Text(tx.loQueEscuchesApareceAquiTodo, style: TextStyle(color: KijiColors.muted)),
          const SizedBox(height: 14),
          FilledButton.icon(onPressed: onSearch, icon: const Icon(Icons.search_rounded), label: Text(tx.buscarMusica)),
        ],
      ),
    );
  }
}

/// «🔥 5» junto a la hora: días seguidos escuchando (desde 2). Con su nombre para TalkBack.
class _StreakBadge extends ConsumerWidget {
  const _StreakBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // La tarjeta de racha va más abajo (1.0): aquí, el 🔥 siempre.
    final days = ref.watch(currentStreakProvider);
    if (days < 2) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Tooltip(
        message: tx.rachaDias(days),
        child: Semantics(
          label: tx.rachaDias(days),
          excludeSemantics: true,
          child: Row(
            key: const Key('streak-badge'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_fire_department_rounded, size: 16, color: KijiColors.violet),
              const SizedBox(width: 2),
              Text('$days', style: KijiText.mono(size: 13, color: KijiColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
