// Linux: arreglos chicos en plugins de terceros que fallan en Linux.
// Editan la copia del paquete en el caché de pub (nada del repo), solo si hace falta, y avisan si el paquete
// cambió y el parche ya no aplica.
//
// Se corre después de `flutter pub get` y antes de `flutter build linux` (ci.yml y release.yml):
//   dart run tool/patch_linux_plugins.dart
//
// hotkey_manager_linux 0.2.0 deja dos punteros sin valor si no encuentra el atajo (sería un fallo al usarlos): se
// inician en "".
import 'dart:convert';
import 'dart:io';

class _Patch {
  const _Patch(this.package, this.path, this.marker, this.edits);

  final String package;
  final String path;
  final String marker;

  /// Pares (texto que tiene que estar, texto nuevo).
  final List<(String, String)> edits;
}

const _patches = [
  _Patch('hotkey_manager_linux', 'linux/hotkey_manager_linux_plugin.cc', '// Kiji: punteros iniciados', [
    ('  const char* identifier;\n', '  const char* identifier = ""; // Kiji: punteros iniciados\n'),
    ('  const char* keystring;\n', '  const char* keystring = "";\n'),
  ]),
];

void main() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) {
    stderr.writeln('Falta .dart_tool/package_config.json: corre `flutter pub get` antes.');
    exit(1);
  }
  final packages = ((jsonDecode(config.readAsStringSync()) as Map<String, dynamic>)['packages'] as List)
      .cast<Map<String, dynamic>>();
  for (final patch in _patches) {
    final entry = packages.where((p) => p['name'] == patch.package).firstOrNull;
    if (entry == null) {
      stdout.writeln('${patch.package}: no está en las dependencias, nada que parchear.');
      continue;
    }
    final rootUri = entry['rootUri'] as String;
    final root = config.absolute.parent.uri.resolve(rootUri.endsWith('/') ? rootUri : '$rootUri/');
    final file = File.fromUri(root.resolve(patch.path));
    if (!file.existsSync()) {
      stdout.writeln('${patch.package}: no está ${patch.path}; revisar si el parche sigue haciendo falta.');
      continue;
    }
    var source = file.readAsStringSync().replaceAll('\r\n', '\n');
    if (source.contains(patch.marker)) {
      stdout.writeln('${patch.package}: ya estaba parcheado.');
      continue;
    }
    final missing = [for (final (from, _) in patch.edits) if (!source.contains(from)) from];
    if (missing.isNotEmpty) {
      stdout.writeln('${patch.package}: el paquete cambió (falta «${missing.first.trim()}»), no se parchea.');
      continue;
    }
    for (final (from, to) in patch.edits) {
      source = source.replaceFirst(from, to);
    }
    file.writeAsStringSync(source);
    stdout.writeln('${patch.package}: parcheado ${file.path}');
  }
}
