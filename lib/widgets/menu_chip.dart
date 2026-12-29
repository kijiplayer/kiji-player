import 'package:flutter/material.dart';

import '../theme/kiji_tokens.dart';

/// Abre un menú pegado a [context] (el botón que se tocó).
Future<T?> showMenuUnder<T>(BuildContext context, List<PopupMenuEntry<T>> items, {T? selected}) {
  final button = context.findRenderObject()! as RenderBox;
  final overlay = Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final origin = button.localToGlobal(Offset(0, button.size.height + 4), ancestor: overlay);
  return showMenu<T>(
    context: context,
    initialValue: selected,
    position: RelativeRect.fromRect(origin & Size(button.size.width, 0), Offset.zero & overlay.size),
    items: items,
  );
}

/// Una opción de un menú, con su check si es la elegida.
PopupMenuItem<T> checkedItem<T>(T value, String label, {required bool selected, Key? key, IconData? icon}) =>
    PopupMenuItem<T>(
      key: key,
      value: value,
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, size: 20, color: KijiColors.muted), const SizedBox(width: 12)],
          Expanded(child: Text(label)),
          if (selected) ...[const SizedBox(width: 12), Icon(Icons.check_rounded, size: 20, color: KijiColors.cyan)],
        ],
      ),
    );

/// Un chip que abre un menú (el orden de una lista): «Más recientes ▾».
class MenuChip<T> extends StatelessWidget {
  const MenuChip({
    super.key,
    required this.label,
    required this.tooltip,
    required this.items,
    required this.onSelected,
    this.selected,
  });

  final String label;
  final String tooltip;
  final List<PopupMenuEntry<T>> Function() items;
  final ValueChanged<T> onSelected;
  final T? selected;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) => ActionChip(
      tooltip: tooltip,
      shape: const StadiumBorder(),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text(label), const SizedBox(width: 4), const Icon(Icons.expand_more_rounded, size: 18)],
      ),
      onPressed: () async {
        final value = await showMenuUnder<T>(context, items(), selected: selected);
        if (value != null) onSelected(value);
      },
    ),
  );
}
