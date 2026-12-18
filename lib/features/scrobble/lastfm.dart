// l10n-ignore-file: parámetros, métodos y direcciones de la API de Last.fm (no se muestran).
//
// Scrobbling a Last.fm (https://www.last.fm), opcional y apagado de fábrica. Lo conecta el usuario
// autorizando a Kiji en la página de Last.fm. La clave de sesión se guarda cifrada, solo en este
// dispositivo, y solo se manda a Last.fm. Cada escucha va directo del dispositivo a Last.fm (artista,
// título, álbum, duración y hora); Kiji no manda nada más («Ahora suena» no se usa).
//
// Claves de la API: las de Kiji se agregan al compilar las versiones oficiales (secretos de GitHub
// Actions, `--dart-define=LASTFM_API_KEY/LASTFM_API_SECRET`; nunca en el repo). Quien compila Kiji
// por su cuenta, o prefiere la suya, puede poner su propia clave en la app.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../models/track.dart';

/// Secretos (cifrados con el Keystore o DPAPI).
const lastFmSessionSecret = 'lastfm_session';
const lastFmOwnKeysSecret = 'lastfm_own_keys';

/// Las claves con las que se compiló Kiji (vacías en una compilación propia).
const builtInLastFmKey = String.fromEnvironment('LASTFM_API_KEY');
const builtInLastFmSecret = String.fromEnvironment('LASTFM_API_SECRET');

@immutable
class LastFmKeys {
  const LastFmKeys(this.apiKey, this.secret, {this.own = false});
  final String apiKey;
  final String secret;

  /// Las puso el usuario.
  final bool own;

  bool get usable => apiKey.trim().isNotEmpty && secret.trim().isNotEmpty;

  static const builtIn = LastFmKeys(builtInLastFmKey, builtInLastFmSecret);
}

/// La firma de Last.fm: md5 de los parámetros ordenados (nombre + valor, sin `format`) más el secreto.
String lastFmSignature(Map<String, String> params, String secret) {
  final keys = params.keys.where((k) => k != 'format' && k != 'callback').toList()..sort();
  final text = StringBuffer();
  for (final key in keys) {
    text
      ..write(key)
      ..write(params[key]);
  }
  text.write(secret);
  return md5.convert(utf8.encode(text.toString())).toString();
}

/// Los parámetros de una escucha (sin firma).
Map<String, String> scrobbleParams(Track track, DateTime startedAt) => {
  'artist': track.artist,
  'track': track.title,
  'timestamp': '${startedAt.toUtc().millisecondsSinceEpoch ~/ 1000}',
  if (track.album case final album? when album.isNotEmpty) 'album': album,
  if (track.durationMs > 0) 'duration': '${track.durationMs ~/ 1000}',
};

/// Last.fm respondió con un error (9: la sesión ya no vale; 14/15: aún sin autorizar).
class LastFmError implements Exception {
  const LastFmError(this.code);
  final int code;
  bool get sessionInvalid => code == 9;
  @override
  String toString() => 'LastFmError($code)';
}

class LastFmClient {
  LastFmClient({Dio? dio})
    : _dio = dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://ws.audioscrobbler.com/2.0/',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  Map<String, String> signed(Map<String, String> params, LastFmKeys keys) {
    final all = {...params, 'api_key': keys.apiKey};
    return {...all, 'api_sig': lastFmSignature(all, keys.secret), 'format': 'json'};
  }

  Future<Map<String, dynamic>> _call(Map<String, String> params, LastFmKeys keys, {bool post = false}) async {
    final body = signed(params, keys);
    final response = post
        ? await _dio.post<Object>(
            '',
            data: body,
            options: Options(contentType: Headers.formUrlEncodedContentType, validateStatus: (_) => true),
          )
        : await _dio.get<Object>('', queryParameters: body, options: Options(validateStatus: (_) => true));
    final raw = response.data;
    final data = raw is String ? jsonDecode(raw) : raw;
    if (data is! Map) throw const LastFmError(-1);
    if (data['error'] != null) throw LastFmError((data['error'] as num).toInt());
    return data.cast<String, dynamic>();
  }

  /// Paso 1: un token para autorizar.
  Future<String> getToken(LastFmKeys keys) async {
    final data = await _call({'method': 'auth.getToken'}, keys);
    return data['token'] as String;
  }

  /// La página donde el usuario autoriza a Kiji.
  static Uri authUrl(LastFmKeys keys, String token) =>
      Uri.https('www.last.fm', '/api/auth/', {'api_key': keys.apiKey, 'token': token});

  /// Paso 2: con el token ya autorizado, la sesión (usuario y clave). Lanza [LastFmError] 14 si aún no se autorizó.
  Future<({String user, String key})> getSession(LastFmKeys keys, String token) async {
    final data = await _call({'method': 'auth.getSession', 'token': token}, keys);
    final session = data['session'] as Map;
    return (user: session['name'] as String, key: session['key'] as String);
  }

  /// Manda una escucha. Lanza [LastFmError] si Last.fm la rechaza; false si no hubo red.
  Future<bool> scrobble(LastFmKeys keys, String sessionKey, Track track, DateTime startedAt) async {
    try {
      await _call({'method': 'track.scrobble', 'sk': sessionKey, ...scrobbleParams(track, startedAt)}, keys, post: true);
      return true;
    } on LastFmError {
      rethrow;
    } catch (error) {
      debugPrint('=== LASTFM: no se pudo mandar la escucha (${error.runtimeType}) ===');
      return false;
    }
  }
}
