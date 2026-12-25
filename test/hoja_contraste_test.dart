// En las hojas de vidrio, el texto, el gris secundario y los botones se leen (4,5:1) también donde el vidrio brilla.
// En «Fondo», los botones «Elegir una imagen» se veían violeta sobre gris claro: 1,6:1.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/theme/app_theme.dart';
import 'package:kiji_player/theme/kiji_tokens.dart';
import 'package:kiji_player/widgets/nocturne/kiji_sheet.dart';

const _size = Size(412, 900);

/// Los tonos de la hoja (sin su borde ni su contenido): el más claro y el más oscuro.
Future<(Color, Color)> _tones(WidgetTester tester, GlobalKey key) async => (await tester.runAsync(() async {
  final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
  final bytes = (await image.toByteData())!;
  Color? light, dark;
  for (var y = 40; y < image.height - 8; y += 12) {
    for (var x = 16; x < image.width - 16; x += 12) {
      final at = (y * image.width + x) * 4;
      final c = Color.fromARGB(255, bytes.getUint8(at), bytes.getUint8(at + 1), bytes.getUint8(at + 2));
      if (light == null || c.computeLuminance() > light.computeLuminance()) light = c;
      if (dark == null || c.computeLuminance() < dark.computeLuminance()) dark = c;
    }
  }
  image.dispose();
  return (light!, dark!);
}))!;

void main() {
  final looks = <String, (KijiStyle, KijiPalette)>{
    for (final style in KijiStyle.values) style.name: (style, KijiPalette.forStyle(style)),
    'nocturne claro': (KijiStyle.nocturne, KijiPalette.resolve(theme: 'light')),
    'nocturne negro': (KijiStyle.nocturne, KijiPalette.resolve(theme: 'darker')),
    'nocturne océano': (KijiStyle.nocturne, KijiPalette.resolve(accent: 'ocean')),
  };
  for (final MapEntry(key: name, value: (style, palette)) in looks.entries) {
    testWidgets('$name: todo se lee en la hoja', (tester) async {
      final before = (KijiLook.style, KijiColors.palette);
      addTearDown(() {
        KijiLook.style = before.$1;
        KijiColors.palette = before.$2;
      });
      KijiLook.style = style;
      KijiColors.palette = palette;
      tester.view.physicalSize = _size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      late BuildContext inside;
      final empty = Builder(builder: (context) {
        inside = context;
        return const SizedBox.expand();
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkWith(),
          home: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: KijiColors.background,
              child: KijiLook.paperLike ? Material(color: KijiColors.surface, child: empty) : FrostedSheet(handle: false, child: empty),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final (light, dark) = await _tones(tester, key);
      final theme = Theme.of(inside);
      final button = theme.textButtonTheme.style?.foregroundColor?.resolve({}) ?? theme.colorScheme.primary;
      final outlined = theme.outlinedButtonTheme.style?.foregroundColor?.resolve({}) ?? theme.colorScheme.primary;
      final colors = {'texto': KijiColors.text, 'secundario': KijiColors.muted, 'botón': button, 'botón con borde': outlined};
      final ratios = {
        for (final MapEntry(key: what, value: color) in colors.entries)
          what: math.min(KijiPalette.contrastOf(color, light), KijiPalette.contrastOf(color, dark)),
      };
      debugPrint('$name: ${light.toARGB32().toRadixString(16)} ${dark.toARGB32().toRadixString(16)} '
          '${ratios.map((k, v) => MapEntry(k, v.toStringAsFixed(2)))}');
      for (final MapEntry(key: what, value: ratio) in ratios.entries) {
        expect(ratio, greaterThanOrEqualTo(4.5), reason: '$name: $what');
      }
    });
  }
}
