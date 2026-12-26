// Etapa 4 de la 1.0 (Experiencia): DJ Kiji, modo mini y modo auto. Datos inventados.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/desktop/mini_mode.dart';
import 'package:kiji_player/features/dj/dj_kiji.dart';
import 'package:kiji_player/features/history/listening_history.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/models/track.dart';

Track _t(String id, String artist) => Track(
  id: id,
  title: 'Canción $id',
  artist: artist,
  coverColor: const Color(0xFF7C5CFF),
  audioUrl: '',
  source: TrackSource.local,
);

class _FakeWindow extends WindowControls {
  final calls = <String>[];
  Rect at = const Rect.fromLTWH(100, 100, 1200, 800);
  @override
  Future<Rect> bounds() async => at;
  @override
  Future<void> mini(Size size) async => calls.add('mini ${size.width.round()}x${size.height.round()}');
  @override
  Future<void> restore(Rect? before) async => calls.add('restore ${before?.width.round()}x${before?.height.round()}');
}

void main() {
  group('DJ Kiji', () {
    final now = DateTime(2026, 12, 16, 20);
    // Biblioteca inventada: 3 artistas con varias canciones y otros 6 que casi no suenan.
    final library = [
      for (var i = 0; i < 6; i++) _t('gh$i', 'Glass Harbor'),
      for (var i = 0; i < 4; i++) _t('pl$i', 'Paper Lanterns'),
      for (var i = 0; i < 6; i++) _t('n$i', 'Nuevo $i'),
    ];
    var log = const ListeningLog();
    for (var i = 0; i < 3; i++) {
      log = log.add('Glass Harbor', 900, now.subtract(Duration(days: i)), track: library[i]);
    }
    log = log.add('Paper Lanterns', 300, now, track: library[6]);
    final history = [
      HistoryEntry(track: library[0], lastPlayed: now, playCount: 12),
      HistoryEntry(track: library[7], lastPlayed: now.subtract(const Duration(days: 40)), playCount: 5),
      HistoryEntry(track: library[8], lastPlayed: now.subtract(const Duration(days: 30)), playCount: 3),
    ];

    test('alterna tramos, sin repetir canción ni artista seguido', () {
      final mix = buildDjMix(library: library, history: history, log: log, now: now, random: Random(1));
      expect(mix, isNotEmpty);
      expect({for (final p in mix) p.track.id}.length, mix.length, reason: 'sin repetidas');
      for (var i = 1; i < mix.length; i++) {
        expect(mix[i].track.artist, isNot(mix[i - 1].track.artist), reason: 'artista seguido en $i');
      }
      final segments = {for (final p in mix) p.segment};
      expect(segments, containsAll([DjSegment.favorites, DjSegment.rediscover, DjSegment.deepCut, DjSegment.fresh]));
      expect(mix.first.segment, DjSegment.favorites);
      // Redescubrir: lo que no suena hace 3 semanas o más.
      expect(
        mix.where((p) => p.segment == DjSegment.rediscover).map((p) => p.track.id),
        everyElement(isIn(['pl1', 'pl2'])),
      );
      // Más de tus artistas del mes, sin lo que ya sonó estos días.
      final deep = mix.where((p) => p.segment == DjSegment.deepCut).toList();
      expect(deep, isNotEmpty);
      for (final p in deep) {
        expect(p.artist, isIn(['Glass Harbor', 'Paper Lanterns']));
        expect(p.track.id, isNot(isIn(['gh0', 'gh1', 'gh2', 'pl0'])));
      }
    });

    test('sin biblioteca ni historial: nada (DJ Kiji lo dice)', () {
      expect(buildDjMix(library: const [], history: const [], log: const ListeningLog(), now: now), isEmpty);
    });
  });

  group('Modo mini de la PC', () {
    test('se achica, queda encima y al ampliar vuelve al tamaño y lugar de antes', () async {
      final window = _FakeWindow();
      final c = ProviderContainer(overrides: [miniModeProvider.overrideWith(() => MiniModeNotifier(window: window))]);
      addTearDown(c.dispose);
      expect(c.read(miniModeProvider), isFalse);
      await c.read(miniModeProvider.notifier).enter();
      expect(c.read(miniModeProvider), isTrue);
      await c.read(miniModeProvider.notifier).toggle();
      expect(c.read(miniModeProvider), isFalse);
      expect(window.calls, ['mini 380x172', 'restore 1200x800']);
    });
  });
}
