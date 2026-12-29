// l10n-ignore-file: parámetros y campos de la API de Subsonic (no se muestran).
//
// Servidores Subsonic / OpenSubsonic (Navidrome, Gonic, Airsonic…), del propio usuario. Autenticación con
// token y sal (md5(contraseña + sal), una sal nueva en cada pedido): la contraseña nunca viaja ni se
// guarda en claro, y las direcciones con token nunca se guardan ni se escriben en logs. El audio se pide
// con `format=raw`: el archivo original, sin recomprimir (un FLAC suena como FLAC).
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' show Color;

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../models/track.dart';
import '../domain/media_server.dart';

/// El servidor respondió con un error (40: usuario o contraseña incorrectos).
class SubsonicError implements Exception {
  const SubsonicError(this.code, this.message);
  final int code;
  final String message;
  bool get badCredentials => code == 40 || code == 41 || code == 44;
  @override
  String toString() => 'SubsonicError($code)';
}

const _colors = [0xFF7C5CFF, 0xFF22D3EE, 0xFFE8335F, 0xFFE8C26A, 0xFF2E9B3A, 0xFF8E1B2B];

class SubsonicClient {
  SubsonicClient(this.server, this._password, {Dio? dio, Random? random, this.coversDir})
    : _dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 20))),
      _random = random ?? Random.secure();

  final MediaServer server;
  final String _password;
  final Dio _dio;
  final Random _random;

  /// Dónde se guardan las portadas de las canciones (para mostrarlas sin volver a pedir credenciales).
  final Directory? coversDir;

  static const apiVersion = '1.16.1';
  static const clientName = 'Kiji';

  /// Los parámetros de autenticación de un pedido: usuario, token y sal nuevos.
  Map<String, String> authParams() {
    final salt = List.generate(12, (_) => _random.nextInt(16).toRadixString(16)).join();
    return {
      'u': server.username,
      't': md5.convert(utf8.encode('$_password$salt')).toString(),
      's': salt,
      'v': apiVersion,
      'c': clientName,
    };
  }

  Uri uri(String endpoint, [Map<String, String> params = const {}]) {
    final base = Uri.parse(normalizeHttpUrl(server.url));
    final path = '${base.path}/rest/$endpoint.view';
    return base.replace(path: path, queryParameters: {...authParams(), ...params});
  }

  Future<Map<String, dynamic>> _get(String endpoint, [Map<String, String> params = const {}]) async {
    final response = await _dio.getUri<Object>(uri(endpoint, {...params, 'f': 'json'}));
    final data = response.data is String ? jsonDecode(response.data! as String) : response.data;
    final body = (data as Map?)?['subsonic-response'] as Map?;
    if (body == null) throw const SubsonicError(-1, 'not subsonic');
    if (body['status'] != 'ok') {
      final error = body['error'] as Map? ?? const {};
      throw SubsonicError((error['code'] as num?)?.toInt() ?? 0, error['message'] as String? ?? '');
    }
    return body.cast<String, dynamic>();
  }

  /// Comprueba la conexión y las credenciales. Lanza [SubsonicError] o un error de red.
  Future<void> ping() => _get('ping');

  /// La dirección del audio original de [songId] (con token: solo para sonar, nunca se guarda).
  Uri streamUri(String songId) => uri('stream', {'id': songId, 'format': 'raw'});

  /// La portada [coverId] (con token: solo para mostrar mientras se navega).
  Uri coverUri(String coverId, {int size = 600}) => uri('getCoverArt', {'id': coverId, 'size': '$size'});

  List<Map> _list(Object? value) => value is List ? value.whereType<Map>().toList() : (value is Map ? [value] : const []);

  RemoteEntry _albumEntry(Map album) => RemoteEntry.folder(
    album['name'] as String? ?? album['title'] as String? ?? '?',
    'album:${album['id']}',
    subtitle: [album['artist'], album['year']].whereType<Object>().join(' · '),
    coverUrl: album['coverArt'] == null ? null : coverUri('${album['coverArt']}', size: 300).toString(),
  );

  /// Los álbumes agregados hace poco.
  Future<List<RemoteEntry>> recentAlbums({int size = 40}) async {
    final body = await _get('getAlbumList2', {'type': 'newest', 'size': '$size'});
    return [for (final album in _list((body['albumList2'] as Map?)?['album'])) _albumEntry(album)];
  }

  /// Todos los artistas.
  Future<List<RemoteEntry>> artists() async {
    final body = await _get('getArtists');
    final indexes = _list((body['artists'] as Map?)?['index']);
    return [
      for (final index in indexes)
        for (final artist in _list(index['artist']))
          RemoteEntry.folder(
            artist['name'] as String? ?? '?',
            'artist:${artist['id']}',
            subtitle: artist['albumCount'] == null ? null : '${artist['albumCount']}',
          ),
    ];
  }

  /// Los álbumes de un artista.
  Future<List<RemoteEntry>> artistAlbums(String artistId) async {
    final body = await _get('getArtist', {'id': artistId});
    return [for (final album in _list((body['artist'] as Map?)?['album'])) _albumEntry(album)];
  }

  /// Las canciones de un álbum (con su portada guardada en el dispositivo).
  Future<List<Track>> album(String albumId) async {
    final body = await _get('getAlbum', {'id': albumId});
    final album = body['album'] as Map? ?? const {};
    final cover = await _saveCover(album['coverArt']?.toString());
    return [for (final (i, song) in _list(album['song']).indexed) songToTrack(song, i, coverPath: cover)];
  }

  /// Búsqueda: álbumes y canciones.
  Future<List<RemoteEntry>> search(String text) async {
    final body = await _get('search3', {'query': text, 'artistCount': '0', 'albumCount': '20', 'songCount': '40'});
    final result = body['searchResult3'] as Map? ?? const {};
    return [
      for (final album in _list(result['album'])) _albumEntry(album),
      for (final (i, song) in _list(result['song']).indexed) RemoteEntry.song(songToTrack(song, i)),
    ];
  }

  /// Una canción del servidor como [Track] (sin credenciales: la dirección se arma al sonar).
  Track songToTrack(Map song, int index, {String? coverPath}) {
    final suffix = song['suffix'] as String?;
    return Track(
      id: serverTrackId(ServerKind.subsonic, server.id, '${song['id']}'),
      title: song['title'] as String? ?? '?',
      artist: song['artist'] as String? ?? '',
      album: song['album'] as String?,
      coverColor: Color(_colors[index % _colors.length]),
      audioUrl: suffix == null ? '' : 'subsonic.$suffix',
      source: TrackSource.remote,
      thumbnailUrl: coverPath,
      durationMs: ((song['duration'] as num?)?.toInt() ?? 0) * 1000,
      sizeBytes: (song['size'] as num?)?.toInt(),
      trackNumber: (song['track'] as num?)?.toInt(),
      discNumber: (song['discNumber'] as num?)?.toInt(),
      year: (song['year'] as num?)?.toInt(),
      genre: song['genre'] as String?,
    );
  }

  Future<String?> _saveCover(String? coverId) async {
    final dir = coversDir;
    if (coverId == null || dir == null) return null;
    final safe = '${server.id}_$coverId'.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final file = File('${dir.path}${Platform.pathSeparator}$safe.jpg');
    if (await file.exists()) return file.path;
    try {
      await dir.create(recursive: true);
      final response = await _dio.getUri<List<int>>(coverUri(coverId), options: Options(responseType: ResponseType.bytes));
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) return null;
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (error) {
      // Nunca la dirección (lleva el token).
      debugPrint('=== SERVIDORES: no se pudo guardar una portada de Subsonic (${error.runtimeType}) ===');
      return null;
    }
  }
}
