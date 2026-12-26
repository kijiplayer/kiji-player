import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/nocturne/kiji_sheet.dart';
import '../../settings/data/settings_store.dart';
import '../../style/presentation/style_parts.dart' show styleName;
import '../data/app_icon_channel.dart';
import '../domain/app_icon.dart';

/// Apariencia → Ícono de la app (1.0): el de siempre, a juego con el estilo o uno de los paquetes.
/// En Android el cambio se aplica al salir de Kiji y sin música (ver `appIconSyncProvider`).
Future<void> showAppIconPicker(BuildContext context) =>
    showKijiSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => const _Picker());

String packName(String pack) => switch (pack) {
  'kiji' => tx.paqueteIconosKiji,
  'styles' => tx.paqueteIconosEstilos,
  'neon' => tx.paqueteIconosNeon,
  'minimal' => tx.paqueteIconosMinimal,
  _ => tx.paqueteIconosPastel,
};

/// Para el lector de pantalla: antes leía el nombre interno («neon_lima»).
String iconName(String pack, String variant) {
  if (KijiStyle.values.asNameMap()[variant] case final style? when pack == 'styles') return styleName(style);
  final variants = appIconPacks[pack]!;
  return '${packName(pack)} ${variants.indexOf(variant) + 1}/${variants.length}';
}

class _Picker extends ConsumerWidget {
  const _Picker();

  Future<bool> _confirm(BuildContext context, WidgetRef ref) async {
    // Android: el mismo aviso honesto que "Ícono a juego con el estilo", solo la primera vez.
    final s = ref.read(settingsProvider);
    if (!ref.read(appIconChangerProvider).appliesOnExit || s.matchIconToStyle || s.appIcon.isNotEmpty) return true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(tx.iconoAvisoTitulo),
        content: Text(tx.iconoAviso),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tx.cancelar)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(tx.iconoActivar)),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _choose(BuildContext context, WidgetRef ref, {required String icon, required bool match}) async {
    if (icon != defaultAppIcon || match) {
      if (!await _confirm(context, ref)) return;
    }
    await ref.read(settingsProvider.notifier).update((s) => s.copyWith(appIcon: icon, matchIconToStyle: match));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (chosen, match) = ref.watch(settingsProvider.select((s) => (s.appIcon, s.matchIconToStyle)));
    final android = ref.watch(appIconChangerProvider).appliesOnExit;
    Widget option(String key, String label, bool selected, VoidCallback onTap, {Widget? leading}) => ListTile(
      key: Key(key),
      leading: leading,
      title: Text(label),
      trailing: selected ? Icon(Icons.check_rounded, color: KijiColors.violet) : null,
      selected: selected,
      onTap: onTap,
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tx.iconoDeLaApp, style: KijiText.title(size: 20)),
            const SizedBox(height: 4),
            Text(android ? tx.iconoDeLaAppNotaAndroid : tx.iconoDeLaAppNota, style: TextStyle(color: KijiColors.muted)),
            const SizedBox(height: 8),
            option(
              'app-icon-default',
              tx.iconoDeSiempre,
              chosen == defaultAppIcon || (chosen.isEmpty && !match),
              () => _choose(context, ref, icon: defaultAppIcon, match: false),
              leading: const AppIconPreview(variant: defaultAppIcon, size: 36),
            ),
            option(
              'app-icon-match',
              tx.iconoAJuegoConElEstilo,
              chosen.isEmpty && match,
              () => _choose(context, ref, icon: '', match: true),
              leading: const Icon(Icons.auto_awesome_outlined),
            ),
            for (final MapEntry(key: pack, value: variants) in appIconPacks.entries) ...[
              const SizedBox(height: 14),
              Text(KijiText.sectionText(packName(pack)), style: KijiText.section(size: 15)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final variant in variants)
                    Semantics(
                      container: true,
                      button: true,
                      selected: chosen == variant,
                      label: iconName(pack, variant),
                      child: InkWell(
                        key: Key('app-icon-$variant'),
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _choose(context, ref, icon: variant, match: false),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: chosen == variant ? KijiColors.violet : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: AppIconPreview(variant: variant, size: 56),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// El ícono de [variant] dibujado como en el lanzador (el mismo logo de onda y colores).
class AppIconPreview extends StatelessWidget {
  const AppIconPreview({super.key, required this.variant, this.size = 48});

  final String variant;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _IconPainter(appIconColors[variant] ?? appIconColors['nocturne']!));
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.colors);

  final (int, int, int) colors;

  /// Las barras del logo (x, y, ancho, alto) en un lienzo de 200 × 200, como en el SVG.
  static const _bars = [(50, 46, 16, 108), (80, 88, 14, 24), (104, 76, 14, 48), (128, 62, 14, 76), (152, 48, 14, 104)];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200;
    final (bg, first, last) = colors;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(46 * s)),
      Paint()..color = Color(bg),
    );
    // Contorno apenas visible: un ícono blanco sobre una hoja blanca se distingue igual.
    canvas.drawRRect(
      RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), Radius.circular(46 * s)),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = KijiColors.glassBorder,
    );
    for (final (i, (x, y, w, h)) in _bars.indexed) {
      final t = i == 0 ? 0.0 : (i == _bars.length - 1 ? 1.0 : ((x + w / 2 - 80) / 86).clamp(0.0, 1.0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x * s, y * s, w * s, h * s), Radius.circular(w / 2 * s)),
        Paint()..color = Color.lerp(Color(first), Color(last), t)!,
      );
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.colors != colors;
}
