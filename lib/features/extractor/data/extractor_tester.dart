import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../yt_music/data/yt_clients.dart';
import '../../yt_music/data/ytm_client.dart';
import '../domain/resolved_stream.dart';
import 'engines.dart';
import 'path_health.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Canciones de CONTROL: normales, públicas y disponibles en todo el mundo. Las
/// pruebas nunca usan el historial ni nada del usuario.
const controlVideos = <(String id, String name)>[
  ('BSTsnWoslP4', 'Bohemian Rhapsody · Queen'), // l10n-ignore
  ('8Xv_Hg8o1fw', 'Clocks · Coldplay'), // l10n-ignore
  ('BycLmWI97Nc', 'La Bamba · Ritchie Valens'), // l10n-ignore
];

/// Formas del motor A que se prueban una por una (las automáticas de InnerTubeX que sirven sin
/// cuenta; las demás las usa solo si hacen falta).
/// WEB_EMBEDDED_PLAYER se retiró también del motor A (YouTube responde "This video is unavailable").
const engineAForms = ['VISIONOS_0_1', 'VISIONOS', 'WEB_REMIX', 'TVHTML5_SIMPLY'];

/// Formas retiradas del motor A: no se usan ni se muestran (un registro viejo no cuenta).
const retiredEngineAForms = {'WEB_EMBEDDED_PLAYER'};

/// Si un camino del motor A ("A/FORMA" o "A/FORMA__variante") se muestra en la Salud.
bool engineAPathShown(String path) =>
    path.startsWith('A/') && !retiredEngineAForms.contains(path.substring(2).split('__').first);

/// Resultado de probar un camino con una canción de control.
/// Las listas HLS solo se reproducen en Android, iOS y macOS (en la PC todavía no).
bool get hlsPlaysHere => !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

/// Formas del motor B que se prueban y se muestran en este dispositivo: ni las retiradas ni,
/// en la PC, las HLS (nunca se usan ahí: contarlas como "no funciona" confundía).
bool formUsableHere(YtPlayerClient c, {bool? hls}) => !c.isRetired && (!c.useHls || (hls ?? hlsPlaysHere));

class PathTestResult {
  const PathTestResult(this.path, {required this.ok, this.reason, this.elapsed = Duration.zero, this.control});

  final String path;
  final bool ok;
  final String? reason;
  final Duration elapsed;
  final String? control;
}

/// Prueba cada camino con una canción de control y la prueba del ÚLTIMO byte (así se detectan
/// las formas que cortan en 1 MiB, como hace `validateStatus` en Echo).
class ExtractorTester {
  ExtractorTester({
    required this.client,
    InnerTubeXEngine? engineA,
    PathHealth? health,
    Dio? dio,
    DateTime Function()? now,
  }) : engineA = engineA ?? InnerTubeXEngine(),
       health = health ?? PathHealth.instance,
       _dio =
           dio ??
           Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 20))),
       _now = now ?? DateTime.now;

  final YtMusicClient client;
  final InnerTubeXEngine engineA;
  final PathHealth health;
  final Dio _dio;
  final DateTime Function() _now;

  /// Una canción de control por forma, rotando cada día.
  (String, String) controlFor(int index) => controlVideos[(index + _now().day) % controlVideos.length];

  /// null si el último byte llegó; si no, el motivo.
  Future<String?> lastByteCheck(ResolvedStream stream) async {
    try {
      if (stream.isHls) {
        final r = await _dio.get<String>(
          stream.url,
          options: Options(headers: stream.headers, validateStatus: (_) => true),
        );
        return r.statusCode == 200 ? null : tx.laListaHlsNoRespondeHttp(r.statusCode);
      }
      var length = stream.contentLength;
      if (length == null || length <= 0) {
        final first = await _get(stream, 'bytes=0-0');
        length = int.tryParse((first.headers.value('content-range') ?? '').split('/').last);
        if (length == null) return tx.youtubeNoDijoElTamanoDel(first.statusCode);
      }
      final last = await _get(stream, 'bytes=${length - 1}-${length - 1}');
      final status = last.statusCode ?? 0;
      if ((status == 206 || status == 200) && (last.data?.isNotEmpty ?? false)) return null;
      return status == 403 ? tx.cortaAntesDelFinal : tx.elUltimoByteNoLlegoHttp(status);
    } catch (error) {
      return tx.noSePudoPedirElUltimo(error.runtimeType);
    }
  }

  Future<Response<List<int>>> _get(ResolvedStream s, String range) => _dio.get<List<int>>(
    s.url,
    options: Options(
      responseType: ResponseType.bytes,
      headers: {...s.headers, 'Range': range},
      validateStatus: (_) => true,
    ),
  );

  /// Prueba todos los caminos (A en Android, B siempre) y lo anota en la Salud.
  Future<List<PathTestResult>> runAll({void Function(PathTestResult)? onResult}) async {
    final results = <PathTestResult>[];
    void add(PathTestResult r) {
      results.add(r);
      // Con una canción de control cualquier falla es de la forma (la canción sí se puede escuchar).
      r.ok ? health.recordSuccess(r.path) : health.recordFormFailure(r.path, r.reason ?? tx.falloLaPrueba);
      onResult?.call(r);
    }

    var i = 0;
    if (engineA.isSupported) {
      for (final form in engineAForms) {
        final (videoId, name) = controlFor(i++);
        final watch = Stopwatch()..start();
        final result = await engineA.resolveWith(videoId, only: form);
        final stream = result.stream;
        if (stream == null) {
          final f = result.failures.isEmpty ? null : result.failures.first.$2;
          add(
            PathTestResult(
              'A/$form',
              ok: false,
              reason: f?.message ?? tx.sinAudio,
              elapsed: watch.elapsed,
              control: name,
            ),
          );
          continue;
        }
        final problem = await lastByteCheck(stream);
        add(PathTestResult('A/$form', ok: problem == null, reason: problem, elapsed: watch.elapsed, control: name));
      }
    }
    // En la PC el reproductor no abre listas HLS: esas formas no aplican (no son una falla).
    for (final c in ytPlayerClients) {
      if (!formUsableHere(c)) continue;
      final (videoId, name) = controlFor(i++);
      final attempt = await client.tryClient(videoId, c);
      // tryClient ya pide el final del archivo (y el último segmento en HLS).
      add(
        PathTestResult(
          'B/${c.label}',
          ok: attempt.ok,
          reason: attempt.ok ? null : (attempt.offline ? tx.sinConexion : attempt.reason),
          elapsed: attempt.elapsed,
          control: name,
        ),
      );
    }
    health.markTested();
    debugPrint(
      '=== SALUD: prueba completa, ${results.where((r) => r.ok).length} de ${results.length} caminos andan ===',
    );
    return results;
  }
}

/// Resumen en palabras simples para arriba de la Salud del Extractor.
String healthSummary(List<PathTestResult> results) {
  final ok = results.where((r) => r.ok).length;
  if (results.isEmpty) return tx.todaviaNoSeProbo;
  if (ok == 0) return tx.cancionesNormalesNingunaFormaFuncionaAho;
  return tx.cancionesNormalesFormas(ok);
}

/// El problema de contenido nunca baja el contador de formas.
String get ageSummary => tx.conRestriccionDeEdadNecesitanCuenta;

/// YouTube pide "confirmar que no eres un bot": bloquea esa IP (pasa con los servidores de
/// GitHub), no es que la forma se haya roto.
bool isBotCheck(String reason) =>
    RegExp(r'not a bot|no eres un bot|confirm you.re not|confirmar que no', caseSensitive: false).hasMatch(reason);

/// Resultado de la prueba en vivo (`test_live/`, la Action diaria y `tool/extractor_pc.dart`):
/// "ok" si anda, "aviso" si el audio anda y solo falla la búsqueda (YouTube la frena un rato en una IP
/// que buscó mucho: no es que "no dé el audio"), "bloqueo" si la búsqueda anda y el audio falla solo por
/// el pedido de "no eres un bot" (no se puede saber desde ahí si Kiji anda), y "falla" en cualquier otro caso.
String liveCheckResult({
  required bool searchOk,
  required int songsOk,
  required int songs,
  required List<String> failures,
}) {
  if (songsOk >= songs - 1) return searchOk ? 'ok' : 'aviso';
  if (searchOk && failures.isNotEmpty && failures.every(isBotCheck)) return 'bloqueo';
  return 'falla';
}
