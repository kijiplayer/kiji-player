// Calidad y Rayos X (1.0): cabeceras de archivos y espectrograma con señales inventadas.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/audio_quality/data/audio_quality_source.dart';
import 'package:kiji_player/features/audio_quality/domain/audio_quality.dart';
import 'package:kiji_player/features/audio_quality/domain/xray.dart';

/// Cabecera FLAC mínima: «fLaC» + STREAMINFO.
Uint8List _flac({required int rate, required int bits, required int channels, required int samples}) {
  final b = Uint8List(42);
  b.setAll(0, 'fLaC'.codeUnits);
  b[4] = 0x80; // último bloque, tipo 0 (STREAMINFO)
  b[7] = 34;
  const s = 8 + 10;
  b[s] = (rate >> 12) & 0xFF;
  b[s + 1] = (rate >> 4) & 0xFF;
  b[s + 2] = ((rate & 0x0F) << 4) | (((channels - 1) & 0x07) << 1) | (((bits - 1) >> 4) & 0x01);
  b[s + 3] = (((bits - 1) & 0x0F) << 4) | ((samples >> 32) & 0x0F);
  b[s + 4] = (samples >> 24) & 0xFF;
  b[s + 5] = (samples >> 16) & 0xFF;
  b[s + 6] = (samples >> 8) & 0xFF;
  b[s + 7] = samples & 0xFF;
  return b;
}

Uint8List _wav({required int rate, required int bits, required int channels, required int dataBytes}) {
  final d = ByteData(44);
  void str(int o, String s) => s.codeUnits.asMap().forEach((i, c) => d.setUint8(o + i, c));
  str(0, 'RIFF');
  d.setUint32(4, 36 + dataBytes, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  d
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, channels, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * channels * bits ~/ 8, Endian.little)
    ..setUint16(32, channels * bits ~/ 8, Endian.little)
    ..setUint16(34, bits, Endian.little);
  str(36, 'data');
  d.setUint32(40, dataBytes, Endian.little);
  return d.buffer.asUint8List();
}

/// Suma de tonos de 100 Hz a [topHz], con fases al azar (semilla fija), [seconds] s a 44,1 kHz.
Int16List _band(double topHz, {int seconds = 4}) {
  const rate = 44100;
  final random = math.Random(7);
  final freqs = [for (var f = 100.0; f <= topHz; f += 173) f];
  final phases = [for (final _ in freqs) random.nextDouble() * 2 * math.pi];
  final out = Int16List(rate * seconds);
  for (var i = 0; i < out.length; i++) {
    var v = 0.0;
    for (var k = 0; k < freqs.length; k++) {
      v += math.sin(2 * math.pi * freqs[k] * i / rate + phases[k]);
    }
    out[i] = (v / math.sqrt(freqs.length) * 3000).round().clamp(-32768, 32767);
  }
  return out;
}

void main() {
  group('Cabeceras', () {
    test('FLAC de 24 bits a 44,1 kHz', () {
      final q = probeAudioBytes(_flac(rate: 44100, bits: 24, channels: 2, samples: 44100 * 180), 30 * 1024 * 1024)!;
      expect(q.codec, 'FLAC');
      expect(q.lossless, isTrue);
      expect(q.bitDepth, 24);
      expect(q.sampleRate, 44100);
      expect(q.channels, 2);
      expect(q.durationMs, 180000);
      expect(q.label, anyOf('24-bit / 44,1 kHz', '24-bit / 44.1 kHz'));
      expect(q.hiRes, isTrue);
    });

    test('WAV de CD', () {
      final q = probeAudioBytes(_wav(rate: 44100, bits: 16, channels: 2, dataBytes: 44100 * 4 * 10), 44100 * 40)!;
      expect(q.codec, 'WAV');
      expect(q.bitDepth, 16);
      expect(q.kbps, 1411);
      expect(q.durationMs, 10000);
      expect(q.hiRes, isFalse);
    });

    test('MP3 de 320 kbps (con ID3)', () {
      final head = Uint8List(64);
      head.setAll(0, 'ID3'.codeUnits);
      head[3] = 4; // versión; tamaño de la etiqueta = 10 (syncsafe)
      head[9] = 10;
      // Cuadro: MPEG1, Layer III, 320 kbps (14), 44,1 kHz (0), estéreo.
      head.setAll(20, [0xFF, 0xFB, 0xE0, 0x00]);
      final q = probeAudioBytes(head, 8 * 1024 * 1024)!;
      expect(q.codec, 'MP3');
      expect(q.kbps, 320);
      expect(q.sampleRate, 44100);
      expect(q.label, 'MP3 320 kbps');
    });

    test('Opus en Ogg: kbps por tamaño y duración', () {
      final head = Uint8List(80);
      head.setAll(0, 'OggS'.codeUnits);
      head.setAll(28, 'OpusHead'.codeUnits);
      head[37] = 2;
      final q = probeAudioBytes(head, 160 * 1000 * 60 ~/ 8, durationMs: 60000)!;
      expect(q.codec, 'Opus');
      expect(q.kbps, 160);
      expect(q.label, 'Opus 160 kbps');
    });

    test('YouTube: del mime', () {
      expect(AudioQuality.fromYouTube(mime: 'audio/webm; codecs="opus"', kbps: 133)!.label, 'Opus 133 kbps');
      expect(AudioQuality.fromYouTube(mime: 'audio/mp4; codecs="mp4a.40.2"', kbps: 128)!.label, 'AAC 128 kbps');
    });

    test('lo que no es audio: null', () {
      expect(probeAudioBytes(Uint8List.fromList(List.filled(100, 7)), 100), isNull);
    });
  });

  group('Rayos X', () {
    test('sin pérdida con agudos hasta arriba: genuino', () {
      final xray = computeXRay((_band(21500), 44100));
      expect(xray.cutoffHz, greaterThan(20500));
      expect(xrayVerdict(xray, lossless: true), XRayVerdict.genuine);
    });

    test('sin pérdida pero cortado en 16 kHz (como un MP3): probablemente falso', () {
      final xray = computeXRay((_band(16000), 44100));
      expect(xray.cutoffHz, inInclusiveRange(15500, 17000));
      expect(xrayVerdict(xray, lossless: true), XRayVerdict.likelyLossySource);
    });

    test('un archivo con pérdida no se acusa', () {
      final xray = computeXRay((_band(16000), 44100));
      expect(xrayVerdict(xray, lossless: false), XRayVerdict.lossyFile);
    });

    test('la imagen tiene el tamaño del espectrograma', () {
      final xray = computeXRay((_band(8000, seconds: 2), 44100));
      expect(xray.pixels.length, xray.columns * xray.rows);
      expect(xray.rows, xrayRows);
    });

    test('WAV de mpv a muestras', () {
      final header = _wav(rate: 48000, bits: 16, channels: 1, dataBytes: 8);
      final bytes = Uint8List.fromList([...header, 1, 0, 2, 0, 0xFF, 0xFF, 0, 0x80]);
      final (samples, rate) = wavToPcm(bytes)!;
      expect(rate, 48000);
      expect(samples, [1, 2, -1, -32768]);
    });

    test('WAV estéreo fuerte: la mezcla a mono promedia y no recorta', () {
      final header = _wav(rate: 44100, bits: 16, channels: 2, dataBytes: 8);
      final bytes = Uint8List.fromList([...header, 0x30, 0x75, 0x30, 0x75, 0xD0, 0x8A, 0x30, 0x75]);
      final (samples, _) = wavToPcm(bytes)!;
      expect(samples, [30000, 0]);
    });
  });
}
