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
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/shell_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';

import 'support/demo_app.dart';
import 'support/qa_app.dart';

/// Quién pide los cuadros: las líneas de Kiji que más aparecen al pedirlos durante un segundo.
Future<void> _whoAsks(WidgetTester tester, LiveTestWidgetsFlutterBinding binding) async {
  final count = <String, int>{};
  final print = debugPrint;
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  debugPrint = (message, {wrapWidth}) {
    final lines = '$message'.split('\n').where((l) => l.contains('package:') && !l.contains('scheduler/binding.dart'));
    final own = lines.where((l) => l.contains('package:kiji_player')).firstOrNull ?? lines.take(4).join(' < ');
    count[own.trim()] = (count[own.trim()] ?? 0) + 1;
  };
  debugPrintScheduleFrameStacks = true;
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
  debugPrintScheduleFrameStacks = false;
  debugPrint = print;
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fadePointers;
  for (final e in (count.entries.toList()..sort((a, b) => b.value - a.value)).take(8)) {
    debugPrint('=== QUIETO pide ${e.value}: ${e.key} ===');
  }
}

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
      // Suena una sola canción, en repetición: las de prueba duran segundos, y cada cambio trae su título en movimiento.
      app.player.toggleRepeatMode();
      while (app.container.read(playbackProvider).repeatMode != PlaybackRepeatMode.one) {
        app.player.toggleRepeatMode();
      }
      for (var i = 0; i < 20 && !app.container.read(playbackProvider).isPlaying; i++) {
        await tester.runAsync(app.player.togglePlayPause);
        await app.settle(10);
      }
      expect(app.container.read(playbackProvider).isPlaying, isTrue, reason: 'tiene que estar sonando');
      for (final (name, open) in <(String, Future<void> Function())>[
        ('inicio', app.home),
        ('biblioteca', () => app.home(ShellTab.library)),
        ('configuración', () async {
          await app.home();
          SettingsScreen.open(qaContext).ignore();
        }),
        ('reproductor', () async {
          await app.home();
          PlayerScreen.open(qaContext).ignore();
        }),
      ]) {
        await open();
        await app.settle(200);
        // Los adornos de Inicio y del reproductor van a 30, todos juntos (SparseTicker), más el avance de la canción. El
        // disco de Tocadiscos gira a 60.
        final limit = switch (name) {
          'inicio' => 40,
          'reproductor' => style == 'tocadiscos' ? 70 : 40,
          _ => 15,
        };
        // Cuántos cuadros se dibujan de verdad en 3 segundos: lo que gasta batería. Un título largo da tres vueltas y
        // para, así que se mira hasta medio minuto: lo que no puede pasar es que nunca se calme.
        var frames = 0;
        void count(List<FrameTiming> timings) => frames += timings.length;
        for (var i = 0; i < 9; i++) {
          frames = 0;
          binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
          await tester.runAsync(() async {
            await Future<void>.delayed(const Duration(milliseconds: 1200)); // lo que venía de antes
            SchedulerBinding.instance.addTimingsCallback(count);
            await Future<void>.delayed(const Duration(milliseconds: 3000));
            SchedulerBinding.instance.removeTimingsCallback(count);
          });
          binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fadePointers;
          debugPrint('=== QUIETO $style $name: ${(frames / 3).toStringAsFixed(1)} cuadros por segundo ===');
          if (frames / 3 < limit) break;
        }
        if (frames / 3 >= limit) await _whoAsks(tester, binding);
        expect(frames / 3, lessThan(limit), reason: '$style $name dibuja de más');
        tester.takeException();
      }
      await app.close();
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
