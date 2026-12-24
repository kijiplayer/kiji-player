// Batería: con música sonando, Inicio (y Biblioteca y Configuración) no dibujan sin parar. En la app real, por estilo.
//   dart run tool/qa_android.dart integracion --solo quieto
// Los títulos largos dan tres vueltas y paran, así que primero se espera a que terminen.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/settings/presentation/settings_screen.dart';
import 'package:kiji_player/providers/shell_provider.dart';

import 'support/demo_app.dart';
import 'support/qa_app.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);
  demoRoot = Directory('${Directory.systemTemp.path}/kiji_quieto');

  for (final style in AppSettings.styles) {
    testWidgets('quieto en $style', (tester) async {
      final app = await QaApp.start(
        tester,
        'quieto-$style',
        size: Size(Platform.isAndroid ? 412 : 1280, 900),
        settings: (s) => s.copyWith(style: style, batteryAsked: true),
      );
      await tester.runAsync(app.player.togglePlayPause);
      for (final (name, open) in <(String, Future<void> Function())>[
        ('inicio', app.home),
        ('biblioteca', () => app.home(ShellTab.library)),
        ('configuración', () async {
          await app.home();
          SettingsScreen.open(qaContext).ignore();
        }),
      ]) {
        await open();
        await app.settle(200);
        // Cuántos cuadros se dibujan de verdad en 3 segundos: lo que gasta batería. El avance de la canción pide unos
        // pocos; una animación que no para, 30 o más por segundo.
        var frames = 0;
        void count(List<FrameTiming> timings) => frames += timings.length;
        binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 1200)); // lo que venía de antes
          SchedulerBinding.instance.addTimingsCallback(count);
          await Future<void>.delayed(const Duration(milliseconds: 3000));
          SchedulerBinding.instance.removeTimingsCallback(count);
        });
        binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fadePointers;
        debugPrint('=== QUIETO $style $name: ${(frames / 3).toStringAsFixed(1)} cuadros por segundo ===');
        // «Sonando ahora», en Inicio, tiene una onda que se mueve despacio.
        expect(frames / 3, lessThan(name == 'inicio' ? 35 : 15), reason: '$style $name dibuja sin parar');
        tester.takeException();
      }
      await app.close();
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
