// «Volumen parejo» (1.0): baja las canciones fuertes hasta el nivel de referencia, nunca sube y no
// cuenta los silencios.
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/loudness/domain/loudness.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/yt_music/data/ytm_client.dart';

/// Envolvente constante a [db] dBFS (ver levelByte).
Uint8List _flat(double db, int count) => Uint8List.fromList(List.filled(count, ((db + 60) / 60 * 255).round()));

double _toDb(double gain) => 20 * log(gain) / ln10;

void main() {
  test('una canción fuerte (−8 dBFS) baja unos 10 dB', () {
    final gain = normalizationGain(_flat(-8, 500));
    expect(_toDb(gain), closeTo(-10, 0.3));
  });

  test('una canción suave no sube (nunca satura)', () {
    expect(normalizationGain(_flat(-26, 500)), 1);
  });

  test('nunca baja más de lo que dice el tope', () {
    expect(_toDb(normalizationGain(_flat(0, 500))), closeTo(-normalizeMaxCutDb, 0.01));
  });

  test('los silencios no cuentan', () {
    final song = _flat(-8, 500);
    final withSilence = Uint8List.fromList([...List.filled(800, 0), ...song, ...List.filled(800, 10)]);
    expect(normalizationGain(withSilence), closeTo(normalizationGain(song), 1e-9));
  });

  test('sin datos o solo silencio, no cambia nada', () {
    expect(normalizationGain(Uint8List(0)), 1);
    expect(normalizationGain(_flat(-58, 100)), 1);
  });

  test('el ajuste viene apagado y se guarda', () {
    expect(const AppSettings().normalizeVolume, isFalse);
    final on = const AppSettings().copyWith(normalizeVolume: true);
    expect(AppSettings.fromJson(on.toJson()).normalizeVolume, isTrue);
  });

  group('YouTube', () {
    test('lee el volumen de cada forma', () {
      // WEB_REMIX: audioConfig.loudnessDb.
      expect(
        AudioFormatInfo.youTubeLoudnessDb({
          'playerConfig': {
            'audioConfig': {'loudnessDb': 3.5},
          },
        }),
        3.5,
      );
      // VISIONOS y TV: el absoluto menos la referencia.
      expect(
        AudioFormatInfo.youTubeLoudnessDb({
          'playerConfig': {
            'audioConfig': {'trackAbsoluteLoudnessLkfs': -12.35, 'loudnessTargetLkfs': -14},
          },
        }),
        closeTo(1.65, 1e-9),
      );
      // El del formato elegido manda.
      expect(
        AudioFormatInfo.youTubeLoudnessDb(
          {
            'playerConfig': {
              'audioConfig': {'loudnessDb': 3.5},
            },
          },
          {'loudnessDb': 2.0},
        ),
        2.0,
      );
      expect(AudioFormatInfo.youTubeLoudnessDb({}), isNull);
    });

    test('la cuenta: −14 LUFS baja 4 dB; algo suave no sube', () {
      expect(_toDb(youTubeNormalizationGain(0)), closeTo(-4, 1e-9));
      expect(_toDb(youTubeNormalizationGain(1.64)), closeTo(-5.64, 1e-9));
      expect(youTubeNormalizationGain(-9), 1);
      expect(_toDb(youTubeNormalizationGain(20)), closeTo(-normalizeMaxCutDb, 1e-9));
    });

    test('el formato de YouTube sale de la misma respuesta', () {
      final info = AudioFormatInfo.fromYouTube(
        {
          'mimeType': 'audio/webm; codecs="opus"',
          'bitrate': 160000,
          'averageBitrate': 133000,
          'audioSampleRate': '48000',
        },
        {
          'playerConfig': {
            'audioConfig': {'loudnessDb': 1.0},
          },
        },
      );
      expect(info.kbps, 133);
      expect(info.sampleRate, 48000);
      expect(info.loudnessDb, 1.0);
    });
  });
}
