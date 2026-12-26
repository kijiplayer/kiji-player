// La cadena de formas sigue hasta VISIONOS aunque una forma con solver reviente (0.9.1): en la PC
// pasaba que un error inesperado del solver cortaba la cadena entera.

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/yt_music/data/player_script.dart';
import 'package:kiji_player/features/yt_music/data/po_token.dart';
import 'package:kiji_player/features/yt_music/data/ytm_client.dart';
import 'package:kiji_player/features/yt_music/domain/js_challenge_solver.dart';

/// YouTube de mentira: VISIONOS da una URL directa; las demás formas, una firma cifrada.
class _FakeYouTube implements HttpClientAdapter {
  final asked = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (options.path.contains('/player')) {
      final data = options.data is String ? jsonDecode(options.data as String) : options.data;
      final name = '${(data as Map)['context']['client']['clientName']}';
      asked.add(name);
      final format = name == 'VISIONOS'
          ? {'mimeType': 'audio/webm', 'bitrate': 128000, 'contentLength': '9000', 'url': 'https://audio.invalid/directo'}
          : {
              'mimeType': 'audio/webm',
              'bitrate': 160000,
              'contentLength': '9000',
              'signatureCipher': 's=firma&url=${Uri.encodeComponent('https://audio.invalid/cifrado?n=abc')}',
            };
      return ResponseBody.fromString(
        jsonEncode({
          'playabilityStatus': {'status': 'OK'},
          'streamingData': {
            'adaptiveFormats': [format],
          },
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }
    // El audio: responde el tramo pedido.
    return ResponseBody.fromBytes(Uint8List(16), 206);
  }

  @override
  void close({bool force = false}) {}
}

/// Un solver que revienta (como una WebView rota), en vez de devolver una falla.
class _BrokenSolver implements JsChallengeSolver {
  @override
  bool get isSupported => true;

  @override
  Future<ChallengeAnswers> solve({
    required String playerHash,
    required Future<String> Function() playerJs,
    List<String> n = const [],
    List<String> sig = const [],
  }) => throw StateError('WebView rota');

  @override
  Future<void> close() async {}
}

class _FixedPlayer extends PlayerScriptSource {
  @override
  Future<PlayerScript?> current({bool refresh = false}) async =>
      PlayerScript(hash: 'abcd1234', signatureTimestamp: 20000, load: () async => '');
}

void main() {
  test('si una forma con solver revienta, la cadena sigue y suena por VISIONOS', () async {
    final youtube = _FakeYouTube();
    final client = YtMusicClient(
      solver: _BrokenSolver(),
      playerScripts: _FixedPlayer(),
      poTokens: const NoPoTokens(),
      playerDio: Dio()..httpClientAdapter = youtube,
    )..debugVisitorData = 'visitante';

    final attempts = <StreamAttempt>[];
    final stream = await client.resolveStream(
      'videoInventad',
      attempts: attempts,
      // Primero una forma con solver, después VISIONOS.
      order: ['WEB_REMIX', 'VISIONOS'],
    );

    expect(stream, isNotNull);
    expect(stream!.client, 'VISIONOS');
    expect(attempts.first.client, 'WEB_REMIX');
    expect(attempts.first.ok, isFalse);
    expect(attempts.first.reason, contains('WebView rota'));
    expect(youtube.asked, ['WEB_REMIX', 'VISIONOS']);
  });
}
