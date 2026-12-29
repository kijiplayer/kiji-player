import 'package:flutter/widgets.dart';

/// Cuando el teclado del teléfono se cierra («Atrás» o su flecha), el cuadro de texto suelta el foco. Sin esto quedaba
/// con el cursor puesto y el teclado volvía a salir solo al cerrar cualquier hoja o volver de otra pantalla.
class KeyboardFocus extends StatefulWidget {
  const KeyboardFocus({super.key, required this.child});

  final Widget child;

  @override
  State<KeyboardFocus> createState() => _KeyboardFocusState();
}

class _KeyboardFocusState extends State<KeyboardFocus> with WidgetsBindingObserver {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final open = View.of(context).viewInsets.bottom > 0;
    if (_open && !open) {
      final focus = FocusManager.instance.primaryFocus;
      if (focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) focus!.unfocus();
    }
    _open = open;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
