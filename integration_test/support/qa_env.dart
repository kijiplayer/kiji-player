// Variables de las pruebas de QA: en la PC, las del proceso; en Android (que no deja pasarlas), un archivo que
// escribe tool/qa_android.dart en la carpeta temporal de Kiji Dev.
import 'dart:convert';
import 'dart:io';

final Map<String, String> qaEnv = () {
  final file = File('${Directory.systemTemp.path}/qa_env.json');
  if (!Platform.isAndroid || !file.existsSync()) return Platform.environment;
  return (jsonDecode(file.readAsStringSync()) as Map).cast<String, String>();
}();
