import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/appearance_provider.dart';
import '../../loudness/data/loudness_analyzer.dart';
import '../../settings/data/settings_store.dart';
import '../../../providers/playback_provider.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/nocturne/waveform_progress.dart';
import '../domain/sleep_timer_logic.dart';
import '../sleep_timer_provider.dart';
import '../../moments/presentation/moment_marks.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Fracción de la canción donde va la luna del temporizador, o null.
double? sleepMarkerFraction(SleepTimerState? timer, PlaybackState playback) {
  final target = timer?.targetPosition;
  if (timer == null || timer.mode != SleepTimerMode.atPosition || target == null) return null;
  if (playback.track?.id != timer.targetTrackId || playback.duration <= Duration.zero) return null;
  return target.inMilliseconds / playback.duration.inMilliseconds;
}

/// La onda del reproductor, conectada al temporizador: muestra la
/// luna donde se va a pausar y, en el modo "Marcar en la onda", tocarla elige
/// ese momento en vez de saltar.
class TimerWaveform extends ConsumerWidget {
  const TimerWaveform({super.key, this.height = 44, this.barWidth = 3, this.canMark = true});

  final double height;
  final double barWidth;

  /// En la ventanita del modo mini no hay lugar para la guía de «Marcar en la onda»: ahí la onda solo salta.
  final bool canMark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(playbackProvider);
    final timer = ref.watch(sleepTimerProvider);
    final marking = canMark && ref.watch(sleepTimerMarkingProvider);
    final track = playback.track;
    if (track == null) return SizedBox(height: height);
    // Modo alto rendimiento: la onda salta con el volumen real (se analiza el archivo una vez).
    final highPerformance = ref.watch(settingsProvider.select((s) => s.highPerformance));
    final loudness = highPerformance ? ref.watch(loudnessProvider(track.id)).valueOrNull : null;

    final wave = WaveformProgress(
      seed: track.id,
      progress: playback.progress,
      height: height,
      barWidth: barWidth,
      marker: sleepMarkerFraction(timer, playback),
      // Se dibuja de izquierda a derecha y se mueve mientras suena.
      animateIn: !reduceMotion(context, ref),
      alive: playback.isPlaying && !reduceMotion(context, ref),
      loudness: loudness,
      position: playback.position,
      onSeek: marking
          ? (fraction) {
              final target = Duration(milliseconds: (playback.duration.inMilliseconds * fraction).round());
              ref.read(sleepTimerProvider.notifier).startAtPosition(target);
              ref.read(playbackNoticeProvider.notifier).state = PlaybackNotice(
                tx.laMusicaSeVaAPausar2(
                  SleepTimerLogic.format(target),
                  SleepTimerLogic.alreadyPassed(target, playback.position) ? tx.cuandoVuelvaAhiSufijo : '',
                ),
              );
            }
          : ref.read(playbackProvider.notifier).seekToProgress,
    );
    // Momentos de esta canción sobre la onda: puntos y tramos.
    final withMoments = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const MomentMarks(),
        Stack(
          children: [
            wave,
            const Positioned.fill(child: MomentIntervalsHighlight()),
          ],
        ),
      ],
    );
    if (!marking) return withMoments;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.bedtime_outlined, size: 16, color: KijiColors.cyan),
            const SizedBox(width: 6),
            Expanded(
              child: Text(tx.tocaLaOndaDondeQuieresQue, style: TextStyle(color: KijiColors.cyan)),
            ),
            TextButton(
              onPressed: () => ref.read(sleepTimerMarkingProvider.notifier).state = false,
              child: Text(tx.cancelar),
            ),
          ],
        ),
        withMoments,
      ],
    );
  }
}
