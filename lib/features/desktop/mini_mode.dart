import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../providers/playback_provider.dart';
import '../../theme/kiji_tokens.dart';
import '../../widgets/album_cover.dart';
import '../../widgets/nocturne/loading_ring.dart';
import '../sleep_timer/presentation/timer_waveform.dart';
import '../customize/presentation/track_text.dart';
import 'desktop_window.dart';

/// Modo mini de la PC (1.0): la misma ventana de Kiji se achica a una tarjeta siempre encima, con
/// la portada, los controles y la onda. «Ampliar» la deja como estaba (tamaño y lugar). No abre
/// otra ventana: así no hay dos motores ni dos reproductores.
class MiniModeNotifier extends Notifier<bool> {
  MiniModeNotifier({WindowControls? window}) : _window = window ?? const WindowControls();

  final WindowControls _window;
  Rect? _before;

  /// Tamaño de la tarjeta (área de Flutter, sin marco: la barra de título se oculta).
  static const size = Size(380, 172);

  @override
  bool build() => false;

  Future<void> toggle() => state ? exit() : enter();

  Future<void> enter() async {
    if (state || !DesktopWindow.isDesktop) return;
    try {
      _before = await _window.bounds();
      // Primero el estado: así la app de abajo ya conserva su tamaño mientras la ventana se achica.
      state = true;
      await _window.mini(size);
    } catch (error) {
      debugPrint('=== VENTANA: no se pudo pasar al modo mini: $error ===');
      await _window.restore(_before);
      state = false;
    }
  }

  Future<void> exit() async {
    if (!state) return;
    // Primero la ventana: la app vuelve cuando ya tiene su tamaño.
    try {
      await _window.restore(_before);
    } catch (error) {
      debugPrint('=== VENTANA: no se pudo salir del modo mini: $error ===');
    }
    state = false;
  }
}

/// Lo que el modo mini le pide a la ventana (las pruebas lo cambian).
class WindowControls {
  const WindowControls();

  Future<Rect> bounds() => windowManager.getBounds();

  Future<void> mini(Size size) async {
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden, windowButtonVisibility: false);
    await windowManager.setMinimumSize(size);
    await windowManager.setSize(size);
    await windowManager.setAlwaysOnTop(true);
  }

  /// Primero el tamaño y después la barra de título: con la barra en la ventanita, la tarjeta no entraba.
  Future<void> restore(Rect? before) async {
    if (before != null) await windowManager.setBounds(before);
    await windowManager.setMinimumSize(DesktopWindow.minimumSize);
    await windowManager.setTitleBarStyle(TitleBarStyle.normal);
    await windowManager.setAlwaysOnTop(false);
  }
}

final miniModeProvider = NotifierProvider<MiniModeNotifier, bool>(MiniModeNotifier.new);

/// La tarjeta del modo mini. Se arrastra desde cualquier lado que no sea un botón.
class MiniModeView extends ConsumerWidget {
  const MiniModeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(playbackProvider.select((p) => p.track));
    final playing = ref.watch(playbackProvider.select((p) => p.isPlaying));
    final notifier = ref.read(playbackProvider.notifier);
    final tint = track?.coverColor ?? KijiColors.violet;
    return Material(
      key: const Key('mini-mode'),
      color: KijiColors.background,
      child: DragToMoveArea(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.alphaBlend(tint.withValues(alpha: 0.22), KijiColors.surface), KijiColors.background],
            ),
            border: Border.all(color: KijiColors.glassBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                if (track != null)
                  TrackArtwork(track: track, size: 112, radius: 14, showDownloadState: false)
                else
                  SizedBox(
                    width: 112,
                    height: 112,
                    child: Icon(Icons.music_note_rounded, size: 48, color: KijiColors.muted),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: track == null
                                ? Text(tx.nadaSonando, style: TextStyle(color: KijiColors.muted))
                                : TrackTitleText(
                                    track,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: KijiText.title(size: 15),
                                  ),
                          ),
                          IconButton(
                            key: const Key('mini-mode-exit'),
                            tooltip: tx.ampliar,
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            onPressed: () => ref.read(miniModeProvider.notifier).exit(),
                            icon: Icon(Icons.open_in_full_rounded, color: KijiColors.muted),
                          ),
                        ],
                      ),
                      if (track != null)
                        TrackArtistText(
                          track,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: KijiColors.muted, fontSize: 12),
                        ),
                      const Spacer(),
                      const SizedBox(height: 30, child: TimerWaveform(height: 22, barWidth: 2, canMark: false)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            tooltip: tx.anterior,
                            onPressed: track == null ? null : notifier.previousTrack,
                            icon: const Icon(Icons.skip_previous_rounded),
                          ),
                          LoadingRing(
                            size: 46,
                            child: IconButton.filled(
                              key: const Key('mini-mode-play'),
                              tooltip: playing ? tx.pausar : tx.reproducir,
                              onPressed: track == null ? null : notifier.togglePlayPause,
                              icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                            ),
                          ),
                          IconButton(
                            tooltip: tx.siguiente,
                            onPressed: track == null ? null : notifier.nextTrack,
                            icon: const Icon(Icons.skip_next_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pone [child] (toda la app) debajo y, en modo mini, la tarjeta encima. La app no se desarma
/// (Offstage) y conserva el tamaño de antes (no se acomoda a la ventanita ni cambia de diseño): al
/// ampliar vuelve igual que estaba. La estructura de widgets es siempre la misma, para no perder estado.
class MiniModeHost extends ConsumerStatefulWidget {
  const MiniModeHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MiniModeHost> createState() => _MiniModeHostState();
}

class _MiniModeHostState extends ConsumerState<MiniModeHost> {
  MediaQueryData? _full;

  @override
  Widget build(BuildContext context) {
    final mini = ref.watch(miniModeProvider);
    final media = MediaQuery.of(context);
    if (!mini) _full = media;
    final kept = mini ? (_full ?? media) : media;
    // expand: con la app oculta (Offstage mide 0×0) el Stack igual ocupa toda la ventana.
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: mini,
          child: TickerMode(
            enabled: !mini,
            child: MediaQuery(
              data: kept,
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: mini ? kept.size.width : null,
                maxWidth: mini ? kept.size.width : null,
                minHeight: mini ? kept.size.height : null,
                maxHeight: mini ? kept.size.height : null,
                child: widget.child,
              ),
            ),
          ),
        ),
        // Overlay propio: está fuera del Navigator y los botones tienen tooltips.
        if (mini)
          Positioned.fill(
            child: Overlay(initialEntries: [OverlayEntry(builder: (_) => const MiniModeView())]),
          ),
      ],
    );
  }
}
