// Sonido 8D en Windows con el reproductor real, SOLO EN PC y con salida de audio (en la nube, una placa virtual):
//   flutter test integration_test/ocho_d_test.dart -d windows
// Suena un tono inventado y apunta en QA_FASES cuándo empezó cada parte; tool/qa_ocho_d.py graba la salida del sistema
// mientras tanto y mide cada oído. Aquí se comprueba que la música no se traba al prender y apagar.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/features/equalizer/data/equalizer_engine.dart';
import 'package:kiji_player/features/equalizer/domain/sound_engine.dart';

import 'support/qa_env.dart';
import 'support/tone.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('8D: gira, no corta la música y al apagar queda parejo', (tester) async {
    final out = qaEnv['QA_FASES'] ?? '';
    if (out.isEmpty) return markTestSkipped('Solo con la grabación al lado (QA_FASES)');
    JustAudioMediaKit.ensureInitialized(windows: true, linux: true);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Text('8D'))));
    await tester.runAsync(() async {
      final phases = <Map<String, Object>>[];
      void phase(String name) => phases.add({'fase': name, 't': DateTime.now().millisecondsSinceEpoch / 1000});
      final dir = Directory.systemTemp.createTempSync('kiji_8d_');
      final player = AudioPlayer();
      await player.setFilePath(writeTone('${dir.path}/tono.wav', seconds: 120).path);
      final engine = MpvSoundEngine();
      expect((await engine.capabilities()).spatial, isTrue);
      const on = SoundMix(enabled: true, gains: [], spatial: true);
      const off = SoundMix(enabled: true, gains: []);
      Future<void> keepsPlaying(int seconds) async {
        final start = player.position;
        final watch = Stopwatch()..start();
        await Future<void>.delayed(Duration(seconds: seconds));
        final drift = (player.position - start - watch.elapsed).inMilliseconds.abs();
        debugPrint('=== PRUEBA: en $seconds s la música se corrió $drift ms ===');
        expect(drift, lessThan(400), reason: 'el 8D no traba la música');
      }

      unawaited(player.play());
      await Future<void>.delayed(const Duration(seconds: 2));
      phase('antes');
      await keepsPlaying(5);
      await engine.apply(on);
      phase('8d');
      await keepsPlaying(24);
      await engine.apply(off);
      phase('despues');
      await keepsPlaying(5);
      // Prender y apagar rápido, como quien duda: tiene que terminar parejo.
      for (var i = 0; i < 10; i++) {
        await engine.apply(i.isEven ? on : off);
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
      await engine.apply(off);
      phase('parejo');
      await keepsPlaying(4);
      // Con 8D y ecualizador a la vez, y se cierra sin apagarlo (como al salir de Kiji).
      await engine.apply(const SoundMix(enabled: true, gains: [0, 0, 0, 3], spatial: true));
      await Future<void>.delayed(const Duration(milliseconds: 1700));
      await engine.dispose();
      phase('cerrado');
      await keepsPlaying(4);
      phase('fin');
      await player.dispose();
      File(out).writeAsStringSync(jsonEncode(phases));
    });
  }, timeout: const Timeout(Duration(minutes: 5)));
}
