// Ningún error se pierde: cada `catch` usa el error, lo relanza, lanza otro o lo anota en el registro.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// El registro no puede registrar sus propias fallas (está explicado en el código).
const _exempt = {'log_file.dart'};

void main() {
  test('Ningún catch silencioso en lib', () {
    final silent = <String>[];
    final catches = RegExp(r'catch \((\w+)(?:, \w+)?\) \{|\.catchError\(\((?:\w+ )?(\w+)[^)]*\) *(\{|=>)');
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final name = file.uri.pathSegments.last;
      if (!name.endsWith('.dart') || _exempt.contains(name)) continue;
      final text = file.readAsStringSync();
      for (final match in catches.allMatches(text)) {
        var end = match.end;
        if (match[0]!.endsWith('{')) {
          for (var depth = 1; depth > 0 && end < text.length; end++) {
            if (text[end] == '{') depth++;
            if (text[end] == '}') depth--;
          }
        } else {
          end = text.indexOf(';', end);
        }
        final body = text.substring(match.end, end);
        final error = match[1] ?? match[2]!;
        final used = error != '_' && RegExp('\\b$error\\b').hasMatch(body);
        if (!used && !RegExp(r'\b(rethrow|throw|debugPrint)\b').hasMatch(body)) {
          silent.add('${file.path}:${'\n'.allMatches(text.substring(0, match.start)).length + 1}');
        }
      }
    }
    expect(silent, isEmpty);
  });

  // `setState(() => _datos = _cargar())` devuelve un Future: Flutter lo rechaza y la pantalla no se actualiza.
  test('Ningún setState devuelve un Future', () {
    final wrong = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final text = file.readAsStringSync();
      final futures = {for (final m in RegExp(r'Future<[^;=]*>\??\s+(_\w+)\s*[;=]').allMatches(text)) m[1]};
      for (final match in RegExp(r'setState\(\s*\(\) =>\s*(\w+)\s*=').allMatches(text)) {
        if (futures.contains(match[1])) wrong.add('${file.path}: ${match[0]}');
      }
    }
    expect(wrong, isEmpty);
  });
}
