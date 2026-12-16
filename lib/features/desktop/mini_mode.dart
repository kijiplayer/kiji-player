import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../providers/playback_provider.dart';
import '../../theme/kiji_tokens.dart';
import '../../widgets/album_cover.dart';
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
  static const size = Size(380, 156);

  @override
  bool build() => false;

  Future<void> toggle() => state ? exit() : enter();

  Future<void> enter() async {
    if (state || !DesktopWindow.isDesktop) return;
    try {
      _before = await _window.bounds();
      await _window.mini(size);
      state = true;
    } catch (error) {
      debugPrint('=== VENTANA: no se pudo pasar al modo mini: $error ===');
      await _window.restore(_before);
    }
  }

  Future<void> exit() async {
    if (!state) return;
    state = false;
    try {
      await _window.restore(_before);
    } catch (error) {
      debugPrint('=== VENTANA: no se pudo salir del modo mini: $error ===');
    }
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

  Future<void> restore(Rect? before) async {
    await windowManager.setAlwaysOnTop(false);
    await windowManager.setTitleBarStyle(TitleBarStyle.normal);
    await windowManager.setMinimumSize(DesktopWindow.minimumSize);
    if (before != null) await windowManager.setBounds(before);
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
                      const SizedBox(height: 22, child: TimerWaveform(height: 22, barWidth: 2)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            tooltip: tx.anterior,
                            onPressed: track == null ? null : notifier.previousTrack,
                            icon: const Icon(Icons.skip_previous_rounded),
                          ),
                          IconButton.filled(
                            key: const Key('mini-mode-play'),
                            tooltip: playing ? tx.pausar : tx.reproducir,
                            onPressed: track == null ? null : notifier.togglePlayPause,
                            icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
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
/// (Offstage): al ampliar vuelve igual que estaba.
class MiniModeHost extends ConsumerWidget {
  const MiniModeHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mini = ref.watch(miniModeProvider);
    return Stack(
      children: [
        Offstage(
          offstage: mini,
          child: TickerMode(enabled: !mini, child: child),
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
