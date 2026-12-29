import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/desktop/mini_mode.dart';
import '../providers/playback_provider.dart';
import '../providers/shell_provider.dart';
import 'global_mini_player.dart';

/// Atajos de teclado para la PC, y para tablets o celulares
/// con teclado:
/// - Espacio: reproducir / pausar.
/// - ← / →: retroceder / adelantar 5 segundos.
/// - ↑ / ↓: subir / bajar el volumen (solo en la PC, donde se ve en la barra). En el teléfono el volumen es el de
///   Android: el de Kiji no se muestra, y con unas teclas quedaba en silencio sin que se supiera por qué.
/// - Teclas multimedia del teclado: reproducir/pausar, siguiente, anterior.
/// - Ctrl K (o ⌘K): ir al buscador, desde cualquier pantalla (cierra las que estén encima).
///
/// Mientras se escribe en un campo de texto (el buscador), las teclas
/// escriben y no controlan la música.
class PlaybackShortcuts extends ConsumerWidget {
  const PlaybackShortcuts({super.key, required this.child});

  final Widget child;

  static const seekStep = Duration(seconds: 5);
  static const volumeStep = 0.1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
        final keyboard = HardwareKeyboard.instance;
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.keyK &&
            (keyboard.isControlPressed || keyboard.isMetaPressed)) {
          _openSearch(ref);
          return KeyEventResult.handled;
        }
        if (_isTyping()) return KeyEventResult.ignored;

        final playback = ref.read(playbackProvider.notifier);
        final key = event.logicalKey;
        final repeat = event is KeyRepeatEvent;
        final phone = defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

        if (!repeat &&
            (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.mediaPlayPause)) {
          playback.togglePlayPause();
        } else if (!repeat && key == LogicalKeyboardKey.mediaTrackNext) {
          playback.nextTrack();
        } else if (!repeat && key == LogicalKeyboardKey.mediaTrackPrevious) {
          playback.previousTrack();
        } else if (key == LogicalKeyboardKey.arrowRight) {
          playback.seekBy(seekStep);
        } else if (key == LogicalKeyboardKey.arrowLeft) {
          playback.seekBy(-seekStep);
        } else if (!phone && key == LogicalKeyboardKey.arrowUp) {
          playback.changeVolume(volumeStep);
        } else if (!phone && key == LogicalKeyboardKey.arrowDown) {
          playback.changeVolume(-volumeStep);
        } else {
          return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      child: child,
    );
  }

  static void _openSearch(WidgetRef ref) {
    if (ref.read(miniModeProvider)) return;
    // La bienvenida no se salta.
    var welcome = false;
    kijiNavigatorKey.currentState?.popUntil((route) {
      welcome = route.settings.name == KijiRoutes.welcome;
      return welcome || route.isFirst;
    });
    if (welcome) return;
    ref.read(shellTabProvider.notifier).state = ShellTab.search;
    // Después del cambio de pestaña, cuando el campo ya existe.
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(searchFocusProvider).requestFocus());
  }

  /// true si el foco está en un campo de texto.
  static bool _isTyping() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;
    return focused.widget is EditableText ||
        focused.findAncestorWidgetOfExactType<EditableText>() != null;
  }
}
