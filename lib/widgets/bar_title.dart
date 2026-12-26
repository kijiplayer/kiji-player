import 'package:flutter/material.dart';

/// Título de la barra de arriba, siempre entero: si no entra (ventana mínima, letra grande, otro idioma), se achica en
/// vez de cortarse con «…» («Servidores y carp…»). Para textos de Kiji; los nombres de la persona pueden ser larguísimos.
class BarTitle extends StatelessWidget {
  const BarTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, maxLines: 1),
  );
}
