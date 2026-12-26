// l10n-ignore-file: herramienta de consola (no es parte de la app).
// Arma `themes/catalog.json` (la tienda de estilos) con el tamaño y el SHA-256 de cada
// `.kijitheme` de la carpeta `themes/`. No revisa los temas: eso lo hace
// `test/theme_catalog_test.dart` (corre en el CI de cada PR).
//
// Uso: dart run tool/themes_catalog.dart
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

void main() {
  final dir = Directory('themes');
  final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.kijitheme')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final themes = [
    for (final file in files)
      () {
        final bytes = file.readAsBytesSync();
        final name = file.uri.pathSegments.last;
        return {
          'id': name.substring(0, name.length - '.kijitheme'.length),
          'file': name,
          'size': bytes.length,
          'sha256': sha256.convert(bytes).toString(),
        };
      }(),
  ];
  final catalog = {'kiji_themes': 1, 'themes': themes};
  File('themes/catalog.json').writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(catalog)}\n');
  stdout.writeln('themes/catalog.json: ${themes.length} temas');
}
