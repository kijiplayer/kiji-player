// Solver actualizable de Kiji: crear la llave, empaquetar, firmar y comprobar `solver/solver.json`.
// Pasos completos en docs/SOLVER.md. La llave PRIVADA vive solo en kiji-keys: nunca en el repo.
//
//   dart run tool/solver_sign.dart keygen <ruta de la llave privada, en kiji-keys>
//   dart run tool/solver_sign.dart pack --serial <n> --source "yt-dlp/ejs X.Y.Z" [--lib <js>] [--core <js>]
//   dart run tool/solver_sign.dart sign <ruta de la llave privada>
//   dart run tool/solver_sign.dart accept <ruta de la llave privada>   (el candidato del mecánico)
//   dart run tool/solver_sign.dart verify

import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';

const _bundle = 'solver/solver.json';
const _signature = 'solver/solver.json.sig';

/// Lo que propone el mecánico (.github/workflows/mecanico.yml): sin firma, la app no lo mira.
const _candidate = 'solver/candidato/solver.json';
const _keysFile = 'lib/features/yt_music/data/solver_keys.dart';
const _marker = '// llaves-solver';

Future<void> main(List<String> args) async {
  if (args.isEmpty) _usage();
  switch (args.first) {
    case 'keygen':
      await _keygen(args.length > 1 ? args[1] : _usage());
    case 'pack':
      _pack(args.skip(1).toList());
    case 'sign':
      await _sign(args.length > 1 ? args[1] : _usage());
    case 'accept':
      await _accept(args.length > 1 ? args[1] : _usage());
    case 'verify':
      exit(await _verify() ? 0 : 1);
    default:
      _usage();
  }
}

Never _usage() {
  stderr.writeln('Uso: keygen <llave> | pack --serial <n> --source <texto> [--lib <js>] [--core <js>] | sign <llave> | accept <llave> | verify');
  exit(64);
}

Never _fail(String message) {
  stderr.writeln('ERROR: $message');
  exit(1);
}

/// La llave privada nunca puede quedar dentro del repo.
void _outsideRepo(String path) {
  final repo = Directory.current.absolute.path.toLowerCase().replaceAll('\\', '/');
  final target = File(path).absolute.path.toLowerCase().replaceAll('\\', '/');
  if (target.startsWith('$repo/')) _fail('la llave privada no puede estar dentro del repo: guárdala en kiji-keys.');
}

Future<void> _keygen(String path) async {
  _outsideRepo(path);
  final file = File(path);
  if (file.existsSync()) _fail('$path ya existe: no se pisa una llave. Usa otra ruta o bórrala a mano.');
  final pair = await Ed25519().newKeyPair();
  final seed = await pair.extractPrivateKeyBytes();
  final public = base64.encode((await pair.extractPublicKey()).bytes);
  file.parent.createSync(recursive: true);
  file.writeAsStringSync('${base64.encode(seed)}\n');

  final keys = File(_keysFile);
  final text = keys.readAsStringSync();
  if (!text.contains(_marker)) _fail('no encontré "$_marker" en $_keysFile');
  keys.writeAsStringSync(text.replaceFirst(_marker, "'$public',\n  $_marker"));
  stdout
    ..writeln('Llave privada guardada en: ${file.absolute.path}')
    ..writeln('Llave pública (ya escrita en $_keysFile): $public')
    ..writeln('Guarda una copia de la privada (es la única forma de firmar solvers para esta llave).');
}

void _pack(List<String> args) {
  String? value(String name) {
    final i = args.indexOf(name);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final serial = int.tryParse(value('--serial') ?? '');
  final source = value('--source');
  if (serial == null || source == null) _usage();
  final lib = File(value('--lib') ?? 'assets/solver/yt.solver.lib.js');
  final core = File(value('--core') ?? 'assets/solver/yt.solver.core.js');
  if (!lib.existsSync() || !core.existsSync()) _fail('no encontré ${lib.path} o ${core.path}');
  final bundled = RegExp(r'const bundledSolverSerial = (\d+);')
      .firstMatch(File('lib/features/yt_music/data/solver_updates.dart').readAsStringSync());
  final inApp = int.parse(bundled!.group(1)!);
  if (serial <= inApp) _fail('la serie debe ser MAYOR que la del solver incluido en la app ($inApp).');
  final json = jsonEncode({
    'format': 1,
    'serial': serial,
    'source': source,
    'created': DateTime.now().toUtc().toIso8601String().substring(0, 10),
    // Los .js tal cual (con saltos de línea \n, como los publica yt-dlp/ejs).
    'lib': lib.readAsStringSync().replaceAll('\r\n', '\n'),
    'core': core.readAsStringSync().replaceAll('\r\n', '\n'),
  });
  File(_bundle)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(utf8.encode(json));
  final old = File(_signature);
  if (old.existsSync()) old.deleteSync(); // La firma vieja ya no vale.
  stdout.writeln('Listo: $_bundle (serie $serial, $source). Ahora: dart run tool/solver_sign.dart sign <llave>');
}

Future<void> _sign(String path) async {
  _outsideRepo(path);
  final key = File(path);
  if (!key.existsSync()) _fail('no existe la llave $path');
  final bundle = File(_bundle);
  if (!bundle.existsSync()) _fail('no existe $_bundle: primero "pack"');
  final pair = await Ed25519().newKeyPairFromSeed(base64.decode(key.readAsStringSync().trim()));
  final signature = await Ed25519().sign(bundle.readAsBytesSync(), keyPair: pair);
  File(_signature).writeAsStringSync('${base64.encode(signature.bytes)}\n');
  stdout.writeln('Firmado: $_signature');
  if (!await _verify()) _fail('la firma no cuadra con las llaves de $_keysFile (¿es la llave correcta?)');
}

/// Pone el candidato del mecánico en su lugar y lo firma. Si algo falla, todo queda como estaba.
Future<void> _accept(String path) async {
  _outsideRepo(path);
  if (!File(path).existsSync()) _fail('no existe la llave $path');
  final candidate = File(_candidate);
  if (!candidate.existsSync()) _fail('no hay candidato en $_candidate (¿estás en la rama mecanico/…?)');
  final bytes = candidate.readAsBytesSync();
  final json = jsonDecode(utf8.decode(bytes));
  final bundle = File(_bundle), sig = File(_signature);
  final before = bundle.existsSync() ? bundle.readAsBytesSync() : null;
  final beforeSig = sig.existsSync() ? sig.readAsBytesSync() : null;
  final last = before == null ? 0 : (jsonDecode(utf8.decode(before)) as Map)['serial'] as int;
  if (json is! Map || json['format'] != 1 || json['serial'] is! int || json['lib'] is! String || json['core'] is! String) {
    _fail('el candidato no tiene el formato de un solver de Kiji.');
  }
  if ((json['serial'] as int) <= last) _fail('la serie del candidato (${json['serial']}) no es mayor que la publicada ($last).');
  final pair = await Ed25519().newKeyPairFromSeed(base64.decode(File(path).readAsStringSync().trim()));
  final signature = await Ed25519().sign(bytes, keyPair: pair);
  bundle.writeAsBytesSync(bytes);
  sig.writeAsStringSync('${base64.encode(signature.bytes)}\n');
  if (!await _verify()) {
    before == null ? bundle.deleteSync() : bundle.writeAsBytesSync(before);
    beforeSig == null ? sig.deleteSync() : sig.writeAsBytesSync(beforeSig);
    _fail('la llave no es la de Kiji: no se cambió nada.');
  }
  candidate.parent.deleteSync(recursive: true);
  stdout.writeln('Listo: el candidato quedó firmado en $_bundle. Ahora: git add -A solver, commit y push.');
}

Future<bool> _verify() async {
  final bundle = File(_bundle);
  final sig = File(_signature);
  if (!bundle.existsSync() || !sig.existsSync()) {
    stderr.writeln('Falta $_bundle o $_signature.');
    return false;
  }
  final keys = RegExp(r"'([A-Za-z0-9+/=]{43,44})'").allMatches(File(_keysFile).readAsStringSync()).map((m) => m.group(1)!);
  final bytes = bundle.readAsBytesSync();
  final signature = base64.decode(sig.readAsStringSync().trim());
  for (final key in keys) {
    final ok = await Ed25519().verify(
      bytes,
      signature: Signature(signature, publicKey: SimplePublicKey(base64.decode(key), type: KeyPairType.ed25519)),
    );
    if (ok) {
      final json = jsonDecode(utf8.decode(bytes)) as Map;
      stdout.writeln('Firma válida (serie ${json['serial']}, ${json['source']}).');
      return true;
    }
  }
  stderr.writeln('La firma NO cuadra con ninguna llave de $_keysFile.');
  return false;
}
