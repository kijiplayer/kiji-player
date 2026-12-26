import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Un tono estéreo inventado (220 Hz, igual en los dos oídos), en WAV de 16 bits.
File writeTone(String path, {required int seconds, int rate = 44100, double hz = 220, int peak = 8000}) {
  final samples = rate * seconds;
  final data = ByteData(44 + samples * 4);
  void text(int at, String s) => s.codeUnits.asMap().forEach((i, c) => data.setUint8(at + i, c));
  text(0, 'RIFF');
  text(8, 'WAVEfmt ');
  text(36, 'data');
  data
    ..setUint32(4, 36 + samples * 4, Endian.little)
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 2, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 4, Endian.little)
    ..setUint16(32, 4, Endian.little)
    ..setUint16(34, 16, Endian.little)
    ..setUint32(40, samples * 4, Endian.little);
  for (var i = 0; i < samples; i++) {
    final v = (math.sin(2 * math.pi * hz * i / rate) * peak).round();
    data
      ..setInt16(44 + i * 4, v, Endian.little)
      ..setInt16(46 + i * 4, v, Endian.little);
  }
  return File(path)..writeAsBytesSync(data.buffer.asUint8List());
}
