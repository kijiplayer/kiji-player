import 'package:flutter/material.dart';

import '../theme/kiji_tokens.dart';

/// Un [AnimatedSize] que con «reducir animaciones» no existe: con duración cero, Flutter lo cambia mientras se acomoda y
/// tira un error.
class SmoothSize extends StatelessWidget {
  const SmoothSize({super.key, required this.child, this.alignment = Alignment.topCenter});

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => KijiEffects.still(context)
      ? child
      : AnimatedSize(duration: KijiMotion.normal, curve: Curves.easeOutCubic, alignment: alignment, child: child);
}
