// Batería: con música sonando, Inicio (y Biblioteca y Configuración) no dibujan sin parar. En la app real, por estilo.
//   dart run tool/qa_android.dart integracion --solo quieto
// Los títulos largos dan tres vueltas y paran, así que primero se espera a que terminen.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show debugPrintScheduleFrameStacks;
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

/// Cuántos cuadros por segundo pide Kiji en [time], y desde qué líneas. No sirve contar los dibujados: el entorno de
/// pruebas pide uno tras otro por su cuenta (`LiveTestWidgetsFlutterBinding.handleDrawFrame`) y siempre daba 60.
Future<(double, Map<String, int>)> _asked(WidgetTester tester, LiveTestWidgetsFlutterBinding binding, Duration time) async {
  final who = <String, int>{};
  var asked = 0;
  final print = debugPrint;
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1200))); // lo que venía de antes
  debugPrint = (message, {wrapWidth}) {
    // Cada pedido escribe dos mensajes: el aviso y la pila.
    if ('$message'.startsWith('scheduleFrame() called')) {
      asked++;
      return;
    }
    final lines = '$message'.split('\n').where((l) => l.contains('package:') && !l.contains('scheduler/binding.dart'));
    if (lines.isEmpty) return;
    final own = lines.where((l) => l.contains('package:kiji_player')).firstOrNull ?? lines.take(4).join(' < ');
    who[own.trim()] = (who[own.trim()] ?? 0) + 1;
  };
  debugPrintScheduleFrameStacks = true;
  await tester.runAsync(() => Future<void>.delayed(time));
  debugPrintScheduleFrameStacks = false;
  debugPrint = print;
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fadePointers;
  return (asked * 1000 / time.inMilliseconds, who);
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
        // disco de Tocadiscos gira a 60. En la PC, la onda de la barra de abajo está a la vista en todas las pantallas.
        final limit = switch (name) {
          'inicio' => 40,
          'reproductor' => style == 'tocadiscos' ? 70 : 40,
          _ => Platform.isAndroid ? 15 : 40,
        };
        // Un título largo da tres vueltas y para, así que se mira hasta medio minuto: lo que no puede pasar es que nunca
        // se calme.
        var (rate, who) = (0.0, const <String, int>{});
        for (var i = 0; i < 9; i++) {
          (rate, who) = await _asked(tester, binding, const Duration(seconds: 3));
          debugPrint('=== QUIETO $style $name: ${rate.toStringAsFixed(1)} cuadros por segundo ===');
          if (rate < limit) break;
        }
        // Si no pidiera ninguno con la música sonando (avanza el tiempo), la medida estaría rota.
        if (name == 'inicio') expect(rate, greaterThan(0), reason: 'no se midió nada');
        for (final e in (who.entries.toList()..sort((a, b) => b.value - a.value)).take(6)) {
          debugPrint('=== QUIETO   ${(e.value / 3).toStringAsFixed(1)}: ${e.key} ===');
        }
        expect(rate, lessThan(limit), reason: '$style $name pide cuadros de más: $who');
        tester.takeException();
      }
      await app.close();
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
