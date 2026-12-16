// Linux: arreglos chicos en plugins de terceros que no compilan con el clang y el WPE WebKit de Debian forky.
// Editan la copia del paquete en el caché de pub (nada del repo), solo si hace falta, y avisan si el paquete
// cambió y el parche ya no aplica.
//
// Se corre después de `flutter pub get` y antes de `flutter build linux` (ci.yml y release.yml):
//   dart run tool/patch_linux_plugins.dart
//
// 1. flutter_inappwebview_linux 0.1.0-beta.1 usa WPE_SETTING_DISABLE_ANIMATIONS, que WPE 2.54 ya no declara.
//    Es un texto que se pasa a wpe_settings_set_boolean; si WPE no lo conoce, el error se descarta
//    (g_clear_error), como ya hace el plugin.
// 2. hotkey_manager_linux 0.2.0 deja dos punteros sin valor si no encuentra el atajo (-Werror los frena,
//    y además sería un fallo al usarlos): se inician en "".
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
  _Patch(
    'flutter_inappwebview_linux',
    'linux/in_app_webview/in_app_webview_settings.cc',
    '// Kiji: WPE 2.54 sin WPE_SETTING_DISABLE_ANIMATIONS',
    [
      (
        '  // Apply disable animations setting',
        '// Kiji: WPE 2.54 sin WPE_SETTING_DISABLE_ANIMATIONS\n'
            '#ifndef WPE_SETTING_DISABLE_ANIMATIONS\n'
            '#define WPE_SETTING_DISABLE_ANIMATIONS "/wpe-platform/disable-animations"\n'
            '#endif\n'
            '  // Apply disable animations setting',
      ),
    ],
  ),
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
