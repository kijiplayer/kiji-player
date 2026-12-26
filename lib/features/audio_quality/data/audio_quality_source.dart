// l10n-ignore-file: textos técnicos (no se muestran en la interfaz).
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../models/track.dart';
import '../../../providers/downloads_provider.dart';
import '../../loudness/data/loudness_analyzer.dart' show localAudioPathFor;
import '../domain/audio_quality.dart';
import '../domain/xray.dart';
import 'yt_audio_info_store.dart';

/// Cuántos bytes del principio del archivo se leen para la cabecera.
const _headBytes = 256 * 1024;

/// Lo que hace falta de una canción para su ficha (un registro: se compara por valor).
typedef TrackKey = ({String id, String audioUrl, int durationMs, TrackSource source});

TrackKey trackKey(Track t) => (id: t.id, audioUrl: t.audioUrl, durationMs: t.durationMs, source: t.source);

/// La ficha de una canción: su calidad y de dónde sale el audio.
class TrackAudioFacts {
  const TrackAudioFacts({this.quality, this.path, this.sizeBytes, required this.origin});

  final AudioQuality? quality;

  /// El archivo en el dispositivo (música local, descarga o caché completa); null si solo suena por streaming.
  final String? path;
  final int? sizeBytes;
  final TrackAudioOrigin origin;
}

enum TrackAudioOrigin { local, download, youtube }

final trackAudioFactsProvider = FutureProvider.autoDispose.family<TrackAudioFacts, TrackKey>((ref, key) async {
  final track = Track(
    id: key.id,
    title: '',
    artist: '',
    coverColor: const Color(0xFF000000),
    audioUrl: key.audioUrl,
    source: key.source,
    durationMs: key.durationMs,
  );
  String? path;
  try {
    path = await localAudioPathFor(ref, track);
  } catch (error) {
    debugPrint('=== CALIDAD: no se pudo ubicar el archivo (${error.runtimeType}) ===');
  }
  AudioQuality? fromFile;
  int? size;
  if (path != null) {
    try {
      final file = File(path);
      size = await file.length();
      final raf = await file.open();
      try {
        final head = await raf.read(_headBytes);
        fromFile = probeAudioBytes(head, size, durationMs: key.durationMs > 0 ? key.durationMs : null);
      } finally {
        await raf.close();
      }
    } catch (error) {
      debugPrint('=== CALIDAD: no se pudo leer la cabecera (${error.runtimeType}) ===');
    }
  }
  final videoId = track.youtubeVideoId;
  if (videoId == null) {
    return TrackAudioFacts(quality: fromFile, path: path, sizeBytes: size, origin: TrackAudioOrigin.local);
  }
  // De YouTube: lo que YouTube dijo del formato manda (kbps exactos); si no se sabe, la cabecera.
  final info = await YtAudioInfoStore.instance.get(videoId);
  final fromYouTube = AudioQuality.fromYouTube(mime: info?.mime, kbps: info?.kbps, sampleRate: info?.sampleRate);
  final downloaded = await ref.read(downloadsRepositoryProvider).fileFor(videoId) != null;
  return TrackAudioFacts(
    quality: fromYouTube ?? fromFile,
    path: path,
    sizeBytes: size,
    origin: downloaded ? TrackAudioOrigin.download : TrackAudioOrigin.youtube,
  );
});

/// Un tramo decodificado del archivo (PCM mono de 16 bits y su frecuencia), para Rayos X.
abstract class PcmReader {
  Future<(Int16List, int)?> read(String path, {double start = 0.3, int seconds = 30});

  static PcmReader? forPlatform() {
    if (kIsWeb) return null;
    if (Platform.isAndroid) return _AndroidPcmReader();
    if (Platform.isWindows || Platform.isLinux) return MpvPcmReader();
    return null;
  }
}

/// Android: MediaExtractor + MediaCodec (`LoudnessAnalyzer.kt`, método `pcm`).
class _AndroidPcmReader implements PcmReader {
  static const _channel = MethodChannel('kiji/loudness');

  @override
  Future<(Int16List, int)?> read(String path, {double start = 0.3, int seconds = 30}) async {
    final bytes = await _channel.invokeMethod<Uint8List>('pcm', {'path': path, 'start': start, 'seconds': seconds});
    if (bytes == null || bytes.length < 8) return null;
    final data = ByteData.sublistView(bytes);
    final rate = data.getInt32(0, Endian.little);
    final samples = Int16List((bytes.length - 4) ~/ 2);
    for (var i = 0; i < samples.length; i++) {
      samples[i] = data.getInt16(4 + i * 2, Endian.little);
    }
    return (samples, rate);
  }
}

/// PC: libmpv vuelca el tramo a un WAV sin sonar (`ao=pcm`), a la frecuencia del archivo.
class MpvPcmReader implements PcmReader {
  MpvPcmReader({Future<Directory> Function()? tempDirectory}) : _tempDirectory = tempDirectory ?? getTemporaryDirectory;

  final Future<Directory> Function() _tempDirectory;

  @override
  Future<(Int16List, int)?> read(String path, {double start = 0.3, int seconds = 30}) async {
    final wav = File(p.join((await _tempDirectory()).path, 'kiji_rayosx_${DateTime.now().microsecondsSinceEpoch}.wav'));
    final player = mk.Player(
      configuration: const mk.PlayerConfiguration(title: 'Kiji (Rayos X)', logLevel: mk.MPVLogLevel.error),
    );
    var disposed = false;
    try {
      final mpv = player.platform as mk.NativePlayer;
      for (final (key, value) in [
        ('vid', 'no'),
        ('ao', 'pcm'),
        ('ao-pcm-file', wav.path),
        ('ao-pcm-waveheader', 'yes'),
        // Estéreo y la mezcla a mono la hace [wavToPcm] (promedio): la mezcla de mpv suma los canales y
        // recorta las canciones fuertes, y ese recorte llena los agudos (un MP3 parecía llegar a 22 kHz).
        ('audio-channels', 'stereo'),
        ('audio-format', 's16'),
        ('volume', '100'),
        ('start', '${(start * 100).round()}%'),
        ('length', '$seconds'),
        ('sub-auto', 'no'),
        ('audio-file-auto', 'no'),
        ('cover-art-auto', 'no'),
      ]) {
        await mpv.setProperty(key, value);
      }
      final done = player.stream.completed.firstWhere((completed) => completed);
      await player.open(mk.Media(Uri.file(path).toString()));
      await done.timeout(const Duration(minutes: 1));
      disposed = true;
      await player.dispose();
      return await compute(wavToPcm, await wav.readAsBytes());
    } finally {
      if (!disposed) {
        unawaited(
          player.dispose().catchError(
            (Object e) => debugPrint('=== RAYOS X: no se pudo cerrar mpv: ${e.runtimeType} ==='),
          ),
        );
      }
      if (await wav.exists()) await wav.delete();
    }
  }
}

/// WAV de 16 bits (mono) a muestras y frecuencia; busca los bloques `fmt ` y `data`.
@visibleForTesting
(Int16List, int)? wavToPcm(Uint8List bytes) {
  if (bytes.length < 44) return null;
  final data = ByteData.sublistView(bytes);
  var at = 12;
  var rate = 0;
  var channels = 1;
  while (at + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(at, at + 4));
    var size = data.getUint32(at + 4, Endian.little);
    if (id == 'fmt ') {
      channels = data.getUint16(at + 10, Endian.little);
      rate = data.getUint32(at + 12, Endian.little);
    }
    if (id == 'data') {
      // mpv no siempre llena el tamaño (escribe mientras suena): lo que haya.
      if (size == 0 || at + 8 + size > bytes.length) size = bytes.length - at - 8;
      final count = size ~/ (2 * channels);
      final samples = Int16List(count);
      for (var i = 0; i < count; i++) {
        var sum = 0;
        for (var c = 0; c < channels; c++) {
          sum += data.getInt16(at + 8 + (i * channels + c) * 2, Endian.little);
        }
        samples[i] = sum ~/ channels;
      }
      return rate == 0 ? null : (samples, rate);
    }
    at += 8 + size + (size.isOdd ? 1 : 0);
  }
  return null;
}

/// Rayos X de un archivo: lee el tramo y calcula el espectrograma en un isolate.
Future<XRay?> xrayOf(String path, {PcmReader? reader}) async {
  final pcm = await (reader ?? PcmReader.forPlatform())?.read(path);
  if (pcm == null || pcm.$1.length < xrayFftSize) return null;
  return compute(computeXRay, pcm);
}
