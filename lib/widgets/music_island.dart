import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../features/customize/presentation/track_text.dart';
import '../features/settings/data/settings_store.dart';
import '../models/track.dart';
import '../providers/playback_provider.dart';
import '../screens/player/player_screen.dart';
import '../theme/kiji_tokens.dart';
import 'nocturne/loading_ring.dart';
import 'nocturne/ornament_loop.dart';
import 'album_cover.dart';
import 'global_mini_player.dart';

/// Isla de música (1.0, teléfono y PC): al cambiar de canción aparece arriba una cápsula con la
/// portada y el título, y se va sola. Tocarla la abre con los controles; tocar el título abre el
/// reproductor. No se muestra en el reproductor ni con hojas abiertas. Ajuste `musicIsland`.
class MusicIsland extends ConsumerStatefulWidget {
  const MusicIsland({super.key, required this.observer});

  final MiniPlayerRouteObserver observer;

  /// Cuánto se queda a la vista: cerrada y abierta.
  static const shortStay = Duration(seconds: 4);
  static const longStay = Duration(seconds: 8);

  @override
  ConsumerState<MusicIsland> createState() => _MusicIslandState();
}

enum _IslandState { hidden, pill, open }

class _MusicIslandState extends ConsumerState<MusicIsland> {
  _IslandState _state = _IslandState.hidden;
  Timer? _hide;
  String? _lastId;

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _show(_IslandState state) {
    _hide?.cancel();
    setState(() => _state = state);
    _hide = Timer(state == _IslandState.open ? MusicIsland.longStay : MusicIsland.shortStay, () {
      if (mounted) setState(() => _state = _IslandState.hidden);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(playbackProvider.select((p) => p.track?.id), (_, id) {
      if (id == null || id == _lastId) return;
      final first = _lastId == null;
      _lastId = id;
      // La primera canción al abrir Kiji (la cola restaurada) no se anuncia.
      if (!first && ref.read(settingsProvider).musicIsland) _show(_IslandState.pill);
    });
    final track = ref.watch(playbackProvider.select((p) => p.track));
    final calm = MediaQuery.of(context).disableAnimations;
    return ValueListenableBuilder<RouteStackInfo>(
      valueListenable: widget.observer.info,
      builder: (context, routes, _) {
        final blocked = routes.popupOpen || KijiRoutes.hideMiniPlayer.difference({'/'}).contains(routes.topPageName);
        final visible = track != null && _state != _IslandState.hidden && !blocked;
        final open = _state == _IslandState.open;
        return Align(
          alignment: Alignment.topCenter,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: AnimatedSlide(
                offset: visible ? Offset.zero : const Offset(0, -1.6),
                duration: calm ? Duration.zero : const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: visible ? 1 : 0,
                  duration: calm ? Duration.zero : const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: !visible,
                    child: track == null
                        ? const SizedBox.shrink()
                        // Escondida, sus barritas no se animan: hacían dibujar toda la pantalla sin parar
                        // mientras sonaba algo (60 cuadros por segundo y medio núcleo del teléfono).
                        : TickerMode(
                            enabled: visible,
                            child: _Island(
                              track: track,
                              open: open,
                              calm: calm,
                              onTap: () => _show(open ? _IslandState.pill : _IslandState.open),
                              onOpenPlayer: () {
                                setState(() => _state = _IslandState.hidden);
                                final context = kijiNavigatorKey.currentContext;
                                if (context != null) unawaited(PlayerScreen.open(context));
                              },
                              onAction: () => _show(_IslandState.open),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Island extends ConsumerWidget {
  const _Island({
    required this.track,
    required this.open,
    required this.calm,
    required this.onTap,
    required this.onOpenPlayer,
    required this.onAction,
  });

  final Track track;
  final bool open;
  final bool calm;
  final VoidCallback onTap;
  final VoidCallback onOpenPlayer;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(playbackProvider.select((p) => p.isPlaying));
    final notifier = ref.read(playbackProvider.notifier);
    final width = MediaQuery.sizeOf(context).width;
    // Siempre oscura (como las islas de los teléfonos): texto blanco con contraste alto.
    const ink = Colors.white;
    final soft = Colors.white.withValues(alpha: 0.7);
    return Semantics(
      container: true,
      label: tx.islaSonando(track.title, track.artist),
      child: Material(
        key: const Key('music-island'),
        color: const Color(0xF0101014),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(open ? 26 : KijiRadii.pill),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
        elevation: 10,
        child: InkWell(
          borderRadius: BorderRadius.circular(open ? 26 : KijiRadii.pill),
          onTap: onTap,
          child: AnimatedSize(
            duration: calm ? Duration.zero : const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: SizedBox(
              width: open ? (width - 24).clamp(240.0, 420.0) : (width - 48).clamp(200.0, 320.0),
              child: Padding(
                padding: EdgeInsets.fromLTRB(8, 6, 14, open ? 10 : 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        TrackArtwork(
                          track: track,
                          size: open ? 48 : 30,
                          radius: open ? 12 : 15,
                          showDownloadState: false,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            key: const Key('music-island-title'),
                            onTap: open ? onOpenPlayer : onTap,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TrackTitleText(
                                  track,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: ink, fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                                if (open)
                                  TrackArtistText(
                                    track,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: soft, fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Bars(playing: playing && !calm, color: track.coverColor),
                      ],
                    ),
                    if (open)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            tooltip: tx.anterior,
                            color: ink,
                            onPressed: () {
                              onAction();
                              notifier.previousTrack();
                            },
                            icon: const Icon(Icons.skip_previous_rounded),
                          ),
                          IconButton(
                            key: const Key('music-island-play'),
                            tooltip: playing ? tx.pausar : tx.reproducir,
                            color: ink,
                            iconSize: 34,
                            onPressed: () {
                              onAction();
                              notifier.togglePlayPause();
                            },
                            icon: LoadingRing(
                              size: 40,
                              color: ink,
                              child: Icon(playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded),
                            ),
                          ),
                          IconButton(
                            tooltip: tx.siguiente,
                            color: ink,
                            onPressed: () {
                              onAction();
                              notifier.nextTrack();
                            },
                            icon: const Icon(Icons.skip_next_rounded),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tres barritas que bailan mientras suena (quietas en pausa o con «reducir animaciones»).
class _Bars extends StatefulWidget {
  const _Bars({required this.playing, required this.color});
  final bool playing;
  final Color color;
  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> with SingleTickerProviderStateMixin {
  late final _c = OrnamentLoop(vsync: this, period: const Duration(milliseconds: 900), reverse: true);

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
  Widget build(BuildContext context) {
    final color = Color.lerp(widget.color, Colors.white, 0.45)!;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final phase in const [0.0, 0.45, 0.8])
            Container(
              width: 3,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              height: 6 + 10 * ((_c.value + phase) % 1.0),
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
            ),
        ],
      ),
    );
  }
}
