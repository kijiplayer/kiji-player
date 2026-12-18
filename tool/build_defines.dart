// Valores que se agregan al compilar las versiones oficiales, desde variables de entorno (en GitHub
// Actions, secretos del repo). Nunca están en el repo. Sin la variable, no se agrega nada: la app
// funciona igual y, por ejemplo, Last.fm pide la clave propia del usuario.
import 'dart:io';

const _names = ['LASTFM_API_KEY', 'LASTFM_API_SECRET'];

/// `--dart-define=...` por cada variable que exista y no esté vacía.
List<String> buildDefines([Map<String, String>? environment]) {
  final env = environment ?? Platform.environment;
  return [
    for (final name in _names)
      if ((env[name] ?? '').trim().isNotEmpty) '--dart-define=$name=${env[name]!.trim()}',
  ];
}

/// En Linux (CI): `flutter build linux --release $(dart run tool/build_defines.dart)`. Solo nombres y
/// valores ya enmascarados por GitHub en los registros.
void main() => stdout.write(buildDefines().join(' '));
