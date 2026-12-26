import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/favorites/favorites.dart';
import '../../features/lyrics/domain/lyrics.dart';
import '../../features/lyrics/lyrics_provider.dart';
import '../../features/lyrics/presentation/karaoke_line.dart';
import '../../features/lyrics/presentation/lyrics_screen.dart';
import '../../features/queue/presentation/queue_screen.dart';
import '../../features/settings/data/settings_store.dart';
import '../../features/share_cards/now_playing_card.dart';
import '../../models/track.dart';
import '../../providers/appearance_provider.dart';
import '../../providers/playback_provider.dart';
import '../../theme/kiji_tokens.dart';
import '../../utils/duration_formatter.dart';
import '../../widgets/album_cover.dart';
import '../../widgets/nocturne/glass.dart';
import '../../features/customize/presentation/track_text.dart';

import 'package:kiji_player/l10n/l10n.dart';

import 'player_screen.dart' show showPlayerMenu;

/// Marcas del arco de progreso.
const immersiveTicks = 41;

/// Dónde empieza el arco (en radianes, 0 = a la derecha, sentido horario) y cuánto recorre: abierto
/// abajo, pasando por arriba de la portada.
const _arcStart = 150 * pi / 180;
const _arcSweep = 240 * pi / 180;

/// Dónde empiezan las marcas, desde el centro de la portada ([size]: el lado reservado para ella).
double immersiveRing(double size) => size / 2 + 18;

/// Redondeo de las esquinas de la portada, en partes de su lado (en los estilos que lo permiten).
const _coverRounding = 0.26;

/// Lado de la portada para que el arco de marcas pase por afuera, sin tapar sus esquinas: son lo que más se aleja del
/// centro. Con esquinas rectas (Consola, Papel…) queda un poco más chica que con esquinas redondas.
double immersiveCoverSide(double size) {
  // La punta de una esquina de radio r queda a lado·√2/2 − r·(√2 − 1) del centro.
  final reach = immersiveRing(size) - 8;
  final rounded = reach / (sqrt2 / 2 - _coverRounding * (sqrt2 - 1));
  final radius = KijiLook.cover(rounded * _coverRounding);
  return (reach + radius * (sqrt2 - 1)) / (sqrt2 / 2);
}

/// Qué parte de la canción corresponde a tocar en [point] (relativo al centro de la portada), o
/// null si cae en el hueco de abajo del arco.
double? arcProgressAt(Offset point) {
  var angle = atan2(point.dy, point.dx); // -pi..pi, 0 a la derecha, positivo hacia abajo
  var fromStart = angle - _arcStart;
  while (fromStart < 0) {
    fromStart += 2 * pi;
  }
  if (fromStart <= _arcSweep) return fromStart / _arcSweep;
  // En el hueco: lo más cercano de las dos puntas.
  angle = fromStart - _arcSweep;
  return angle < (2 * pi - _arcSweep) / 2 ? 1 : 0;
}

/// Reproductor 1.0 para el teléfono: fondo con el color de la portada, la portada rodeada por un
/// arco de marcas que es la barra de progreso (se arrastra), la letra grande palabra por palabra
/// (solo si la persona la pidió con «Letra»: la letra nunca se busca sola), título y artista abajo a
/// la izquierda y una columna de botones de vidrio a la derecha.
class ImmersivePlayer extends ConsumerWidget {
  const ImmersivePlayer({super.key, required this.track, required this.topBar, required this.controls});

  final Track track;

  /// La barra de arriba del reproductor (bajar, «Reproduciendo desde»).
  final Widget topBar;

  /// Anterior, play y siguiente.
  final Widget controls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lyricsOn = ref.watch(settingsProvider.select((s) => s.playerLyrics));
    return LayoutBuilder(
      builder: (context, box) {
        final ideal = min(box.maxWidth - 120, box.maxHeight * (lyricsOn ? 0.32 : 0.4)).clamp(140.0, 420.0);
        // Todo lo que no es la portada ocupa unos 590 px con los botones en columna. Si no entra (muchos
        // teléfonos de 360 × 800), los botones van en fila, debajo del título; y si aun así no entra
        // (ventana mínima, letra del sistema grande), se desliza.
        final rest = 590 + 120 * (MediaQuery.textScalerOf(context).scale(1) - 1);
        final short = box.maxHeight < ideal + rest;
        final cover = short ? min(ideal, box.maxHeight - (lyricsOn ? 550 : 440)).clamp(140.0, 420.0) : ideal;
        Widget gap() => short ? const SizedBox(height: 8) : const Spacer();
        final content = Column(
          key: const Key('immersive-player'),
          children: [
            topBar,
            gap(),
            Center(
              child: _CoverArc(track: track, size: cover),
            ),
            const SizedBox(height: 8),
            const _Times(),
            gap(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (lyricsOn) LyricsPreview(track: track),
                        const SizedBox(height: 16),
                        TrackTitleText(
                          track,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: KijiText.title(size: 26),
                        ),
                        const SizedBox(height: 4),
                        TrackArtistText(
                          track,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: KijiColors.muted, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  if (!short) ...[const SizedBox(width: 12), _SideButtons(track: track)],
                ],
              ),
            ),
            if (short) _SideButtons(track: track, row: true),
            const SizedBox(height: 16),
            controls,
            const SizedBox(height: 12),
          ],
        );
        return short ? SingleChildScrollView(child: content) : content;
      },
    );
  }
}

/// Fondo del reproductor inmersivo: un degradado desde el color de la portada. En un estilo claro
/// (Papel), apenas un tinte: el texto sigue con los colores del estilo.
class ImmersiveBackground extends StatelessWidget {
  const ImmersiveBackground({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final light = KijiColors.palette.isLight;
    final tint = track.coverColor;
    final top = light
        ? Color.alphaBlend(tint.withValues(alpha: 0.12), KijiColors.background)
        : Color.alphaBlend(Color.lerp(tint, Colors.black, 0.45)!.withValues(alpha: 0.9), KijiColors.background);
    return AnimatedContainer(
      duration: KijiMotion.normal,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, KijiColors.background],
          stops: const [0, 0.85],
        ),
      ),
    );
  }
}

class _CoverArc extends ConsumerStatefulWidget {
  const _CoverArc({required this.track, required this.size});

  final Track track;
  final double size;

  @override
  ConsumerState<_CoverArc> createState() => _CoverArcState();
}

class _CoverArcState extends ConsumerState<_CoverArc> {
  /// Mientras se arrastra: dónde va el dedo (la canción salta al soltar).
  double? _dragging;
  int _lastTick = -1;

  double get _box => widget.size + 64;

  /// Sobre las marcas (con lugar para el dedo), no sobre la portada.
  bool _onArc(Offset local) =>
      ((local - Offset(_box / 2, _box / 2)).distance - immersiveRing(widget.size)).abs() <= 26;

  void _move(Offset local) {
    final value = arcProgressAt(local - Offset(_box / 2, _box / 2));
    if (value == null) return;
    final tick = (value * (immersiveTicks - 1)).round();
    if (tick != _lastTick) {
      _lastTick = tick;
      HapticFeedback.selectionClick();
    }
    setState(() => _dragging = value);
  }

  void _release() {
    final value = _dragging;
    setState(() => _dragging = null);
    _lastTick = -1;
    if (value != null) ref.read(playbackProvider.notifier).seekToProgress(value);
  }

  @override
  Widget build(BuildContext context) {
    final double progress =
        _dragging ??
        ref.watch(
          playbackProvider.select(
            (s) => s.duration.inMilliseconds == 0
                ? 0.0
                : (s.position.inMilliseconds / s.duration.inMilliseconds).clamp(0.0, 1.0).toDouble(),
          ),
        );
    final cover = immersiveCoverSide(widget.size);
    return Semantics(
      // Un nodo propio: si no, el lector de pantalla junta el título, el artista y los tiempos en uno solo.
      container: true,
      slider: true,
      label: tx.posicionDeLaCancion,
      value: '${(progress * 100).round()} %',
      increasedValue: '${min(100, (progress * 100).round() + 5)} %',
      decreasedValue: '${max(0, (progress * 100).round() - 5)} %',
      onIncrease: () => ref.read(playbackProvider.notifier).seekToProgress(min(1, progress + 0.05)),
      onDecrease: () => ref.read(playbackProvider.notifier).seekToProgress(max(0, progress - 0.05)),
      child: RawGestureDetector(
        key: const Key('immersive-arc'),
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        gestures: {
          _ArcDragRecognizer: GestureRecognizerFactoryWithHandlers<_ArcDragRecognizer>(
            _ArcDragRecognizer.new,
            (recognizer) => recognizer
              ..onArc = _onArc
              ..onStart = ((d) => _move(d.localPosition))
              ..onUpdate = ((d) => _move(d.localPosition))
              ..onEnd = ((_) => _release())
              ..onCancel = _release,
          ),
        },
        child: SizedBox.square(
          dimension: _box,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Hero(
                tag: 'immersive-cover-${widget.track.id}',
                child: TrackArtwork(
                  track: widget.track,
                  size: cover,
                  radius: cover * _coverRounding,
                  showDownloadState: false,
                ),
              ),
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: ArcTicksPainter(
                      progress: progress,
                      radius: immersiveRing(widget.size),
                      done: KijiLook.museum ? Colors.white : KijiColors.cyan,
                      rest: KijiColors.text.withValues(alpha: 0.28),
                      dragging: _dragging != null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lo que empieza sobre el arco es del arco desde el primer toque. Con un arrastre común, a los costados el
/// dedo se mueve en vertical y el gesto se lo quedaba «deslizar» (cerrar el reproductor o abrir la letra).
class _ArcDragRecognizer extends PanGestureRecognizer {
  bool Function(Offset local) onArc = (_) => true;

  @override
  bool isPointerAllowed(PointerEvent event) => onArc(event.localPosition) && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolvePointer(event.pointer, GestureDisposition.accepted);
  }
}

/// Las marcas del arco: las que ya sonaron, con el acento; las que faltan, apagadas. La marca de
/// donde va la canción, más larga.
class ArcTicksPainter extends CustomPainter {
  ArcTicksPainter({
    required this.progress,
    required this.radius,
    required this.done,
    required this.rest,
    this.dragging = false,
  });

  final double progress;
  final double radius;
  final Color done;
  final Color rest;
  final bool dragging;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final current = (progress * (immersiveTicks - 1)).round();
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    for (var i = 0; i < immersiveTicks; i++) {
      final angle = _arcStart + _arcSweep * i / (immersiveTicks - 1);
      final direction = Offset(cos(angle), sin(angle));
      final long = i == current ? (dragging ? 22.0 : 16.0) : 10.0;
      paint
        ..color = i <= current ? done : rest
        ..strokeWidth = i == current ? 4 : 3;
      canvas.drawLine(center + direction * radius, center + direction * (radius + long), paint);
    }
  }

  @override
  bool shouldRepaint(ArcTicksPainter old) =>
      (old.progress * (immersiveTicks - 1)).round() != (progress * (immersiveTicks - 1)).round() ||
      old.radius != radius ||
      old.done != done ||
      old.rest != rest ||
      old.dragging != dragging;
}

class _Times extends ConsumerWidget {
  const _Times();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final times = ref.watch(
      playbackProvider.select((s) => (position: s.position.inSeconds, duration: s.duration.inSeconds)),
    );
    return Text(
      '${formatDuration(Duration(seconds: times.position))}  /  ${formatDuration(Duration(seconds: times.duration))}',
      style: KijiText.mono(size: 12, color: KijiColors.muted),
    );
  }
}

/// La línea que suena, grande y palabra por palabra, y la siguiente apagada. Sin letra
/// sincronizada: nada (la letra completa sigue a un toque, en «Letra»).
class LyricsPreview extends ConsumerWidget {
  const LyricsPreview({super.key, required this.track, this.size = 28, this.lines = 1});

  final Track track;

  /// Tamaño de la línea que suena (la siguiente, un poco más chica).
  final double size;

  /// Cuántas líneas siguientes se ven, apagadas.
  final int lines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lyrics = ref.watch(lyricsProvider(lyricsRequestFor(track))).valueOrNull;
    final synced = lyrics?.synced ?? const <LyricLine>[];
    if (synced.isEmpty) return const SizedBox.shrink();
    final offset = ref.watch(lyricsOffsetProvider(track.id)).valueOrNull ?? Duration.zero;
    final index = ref.watch(playbackProvider.select((s) => currentLineIndex(synced, s.position + offset)));
    final calm = reduceMotion(context, ref);
    final line = index >= 0 ? synced[index] : null;
    final next = index + 1 < synced.length ? synced[index + 1] : null;
    final after = [for (var i = index + 1; i < min(synced.length, index + 1 + lines); i++) synced[i]];
    return GestureDetector(
      onTap: () => LyricsScreen.open(context),
      child: AnimatedSwitcher(
        duration: calm ? Duration.zero : KijiMotion.normal,
        child: Column(
          key: ValueKey(index),
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (line != null && line.text.trim().isNotEmpty)
              DefaultTextStyle.merge(
                style: KijiText.title(size: size, color: KijiColors.text).copyWith(height: 1.2),
                child: KaraokeLine(line: line, next: next?.time, offset: offset, calm: calm),
              ),
            for (final later in after)
              if (later.text.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  later.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: KijiText.title(size: size * 0.72, color: KijiColors.muted, weight: FontWeight.w600),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

/// Me gusta, cola, letra, compartir y más.
class _SideButtons extends ConsumerWidget {
  const _SideButtons({required this.track, this.row = false});

  final Track track;

  /// En fila (pantallas bajas) en vez de en columna.
  final bool row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liked = ref.watch(favoritesProvider).containsKey(track.id);
    final lyricsOn = ref.watch(settingsProvider.select((s) => s.playerLyrics));
    Widget button(Key key, IconData icon, String label, VoidCallback onTap, {bool on = false}) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: GlassIconButton(key: key, icon: icon, tooltip: label, active: on, onPressed: onTap),
    );
    return Flex(
      direction: row ? Axis.horizontal : Axis.vertical,
      mainAxisSize: row ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        button(
          const Key('immersive-like'),
          liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          liked ? tx.quitarDeMeGusta : tx.meGustaBoton,
          () => ref.read(favoritesProvider.notifier).toggle(track),
          on: liked,
        ),
        button(const Key('immersive-queue'), Icons.queue_music_rounded, tx.cola, () => QueueScreen.open(context)),
        // La primera vez muestra la letra aquí; después, abre la letra completa. Mantener: quitarla.
        GestureDetector(
          onLongPress: lyricsOn
              ? () => ref.read(settingsProvider.notifier).update((s) => s.copyWith(playerLyrics: false))
              : null,
          child: button(const Key('immersive-lyrics'), Icons.lyrics_outlined, tx.letra, () {
            if (lyricsOn) {
              LyricsScreen.open(context);
            } else {
              ref.read(settingsProvider.notifier).update((s) => s.copyWith(playerLyrics: true));
            }
          }, on: lyricsOn),
        ),
        button(const Key('immersive-share'), Icons.ios_share_rounded, tx.compartir, () {
          showShareCardScreen(context, track);
        }),
        button(const Key('immersive-more'), Icons.more_horiz_rounded, tx.masOpciones, () {
          showPlayerMenu(context, ref, track, tools: true);
        }),
      ],
    );
  }
}
