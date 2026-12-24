// Reproductor inmersivo (1.0): el arco de progreso y la letra que solo aparece si se pide.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/screens/player/immersive_player.dart';
import 'package:kiji_player/theme/kiji_tokens.dart';

void main() {
  test('El arco: abierto abajo, empieza abajo a la izquierda y pasa por arriba', () {
    Offset at(double degrees) => Offset(cos(degrees * pi / 180), sin(degrees * pi / 180)) * 100;
    expect(arcProgressAt(at(150)), closeTo(0, 0.001));
    expect(arcProgressAt(at(270)), closeTo(0.5, 0.001), reason: 'arriba: la mitad');
    expect(arcProgressAt(at(30)), closeTo(1, 0.001));
    expect(arcProgressAt(at(80)), 1, reason: 'en el hueco, cerca del final');
    expect(arcProgressAt(at(100)), 0, reason: 'en el hueco, cerca del principio');
  });

  test('El arco nunca tapa la portada, en ningún estilo ni tamaño', () {
    addTearDown(() => KijiLook.style = KijiStyle.nocturne);
    for (final style in KijiStyle.values) {
      KijiLook.style = style;
      for (final size in [140.0, 200.0, 280.0, 420.0]) {
        final side = immersiveCoverSide(size);
        final radius = KijiLook.cover(side * 0.26);
        // Lo más lejos del centro que llega la portada: la punta de cada esquina.
        final corner = side * sqrt2 / 2 - radius * (sqrt2 - 1);
        // 2 px: media línea con su punta redonda.
        expect(max(corner, side / 2), lessThan(immersiveRing(size) - 2 - 4), reason: '${style.name}, $size');
        expect(side, greaterThan(size * 0.7), reason: 'sigue grande: ${style.name}, $size');
      }
    }
  });

  test('La letra grande arranca apagada (nunca se busca sola) y se guarda', () {
    expect(const AppSettings().playerLyrics, isFalse);
    expect(AppSettings.playerModes, contains('immersive'));
    final on = AppSettings.fromJson(const AppSettings(playerMode: 'immersive', playerLyrics: true).toJson());
    expect(on.playerMode, 'immersive');
    expect(on.playerLyrics, isTrue);
  });
}
