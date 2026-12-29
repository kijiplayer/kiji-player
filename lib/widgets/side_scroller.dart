import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

/// Una fila que se desliza de costado también arrastrando con el mouse (de fábrica, en la PC solo con Mayús + rueda).
class SideScroller extends StatelessWidget {
  const SideScroller({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(
      context,
    ).copyWith(scrollbars: false, dragDevices: PointerDeviceKind.values.toSet()),
    child: child,
  );
}
