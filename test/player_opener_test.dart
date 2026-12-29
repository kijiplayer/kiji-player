import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:kiji_player/providers/player_opener.dart';

import 'support/fake_audio.dart';

/// Tocar play apenas se abre Kiji (o varias canciones seguidas) dejaba el reproductor trabado: ninguna canción volvía a
/// sonar hasta cerrar la app (24/12/2026).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeJustAudio engine;
  late AudioPlayer player;
  late PlayerOpener opener;
  var chosen = 0;

  setUp(() {
    engine = FakeJustAudio.install();
    player = AudioPlayer(handleInterruptions: false);
    opener = PlayerOpener();
    chosen = 0;
  });
  tearDown(() => player.dispose());

  /// Elegir una canción, como lo hace Kiji: la última elegida es la que vale. Devuelve cómo terminó.
  Future<String> choose(String name) async {
    final mine = ++chosen;
    try {
      await opener.open(player, () => player.setFilePath('/musica/$name'), current: () => mine == chosen);
      return 'lista';
    } on PlayerInterruptedException {
      return 'interrumpida';
    } on PlayerException {
      return 'no abre';
    }
  }

  Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

  /// Lo que quedó cargado y si está listo para sonar.
  (String?, ProcessingState) loaded() => (engine.players.values.lastOrNull?.current, player.processingState);

  test('Así falla just_audio solo: dos cargas seguidas al crearse y ya ninguna abre', () async {
    // Si esta prueba deja de pasar, just_audio lo arregló y PlayerOpener ya no hace falta.
    Future<String> direct(String name) async {
      try {
        await player.setFilePath('/musica/$name');
        return 'lista';
      } on PlayerInterruptedException {
        return 'interrumpida';
      }
    }

    final first = direct('a.mp3');
    await wait(10);
    final second = direct('b.mp3');
    expect(await first, 'interrumpida');
    expect(await second, 'interrumpida');
    await wait(200);
    expect(await direct('c.mp3'), 'interrumpida');
    expect(await direct('d.mp3'), 'interrumpida');
  });

  test('Dos cargas seguidas al crearse: queda la última, y las siguientes abren', () async {
    final first = choose('a.mp3');
    await wait(10);
    expect(await choose('b.mp3'), 'lista');
    expect(await first, 'interrumpida');
    expect(loaded(), ('b.mp3', ProcessingState.ready));
    expect(await choose('c.mp3'), 'lista');
    expect(loaded(), ('c.mp3', ProcessingState.ready));
    expect(engine.players, hasLength(1));
  });

  test('En cualquier momento de la creación, con esperas de 0 a 90 ms', () async {
    for (var ms = 0; ms <= 90; ms += 5) {
      await player.dispose();
      player = AudioPlayer(handleInterruptions: false);
      opener = PlayerOpener();
      unawaited(choose('a.mp3'));
      await wait(ms);
      expect(await choose('b$ms.mp3'), 'lista', reason: 'a los $ms ms');
      expect(loaded(), ('b$ms.mp3', ProcessingState.ready), reason: 'a los $ms ms');
      expect(await choose('c$ms.mp3'), 'lista', reason: 'a los $ms ms, la siguiente');
    }
  });

  test('Cinco canciones tocadas sin parar: suena la última', () async {
    final all = [for (var i = 1; i <= 5; i++) choose('$i.mp3')];
    expect(await Future.wait(all), ['interrumpida', 'interrumpida', 'interrumpida', 'interrumpida', 'lista']);
    expect(loaded(), ('5.mp3', ProcessingState.ready));
    expect(await choose('6.mp3'), 'lista');
  });

  test('Una primera carga lenta no hace esperar a la siguiente', () async {
    final slow = choose('lenta.mp3');
    await wait(120);
    final clock = Stopwatch()..start();
    expect(await choose('b.mp3'), 'lista');
    expect(clock.elapsed, lessThan(const Duration(seconds: 1)));
    expect(await slow, 'interrumpida');
  });

  test('Si ya estaba trabado, se suelta solo y la canción abre', () async {
    // Dos cargas por fuera, como hacía la 0.9.0.
    unawaited(player.setFilePath('/musica/a.mp3').then((_) {}, onError: (_) {}));
    await wait(10);
    unawaited(player.setFilePath('/musica/b.mp3').then((_) {}, onError: (_) {}));
    await wait(200);
    expect(await choose('c.mp3'), 'lista');
    expect(loaded(), ('c.mp3', ProcessingState.ready));
  });

  test('Un archivo dañado no se intenta tres veces: el error llega tal cual', () async {
    expect(await choose('danada.mp3'), 'no abre');
    expect(engine.loads, ['danada.mp3']);
    expect(await choose('b.mp3'), 'lista');
  });
}
