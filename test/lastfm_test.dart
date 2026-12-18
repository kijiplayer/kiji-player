// Last.fm: firma, autorización, escuchas y desconexión, contra un servidor local que imita la API.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/scrobble/lastfm.dart';
import 'package:kiji_player/features/scrobble/scrobble_provider.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/utils/secret_store.dart';

import '../tool/build_defines.dart';

class _MemorySecrets implements SecretStore {
  final values = <String, String>{};
  @override
  bool get isSupported => true;
  @override
  Future<bool> write(String name, String value) async => (values[name] = value) == value;
  @override
  Future<String?> read(String name) async => values[name];
  @override
  Future<void> delete(String name) async => values.remove(name);
}

const _track = Track(
  id: 'local-1',
  title: 'Marea baja',
  artist: 'Glass Harbor',
  album: 'Faro de vidrio',
  coverColor: Colors.black,
  audioUrl: '/x.flac',
  source: TrackSource.local,
  durationMs: 200500,
);

void main() {
  test('La firma: parámetros ordenados, sin format, más el secreto', () {
    final sig = lastFmSignature({'method': 'auth.getToken', 'api_key': 'k', 'format': 'json'}, 's3');
    expect(sig, md5.convert(utf8.encode('api_keykmethodauth.getTokens3')).toString());
  });

  test('Una escucha manda solo artista, título, álbum, duración y hora', () {
    final params = scrobbleParams(_track, DateTime.utc(2026, 12, 17, 20));
    expect(params.keys.toSet(), {'artist', 'track', 'album', 'duration', 'timestamp'});
    expect(params['duration'], '200');
    expect(params['timestamp'], '${DateTime.utc(2026, 12, 17, 20).millisecondsSinceEpoch ~/ 1000}');
  });

  test('Sin clave compilada ni propia, no se puede conectar (apagado de fábrica)', () {
    expect(LastFmKeys.builtIn.usable, isFalse, reason: 'las pruebas no compilan con la clave de Kiji');
    expect(const LastFmState().canConnect, isFalse);
    expect(const LastFmState().user, isNull);
  });

  test('La clave de Kiji solo entra al compilar con las variables', () {
    expect(buildDefines(const {}), isEmpty);
    expect(buildDefines(const {'LASTFM_API_KEY': ' k ', 'LASTFM_API_SECRET': ''}), ['--dart-define=LASTFM_API_KEY=k']);
  });

  group('Con un Last.fm de mentira', () {
    late HttpServer server;
    late List<Map<String, String>> requests;
    var rejectSession = false;
    var authorized = false;

    setUp(() async {
      requests = [];
      rejectSession = false;
      authorized = false;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        final body = await utf8.decodeStream(request);
        final params = {...request.uri.queryParameters, if (body.isNotEmpty) ...Uri.splitQueryString(body)};
        requests.add(params);
        final expected = lastFmSignature({...params}..remove('api_sig'), 'secreto');
        Object reply;
        if (params['api_sig'] != expected) {
          reply = {'error': 13, 'message': 'Invalid method signature'};
        } else {
          reply = switch (params['method']) {
            'auth.getToken' => {'token': 'tok123'},
            'auth.getSession' => authorized
                ? {'session': {'name': 'oyente', 'key': 'ses456', 'subscriber': 0}}
                : {'error': 14, 'message': 'Unauthorized Token'},
            'track.scrobble' => rejectSession ? {'error': 9, 'message': 'Invalid session key'} : {'scrobbles': {}},
            _ => {'error': 3},
          };
        }
        request.response
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(reply));
        await request.response.close();
      });
    });

    tearDown(() => server.close(force: true));

    test('Clave propia → autorizar → escuchas firmadas; si la sesión se cae, se desconecta', () async {
      final secrets = _MemorySecrets();
      final container = ProviderContainer(
        overrides: [
          scrobbleSecretsProvider.overrideWithValue(secrets),
          lastFmClientProvider.overrideWithValue(
            LastFmClient(dio: Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}/2.0/'))),
          ),
        ],
      );
      addTearDown(container.dispose);
      final lastFm = container.read(lastFmProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      await lastFm.setOwnKeys('miclave', 'secreto');
      expect(container.read(lastFmProvider).canConnect, isTrue);
      expect(secrets.values[lastFmOwnKeysSecret], contains('miclave'));

      final auth = await lastFm.startAuth();
      expect(auth!.token, 'tok123');
      expect(auth.url.toString(), 'https://www.last.fm/api/auth/?api_key=miclave&token=tok123');

      expect(await lastFm.finishAuth('tok123'), isFalse, reason: 'todavía sin autorizar');
      authorized = true;
      expect(await lastFm.finishAuth('tok123'), isTrue);
      expect(container.read(lastFmProvider).user, 'oyente');
      expect(secrets.values[lastFmSessionSecret], contains('ses456'));

      await lastFm.submit(_track, DateTime.utc(2026, 12, 17, 20));
      final scrobble = requests.last;
      expect(scrobble['method'], 'track.scrobble');
      expect(scrobble['sk'], 'ses456');
      expect(scrobble['artist'], 'Glass Harbor');
      expect(scrobble.containsKey('secret'), isFalse);
      expect(requests.any((r) => r.values.contains('secreto')), isFalse, reason: 'el secreto nunca viaja');

      rejectSession = true;
      await lastFm.submit(_track, DateTime.utc(2026, 12, 17, 21));
      expect(container.read(lastFmProvider).user, isNull);
      expect(secrets.values.containsKey(lastFmSessionSecret), isFalse);
      expect(container.read(lastFmProvider).ownKeys, isNotNull, reason: 'la clave propia queda');
    });
  });
}
