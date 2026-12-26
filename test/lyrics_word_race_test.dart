import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiji_player/features/lyrics/lyrics_provider.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiji_player/features/lyrics/data/lrclib_client.dart';
import 'package:kiji_player/features/lyrics/data/lyrics_repository.dart';
import 'package:kiji_player/features/lyrics/data/lyrics_sources.dart';
import 'package:kiji_player/features/lyrics/domain/lyrics.dart';

// Letras inventadas (nunca letras reales).
const _byLine = Lyrics(
  synced: [LyricLine(Duration(seconds: 1), 'Una línea inventada'), LyricLine(Duration(seconds: 60), 'Otra')],
  source: LyricsSource.lrclib,
);
const _byWord = Lyrics(
  synced: [
    LyricLine(
      Duration(seconds: 1),
      'Una línea inventada',
      words: [LyricWord(Duration(seconds: 1), 'Una '), LyricWord(Duration(milliseconds: 1500), 'línea')],
    ),
    LyricLine(Duration(seconds: 60), 'Otra'),
  ],
  source: LyricsSource.youlyplus,
);

class _Fake implements LyricsFetcher {
  _Fake(this.source, {this.lyrics, this.delay = Duration.zero, this.fails = false});

  @override
  final LyricsSource source;
  final Lyrics? lyrics;
  final Duration delay;
  final bool fails;
  int calls = 0;

  @override
  Future<Lyrics?> fetch(LyricsRequest request) async {
    calls++;
    await Future<void>.delayed(delay);
    if (fails) throw const LyricsUnavailableException('403', refused: true);
    return lyrics;
  }
}

const LyricsRequest _request = (
  id: 'yt-inventada',
  title: 'Canción inventada',
  artist: 'Grupo Inventado',
  album: null,
  durationMs: 180000,
  localPath: null,
);

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('kiji_karaoke_'));
  tearDown(() => dir.deleteSync(recursive: true));

  LyricsRepository repo(List<LyricsFetcher> fetchers, {DateTime Function()? clock}) =>
      LyricsRepository(fetchers: fetchers, baseDirectory: () async => dir, clock: clock);

  test('Si una fuente con palabras responde a tiempo, gana sobre la de línea (aunque LRCLIB va primero)', () async {
    final words = _Fake(LyricsSource.youlyplus, lyrics: _byWord, delay: const Duration(milliseconds: 300));
    final lyrics = await repo([_Fake(LyricsSource.lrclib, lyrics: _byLine), words]).get(_request);
    expect(lyrics.hasWordTiming, isTrue);
    expect(lyrics.source, LyricsSource.youlyplus);
  });

  test('Si las de palabras tardan más de 2 s, queda la de línea', () async {
    // La lenta tarda mucho más que los 2 s de espera: con margen, para que una PC cargada (o la CI)
    // no la haga fallar sin motivo.
    final slow = _Fake(LyricsSource.youlyplus, lyrics: _byWord, delay: const Duration(seconds: 10));
    final watch = Stopwatch()..start();
    final lyrics = await repo([_Fake(LyricsSource.lrclib, lyrics: _byLine), slow]).get(_request);
    expect(lyrics.source, LyricsSource.lrclib);
    expect(watch.elapsed, lessThan(const Duration(seconds: 8)), reason: 'no espera a la lenta');
  });

  test('Una fuente que da 403 queda en pausa: no se le vuelve a preguntar enseguida, sin avisos', () async {
    var now = DateTime(2026, 11, 10, 12);
    final broken = _Fake(LyricsSource.paxsenix, fails: true);
    final r = repo([_Fake(LyricsSource.lrclib, lyrics: _byLine), broken], clock: () => now);
    expect((await r.search(_request)).source, LyricsSource.lrclib);
    expect(broken.calls, 1);
    await r.search(_request);
    expect(broken.calls, 1, reason: 'en pausa');
    now = now.add(LyricsRepository.failureCooldown + const Duration(minutes: 1));
    await r.search(_request);
    expect(broken.calls, 2, reason: 'pasada la pausa se vuelve a probar');
  });

  test('La pausa se guarda (no se pierde al reabrir Kiji) y crece si la fuente sigue fallando', () async {
    var now = DateTime(2026, 11, 17, 12);
    final broken = _Fake(LyricsSource.paxsenix, fails: true);
    await repo([_Fake(LyricsSource.lrclib, lyrics: _byLine), broken], clock: () => now).search(_request);
    expect(broken.calls, 1);
    // "Se reabre Kiji": otro repositorio, misma carpeta. Sigue en pausa.
    final again = repo([_Fake(LyricsSource.lrclib, lyrics: _byLine), broken], clock: () => now);
    await again.search(_request);
    expect(broken.calls, 1, reason: 'la pausa quedó guardada');
    // Pasada la primera pausa (30 min) vuelve a fallar: ahora la pausa es de 1 h.
    now = now.add(const Duration(minutes: 31));
    await again.search(_request);
    expect(broken.calls, 2);
    now = now.add(const Duration(minutes: 45));
    await again.search(_request);
    expect(broken.calls, 2, reason: 'la segunda pausa es más larga');
    now = now.add(const Duration(minutes: 20));
    await again.search(_request);
    expect(broken.calls, 3);
  });

  test('Pasando canciones rápido solo se busca la letra de la última (QA 1.0 en Android)', () async {
    final source = _Fake(LyricsSource.lrclib, lyrics: _byLine);
    final container = ProviderContainer(
      overrides: [
        lyricsRepositoryProvider.overrideWithValue(repo([source])),
        settingsProvider.overrideWith(() => SettingsNotifier(directory: () async => dir)),
      ],
    );
    addTearDown(container.dispose);
    LyricsRequest song(int i) =>
        (id: 'yt-$i', title: 'Canción $i', artist: 'Grupo Inventado', album: null, durationMs: 180000, localPath: null);
    for (var i = 0; i < 20; i++) {
      final watching = container.listen(lyricsProvider(song(i)), (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 20));
      if (i < 19) watching.close();
    }
    final last = await container.read(lyricsProvider(song(19)).future);
    expect(last.isEmpty, isFalse);
    expect(source.calls, 1);
  });

  test('Si LRCLIB frena a Kiji (429), se le deja descansar 5 minutos', () async {
    var now = DateTime(2026, 12, 23, 12);
    final lrclib = _Fake(LyricsSource.lrclib, fails: true);
    final r = repo([lrclib, _Fake(LyricsSource.kugou, lyrics: _byLine)], clock: () => now);
    await r.search(_request);
    await r.search(_request);
    expect(lrclib.calls, 1);
    now = now.add(const Duration(minutes: 6));
    await r.search(_request);
    expect(lrclib.calls, 2);
  });
}
