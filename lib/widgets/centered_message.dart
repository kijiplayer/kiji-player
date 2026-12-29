import 'package:flutter/material.dart';

import '../theme/kiji_tokens.dart';

/// Un aviso en el medio de la pantalla (vacío, error), con margen y centrado aunque ocupe varias líneas.
class CenteredMessage extends StatelessWidget {
  const CenteredMessage(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Text(text, textAlign: TextAlign.center, style: TextStyle(color: KijiColors.muted)),
    ),
  );
}
