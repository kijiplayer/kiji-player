// Efectos de sonido reales de Android: ecualizador, bajos, reverb y 8D encendidos a la vez, sin pisarse. Antes el 8D
// dejaba sin efecto al ecualizador (Android tiene un solo DynamicsProcessing por sesión).
//   dart run tool/qa_android.dart integracion --solo efectos_android
// Con el emulador grabando su salida (QEMU_AUDIO_DRV=wav), los tramos anotados sirven para medir el giro del 8D.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';

import 'support/demo_app.dart';

/// Un FLAC estéreo de 16 bits y 44,1 kHz con bloques de 47 muestras, como los que salen al convertir algunos MP3: cada
/// bloque es un valor fijo que sube y baja (una onda cuadrada).
Uint8List _tinyBlockFlac(int seconds) {
  int crc(List<int> bytes, int bits, int poly) {
    final top = 1 << (bits - 1), mask = (1 << bits) - 1;
    var c = 0;
    for (final b in bytes) {
      c ^= b << (bits - 8);
      for (var i = 0; i < 8; i++) {
        c = ((c & top) != 0 ? (c << 1) ^ poly : c << 1) & mask;
      }
    }
    return c;
  }

  const block = 47, rate = 44100;
  final frames = seconds * rate ~/ block;
  final total = frames * block;
  final out = BytesBuilder(copy: false)
    ..add('fLaC'.codeUnits)
    ..add([0x80, 0, 0, 34, 0, block, 0, block, 0, 0, 0, 0, 0, 0])
    // Frecuencia (20 bits), canales − 1 (3), bits − 1 (5) y muestras (36).
    ..add([rate >> 12, (rate >> 4) & 0xFF, (rate & 0xF) << 4 | 1 << 1, 15 << 4, ...[for (var s = 24; s >= 0; s -= 8) (total >> s) & 0xFF]])
    ..add(List.filled(16, 0));
  for (var n = 0; n < frames; n++) {
    // El número de bloque, codificado como en UTF-8.
    final number = n < 0x80
        ? [n]
        : n < 0x800
        ? [0xC0 | n >> 6, 0x80 | n & 0x3F]
        : [0xE0 | n >> 12, 0x80 | (n >> 6) & 0x3F, 0x80 | n & 0x3F];
    final head = [0xFF, 0xF8, 0x69, 0x18, ...number, block - 1];
    final value = n.isEven ? [0x20, 0x00] : [0xE0, 0x00];
    final frame = [...head, crc(head, 8, 0x07), 0, ...value, 0, ...value];
    final check = crc(frame, 16, 0x8005);
    out
      ..add(frame)
      ..add([check >> 8, check & 0xFF]);
  }
  return out.takeBytes();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Rayos X y la onda leen rápido un FLAC de bloques muy chicos (tardaban minutos)', (tester) async {
    if (!Platform.isAndroid) return;
    const channel = MethodChannel('kiji/loudness');
    final dir = Directory.systemTemp.createTempSync('kiji_flac');
    final file = File('${dir.path}/chicos.flac')..writeAsBytesSync(_tinyBlockFlac(60));
    await tester.runAsync(() async {
      final watch = Stopwatch()..start();
      final pcm = await channel.invokeMethod<Uint8List>('pcm', {'path': file.path, 'start': 0.3, 'seconds': 30});
      debugPrint('=== RAYOS X: ${pcm!.length} bytes en ${watch.elapsedMilliseconds} ms ===');
      final data = ByteData.sublistView(pcm);
      expect(data.getUint32(0, Endian.little), 44100);
      expect((pcm.length - 4) ~/ 2, inInclusiveRange(30 * 44100, 30 * 44100 + 65536));
      // La señal: ±0x2000 en bloques de 47 muestras.
      final samples = {for (var i = 4; i < 4000; i += 2) data.getInt16(i, Endian.little)};
      expect(samples, {0x2000, -0x2000});
      watch.reset();
      final levels = await channel.invokeMethod<Uint8List>('analyze', {'path': file.path, 'stepMs': 40});
      debugPrint('=== ONDA: ${levels!.length} valores en ${watch.elapsedMilliseconds} ms ===');
      expect(levels.length, inInclusiveRange(1480, 1500));
      // 0x2000 son −12 dBFS: (60 − 12) / 60 de 255.
      expect(levels.skip(1).take(1400), everyElement(inInclusiveRange(202, 206)));
    });
    dir.deleteSync(recursive: true);
  }, timeout: const Timeout(Duration(seconds: 40)));

  testWidgets('ecualizador, bajos, reverb y 8D a la vez', (tester) async {
    if (!Platform.isAndroid) return;
    const channel = MethodChannel('kiji/sound');
    final dir = Directory.systemTemp.createTempSync('kiji_efectos');
    final file = File('${dir.path}/tono.wav')..writeAsBytesSync(demoTone(60, 440, rate: 44100));
    await tester.runAsync(() async {
      final player = AudioPlayer();
      await player.setFilePath(file.path);
      player.play().ignore();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final session = player.androidAudioSessionId ?? await player.androidAudioSessionIdStream.firstWhere((id) => id != null);
      // Lo que se muestra en Sonido sale de aquí: si falta uno, esa sección no aparece.
      final found = await channel.invokeMapMethod<String, bool>('capabilities');
      debugPrint('=== EFECTOS: disponibles $found ===');
      expect(found!.values, everyElement(isTrue), reason: 'disponibles: $found');
      final flat = List.filled(10, 0.0);
      // 440 Hz cae en la banda de 500 Hz (de 354 a 707): se baja 12 dB.
      final cut = [...flat]..[4] = -12;
      for (final (name, seconds, args) in [
        ('sin efectos', 3, {'enabled': false, 'gains': flat, 'bass': 0.0, 'reverb': 0, 'spatial': false}),
        ('8D', 17, {'enabled': true, 'gains': flat, 'bass': 0.0, 'reverb': 0, 'spatial': true, 'headroomDb': 0.0}),
        ('8D y ecualizador', 9, {'enabled': true, 'gains': cut, 'bass': 0.0, 'reverb': 0, 'spatial': true}),
        ('ecualizador', 3, {'enabled': true, 'gains': cut, 'bass': 0.0, 'reverb': 0, 'spatial': false}),
        ('todo', 3, {'enabled': true, 'gains': cut, 'bass': 0.6, 'reverb': 2, 'spatial': true, 'headroomDb': -3.0}),
        ('apagado', 3, {'enabled': false, 'gains': flat, 'bass': 0.0, 'reverb': 0, 'spatial': false}),
      ]) {
        final done = await channel.invokeMapMethod<String, bool>('apply', {'session': session, ...args});
        debugPrint('=== EFECTOS: $name en ${player.position.inMilliseconds} ms: $done ===');
        // El margen va en el ecualizador de 10 bandas (no en el volumen, que Android aplica al final).
        final headroom = done!.remove('headroom');
        if (args['enabled'] == true) expect(headroom, isTrue, reason: '$name: sin margen en el ecualizador');
        expect(done.values, everyElement(isTrue), reason: '$name: $done');
        if (name == 'todo') {
          // Ecualizador, reverb y 8D: los bajos van en el ecualizador. Con el BassBoost del sistema además, los dos se
          // disputaban el volumen y la música quedaba muy baja o muda.
          expect(await channel.invokeMethod<int>('count'), 3, reason: 'sin BassBoost aparte');
        }
        await Future<void>.delayed(Duration(seconds: seconds));
      }
      expect(player.playing, isTrue, reason: 'la música siguió todo el tiempo');
      await channel.invokeMethod<void>('release');
      await player.dispose();
    });
  }, timeout: const Timeout(Duration(minutes: 2)));
}
