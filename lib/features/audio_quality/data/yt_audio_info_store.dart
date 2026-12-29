import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../extractor/domain/resolved_stream.dart';
import '../../yt_music/data/ytm_client.dart' show AudioFormatInfo;

/// Lo que YouTube dijo del audio de cada canción (formato, kbps, frecuencia y volumen), guardado en el
/// dispositivo (`<soporte>/yt_audio_info.json`). Así, cuando la canción vuelve a sonar desde la caché o la
/// descarga, «Volumen parejo» y la etiqueta de calidad siguen sabiéndolo sin pedir nada. Nada sale del
/// dispositivo: son datos de la canción, no de quien escucha.
class YtAudioInfoStore {
  YtAudioInfoStore({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationSupportDirectory;

  static final instance = YtAudioInfoStore();

  /// Las últimas que se guardan (las más viejas se olvidan).
  static const maxEntries = 3000;

  final Future<Directory> Function() _directory;
  Map<String, AudioFormatInfo>? _cache;
  Future<void>? _loading;
  Timer? _saveTimer;

  Future<File> _file() async => File(p.join((await _directory()).path, 'yt_audio_info.json'));

  Future<void> _load() => _loading ??= () async {
    final map = <String, AudioFormatInfo>{};
    try {
      final file = await _file();
      if (await file.exists()) {
        final json = jsonDecode(await file.readAsString());
        if (json is Map) {
          for (final entry in json.entries) {
            final v = entry.value;
            if (v is! Map) continue;
            map['${entry.key}'] = AudioFormatInfo(
              mime: v['mime'] as String?,
              kbps: (v['kbps'] as num?)?.toInt(),
              sampleRate: (v['rate'] as num?)?.toInt(),
              loudnessDb: (v['db'] as num?)?.toDouble(),
            );
          }
        }
      }
    } catch (error) {
      debugPrint('=== CALIDAD: no se pudo leer yt_audio_info.json (${error.runtimeType}) ===');
    }
    _cache = map;
  }();

  /// Lo guardado de [videoId], o null.
  Future<AudioFormatInfo?> get(String videoId) async {
    await _load();
    return _cache![videoId];
  }

  /// Lo guardado, sin esperar (null si todavía no se leyó el archivo).
  AudioFormatInfo? peek(String videoId) => _cache?[videoId];

  /// Lo que dijo YouTube al dar este audio.
  Future<void> rememberStream(String videoId, ResolvedStream stream) => remember(
    videoId,
    AudioFormatInfo(
      mime: stream.mime,
      kbps: stream.kbps,
      sampleRate: stream.sampleRate,
      loudnessDb: stream.loudnessDb,
    ),
  );

  Future<void> remember(String videoId, AudioFormatInfo info) async {
    if (info.mime == null && info.loudnessDb == null) return;
    await _load();
    final map = _cache!;
    final old = map.remove(videoId);
    // HLS no trae el formato: se conserva el que ya se sabía.
    map[videoId] = AudioFormatInfo(
      mime: info.mime ?? old?.mime,
      kbps: info.kbps ?? old?.kbps,
      sampleRate: info.sampleRate ?? old?.sampleRate,
      loudnessDb: info.loudnessDb ?? old?.loudnessDb,
    );
    while (map.length > maxEntries) {
      map.remove(map.keys.first);
    }
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), () => unawaited(_save()));
  }

  Future<void> _save() async {
    final map = _cache;
    if (map == null) return;
    try {
      final file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          for (final e in map.entries)
            e.key: {
              if (e.value.mime != null) 'mime': e.value.mime,
              if (e.value.kbps != null) 'kbps': e.value.kbps,
              if (e.value.sampleRate != null) 'rate': e.value.sampleRate,
              if (e.value.loudnessDb != null) 'db': e.value.loudnessDb,
            },
        }),
        flush: true,
      );
    } catch (error) {
      debugPrint('=== CALIDAD: no se pudo guardar yt_audio_info.json (${error.runtimeType}) ===');
    }
  }

  /// Guarda ya lo pendiente (al cerrar en la PC).
  Future<void> flush() async {
    if (_saveTimer?.isActive != true) return;
    _saveTimer!.cancel();
    await _save();
  }
}
