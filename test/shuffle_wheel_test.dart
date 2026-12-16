// Ruleta «Aleatorio» de Inicio (1.0): al azar y sin pesos, nunca la misma dos veces seguidas,
// sin red solo la biblioteca, y la ganadora queda bajo el punto de arriba.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/shuffle_wheel/domain/shuffle_wheel.dart';
import 'package:kiji_player/models/track.dart';

Track _t(String id, {TrackSource source = TrackSource.local}) => Track(
  id: id,
  title: 'Canción $id',
  artist: 'Artista Inventado',
  coverColor: const Color(0xFF7C5CFF),
  audioUrl: '',
  source: source,
);

void main() {
  final library = [for (var i = 0; i < 20; i++) _t('l$i')];
  final youtube = [for (var i = 0; i < 20; i++) _t('y$i', source: TrackSource.youtube)];

  test('sin red, solo la biblioteca; con red, también YouTube (sin repetidas)', () {
    final offline = ShuffleWheelLogic.pool(library: library, youtube: youtube, online: false);
    expect(offline.every((i) => i.source == WheelSource.library), isTrue);
    expect(offline, hasLength(20));
    final online = ShuffleWheelLogic.pool(library: [...library, library.first], youtube: [...youtube, library[1]], online: true);
    expect(online, hasLength(40), reason: 'una canción de YouTube que ya es tuya cuenta como de tu biblioteca');
    expect(online.where((i) => i.track.id == 'l1').single.source, WheelSource.library);
  });

  test('el anillo tiene 12 portadas con la ganadora adentro', () {
    final pool = ShuffleWheelLogic.pool(library: library, youtube: youtube, online: true);
    final spin = ShuffleWheelLogic.spin(pool, random: Random(1))!;
    expect(spin.items, hasLength(ShuffleWheelLogic.slots));
    expect(spin.items.map((i) => i.track.id).toSet(), hasLength(12), reason: 'sin repetidas en el anillo');
    expect(pool.map((i) => i.track.id), contains(spin.winner.track.id));
  });

  test('nunca gana la misma canción dos veces seguidas', () {
    final pool = ShuffleWheelLogic.pool(library: library.take(3), online: false);
    final random = Random(7);
    String? last;
    for (var i = 0; i < 300; i++) {
      final spin = ShuffleWheelLogic.spin(pool, lastWinnerId: last, random: random)!;
      expect(spin.winner.track.id, isNot(last));
      last = spin.winner.track.id;
    }
  });

  test('con una sola canción, gana esa (no se queda sin girar)', () {
    final pool = ShuffleWheelLogic.pool(library: [library.first], online: false);
    final spin = ShuffleWheelLogic.spin(pool, lastWinnerId: library.first.id, random: Random(3))!;
    expect(spin.winner.track.id, library.first.id);
    expect(ShuffleWheelLogic.spin(const [], random: Random(3)), isNull);
  });

  test('sin pesos: cada canción gana más o menos las mismas veces', () {
    final pool = ShuffleWheelLogic.pool(library: library.take(4), youtube: youtube.take(4), online: true);
    final random = Random(42);
    final wins = <String, int>{};
    for (var i = 0; i < 8000; i++) {
      final id = ShuffleWheelLogic.spin(pool, random: random)!.winner.track.id;
      wins[id] = (wins[id] ?? 0) + 1;
    }
    expect(wins, hasLength(8));
    for (final count in wins.values) {
      expect(count, inInclusiveRange(850, 1150), reason: 'esperado ~1000 de 8000 para cada una');
    }
  });

  test('el giro deja a la ganadora arriba, con al menos 3 vueltas', () {
    for (final (from, index) in [(0.0, 0), (0.25, 5), (0.9, 11), (12.4, 3)]) {
      final to = ShuffleWheelLogic.targetTurns(from: from, index: index, count: 12);
      expect(to - from, greaterThanOrEqualTo(3));
      // Arriba: (index/count + giro) es un número entero de vueltas.
      final position = (index / 12 + to) % 1.0;
      expect(min(position, 1 - position), lessThan(1e-9));
    }
  });

  test('las vibraciones cuentan las portadas que pasan por el punto', () {
    expect(ShuffleWheelLogic.ticksBetween(0, 1, 12), 12);
    expect(ShuffleWheelLogic.ticksBetween(0.01, 0.05, 12), 0);
    expect(ShuffleWheelLogic.ticksBetween(0.05, 0.1, 12), 1);
  });
}
