import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../providers/playback_provider.dart';
import '../../theme/kiji_tokens.dart';

/// Un anillo que gira alrededor de [child] (un botón de play) mientras la canción se prepara: YouTube tarda unos
/// segundos, y sin esto parecía que el toque no había hecho nada. Una del dispositivo está al instante y no lo muestra.
class LoadingRing extends ConsumerWidget {
  const LoadingRing({super.key, required this.size, required this.child, this.width = 2.5, this.color});

  /// Diámetro del anillo (puede salirse de [child] sin mover nada).
  final double size;
  final double width;
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(playbackProvider.select((p) => p.isLoading));
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        child,
        if (loading)
          Positioned.fill(
            child: IgnorePointer(
              child: OverflowBox(
                minWidth: 0,
                minHeight: 0,
                maxWidth: size,
                maxHeight: size,
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  label: tx.cargando,
                  child: ExcludeSemantics(
                    child: SizedBox.square(
                      key: const Key('loading-ring'),
                      dimension: size,
                      child: CircularProgressIndicator(strokeWidth: width, color: color ?? KijiColors.text),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
