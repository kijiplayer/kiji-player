import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/track.dart';
import '../providers/playback_provider.dart';
import '../screens/player/player_screen.dart';
import '../theme/kiji_tokens.dart';
import 'nocturne/micro_motion.dart';
import 'album_cover.dart';
import 'global_mini_player.dart';
import 'nocturne/glow.dart';
import 'nocturne/loading_ring.dart';
import '../features/customize/presentation/track_text.dart';
import '../features/favorites/favorites.dart';
import '../features/queue/presentation/track_actions.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Etiqueta de la carátula que se expande del mini-reproductor al reproductor.
String coverHeroTag(Track track) => 'kiji-cover-${track.id}';

/// Alto del mini-reproductor (fila de 48, la barra de progreso y sus márgenes).
const miniPlayerHeight = 76.0;

/// Sobre el «Liquid Glass real», que deja pasar entero el color de atrás: cuánto del fondo del estilo lleva el
/// mini-reproductor, y el color del artista. Se lee sobre cualquier imagen (test/style_test.dart).
const miniPlayerVeil = 0.68;
Color miniPlayerArtist(Color muted, Color text) => Color.lerp(muted, text, 0.75)!;

/// El vidrio del mini-reproductor (o solo su velo, si ya va adentro de otro vidrio).
Widget _miniShell({required bool bare, required Widget child}) => bare
    ? DecoratedBox(
        decoration: ShapeDecoration(
          color: KijiColors.background.withValues(alpha: miniPlayerVeil),
          shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(KijiRadii.miniPlayer)),
        ),
        child: child,
      )
    : GlowPanel(radius: KijiRadii.miniPlayer, floating: true, strength: 0.35, child: child);

/// Mini-reproductor de vidrio (1.0): portada, título, Me gusta, anterior, pausa y siguiente, y abajo la barra de progreso
/// fina con su punto. Mantenerlo presionado abre las opciones de la canción (agregar a una playlist, compartir…). Sin
/// canción elegida, no ocupa lugar.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key, this.useAppNavigator = false, this.bare = false});

  /// true en el mini-reproductor global, que vive afuera del Navigator.
  final bool useAppNavigator;

  /// Sin vidrio propio: va adentro del «Liquid Glass real» (0.9).
  final bool bare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Solo la canción y si suena: la posición cambia varias veces por segundo y la mira solo la
    // línea de progreso (abajo), así el vidrio con desenfoque no se redibuja entero cada vez.
    final track = ref.watch(playbackProvider.select((p) => p.track));
    if (track == null) return const SizedBox.shrink();
    BuildContext nav() => useAppNavigator ? (kijiNavigatorKey.currentContext ?? context) : context;

    return _miniShell(
      bare: bare,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => PlayerScreen.open(nav()),
              onLongPress: () => showTrackActions(nav(), ref, track),
              onSecondaryTap: () => showTrackActions(nav(), ref, track),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 2),
                child: LayoutBuilder(
                  builder: (context, box) => Row(
                    children: [
                      // Solo el de Inicio (adentro del Navigator) puede volar al reproductor.
                      if (useAppNavigator)
                        TrackArtwork(track: track, size: 44, radius: 12)
                      else
                        Hero(
                          tag: coverHeroTag(track),
                          curve: KijiLook.museum ? KijiMotion.spring : Curves.fastOutSlowIn,
                          child: TrackArtwork(track: track, size: 44, radius: 12),
                        ),
                      const SizedBox(width: 12),
                      // El mini-reproductor tiene alto fijo: con letra muy grande, el título y el artista
                      // crecen hasta un límite (en el reproductor completo se ven enteros).
                      Expanded(
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TrackTitleText(
                                track,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontWeight: FontWeight.w600, color: KijiColors.text),
                              ),
                              const SizedBox(height: 2),
                              TrackArtistText(
                                track,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: bare ? miniPlayerArtist(KijiColors.muted, KijiColors.text) : KijiColors.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Con la letra grande, el título necesita más lugar.
                      _MiniControls(width: box.maxWidth / math.max(1, MediaQuery.textScalerOf(context).scale(1))),
                    ],
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 0, 14, 6),
              child: RepaintBoundary(child: _MiniProgress()),
            ),
          ],
        ),
      ),
    );
  }
}

/// Me gusta, anterior, pausa (el círculo claro) y siguiente. Si no entran (pantalla dividida, teléfono girado), se van
/// primero Me gusta y después anterior: la pausa y siguiente quedan siempre, y todo sigue en el reproductor.
class _MiniControls extends ConsumerWidget {
  const _MiniControls({required this.width});

  /// El ancho de toda la fila, en letras de tamaño normal.
  final double width;

  static const _narrow = 290.0;
  static const _tiny = 240.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (track, isPlaying) = ref.watch(playbackProvider.select((p) => (p.track, p.isPlaying)));
    if (track == null) return const SizedBox.shrink();
    final liked = ref.watch(favoritesProvider.select((f) => f.containsKey(track.id)));
    final notifier = ref.read(playbackProvider.notifier);
    Widget button(Key key, IconData icon, String tooltip, VoidCallback onPressed, {Color? color, double size = 26}) =>
        IconButton(
          key: key,
          tooltip: tooltip,
          onPressed: onPressed,
          iconSize: size,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 42, height: 48),
          color: color ?? KijiColors.text,
          icon: PopSwitcher(child: Icon(icon, key: ValueKey(icon))),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (width >= _narrow)
          button(
            const Key('mini-like'),
            liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            liked ? tx.quitarDeMeGusta : tx.agregarAMeGusta,
            () => ref.read(favoritesProvider.notifier).toggle(track),
            color: liked ? KijiColors.heart : null,
            size: 23,
          ),
        if (width >= _tiny)
          button(const Key('mini-previous'), Icons.skip_previous_rounded, tx.anterior, notifier.previousTrack),
        PressScale(
          child: LoadingRing(
            size: 46,
            child: IconButton(
              key: const Key('mini-play'),
              onPressed: notifier.togglePlayPause,
              tooltip: isPlaying ? tx.pausar : tx.reproducir,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              icon: DecoratedBox(
                decoration: BoxDecoration(color: KijiColors.text, shape: BoxShape.circle),
                child: SizedBox.square(
                  dimension: 40,
                  child: PopSwitcher(
                    child: Icon(
                      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      key: ValueKey(isPlaying),
                      size: 26,
                      color: KijiColors.background,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        button(const Key('mini-next'), Icons.skip_next_rounded, tx.siguiente, notifier.nextTrack),
      ],
    );
  }
}

/// La barra de progreso del mini-reproductor, con su punto: es lo único que cambia con la posición.
class _MiniProgress extends ConsumerWidget {
  const _MiniProgress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // En milésimas: no hace falta redibujar por cambios que no se ven.
    final progress = ref.watch(playbackProvider.select((p) => (p.progress.clamp(0.0, 1.0) * 1000).round()));
    return CustomPaint(
      size: const Size(double.infinity, 9),
      painter: _MiniProgressPainter(
        progress / 1000,
        KijiColors.violet,
        KijiColors.cyan,
        KijiColors.waveRest,
        KijiColors.text,
      ),
    );
  }
}

class _MiniProgressPainter extends CustomPainter {
  const _MiniProgressPainter(this.progress, this.from, this.to, this.rest, this.dot);

  final double progress;
  final Color from, to, rest, dot;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    const radius = 4.0;
    final line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final start = Offset(1.5, y);
    canvas.drawLine(start, Offset(size.width - 1.5, y), line..color = rest);
    final x = radius + (size.width - radius * 2) * progress;
    final done = Rect.fromLTRB(0, 0, x, size.height);
    canvas.drawLine(
      start,
      Offset(x, y),
      line
        ..color = to
        ..shader = LinearGradient(colors: [from, to]).createShader(done),
    );
    canvas.drawCircle(Offset(x, y), radius, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_MiniProgressPainter old) =>
      old.progress != progress || old.from != from || old.to != to || old.rest != rest || old.dot != dot;
}
