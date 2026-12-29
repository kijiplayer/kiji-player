import 'dart:math' as math;
import 'dart:typed_data';

/// Rayos X (1.0): espectrograma de un tramo de la canción y hasta qué frecuencia llega de verdad. Un
/// archivo sin pérdida (FLAC, WAV) hecho desde un MP3 o un AAC conserva el corte que el compresor le hizo
/// a los agudos (por ejemplo, en 16 kHz): ahí se nota. Todo se calcula en el dispositivo.
class XRay {
  const XRay({
    required this.sampleRate,
    required this.columns,
    required this.rows,
    required this.pixels,
    required this.spectrumDb,
    required this.cutoffHz,
  });

  final int sampleRate;

  /// Tamaño del espectrograma: [columns] momentos × [rows] franjas de frecuencia (abajo, las graves).
  final int columns;
  final int rows;

  /// Intensidad 0..255 por celda, fila por fila desde la más aguda (lista para dibujar).
  final Uint8List pixels;

  /// Espectro promedio del tramo, en dB, una franja por fila (de grave a agudo).
  final Float32List spectrumDb;

  /// Hasta dónde llega el sonido (Hz).
  final double cutoffHz;

  double get nyquist => sampleRate / 2;
}

/// Qué dice Rayos X de un archivo.
enum XRayVerdict {
  /// Sin pérdida y con agudos hasta arriba: parece de verdad.
  genuine,

  /// Sin pérdida, pero corta los agudos como un MP3/AAC: probablemente viene de uno.
  likelyLossySource,

  /// Archivo con pérdida (MP3, AAC, Opus): el corte es normal.
  lossyFile,

  /// No se puede asegurar (corte intermedio o música sin agudos).
  unsure,
}

/// El veredicto para un archivo [lossless] o no, con el corte de [xray].
XRayVerdict xrayVerdict(XRay xray, {required bool lossless}) {
  if (!lossless) return XRayVerdict.lossyFile;
  final top = math.min(xray.nyquist, 22050.0);
  if (xray.cutoffHz >= top * 0.9) return XRayVerdict.genuine;
  if (xray.cutoffHz <= 19500) return XRayVerdict.likelyLossySource;
  return XRayVerdict.unsure;
}

const xrayFftSize = 4096;
const xrayRows = 256;
const xrayColumns = 360;

/// El espectrograma de [samples] (PCM mono de 16 bits) a [sampleRate]. Pensado para correr en un isolate
/// (`compute(computeXRay, (samples, rate))`).
XRay computeXRay((Int16List samples, int sampleRate) input) {
  final (samples, sampleRate) = input;
  const n = xrayFftSize;
  const bins = n ~/ 2;
  final window = Float64List(n);
  for (var i = 0; i < n; i++) {
    window[i] = 0.5 - 0.5 * math.cos(2 * math.pi * i / (n - 1));
  }
  final frames = math.max(1, (samples.length - n) ~/ (n ~/ 2) + 1);
  final columns = math.min(xrayColumns, frames);
  final power = Float64List(bins);
  final grid = List.generate(columns, (_) => Float64List(xrayRows));
  final re = Float64List(n);
  final im = Float64List(n);
  // Cada franja agrupa bins: así las filas cubren de 0 a la mitad de la frecuencia de muestreo.
  const binsPerRow = bins / xrayRows;
  for (var f = 0; f < frames; f++) {
    final start = f * (n ~/ 2);
    for (var i = 0; i < n; i++) {
      final at = start + i;
      re[i] = at < samples.length ? samples[at] / 32768 * window[i] : 0;
      im[i] = 0;
    }
    _fft(re, im);
    final column = f * columns ~/ frames;
    final cells = grid[column];
    for (var k = 0; k < bins; k++) {
      final p = (re[k] * re[k] + im[k] * im[k]) / (n * n / 4);
      power[k] += p;
      final row = (k / binsPerRow).floor().clamp(0, xrayRows - 1);
      if (p > cells[row]) cells[row] = p;
    }
  }

  // Espectro promedio por franja, en dB.
  final spectrum = Float32List(xrayRows);
  for (var r = 0; r < xrayRows; r++) {
    final from = (r * binsPerRow).floor();
    final to = math.max(from + 1, ((r + 1) * binsPerRow).floor());
    var sum = 0.0;
    for (var k = from; k < to && k < bins; k++) {
      sum += power[k];
    }
    spectrum[r] = _db(sum / (to - from) / frames);
  }

  // Corte: la franja más aguda que todavía suena a menos de 70 dB del pico (las franjas de los primeros 200 Hz
  // no cuentan para el pico: ahí suele estar el golpe de los graves).
  final skip = (200 / (sampleRate / 2) * xrayRows).ceil();
  var peak = -200.0;
  for (var r = skip; r < xrayRows; r++) {
    peak = math.max(peak, spectrum[r]);
  }
  var top = 0;
  for (var r = xrayRows - 1; r >= 0; r--) {
    if (spectrum[r] >= peak - 70) {
      top = r;
      break;
    }
  }
  final cutoff = (top + 1) / xrayRows * sampleRate / 2;

  // Imagen: de −110 dB a −20 dB, fila 0 arriba (agudos).
  final pixels = Uint8List(columns * xrayRows);
  for (var c = 0; c < columns; c++) {
    for (var r = 0; r < xrayRows; r++) {
      final db = _db(grid[c][r]);
      final v = ((db + 110) / 90).clamp(0.0, 1.0);
      pixels[(xrayRows - 1 - r) * columns + c] = (v * 255).round();
    }
  }
  return XRay(
    sampleRate: sampleRate,
    columns: columns,
    rows: xrayRows,
    pixels: pixels,
    spectrumDb: spectrum,
    cutoffHz: cutoff,
  );
}

double _db(double power) => power <= 1e-14 ? -140 : 10 * math.log(power) / math.ln10;

/// FFT de radix 2, en el lugar.
void _fft(Float64List re, Float64List im) {
  final n = re.length;
  for (var i = 1, j = 0; i < n; i++) {
    var bit = n >> 1;
    for (; (j & bit) != 0; bit >>= 1) {
      j ^= bit;
    }
    j ^= bit;
    if (i < j) {
      final tr = re[i];
      re[i] = re[j];
      re[j] = tr;
      final ti = im[i];
      im[i] = im[j];
      im[j] = ti;
    }
  }
  for (var len = 2; len <= n; len <<= 1) {
    final angle = -2 * math.pi / len;
    final wr = math.cos(angle), wi = math.sin(angle);
    for (var i = 0; i < n; i += len) {
      var cr = 1.0, ci = 0.0;
      for (var k = 0; k < len ~/ 2; k++) {
        final a = i + k, b = i + k + len ~/ 2;
        final xr = re[b] * cr - im[b] * ci;
        final xi = re[b] * ci + im[b] * cr;
        re[b] = re[a] - xr;
        im[b] = im[a] - xi;
        re[a] += xr;
        im[a] += xi;
        final next = cr * wr - ci * wi;
        ci = cr * wi + ci * wr;
        cr = next;
      }
    }
  }
}
