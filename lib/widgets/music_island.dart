import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../features/customize/presentation/track_text.dart';
import '../features/desktop/mini_mode.dart';
import '../features/lyrics/presentation/lyrics_fullscreen.dart' show playerFullscreenProvider;
import '../features/settings/data/settings_store.dart';
import '../models/track.dart';
import '../providers/playback_provider.dart';
import '../screens/player/player_screen.dart';
import '../theme/kiji_tokens.dart';
import '../utils/duration_formatter.dart';
import 'nocturne/loading_ring.dart';
import 'nocturne/ornament_loop.dart';
import 'album_cover.dart';
import 'global_mini_player.dart';
import 'smooth_size.dart';

/// Isla de música (1.0): una cápsula negra arriba, debajo de la barra de estado y de la cámara.
///
/// En el teléfono se queda siempre que haya algo en la cola (sonando o en pausa) y tiene su propio lugar: el contenido
/// empieza debajo ([IslandSpace]), así no tapa nada. No va dentro de la barra de estado porque Android no le pasa los
/// toques de esa franja a ninguna app. En la ventana ancha de la PC, que ya tiene su barra del reproductor, aparece solo
/// al cambiar de canción.
///
/// Al cambiar de canción se estira con el título y el artista y vuelve a cápsula. Tocarla la abre con los controles y el
/// progreso; tocar fuera o «Atrás» la cierra. Ajuste `musicIsland`.
class MusicIsland extends ConsumerStatefulWidget {
  const MusicIsland({super.key, required this.observer});

  final MiniPlayerRouteObserver observer;

  /// Cuánto se queda estirada con la canción nueva.
  static const newsStay = Duration(seconds: 4);

  /// Si se queda siempre a la vista (teléfono, o ventana angosta de la PC).
  static bool stays(BuildContext context) =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      MediaQuery.sizeOf(context).width < KijiSizes.desktopBreakpoint;

  @override
  ConsumerState<MusicIsland> createState() => _MusicIslandState();
}

/// Las pantallas donde no va: las de una sola tarea, las que se comparten como imagen y el modo auto.
const _withoutIsland = {
  KijiRoutes.share,
  KijiRoutes.welcome,
  KijiRoutes.style,
  KijiRoutes.whatsNew,
  KijiRoutes.car,
};

/// Alto de la cápsula: más baja si la pantalla también lo es (teléfono girado).
double _pillHeight(BuildContext context) => MediaQuery.sizeOf(context).height < 520 ? 28 : 34;

/// Dónde se dibuja la cápsula, contando desde arriba de la pantalla.
double _pillTop(BuildContext context) => math.max(MediaQuery.paddingOf(context).top, 2) + 2;

/// Si la isla se ve en esta pantalla.
bool _allowed(BuildContext context, WidgetRef ref, RouteStackInfo routes) {
  final size = MediaQuery.sizeOf(context);
  return ref.watch(settingsProvider.select((s) => s.musicIsland)) &&
      ref.watch(playbackProvider.select((p) => p.track != null)) &&
      !ref.watch(playerFullscreenProvider) &&
      !_withoutIsland.contains(routes.topPageName) &&
      // Teléfono girado: con el teclado abierto casi no queda pantalla, y el reproductor y la letra la usan entera.
      !(size.height < 520 &&
          (MediaQuery.viewInsetsOf(context).bottom > 0 ||
              routes.topPageName == KijiRoutes.player ||
              routes.topPageName == KijiRoutes.lyrics));
}

/// Le guarda a la isla su lugar arriba: la app se acomoda como si la barra de estado fuera más alta (los fondos siguen
/// llegando hasta el borde).
class IslandSpace extends ConsumerWidget {
  const IslandSpace({super.key, required this.observer, required this.child});

  final MiniPlayerRouteObserver observer;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ValueListenableBuilder<RouteStackInfo>(
    valueListenable: observer.info,
    child: child,
    builder: (context, routes, child) {
      final media = MediaQuery.of(context);
      final reserve = MusicIsland.stays(context) && !ref.watch(miniModeProvider) && _allowed(context, ref, routes);
      final top = reserve ? _pillTop(context) + _pillHeight(context) + 2 : media.padding.top;
      return MediaQuery(
        data: media.copyWith(
          padding: media.padding.copyWith(top: top),
          viewPadding: media.viewPadding.copyWith(top: math.max(media.viewPadding.top, top)),
        ),
        child: child!,
      );
    },
  );
}

enum _IslandState { capsule, news, open }

/// Mientras la isla está abierta, «Atrás» la cierra: una ruta que no se ve ni tapa nada.
class _IslandRoute extends PopupRoute<void> {
  _IslandRoute() : super(settings: const RouteSettings(name: KijiRoutes.island));

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => true;
  @override
  String? get barrierLabel => tx.cerrar;
  @override
  Duration get transitionDuration => Duration.zero;
  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondary) =>
      const SizedBox.shrink();
}

class _MusicIslandState extends ConsumerState<MusicIsland> {
  _IslandState _state = _IslandState.capsule;
  Timer? _calm;
  String? _lastId;
  _IslandRoute? _route;

  @override
  void initState() {
    super.initState();
    _lastId = ref.read(playbackProvider).track?.id;
    widget.observer.info.addListener(_onRoutes);
  }

  @override
  void dispose() {
    widget.observer.info.removeListener(_onRoutes);
    _calm?.cancel();
    super.dispose();
  }

  /// Otra pantalla se abrió encima (una notificación, un atajo): la isla no se queda abierta.
  void _onRoutes() {
    if (_route != null && !(_route!.isCurrent)) _close();
  }

  void _announce() {
    if (_state == _IslandState.open) return;
    _calm?.cancel();
    setState(() => _state = _IslandState.news);
    _calm = Timer(MusicIsland.newsStay, () {
      if (mounted && _state == _IslandState.news) setState(() => _state = _IslandState.capsule);
    });
  }

  void _open() {
    if (_state == _IslandState.open) return;
    _calm?.cancel();
    setState(() => _state = _IslandState.open);
    final navigator = kijiNavigatorKey.currentState;
    if (navigator == null) return;
    final route = _route = _IslandRoute();
    unawaited(
      navigator.push(route).whenComplete(() {
        if (identical(_route, route)) _route = null;
        if (mounted && _state == _IslandState.open) setState(() => _state = _IslandState.capsule);
      }),
    );
  }

  void _close() {
    final route = _route;
    _route = null;
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
    if (mounted && _state == _IslandState.open) setState(() => _state = _IslandState.capsule);
  }

  void _openPlayer() {
    _close();
    final context = kijiNavigatorKey.currentContext;
    if (context != null && widget.observer.info.value.topPageName != KijiRoutes.player) {
      unawaited(PlayerScreen.open(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(playbackProvider.select((p) => p.track?.id), (_, id) {
      if (id == null) _close();
      if (id == null || id == _lastId) return;
      final first = _lastId == null;
      _lastId = id;
      // La primera canción al abrir Kiji (la cola restaurada) no se anuncia.
      if (!first && ref.read(settingsProvider).musicIsland) _announce();
    });
    final track = ref.watch(playbackProvider.select((p) => p.track));
    final stays = MusicIsland.stays(context);
    return ValueListenableBuilder<RouteStackInfo>(
      valueListenable: widget.observer.info,
      builder: (context, routes, _) {
        final visible = track != null && _allowed(context, ref, routes) && (stays || _state != _IslandState.capsule);
        final open = visible && _state == _IslandState.open;
        if (track == null) return const SizedBox.shrink();
        final still = KijiEffects.still(context);
        return Stack(
          children: [
            if (open)
              Positioned.fill(
                child: Semantics(
                  container: true,
                  button: true,
                  label: tx.cerrar,
                  child: GestureDetector(
                    key: const Key('music-island-outside'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _close,
                  ),
                ),
              ),
            Positioned(
              top: _pillTop(context),
              left: 8,
              right: 8,
              child: Align(
                alignment: Alignment.topCenter,
                child: AnimatedSlide(
                  offset: visible ? Offset.zero : const Offset(0, -1.6),
                  duration: still ? Duration.zero : KijiMotion.normal,
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: visible ? 1 : 0,
                    duration: still ? Duration.zero : const Duration(milliseconds: 200),
                    child: ExcludeSemantics(
                      excluding: !visible,
                      child: IgnorePointer(
                        // Con una hoja o un diálogo abierto se ve, pero el toque es para cerrarlo.
                        ignoring: !visible || routes.popupOpen,
                        // Escondida, sus barritas no se animan: hacían dibujar toda la pantalla sin parar.
                        child: TickerMode(
                          enabled: visible,
                          child: _Island(
                            track: track,
                            state: _state,
                            still: still,
                            height: _pillHeight(context),
                            onOpen: _open,
                            onOpenPlayer: _openPlayer,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Siempre negra (como las islas de los teléfonos), en todos los estilos: texto blanco con contraste alto.
const _ink = Colors.white;
const _soft = Color(0xB8FFFFFF);
const _black = Color(0xFF000000);

class _Island extends ConsumerWidget {
  const _Island({
    required this.track,
    required this.state,
    required this.still,
    required this.height,
    required this.onOpen,
    required this.onOpenPlayer,
  });

  final Track track;
  final _IslandState state;
  final bool still;
  final double height;
  final VoidCallback onOpen;
  final VoidCallback onOpenPlayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = state == _IslandState.open;
    final playing = ref.watch(playbackProvider.select((p) => p.isPlaying));
    final radius = BorderRadius.circular(open ? 28 : height / 2);
    final width = MediaQuery.sizeOf(context).width - 16;
    final bars = _Bars(playing: playing && !still, color: track.coverColor);
    final cover = TrackArtwork(
      track: track,
      size: open ? 52 : height - 8,
      radius: open ? 12 : (height - 8) / 2.6,
      showDownloadState: false,
    );
    return Semantics(
      container: true,
      button: !open,
      label: playing ? tx.islaSonando(track.title, track.artist) : tx.islaEnPausa(track.title, track.artist),
      onTap: open ? null : onOpen,
      child: AnimatedContainer(
        duration: still ? Duration.zero : KijiMotion.normal,
        curve: Curves.easeOutCubic,
        key: const Key('music-island'),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _black,
          borderRadius: radius,
          // Un hilo de luz: sin él, la cápsula se pierde en los estilos oscuros.
          border: Border.all(color: const Color(0x3DFFFFFF)),
          boxShadow: open ? const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 8))] : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            excludeFromSemantics: true,
            // Abierta, un toque en el fondo negro no hace nada (cerrar es tocar fuera).
            onTap: open ? null : onOpen,
            child: SmoothSize(
              child: SizedBox(
                width: switch (state) {
                  _IslandState.capsule => height * 3.5,
                  _IslandState.news => math.min(width, 300),
                  _IslandState.open => math.min(width, 420),
                },
                height: open ? null : height - 2,
                child: open
                    ? _OpenIsland(track: track, cover: cover, bars: bars, playing: playing, onOpenPlayer: onOpenPlayer)
                    : ExcludeSemantics(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(3, 3, 12, 3),
                          child: Row(
                            children: [
                              cover,
                              const SizedBox(width: 8),
                              Expanded(child: state == _IslandState.news ? _News(track) : const SizedBox.shrink()),
                              const SizedBox(width: 8),
                              bars,
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El título y el artista de la canción que acaba de empezar. La cápsula tiene alto fijo: con letra muy grande crecen
/// hasta un límite (en el mini-reproductor y en la isla abierta se ven enteros).
class _News extends StatelessWidget {
  const _News(this.track);

  final Track track;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.1,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        width: 216,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackTitleText(
              track,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: _ink, fontWeight: FontWeight.w700, fontSize: 12.5, height: 1.15),
            ),
            TrackArtistText(
              track,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: _soft, fontSize: 11, height: 1.15),
            ),
          ],
        ),
      ),
    ),
  );
}

class _OpenIsland extends ConsumerWidget {
  const _OpenIsland({
    required this.track,
    required this.cover,
    required this.bars,
    required this.playing,
    required this.onOpenPlayer,
  });

  final Track track;
  final Widget cover;
  final Widget bars;
  final bool playing;
  final VoidCallback onOpenPlayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(playbackProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            key: const Key('music-island-title'),
            borderRadius: BorderRadius.circular(14),
            onTap: onOpenPlayer,
            child: Row(
              children: [
                cover,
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
                        style: const TextStyle(color: _ink, fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      TrackArtistText(
                        track,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _soft, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                bars,
              ],
            ),
          ),
          const SizedBox(height: 6),
          const _IslandProgress(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                key: const Key('music-island-previous'),
                tooltip: tx.anterior,
                color: _ink,
                iconSize: 30,
                onPressed: notifier.previousTrack,
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              IconButton(
                key: const Key('music-island-play'),
                tooltip: playing ? tx.pausar : tx.reproducir,
                color: _ink,
                iconSize: 42,
                onPressed: notifier.togglePlayPause,
                icon: LoadingRing(
                  size: 48,
                  color: _ink,
                  child: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                ),
              ),
              IconButton(
                key: const Key('music-island-next'),
                tooltip: tx.siguiente,
                color: _ink,
                iconSize: 30,
                onPressed: notifier.nextTrack,
                icon: const Icon(Icons.skip_next_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// El progreso de la isla abierta; se puede arrastrar.
class _IslandProgress extends ConsumerStatefulWidget {
  const _IslandProgress();

  @override
  ConsumerState<_IslandProgress> createState() => _IslandProgressState();
}

class _IslandProgressState extends ConsumerState<_IslandProgress> {
  /// Mientras se arrastra: dónde va el dedo.
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final (seconds, length) = ref.watch(playbackProvider.select((p) => (p.position.inSeconds, p.duration)));
    final total = length.inMilliseconds;
    final value = _dragging ?? (total == 0 ? 0.0 : (seconds * 1000 / total).clamp(0.0, 1.0));
    final at = Duration(milliseconds: (value * total).round());
    Widget time(Duration t) => Text(
      formatDuration(t),
      style: const TextStyle(color: _soft, fontSize: 11.5, fontFeatures: [ui.FontFeature.tabularFigures()]),
    );
    return Row(
      children: [
        time(at),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: _ink,
              thumbColor: _ink,
              inactiveTrackColor: const Color(0x47FFFFFF),
              overlayColor: const Color(0x29FFFFFF),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              key: const Key('music-island-progress'),
              value: value,
              semanticFormatterCallback: (v) => formatDuration(Duration(milliseconds: (v * total).round())),
              onChanged: total == 0 ? null : (v) => setState(() => _dragging = v),
              onChangeEnd: (v) {
                unawaited(ref.read(playbackProvider.notifier).seekToProgress(v));
                setState(() => _dragging = null);
              },
            ),
          ),
        ),
        time(length),
      ],
    );
  }
}

/// Las barritas que bailan mientras suena (quietas en pausa o con «reducir animaciones»).
class _Bars extends StatefulWidget {
  const _Bars({required this.playing, required this.color});
  final bool playing;
  final Color color;
  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> with SingleTickerProviderStateMixin {
  late final _c = OrnamentLoop(vsync: this, period: const Duration(milliseconds: 1100), fps: 15);

  @override
  void initState() {
    super.initState();
    if (widget.playing) _c.repeat();
  }

  @override
  void didUpdateWidget(_Bars old) {
    super.didUpdateWidget(old);
    if (widget.playing) _c.repeat();
    if (!widget.playing) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      key: const Key('music-island-bars'),
      size: const Size(18, 16),
      painter: _BarsPainter(_c, Color.lerp(widget.color, Colors.white, 0.45)!, widget.playing),
    ),
  );
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.phase, this.color, this.playing) : super(repaint: phase);

  final Animation<double> phase;
  final Color color;
  final bool playing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final (i, (speed, shift)) in const [(1, 0.0), (2, 0.35), (1, 0.6), (2, 0.8)].indexed) {
      final x = 1.5 + i * 5.0;
      // En pausa, cuatro puntos parejos.
      final wave = playing ? 0.5 + 0.5 * math.sin((phase.value * speed + shift) * 2 * math.pi) : 0.0;
      final half = playing ? 1.5 + (size.height / 2 - 3) * wave : 0.5;
      canvas.drawLine(Offset(x, size.height / 2 - half), Offset(x, size.height / 2 + half), paint);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.color != color || old.playing != playing;
}
