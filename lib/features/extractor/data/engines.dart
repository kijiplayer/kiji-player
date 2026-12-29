import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../yt_music/data/ytm_client.dart';
import '../domain/extraction_failure.dart';
import '../domain/resolved_stream.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Un motor de extracción: todos dan el mismo [ResolvedStream] o fallas clasificadas.
abstract class ExtractionEngine {
  EngineId get id;

  /// Si funciona en esta plataforma.
  bool get isSupported;

  /// Si no contestó en este tiempo, el motor siguiente empieza a buscar también y gana el primero. null: se lo espera.
  Duration? get patience => null;

  /// Tope: pasado este tiempo se sigue sin él. Un motor trabado nunca deja la música cargando para siempre.
  Duration get limit => const Duration(seconds: 90);

  /// [skip]: formas que ya fallaron con esta canción. [order]: orden preferido de las formas.
  Future<EngineResult> resolve(
    String videoId, {
    bool lowQuality = false,
    Set<String> skip = const {},
    List<String>? order,
  });

  /// YouTube rechazó esta URL a mitad de la canción.
  Future<void> refused(ResolvedStream stream) async {}

  /// Pagar los costos en frío antes de la primera canción.
  Future<void> prewarm() async {}
}

/// Motor A: InnerTubeX en el lado Android, por el canal `kiji/innertubex`.
class InnerTubeXEngine extends ExtractionEngine {
  InnerTubeXEngine({MethodChannel? channel}) : _channel = channel ?? const MethodChannel('kiji/innertubex');

  final MethodChannel _channel;

  @override
  EngineId get id => EngineId.a;

  @override
  bool get isSupported => !kIsWeb && Platform.isAndroid;

  // Sano tarda menos de 2 s. A veces se atasca por dentro varios minutos (medido el 26/12: más de 3).
  @override
  Duration get patience => const Duration(seconds: 5);

  @override
  Duration get limit => const Duration(seconds: 25);

  @override
  Future<EngineResult> resolve(
    String videoId, {
    bool lowQuality = false,
    Set<String> skip = const {},
    List<String>? order,
  }) => resolveWith(videoId, lowQuality: lowQuality, skip: skip);

  /// Con [only], prueba una sola forma de InnerTubeX (para la Salud del Extractor).
  Future<EngineResult> resolveWith(
    String videoId, {
    bool lowQuality = false,
    Set<String> skip = const {},
    String? only,
  }) async {
    if (!isSupported) return const EngineResult.failed([]);
    try {
      final map = await _channel.invokeMapMethod<String, Object?>('extract', {
        'videoId': videoId,
        'quality': lowQuality ? 'low' : 'auto',
        'skip': skip.toList(),
        'only': ?only,
      });
      return innerTubeXResult(videoId, map);
    } on PlatformException catch (error) {
      debugPrint('=== MOTOR A: el canal falló: ${error.code} ${error.message} ===');
      return EngineResult.failed([('AUTO', ExtractionFailure(FailureScope.form, tx.elMotorAFallo(error.message)))]);
    } on MissingPluginException {
      return const EngineResult.failed([]);
    }
  }

  @override
  Future<void> refused(ResolvedStream stream) async {
    try {
      await _channel.invokeMethod<void>('onRefused', {'url': stream.url});
    } on PlatformException catch (error) {
      debugPrint('=== MOTOR A: no se pudo avisar el rechazo: ${error.code} ===');
    }
  }

  @override
  Future<void> prewarm() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('prewarm');
    } on PlatformException catch (error) {
      debugPrint('=== MOTOR A: no se pudo precalentar: ${error.message ?? error.code} ===');
    } on MissingPluginException {
      debugPrint('=== MOTOR A: sin canal todavía; no se precalienta ===');
    }
  }
}

/// Convierte la respuesta del canal (ver `InnerTubeXEngine.kt`) en un [EngineResult].
@visibleForTesting
EngineResult innerTubeXResult(String videoId, Map<String, Object?>? map) {
  if (map == null) return EngineResult.failed([('AUTO', ExtractionFailure(FailureScope.form, tx.elMotorANoRespondio))]);
  final error = map['error'] as String?;
  if (error != null) {
    final reason = '${map['reason'] ?? ''}';
    final failure = switch (reason) {
      'age_restricted' => ExtractionFailure(
        FailureScope.content,
        tx.tieneRestriccionDeEdad,
        problem: ContentProblem.ageRestricted,
        confirmed: true,
      ),
      'unavailable' => ExtractionFailure(
        FailureScope.content,
        tx.youtubeDiceQueNoEstaDisponible,
        problem: ContentProblem.unavailable,
        confirmed: true,
      ),
      'explicit_unsupported' || 'no_music_video' => ExtractionFailure(
        FailureScope.content,
        tx.innertubexNoLaReproduce(reason),
        problem: ContentProblem.unavailable,
      ),
      'network' => ExtractionFailure(FailureScope.network, tx.sinConexion),
      _ => ExtractionFailure(FailureScope.form, tx.motorA(map['message'] ?? reason)),
    };
    return EngineResult.failed([('AUTO', failure)]);
  }
  final url = map['url'] as String?;
  if (url == null) return EngineResult.failed([('AUTO', ExtractionFailure(FailureScope.form, tx.elMotorANoDioUrl))]);
  final expires = map['expiresAtMs'] as int?;
  return EngineResult.ok(
    ResolvedStream(
      videoId: videoId,
      url: url,
      engine: EngineId.a,
      form: '${map['profileId'] ?? map['client'] ?? 'AUTO'}',
      headers: {for (final e in ((map['headers'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}'},
      mime: map['mime'] as String?,
      kbps: map['kbps'] as int?,
      sampleRate: map['sampleRate'] as int?,
      loudnessDb: (map['loudnessDb'] as num?)?.toDouble(),
      expiresAt: expires == null ? null : DateTime.fromMillisecondsSinceEpoch(expires),
      contentLength: (map['contentLength'] as num?)?.toInt(),
      chunkSize: (map['chunkSize'] as num?)?.toInt(),
      isHls: map['isHls'] == true,
    ),
  );
}

/// Motor B: el extractor propio de Kiji (todas las plataformas).
class KijiEngine extends ExtractionEngine {
  KijiEngine(this.client);

  final YtMusicClient client;

  @override
  EngineId get id => EngineId.b;

  @override
  bool get isSupported => true;

  @override
  Future<EngineResult> resolve(
    String videoId, {
    bool lowQuality = false,
    Set<String> skip = const {},
    List<String>? order,
  }) async {
    final attempts = <StreamAttempt>[];
    final stream = await client.resolveStream(
      videoId,
      skipClients: skip,
      lowQuality: lowQuality,
      attempts: attempts,
      order: order,
      isContentProblem: (reason) => classifyFailure(reason).isContent,
    );
    if (stream != null) {
      return EngineResult.ok(
        ResolvedStream(
          videoId: videoId,
          url: stream.url,
          engine: EngineId.b,
          form: stream.client,
          headers: {'User-Agent': stream.userAgent},
          contentLength: stream.contentLength,
          isHls: stream.isHls,
          mime: stream.quality.mime,
          kbps: stream.quality.kbps,
          sampleRate: stream.quality.sampleRate,
          loudnessDb: stream.quality.loudnessDb,
        ),
      );
    }
    return EngineResult.failed([
      for (final a in attempts)
        if (!a.ok)
          (
            a.client,
            a.offline ? ExtractionFailure(FailureScope.network, tx.sinConexion) : classifyFailure(a.reason ?? ''),
          ),
    ]);
  }
}
