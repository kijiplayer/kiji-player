import 'dart:async';

import 'package:flutter/material.dart';
import 'global_mini_player.dart' show kijiNavigatorKey;

import '../theme/kiji_tokens.dart';

/// Cuánto se ve un aviso sin botón, y uno con botón.
const plainDuration = Duration(milliseconds: 2500);
const withActionDuration = Duration(seconds: 6);

OverlayEntry? _current;
Timer? _hide;

/// Un aviso corto arriba de la pantalla (debajo de la barra de estado), para no tapar los
/// controles de abajo del reproductor como un SnackBar. Dura [duration] (o 2,5 s; 6 s si tiene un
/// botón), se cierra deslizándolo
/// hacia arriba o a los costados, y [onAction] se llama con el Navigator raíz guardado antes (no
/// depende del `context` de quien lo mostró, que puede ya no existir).
void showTopNotice(
  BuildContext context, {
  required String message,
  String? actionLabel,
  void Function(NavigatorState navigator)? onAction,
  Duration? duration,
}) {
  // Con un botón («Ver»), más tiempo para alcanzar a tocarlo (2,5 s no alcanzaban).
  final shownFor = duration ?? (actionLabel != null ? withActionDuration : plainDuration);
  // Con el contexto del Navigator de la app (avisos que no salen de una pantalla: DJ Kiji, SponsorBlock), no hay
  // overlay por encima: se usa el del Navigator.
  final navigator = Navigator.maybeOf(context, rootNavigator: true) ?? kijiNavigatorKey.currentState;
  final overlay = Overlay.maybeOf(context, rootOverlay: true) ?? navigator?.overlay;
  if (overlay == null || navigator == null) {
    debugPrint('=== AVISO: sin dónde mostrarlo: $message ===');
    return;
  }
  hideTopNotice();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _TopNotice(
      message: message,
      actionLabel: actionLabel,
      onAction: onAction == null
          ? null
          : () {
              hideTopNotice();
              onAction(navigator);
            },
      onDismissed: () {
        if (identical(_current, entry)) hideTopNotice();
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
  _hide = Timer(shownFor, hideTopNotice);
}

/// Quita el aviso que esté a la vista.
void hideTopNotice() {
  _hide?.cancel();
  _hide = null;
  final entry = _current;
  _current = null;
  if (entry != null && entry.mounted) entry.remove();
}

class _TopNotice extends StatelessWidget {
  const _TopNotice({required this.message, required this.onDismissed, this.actionLabel, this.onAction});

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 8;
    final still = KijiEffects.still(context);
    final card = Material(
      key: const Key('top-notice'),
      color: KijiColors.surface,
      elevation: 6,
      borderRadius: BorderRadius.circular(KijiRadii.card),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                // Un lector de pantalla lo lee solo, como un SnackBar.
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  child: Text(message, style: TextStyle(color: KijiColors.text)),
                ),
              ),
            ),
            if (actionLabel != null && onAction != null)
              TextButton(key: const Key('top-notice-action'), onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: SafeArea(
        top: false,
        bottom: false,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? 1 : 0, end: 1),
          duration: KijiMotion.normal,
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(offset: Offset(0, -24 * (1 - t)), child: child),
          ),
          // Hacia arriba o a los costados lo cierra. En una ventana ancha, centrado y no de lado a lado.
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Dismissible(
                key: UniqueKey(),
                direction: DismissDirection.horizontal,
                onDismissed: (_) => onDismissed(),
                child: GestureDetector(
                  onVerticalDragEnd: (details) {
                    if ((details.primaryVelocity ?? 0) < -200) onDismissed();
                  },
                  child: card,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
