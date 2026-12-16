// Linux: flutter_inappwebview_linux 0.1.0-beta.1 usa WPE_SETTING_DISABLE_ANIMATIONS, que WPE WebKit
// 2.54 (Debian forky) ya no declara, y la compilación se corta ahí. Este parche agrega la clave antes
// de usarla (solo si falta): es un texto que se pasa a wpe_settings_set_boolean, y si WPE no la
// conoce, el error se descarta (g_clear_error), como ya hace el plugin.
//
// Se corre después de `flutter pub get` y antes de `flutter build linux` (ci.yml y release.yml):
//   dart run tool/patch_linux_webview.dart
// No cambia nada en el repo: edita la copia del paquete en el caché de pub. Si el paquete se
// actualiza y ya no hace falta, avisa y no toca nada.
import 'dart:convert';
import 'dart:io';

const _package = 'flutter_inappwebview_linux';
const _marker = '// Kiji: WPE 2.54 sin WPE_SETTING_DISABLE_ANIMATIONS';
const _anchor = '  // Apply disable animations setting';
const _patch = '''
$_marker
#ifndef WPE_SETTING_DISABLE_ANIMATIONS
#define WPE_SETTING_DISABLE_ANIMATIONS "/wpe-platform/disable-animations"
#endif
''';

void main() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) {
    stderr.writeln('Falta .dart_tool/package_config.json: corre `flutter pub get` antes.');
    exit(1);
  }
  final packages = (jsonDecode(config.readAsStringSync()) as Map<String, dynamic>)['packages'] as List;
  final entry = packages.cast<Map<String, dynamic>>().where((p) => p['name'] == _package).firstOrNull;
  if (entry == null) {
    stdout.writeln('$_package no está en las dependencias: nada que parchear.');
    return;
  }
  final rootUri = entry['rootUri'] as String;
  final root = config.absolute.parent.uri.resolve(rootUri.endsWith('/') ? rootUri : '$rootUri/');
  final file = File.fromUri(root.resolve('linux/in_app_webview/in_app_webview_settings.cc'));
  if (!file.existsSync()) {
    stdout.writeln('No está ${file.path}: el paquete cambió, revisar si el parche sigue haciendo falta.');
    return;
  }
  final source = file.readAsStringSync();
  if (source.contains(_marker)) {
    stdout.writeln('Ya estaba parcheado: ${file.path}');
    return;
  }
  if (!source.contains(_anchor)) {
    stdout.writeln('El paquete cambió (no está «$_anchor»): no se parchea.');
    return;
  }
  file.writeAsStringSync(source.replaceFirst(_anchor, '$_patch$_anchor'));
  stdout.writeln('Parcheado: ${file.path}');
}
