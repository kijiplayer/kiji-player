// Kiji en Linux, dentro del AppImage (tool/qa_linux.sh lo corre en Ubuntu y Fedora, con pantalla y sonido virtuales):
// la libmpv que suena es la de adentro, la música sale de verdad (el guion graba la salida) y los filtros andan.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/features/equalizer/data/equalizer_engine.dart';
import 'package:kiji_player/features/equalizer/domain/sound_engine.dart';
import 'package:kiji_player/utils/webview_host.dart';

import 'support/tone.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Linux: suena con la libmpv del AppImage', (tester) async {
    if (!Platform.isLinux) return markTestSkipped('Solo Linux');
    JustAudioMediaKit.ensureInitialized(windows: true, linux: true);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Text('Linux'))));
    await tester.runAsync(() async {
      expect(hasWebView, isFalse);
      final dir = Directory.systemTemp.createTempSync('kiji_linux_');
      final player = AudioPlayer();
      await player.setFilePath(writeTone('${dir.path}/tono.wav', seconds: 60).path);
      unawaited(player.play());
      await Future<void>.delayed(const Duration(seconds: 2));
      final appDir = Platform.environment['APPDIR'];
      if (appDir != null) {
        final loaded = {
          for (final line in File('/proc/self/maps').readAsLinesSync())
            if (line.contains('libmpv')) line.substring(line.indexOf('/')),
        };
        debugPrint('=== PRUEBA: libmpv cargada: $loaded ===');
        expect(loaded, isNotEmpty);
        expect(loaded.every((path) => path.startsWith(appDir)), isTrue, reason: 'la de adentro, no la del sistema');
      }
      final engine = MpvSoundEngine();
      final caps = await engine.capabilities();
      expect(caps.bass, isTrue);
      expect(caps.spatial, isFalse, reason: 'el 8D no está en Linux');
      final start = player.position;
      final watch = Stopwatch()..start();
      await engine.apply(const SoundMix(enabled: true, gains: [0, 3, 0, 0, 0, 0, 0, 0, 0, -3], bass: 0.3));
      await Future<void>.delayed(const Duration(seconds: 6));
      final drift = (player.position - start - watch.elapsed).inMilliseconds.abs();
      debugPrint('=== PRUEBA: con ecualizador la música se corrió $drift ms en 6 s ===');
      expect(drift, lessThan(500));
      await player.dispose();
    });
  }, timeout: const Timeout(Duration(minutes: 3)));
}
