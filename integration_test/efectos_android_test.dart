// Efectos de sonido reales de Android: ecualizador, bajos, reverb y 8D encendidos a la vez, sin pisarse. Antes el 8D
// dejaba sin efecto al ecualizador (Android tiene un solo DynamicsProcessing por sesión).
//   dart run tool/qa_android.dart integracion --solo efectos_android
// Con el emulador grabando su salida (QEMU_AUDIO_DRV=wav), los tramos anotados sirven para medir el giro del 8D.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';

import 'support/demo_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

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
