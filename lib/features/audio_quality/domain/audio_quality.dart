// l10n-ignore-file: unidades y nombres de formatos (iguales en todos los idiomas) y marcas de las cabeceras.
import 'dart:typed_data';

import 'package:kiji_player/l10n/l10n.dart';

/// Calidad del audio de una canción (1.0): para la etiqueta («24-bit / 44,1 kHz», «Opus 160 kbps») y la
/// ficha de la pista. Todo se calcula en el dispositivo: la cabecera del archivo o lo que YouTube ya dijo.
class AudioQuality {
  const AudioQuality({
    required this.codec,
    this.lossless = false,
    this.bitDepth,
    this.sampleRate,
    this.kbps,
    this.channels,
    this.durationMs,
  });

  /// «FLAC», «WAV», «MP3», «AAC», «Opus», «Vorbis», «ALAC».
  final String codec;
  final bool lossless;
  final int? bitDepth;
  final int? sampleRate;
  final int? kbps;
  final int? channels;
  final int? durationMs;

  /// La etiqueta corta: sin pérdida, bits y frecuencia; con pérdida, códec y kbps.
  String get label {
    if (lossless && bitDepth != null && sampleRate != null) return '$bitDepth-bit / ${formatKhz(sampleRate!)}';
    if (lossless) return codec;
    return kbps == null ? codec : '$codec $kbps kbps';
  }

  /// Más que CD (24 bits o más de 48 kHz).
  bool get hiRes => lossless && ((bitDepth ?? 0) > 16 || (sampleRate ?? 0) > 48000);

  /// «44,1 kHz», «48 kHz», «96 kHz».
  static String formatKhz(int hz) {
    final khz = hz / 1000;
    final text = khz == khz.roundToDouble() ? '${khz.round()}' : khz.toStringAsFixed(1);
    return '${tx.localeName.startsWith('es') ? text.replaceAll('.', ',') : text} kHz';
  }

  /// Lo que dijo YouTube del formato elegido (``audio/webm; codecs="opus"``).
  static AudioQuality? fromYouTube({String? mime, int? kbps, int? sampleRate}) {
    if (mime == null) return null;
    return AudioQuality(codec: codecFromMime(mime), kbps: kbps, sampleRate: sampleRate, channels: 2);
  }

  static String codecFromMime(String mime) {
    final m = mime.toLowerCase();
    if (m.contains('opus')) return 'Opus';
    if (m.contains('vorbis')) return 'Vorbis';
    if (m.contains('mp4a') || m.contains('aac') || m.contains('mp4')) return 'AAC';
    if (m.contains('flac')) return 'FLAC';
    if (m.contains('mpeg') || m.contains('mp3')) return 'MP3';
    return mime.split(';').first.split('/').last.toUpperCase();
  }
}

/// La calidad de un archivo por su cabecera ([head]: los primeros bytes, 256 KB alcanzan) y su tamaño.
/// [durationMs] sirve para calcular los kbps cuando la cabecera no los dice. null si no se reconoce.
AudioQuality? probeAudioBytes(Uint8List head, int fileSize, {int? durationMs}) {
  if (head.length < 12) return null;
  final data = ByteData.sublistView(head);
  String ascii(int at, int length) =>
      at + length > head.length ? '' : String.fromCharCodes(head.sublist(at, at + length));
  int? average(int bytes) => durationMs == null || durationMs <= 0 ? null : (bytes * 8 / durationMs).round();

  // FLAC: «fLaC» y el bloque STREAMINFO.
  if (ascii(0, 4) == 'fLaC' && head.length >= 42) {
    final b = head.sublist(8 + 10);
    final rate = (b[0] << 12) | (b[1] << 4) | (b[2] >> 4);
    final channels = ((b[2] >> 1) & 0x07) + 1;
    final bits = (((b[2] & 0x01) << 4) | (b[3] >> 4)) + 1;
    final samples = ((b[3] & 0x0F) << 32) | (b[4] << 24) | (b[5] << 16) | (b[6] << 8) | b[7];
    final ms = rate > 0 && samples > 0 ? samples * 1000 ~/ rate : durationMs;
    return AudioQuality(
      codec: 'FLAC',
      lossless: true,
      bitDepth: bits,
      sampleRate: rate,
      channels: channels,
      durationMs: ms,
      kbps: ms == null || ms <= 0 ? null : (fileSize * 8 / ms).round(),
    );
  }

  // WAV: RIFF/WAVE y el bloque «fmt ».
  if (ascii(0, 4) == 'RIFF' && ascii(8, 4) == 'WAVE') {
    var at = 12;
    int? channels, rate, bits;
    while (at + 8 <= head.length) {
      final id = ascii(at, 4);
      final size = data.getUint32(at + 4, Endian.little);
      if (id == 'fmt ' && at + 24 <= head.length) {
        channels = data.getUint16(at + 10, Endian.little);
        rate = data.getUint32(at + 12, Endian.little);
        bits = data.getUint16(at + 22, Endian.little);
      }
      if (id == 'data') {
        final ms = rate == null || channels == null || bits == null || bits == 0
            ? durationMs
            : size * 1000 ~/ (rate * channels * (bits ~/ 8));
        return AudioQuality(
          codec: 'WAV',
          lossless: true,
          bitDepth: bits,
          sampleRate: rate,
          channels: channels,
          durationMs: ms,
          kbps: rate == null || channels == null || bits == null ? null : rate * channels * bits ~/ 1000,
        );
      }
      at += 8 + size + (size.isOdd ? 1 : 0);
    }
    return const AudioQuality(codec: 'WAV', lossless: true);
  }

  // Ogg: Opus o Vorbis.
  if (ascii(0, 4) == 'OggS') {
    final opus = _indexOf(head, 'OpusHead'.codeUnits);
    if (opus >= 0 && opus + 16 <= head.length) {
      return AudioQuality(
        codec: 'Opus',
        sampleRate: 48000,
        channels: head[opus + 9],
        kbps: average(fileSize),
        durationMs: durationMs,
      );
    }
    final vorbis = _indexOf(head, 'vorbis'.codeUnits);
    if (vorbis >= 1 && vorbis + 20 <= head.length) {
      final nominal = data.getInt32(vorbis + 16, Endian.little);
      return AudioQuality(
        codec: 'Vorbis',
        channels: head[vorbis + 10],
        sampleRate: data.getUint32(vorbis + 11, Endian.little),
        kbps: nominal > 0 ? nominal ~/ 1000 : average(fileSize),
        durationMs: durationMs,
      );
    }
  }

  // WebM / Matroska (las descargas de YouTube): Opus o Vorbis, 48 kHz.
  if (data.getUint32(0) == 0x1A45DFA3) {
    final isOpus = _indexOf(head, 'A_OPUS'.codeUnits) >= 0;
    return AudioQuality(
      codec: isOpus ? 'Opus' : 'Vorbis',
      sampleRate: isOpus ? 48000 : null,
      kbps: average(fileSize),
      durationMs: durationMs,
    );
  }

  // MP4 / M4A: AAC o ALAC.
  if (ascii(4, 4) == 'ftyp') {
    final alac = _indexOf(head, 'alac'.codeUnits);
    final mp4a = _indexOf(head, 'mp4a'.codeUnits);
    final entry = alac >= 0 ? alac : mp4a;
    int? rate, channels, bits;
    // Entrada de la muestra: 6+2 reservados, 8 de versión, canales, bits, 4 más y la frecuencia (16.16).
    if (entry >= 0 && entry + 30 <= head.length) {
      channels = data.getUint16(entry + 20);
      bits = data.getUint16(entry + 22);
      rate = data.getUint16(entry + 28);
    }
    return AudioQuality(
      codec: alac >= 0 ? 'ALAC' : 'AAC',
      lossless: alac >= 0,
      bitDepth: alac >= 0 ? bits : null,
      sampleRate: rate == 0 ? null : rate,
      channels: channels,
      kbps: average(fileSize),
      durationMs: durationMs,
    );
  }

  // MP3: después de la etiqueta ID3, el primer cuadro.
  var at = 0;
  if (ascii(0, 3) == 'ID3' && head.length > 10) {
    at = 10 + ((head[6] & 0x7F) << 21 | (head[7] & 0x7F) << 14 | (head[8] & 0x7F) << 7 | (head[9] & 0x7F));
  }
  for (var i = at; i + 4 < head.length && i < at + 65536; i++) {
    if (head[i] != 0xFF || (head[i + 1] & 0xE0) != 0xE0) continue;
    final frame = _mp3Frame(head, i);
    if (frame == null) continue;
    // Xing/Info (VBR): cantidad de cuadros → kbps promedio.
    var kbps = frame.kbps;
    var ms = durationMs;
    for (final tag in ['Xing', 'Info']) {
      final x = _indexOf(head, tag.codeUnits, from: i, to: i + 200);
      if (x < 0 || x + 12 > head.length) continue;
      if ((data.getUint32(x + 4) & 0x1) != 0) {
        final frames = data.getUint32(x + 8);
        final samplesPerFrame = frame.mpeg1 ? 1152 : 576;
        ms = frames * samplesPerFrame * 1000 ~/ frame.rate;
        if (ms > 0) kbps = ((fileSize - i) * 8 / ms).round();
      }
    }
    return AudioQuality(codec: 'MP3', sampleRate: frame.rate, channels: frame.channels, kbps: kbps, durationMs: ms);
  }
  return null;
}

({int kbps, int rate, int channels, bool mpeg1})? _mp3Frame(Uint8List b, int i) {
  final version = (b[i + 1] >> 3) & 0x03; // 3 = MPEG1, 2 = MPEG2, 0 = MPEG2.5
  final layer = (b[i + 1] >> 1) & 0x03; // 1 = Layer III
  final bitrateIndex = b[i + 2] >> 4;
  final rateIndex = (b[i + 2] >> 2) & 0x03;
  if (version == 1 || layer != 1 || bitrateIndex == 0 || bitrateIndex == 15 || rateIndex == 3) return null;
  const v1 = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320];
  const v2 = [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160];
  const rates = [44100, 48000, 32000];
  final mpeg1 = version == 3;
  final rate = rates[rateIndex] ~/ (mpeg1 ? 1 : (version == 2 ? 2 : 4));
  return (kbps: (mpeg1 ? v1 : v2)[bitrateIndex], rate: rate, channels: (b[i + 3] >> 6) == 3 ? 1 : 2, mpeg1: mpeg1);
}

int _indexOf(Uint8List data, List<int> pattern, {int from = 0, int? to}) {
  final end = (to ?? data.length) - pattern.length;
  outer:
  for (var i = from; i <= end && i + pattern.length <= data.length; i++) {
    for (var j = 0; j < pattern.length; j++) {
      if (data[i + j] != pattern[j]) continue outer;
    }
    return i;
  }
  return -1;
}
