// Inspirado en Echo Music (https://github.com/EchoMusicApp/Echo-Music), GPL-3.0.
// Archivo de referencia: lyrics/LyricsHelper.kt (primero la caché, después las fuentes, y si
// una falla se prueba la siguiente).

import '../../../utils/source_pauses.dart';
import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../utils/json_file.dart';
import '../domain/lyrics.dart';
import 'lrclib_client.dart';
import 'lyrics_sources.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Lo necesario para buscar una letra. Es un registro: dos pedidos con los
/// mismos datos son iguales (sirve de clave para Riverpod).
typedef LyricsRequest = ({
  String id,
  String title,
  String artist,
  String? album,
  int durationMs,

  /// Ruta del archivo, si es una canción local (puede traer la letra adentro).
  String? localPath,
});

/// Qué respondió una fuente al comparar (⋯ → Fuente).
enum LyricsProbeState { off, none, failed, plain, synced }

class LyricsProbe {
  const LyricsProbe(this.source, this.state, [this.lyrics]);

  final LyricsSource source;
  final LyricsProbeState state;
  final Lyrics? lyrics;
}

/// Letras guardadas en `<appSupportDir>/lyrics/`, para pedirlas una sola vez.
class LyricsRepository {
  LyricsRepository({
    LrcLibClient? client,
    List<LyricsFetcher>? fetchers,
    Future<Directory> Function()? baseDirectory,
    DateTime Function()? clock,
    this.offline,
  }) : _fetchers = fetchers ?? defaultLyricsFetchers(lrclib: client),
       _baseDirectory = baseDirectory ?? getApplicationSupportDirectory,
       _clock = clock ?? DateTime.now;

  /// "No encontrada" se vuelve a preguntar pasado este tiempo (LRCLIB suma
  /// letras todo el tiempo).
  static const notFoundRetry = Duration(days: 7);

  final List<LyricsFetcher> _fetchers;

  /// Fuentes que suelen traer tiempos por palabra: se consultan en paralelo con las demás y, si
  /// responden a tiempo ([wordWait]) con palabras, ganan sobre una letra por línea.
  static const wordSources = {
    LyricsSource.youlyplus,
    LyricsSource.paxsenix,
    LyricsSource.unison,
    LyricsSource.betterlyrics,
  };
  static const wordWait = Duration(seconds: 2);

  /// Una fuente que rechaza (403, 429, 5xx) se saltea este tiempo, sin avisos. Si sigue fallando,
  /// la pausa crece (hasta 24 h) y se guarda en el dispositivo: no se vuelve a probar cada vez que
  /// se abre Kiji (0.8.3; PaxSenix daba 403 siempre).
  static const failureCooldown = SourcePauses.base;
  late final SourcePauses _pauses = SourcePauses(directory: _baseDirectory, clock: _clock);

  static String _pauseId(LyricsSource source) => 'letras:${source.name}';

  bool _coolingDown(LyricsSource source) => _pauses.paused(_pauseId(source));

  /// La letra guardada con la canción descargada (sin internet), si la hay.
  final Future<Lyrics?> Function(LyricsRequest request)? offline;
  final Future<Directory> Function() _baseDirectory;
  final DateTime Function() _clock;

  Future<JsonFile> _fileFor(String id) async {
    final safe = id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return JsonFile(p.join((await _baseDirectory()).path, 'lyrics', '$safe.json'), logTag: 'LETRAS');
  }

  /// La letra de [request]: la guardada; si no, la incluida en el archivo;
  /// si no, la primera fuente que la tenga, salteando las de
  /// [disabled]. Si ninguna respondió (sin conexión), tira
  /// [LyricsUnavailableException] y no se guarda nada.
  ///
  /// [stillWanted] se pregunta justo antes de salir a internet: con false, no se le pregunta a nadie.
  Future<Lyrics> get(
    LyricsRequest request, {
    Set<LyricsSource> disabled = const {},
    List<LyricsSource> order = LyricsSource.online,
    Future<bool> Function()? stillWanted,
  }) async {
    final file = await _fileFor(request.id);
    final local = await _onDevice(request, file, keepNotFound: true);
    if (local != null) return local;
    if (stillWanted != null && !await stillWanted()) {
      throw LyricsUnavailableException(tx.elServicioDeLetrasNoRespondio);
    }

    // 4) Las fuentes, en el orden que eligió el usuario.
    final lyrics = await _fromSources(request, disabled, order);
    await _save(file, lyrics);
    return lyrics;
  }

  /// Solo lo que ya está en el teléfono: el .lrc al lado del archivo, la caché, la guardada con la
  /// descarga o la incluida en el archivo. **Nunca pregunta a internet** (para el widget: nada sale
  /// del teléfono sin que el usuario lo pida). null si no hay.
  Future<Lyrics?> onDeviceOnly(LyricsRequest request) async {
    try {
      final lyrics = await _onDevice(request, await _fileFor(request.id), keepNotFound: false);
      return lyrics == null || lyrics.isEmpty ? null : lyrics;
    } catch (error) {
      debugPrint('=== LETRAS: no se pudo leer la guardada en el teléfono (${error.runtimeType}) ===');
      return null;
    }
  }

  /// Pasos 0 a 3 de [get] (sin internet). Con [keepNotFound], una "sin letra" reciente de la caché
  /// también vale (para no volver a preguntar enseguida).
  Future<Lyrics?> _onDevice(LyricsRequest request, JsonFile file, {required bool keepNotFound}) async {
    // 0) Canción del equipo con su .lrc al lado (mismo nombre): manda siempre, aunque haya otra
    // guardada (se puede agregar o cambiar después).
    final local = request.localPath;
    if (local != null && local.isNotEmpty) {
      final sidecar = await readSidecarLrc(local);
      if (sidecar != null) return sidecar;
    }
    // 1) Caché.
    final cached = await file.read();
    if (cached is Map<String, dynamic>) {
      try {
        final lyrics = Lyrics.fromJson(cached['lyrics'] as Map<String, dynamic>);
        final savedAt = DateTime.fromMillisecondsSinceEpoch(cached['savedAt'] as int);
        final fits = syncMatches(lyrics, Duration(milliseconds: request.durationMs)) || cached['chosen'] == true;
        if (!fits) {
          debugPrint('=== LETRAS: la guardada no encaja con la duración de la canción; se busca otra ===');
        } else if (!lyrics.isEmpty || (keepNotFound && _clock().difference(savedAt) < notFoundRetry)) {
          return lyrics.isEmpty && !keepNotFound ? null : lyrics;
        }
      } catch (error) {
        await file.deleteCorrupt(error);
      }
    }

    // 2) Guardada con la descarga (sin internet).
    try {
      final saved = await offline?.call(request);
      if (saved != null && !saved.isEmpty && syncMatches(saved, Duration(milliseconds: request.durationMs))) {
        await _save(file, saved);
        return saved;
      }
    } catch (error) {
      debugPrint('=== LETRAS: no se pudo leer la guardada con la descarga: $error ===');
    }

    // 3) Incluida en el archivo local (sin internet).
    final path = request.localPath;
    if (path != null && path.isNotEmpty) {
      final embedded = await Isolate.run(() => readEmbeddedLyrics(path));
      if (embedded != null && !embedded.isEmpty) {
        await _save(file, embedded);
        return embedded;
      }
    }
    return null;
  }

  /// "Buscar a mano": con otro título o artista, en todas las
  /// fuentes; si encuentra, reemplaza la guardada de la canción [request.id].
  Future<Lyrics> search(
    LyricsRequest request, {
    Set<LyricsSource> disabled = const {},
    List<LyricsSource> order = LyricsSource.online,
  }) async {
    final lyrics = await _fromSources(request, disabled, order);
    if (!lyrics.isEmpty) await _save(await _fileFor(request.id), lyrics);
    return lyrics;
  }

  /// Las fuentes en el orden elegido (las que no estén en [order] van al final).
  List<LyricsFetcher> _ordered(List<LyricsSource> order) {
    int rank(LyricsFetcher f) {
      final i = order.indexOf(f.source);
      return i < 0 ? order.length : i;
    }

    return [..._fetchers]..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  Future<Lyrics> _fromSources(LyricsRequest request, Set<LyricsSource> disabled, List<LyricsSource> order) async {
    var answered = 0;
    final failures = <String>[];
    // Una letra sincronizada que no encaja con la canción: se sigue buscando y, si ninguna otra
    // sirve, se muestra esta sin sincronizar (nunca con un aviso técnico).
    Lyrics? mismatched;
    final duration = Duration(milliseconds: request.durationMs);
    await _pauses.ensureLoaded();
    final ordered = <LyricsFetcher>[];
    for (final f in _ordered(order)) {
      if (disabled.contains(f.source)) continue;
      // En pausa: cuenta como "no respondió" (así nunca se guarda "no hay letra" por eso).
      if (_coolingDown(f.source)) {
        failures.add(tx.noRespondio(f.source.label));
        continue;
      }
      ordered.add(f);
    }

    // Cada fuente se consulta una sola vez (la carrera de palabras y la búsqueda en orden comparten
    // la respuesta). Una que no responde queda en pausa un rato.
    final asked = <LyricsSource, Future<Lyrics?>>{};
    Future<Lyrics?> ask(LyricsFetcher f) => asked.putIfAbsent(f.source, () async {
      try {
        final lyrics = await f.fetch(request);
        unawaited(_pauses.success(_pauseId(f.source)));
        return lyrics;
      } on LyricsUnavailableException catch (error) {
        if (error.refused) {
          // LRCLIB es la principal y suele frenar solo un momento (429): empieza con una pausa más corta.
          final first = f.source == LyricsSource.lrclib ? const Duration(minutes: 5) : null;
          final pause = await _pauses.refuse(_pauseId(f.source), first: first);
          debugPrint('=== LETRAS: ${f.source.label} en pausa ${pause.inMinutes} min ===');
        }
        rethrow;
      }
    });

    // Karaoke por palabra: las fuentes con palabras arrancan ya, en paralelo; la primera que traiga
    // palabras (y encaje con la canción) en [wordWait] gana sobre una letra por línea.
    final withWords = Completer<Lyrics?>();
    final racers = [for (final f in ordered) if (wordSources.contains(f.source)) f];
    var pending = racers.length;
    if (pending == 0) withWords.complete(null);
    for (final f in racers) {
      unawaited(
        ask(f)
            .then((lyrics) {
              if (lyrics != null && lyrics.hasWordTiming && syncMatches(lyrics, duration) && !withWords.isCompleted) {
                debugPrint('=== LETRAS: con palabras en ${f.source.label} ===');
                withWords.complete(lyrics);
              }
            })
            .catchError((Object error) => debugPrint('=== LETRAS: ${f.source.label} no respondió (${error.runtimeType}) ==='))
            .whenComplete(() {
              if (--pending == 0 && !withWords.isCompleted) withWords.complete(null);
            }),
      );
    }
    final wordResult = withWords.future.timeout(wordWait, onTimeout: () => null);

    for (final fetcher in ordered) {
      try {
        final lyrics = await ask(fetcher);
        answered++;
        if (lyrics != null && !lyrics.isEmpty) {
          if (!syncMatches(lyrics, duration)) {
            debugPrint('=== LETRAS: la de ${fetcher.source.label} no encaja con la canción; se prueba otra ===');
            mismatched ??= lyrics.unsynced;
            continue;
          }
          if (!lyrics.hasWordTiming) {
            final words = await wordResult;
            if (words != null) return words;
          }
          debugPrint('=== LETRAS: encontrada en ${fetcher.source.label} ===');
          return lyrics;
        }
      } on LyricsUnavailableException catch (error) {
        failures.add(error.reason);
      } catch (error) {
        debugPrint('=== LETRAS: ${fetcher.source.label} falló: $error ===');
        answered++;
      }
    }
    if (mismatched != null) {
      debugPrint('=== LETRAS: ninguna sincronizada encaja; se muestra sin sincronizar ===');
      return mismatched;
    }
    // Ninguna respondió: probablemente sin conexión. No se guarda "no hay".
    if (answered == 0 && failures.isNotEmpty) {
      throw LyricsUnavailableException(failures.length == 1 ? failures.first : tx.sinConexion2);
    }
    return Lyrics.none;
  }

  /// Pregunta a TODAS las fuentes a la vez (⋯ → Fuente) y avisa cada respuesta apenas llega:
  /// cuáles tienen esta letra y si está sincronizada. Las apagadas se informan sin preguntarles.
  Stream<LyricsProbe> probe(LyricsRequest request, {Set<LyricsSource> disabled = const {}}) {
    final controller = StreamController<LyricsProbe>();
    var pending = 0;
    for (final fetcher in _fetchers) {
      if (disabled.contains(fetcher.source)) {
        controller.add(LyricsProbe(fetcher.source, LyricsProbeState.off));
        continue;
      }
      pending++;
      () async {
        LyricsProbe result;
        try {
          final lyrics = await fetcher.fetch(request);
          result = lyrics == null || lyrics.isEmpty
              ? LyricsProbe(fetcher.source, LyricsProbeState.none)
              : LyricsProbe(fetcher.source, lyrics.isSynced ? LyricsProbeState.synced : LyricsProbeState.plain, lyrics);
        } catch (error) {
          debugPrint('=== LETRAS: ${fetcher.source.label} no respondió al comparar (${error.runtimeType}) ===');
          result = LyricsProbe(fetcher.source, LyricsProbeState.failed);
        }
        if (!controller.isClosed) controller.add(result);
        if (--pending == 0) await controller.close();
      }();
    }
    if (pending == 0) controller.close();
    return controller.stream;
  }

  /// El usuario eligió [lyrics] para la canción [id] (⋯ → Fuente): se guarda y se usa siempre.
  Future<void> choose(String id, Lyrics lyrics) async {
    debugPrint('=== LETRAS: elegida a mano ${lyrics.source?.label} ===');
    await _save(await _fileFor(id), lyrics, chosen: true);
  }

  /// Importar un `.lrc` (o texto) para la canción [id].
  Future<Lyrics> importText(String id, String text) async {
    final lyrics = lyricsFromText(text, LyricsSource.imported);
    if (lyrics == null) throw FormatException(tx.elArchivoNoTieneUnaLetra);
    // La importó el usuario: se respeta aunque no encaje con la duración.
    await _save(await _fileFor(id), lyrics, chosen: true);
    return lyrics;
  }

  /// Desfase guardado de la canción [id] (positivo = la letra va antes).
  Future<Duration> offset(String id) async {
    final cached = await (await _fileFor(id)).read();
    final ms = cached is Map ? cached['offsetMs'] : null;
    return Duration(milliseconds: ms is int ? ms : 0);
  }

  Future<void> setOffset(String id, Duration offset) async {
    final file = await _fileFor(id);
    final cached = await file.read();
    if (cached is! Map<String, dynamic>) return;
    await file.write({...cached, 'offsetMs': offset.inMilliseconds});
  }

  /// Al guardar una letra nueva el desfase vuelve a 0.
  /// [chosen]: la eligió el usuario (⋯ → Fuente): se respeta aunque no encaje con la duración.
  Future<void> _save(JsonFile file, Lyrics lyrics, {bool chosen = false}) => file.write({
    'savedAt': _clock().millisecondsSinceEpoch,
    'lyrics': lyrics.toJson(),
    if (chosen) 'chosen': true,
  });
}

/// El .lrc junto al archivo de música ("Canción.mp3" → "Canción.lrc", también ".LRC"), o null.
Future<Lyrics?> readSidecarLrc(String audioPath) async {
  try {
    final base = p.withoutExtension(audioPath);
    for (final ext in const ['.lrc', '.LRC', '.Lrc']) {
      final file = File('$base$ext');
      if (!await file.exists()) continue;
      final text = (await file.readAsString()).trim();
      if (text.isEmpty) return null;
      final synced = parseLrc(text);
      debugPrint('=== LETRAS: .lrc junto al archivo (${synced.isNotEmpty ? 'sincronizada' : 'texto'}) ===');
      return synced.isNotEmpty
          ? Lyrics(synced: synced, source: LyricsSource.embedded)
          : Lyrics(plain: text, source: LyricsSource.embedded);
    }
  } catch (error) {
    debugPrint('=== LETRAS: no se pudo leer el .lrc junto al archivo: ${error.runtimeType} ===');
  }
  return null;
}

/// Letra guardada en las etiquetas del archivo (LRC o texto), o null.
Lyrics? readEmbeddedLyrics(String path) {
  try {
    final text = readMetadata(File(path)).lyrics?.trim();
    if (text == null || text.isEmpty) return null;
    final synced = parseLrc(text);
    return synced.isNotEmpty
        ? Lyrics(synced: synced, source: LyricsSource.embedded)
        : Lyrics(plain: text, source: LyricsSource.embedded);
  } catch (error) {
    debugPrint('=== LETRAS: sin letra incluida en el archivo: ${error.runtimeType} ===');
    return null;
  }
}
