// QA en Windows, en partes a la vez: compila UN ejecutable con todas las pruebas de integration_test y lo abre varias
// veces, cada una con su propia carpeta TEMP (nunca los datos de Kiji de la PC).
//   dart run tool/qa_windows.dart compilar
//   dart run tool/qa_windows.dart controles [--procesos 4] [--solo inicio,cola]
//   dart run tool/qa_windows.dart visual [--procesos 4]
//   dart run tool/qa_windows.dart integracion [--solo recorrido,crossfade] [--procesos 3]
// Los registros y las capturas quedan en la carpeta QA_SALIDA (o <temp>/kiji_qa).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _exe = 'build/windows/x64/runner/Debug/kiji_player.exe';
const _entry = 'integration_test/qa_todas.dart';

List<String> _tests() => [
  for (final f in Directory('integration_test').listSync().whereType<File>())
    if (f.path.endsWith('_test.dart')) f.uri.pathSegments.last.replaceAll('_test.dart', ''),
]..sort();

/// Un solo punto de entrada con todas las pruebas (`entrada`: solo esto, para el AppImage de pruebas de Linux).
void _writeEntry() {
  final tests = _tests();
  // Un solo punto de entrada: elige la prueba con QA_PRUEBA. No se sube (está en .gitignore).
  File(_entry).writeAsStringSync([
    '// Generado por tool/qa_windows.dart. No editar.',
    "import 'dart:io';",
    for (final t in tests) "import '${t}_test.dart' as $t;",
    'void main() => <String, void Function()>{',
    for (final t in tests) "  '$t': $t.main,",
    "}[Platform.environment['QA_PRUEBA'] ?? 'qa']!();",
  ].join('\n'));
}

Future<void> _build(List<String> defines) async {
  _writeEntry();
  final result = await Process.start(
    'flutter',
    ['build', 'windows', '--debug', '--no-pub', '-t', _entry, for (final d in defines) '--dart-define=$d'],
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await result.exitCode != 0) exit(1);
}

/// Corre una parte y devuelve cómo terminó. Solo cierra el proceso que abrió.
Future<String> _run(String exe, String name, Map<String, String> env, String out, Duration limit) async {
  final temp = Directory('${Directory.systemTemp.path}\\kiji_qa_tmp\\$name');
  if (temp.existsSync()) temp.deleteSync(recursive: true);
  temp.createSync(recursive: true);
  final log = File('$out/registros/$name.log')..parent.createSync(recursive: true);
  final sink = log.openWrite();
  final watch = Stopwatch()..start();
  final process = await Process.start(
    File(exe).absolute.path,
    const [],
    environment: {'KIJI_PRUEBAS': '1', 'TEMP': temp.path, 'TMP': temp.path, 'QA_SALIDA': out, ...env},
  );
  final end = Completer<String>();
  void listen(Stream<List<int>> stream) => stream.transform(const Utf8Decoder(allowMalformed: true)).listen((text) {
    sink.write(text);
    if (end.isCompleted) return;
    if (text.contains('All tests passed!') || text.contains('All tests skipped')) end.complete('bien');
    if (text.contains('Some tests failed')) end.complete('CON FALLAS');
  }, onError: (Object _) {});
  listen(process.stdout);
  listen(process.stderr);
  unawaited(process.exitCode.then((code) {
    if (!end.isCompleted) end.complete('SE CERRÓ ($code)');
  }));
  final result = await end.future.timeout(limit, onTimeout: () => 'SIN TERMINAR en ${limit.inMinutes} min');
  process.kill();
  await process.exitCode;
  await sink.close();
  stdout.writeln('$name: $result (${watch.elapsed.inSeconds} s)');
  return result;
}

Future<void> main(List<String> args) async {
  String? option(String name) {
    final i = args.indexOf('--$name');
    return i < 0 ? null : args[i + 1];
  }

  final mode = args.firstOrNull ?? 'controles';
  final out = (Platform.environment['QA_SALIDA'] ?? '${Directory.systemTemp.path}/kiji_qa').replaceAll('\\', '/');
  if (mode == 'entrada') return _writeEntry();
  if (mode == 'compilar') return _build(args.skip(1).toList());
  final processes = int.parse(option('procesos') ?? '4');
  final only = option('solo');
  // Más partes que procesos: cada uno toma la siguiente al terminar, y si una se cierra solo se pierde esa.
  final parts = only == null ? (mode == 'visual' ? 35 : 40) : only.split(',').length;
  final jobs = <(String, Map<String, String>)>[
    if (mode == 'integracion')
      for (final t in only?.split(',') ?? _tests().where((t) => t != 'qa'))
        if (t == 'recorrido')
          // Son 15 escenarios de unos 3 minutos: van en cinco partes a la vez.
          for (var i = 0; i < 5; i++) ('$t-$i', {'QA_PRUEBA': t, 'QA_PARTE': '$i/5'})
        else
          (t, {'QA_PRUEBA': t})
    else
      for (var i = 0; i < parts; i++)
        ('$mode-$i', {'QA_MODO': mode, 'QA_PARTE': '$i/$parts', 'QA_SOLO': ?only}),
  ];
  // Se corre una copia: así se puede compilar otra vez mientras tanto.
  final copy = Directory('build/qa/${DateTime.now().millisecondsSinceEpoch}')..createSync(recursive: true);
  await Process.run('robocopy', [File(_exe).parent.path.replaceAll('/', '\\'), copy.path.replaceAll('/', '\\'), '/E']);
  final results = <String>[];
  final queue = [...jobs];
  await Future.wait([
    for (var i = 0; i < processes; i++)
      () async {
        while (queue.isNotEmpty) {
          final (name, env) = queue.removeAt(0);
          results.add(await _run('${copy.path}/kiji_player.exe', name, env, out, const Duration(minutes: 40)));
        }
      }(),
  ]);
  copy.deleteSync(recursive: true);
  exitCode = results.every((r) => r == 'bien') ? 0 : 1;
}
