// QA en un EMULADOR de Android, con las mismas pruebas que tool/qa_windows.dart. Nunca en un teléfono de verdad: solo
// acepta dispositivos «emulator-». Reparte las partes entre los emuladores abiertos.
//   dart run tool/qa_android.dart compilar
//   dart run tool/qa_android.dart controles|visual [--solo inicio,cola] [--partes 12]
//   dart run tool/qa_android.dart integracion --solo casos_dificiles,gestos
//   … --tramo 0/9: solo una de cada 9 partes (la nube las reparte entre máquinas: .github/workflows/qa-android.yml)
// Los registros y las capturas quedan en la carpeta QA_SALIDA (o <temp>/kiji_qa_android).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _apk = 'build/qa_android.apk';
const _entry = 'integration_test/qa_todas_android.dart';
const _package = 'io.github.kijiplayer.kiji.dev';
const _activity = '$_package/io.github.kijiplayer.kiji.KijiActivity';

/// Las que tienen sentido en Android (las otras usan mpv o la ventana de la PC).
const _tests = [
  'qa', 'casos_dificiles', 'gestos', 'crossfade', 'recorrido', 'extractor_playback', 'solver_firmado', //
  'download_engines', 'quieto', 'sin_silencios', 'efectos_android', 'sonido_real', 'translation', //
  'descarga_con_letra', 'experiencia', 'smb',
];

Future<String> _adb(String serial, List<String> args) async {
  // Si el emulador se cae a mitad de un comando, adb no contesta nunca: se corta y la corrida sigue (o termina).
  final p = await Process.start('adb', ['-s', serial, ...args]);
  const text = Utf8Decoder(allowMalformed: true);
  final said = Future.wait([p.stdout.transform(text).join(), p.stderr.transform(text).join()]);
  return said.then((s) => s.join()).timeout(const Duration(minutes: 4), onTimeout: () {
    p.kill();
    return 'adb no contestó';
  });
}

Future<void> _build() async {
  File(_entry).writeAsStringSync([
    '// Generado por tool/qa_android.dart. No editar.',
    "import 'support/qa_env.dart';",
    for (final t in _tests) "import '${t}_test.dart' as $t;",
    'void main() => <String, void Function()>{',
    for (final t in _tests) "  '$t': $t.main,",
    "}[qaEnv['QA_PRUEBA'] ?? 'qa']!();",
  ].join('\n'));
  final p = await Process.start(
    'flutter',
    ['build', 'apk', '--debug', '--flavor', 'dev', '--no-pub', '--target-platform', 'android-x64', '-t', _entry],
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await p.exitCode != 0) exit(1);
  File('build/app/outputs/flutter-apk/app-dev-debug.apk').copySync(_apk);
}

Future<String> _run(String serial, String name, Map<String, String> env, String out, Duration limit) async {
  await _adb(serial, ['shell', 'am', 'force-stop', _package]);
  await _adb(serial, ['shell', 'run-as $_package sh -c "rm -rf code_cache/kiji_* code_cache/qa_salida"']);
  const temp = '/data/user/0/$_package/code_cache';
  final file = File('${Directory.systemTemp.path}/qa_env_$serial.json')
    ..writeAsStringSync(jsonEncode({
      'QA_SALIDA': '$temp/qa_salida',
      'QA_REPO': temp,
      // El servidor de la prueba de SMB.
      for (final e in Platform.environment.entries)
        if (e.key.startsWith('QA_SMB')) e.key: e.value,
      ...env,
    }));
  await _adb(serial, ['push', file.path, '/data/local/tmp/qa_env.json']);
  await _adb(serial, ['shell', 'run-as $_package sh -c "mkdir -p code_cache; cat > code_cache/qa_env.json" < /data/local/tmp/qa_env.json']);
  if (env['QA_PRUEBA'] == 'solver_firmado') {
    // El solver firmado del repositorio: la prueba lo sirve como si fuera GitHub.
    for (final name in ['solver.json', 'solver.json.sig']) {
      await _adb(serial, ['push', 'solver/$name', '/data/local/tmp/$name']);
      await _adb(serial, ['shell', 'run-as $_package sh -c "mkdir -p code_cache/solver; cat > code_cache/solver/$name" < /data/local/tmp/$name']);
    }
  }
  await _adb(serial, ['logcat', '-c']);
  // `logcat -c` no siempre borra (Android 10): sin esta marca, el «All tests passed!» de la prueba anterior contaba
  // como el de esta.
  final mark = 'QA_INICIO_${DateTime.now().microsecondsSinceEpoch}';
  await _adb(serial, ['shell', 'log', '-t', 'flutter', mark]);
  final log = File('$out/registros/$name.log')..parent.createSync(recursive: true);
  final sink = log.openWrite();
  final watch = Stopwatch()..start();
  final logcat = await Process.start('adb', ['-s', serial, 'logcat', '-v', 'raw', '-s', 'flutter:V', 'AndroidRuntime:E']);
  final end = Completer<String>();
  var started = false;
  logcat.stdout.transform(const Utf8Decoder(allowMalformed: true)).transform(const LineSplitter()).listen((line) {
    if (!started) {
      started = line.contains(mark);
      return;
    }
    sink.writeln(line);
    if (end.isCompleted) return;
    if (line.contains('All tests passed!') || line.contains('All tests skipped')) end.complete('bien');
    if (line.contains('Some tests failed')) end.complete('CON FALLAS');
    if (line.contains('FATAL EXCEPTION')) end.complete('SE CERRÓ');
  });
  // logcat termina solo si el emulador se cae.
  unawaited(logcat.exitCode.then((_) {
    if (!end.isCompleted) end.complete('EL EMULADOR SE CAYÓ');
  }));
  // QA_EXTRAS: extras del intent (la nube prueba con ellos otras formas de dibujar).
  final extras = Platform.environment['QA_EXTRAS'] ?? '';
  await _adb(serial, ['shell', 'am', 'start', '-W', '-n', _activity, ...extras.split(' ').where((e) => e.isNotEmpty)]);
  final result = await end.future.timeout(limit, onTimeout: () => 'SIN TERMINAR en ${limit.inMinutes} min');
  logcat.kill();
  await sink.close();
  final tar = File('${Directory.systemTemp.path}/qa_$serial.tar');
  final pull = await Process.start('adb', ['-s', serial, 'exec-out', 'run-as', _package, 'tar', 'c', '-C', 'code_cache', 'qa_salida']);
  await pull.stdout.timeout(const Duration(minutes: 2), onTimeout: (sink) {
    pull.kill();
    sink.close();
  }).pipe(tar.openWrite());
  await Process.run('tar', ['-xf', tar.path, '--strip-components=1', '-C', out]);
  await _adb(serial, ['shell', 'am', 'force-stop', _package]);
  stdout.writeln('$name [$serial]: $result (${watch.elapsed.inSeconds} s)');
  return result;
}

Future<void> main(List<String> args) async {
  String? option(String name) {
    final i = args.indexOf('--$name');
    return i < 0 ? null : args[i + 1];
  }

  final mode = args.firstOrNull ?? 'controles';
  if (mode == 'compilar') return _build();
  final out = (Platform.environment['QA_SALIDA'] ?? '${Directory.systemTemp.path}/kiji_qa_android').replaceAll('\\', '/');
  final only = option('solo');
  final parts = int.parse(option('partes') ?? (mode == 'visual' ? '35' : only == null ? '40' : '${only.split(',').length}'));
  final open = [
    for (final line in const LineSplitter().convert((await Process.run('adb', ['devices'])).stdout as String))
      if (line.startsWith('emulator-') && line.endsWith('device')) line.split('\t').first,
  ];
  // Apartado para probar algo a mano a la vez: adb shell setprop debug.kiji.qa no
  // Uno solo, aunque esté apartado: --en emulator-5558
  final one = option('en');
  final devices = [
    for (final d in open)
      if (one != null ? d == one : (await _adb(d, ['shell', 'getprop', 'debug.kiji.qa'])).trim() != 'no') d,
  ];
  if (devices.isEmpty) {
    stderr.writeln('No hay ningún emulador abierto.');
    exit(1);
  }
  for (final d in devices) {
    stdout.writeln('$d: ${(await _adb(d, ['install', '-r', '-g', _apk])).trim()}');
  }
  final queue = <(String, Map<String, String>)>[
    if (mode == 'integracion')
      for (final t in only?.split(',') ?? _tests.where((t) => t != 'qa' && t != 'smb'))
        if (t == 'recorrido')
          for (var i = 0; i < 5; i++) ('$t-$i', {'QA_PRUEBA': t, 'QA_PARTE': '$i/5'})
        else
          (t, {'QA_PRUEBA': t})
    else
      for (var i = 0; i < parts; i++) ('$mode-$i', {'QA_MODO': mode, 'QA_PARTE': '$i/$parts', 'QA_SOLO': ?only}),
  ];
  if (option('tramo')?.split('/') case [final mine, final total]) {
    var i = 0;
    queue.removeWhere((_) => i++ % int.parse(total) != int.parse(mine));
  }
  final results = <String>[];
  await Future.wait([
    for (final d in devices)
      () async {
        while (queue.isNotEmpty) {
          final (name, env) = queue.removeAt(0);
          results.add(await _run(d, name, env, out, const Duration(minutes: 25)));
          // Sin emulador, las que siguen solo esperarían su límite.
          if (results.last == 'EL EMULADOR SE CAYÓ') return;
        }
      }(),
  ]);
  exit(results.every((r) => r == 'bien') ? 0 : 1);
}
