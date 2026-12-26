// l10n-ignore-file: rutas y tipos de archivo (no se muestran).
//
// Carpetas en red por SMB (Windows, Samba, un NAS), con el cliente propio de `smb2/`. La contraseña no sale del
// dispositivo (solo una respuesta calculada con ella, y solo al servidor de la persona) y nunca va a logs.
// ignore_for_file: experimental_member_use
import 'dart:async';
import 'dart:io';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../../../l10n/l10n.dart';
import '../../../models/track.dart';
import '../domain/media_server.dart';
import 'smb2/smb2.dart';

const _colors = [0xFF7C5CFF, 0xFF22D3EE, 0xFFE8335F, 0xFFE8C26A, 0xFF2E9B3A, 0xFF8E1B2B];

/// El tipo de audio por la extensión (para la fuente de just_audio).
String audioMimeFor(String name) {
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  return switch (ext) {
    'flac' => 'audio/flac',
    'mp3' => 'audio/mpeg',
    'm4a' || 'aac' || 'alac' => 'audio/mp4',
    'ogg' || 'oga' => 'audio/ogg',
    'opus' => 'audio/opus',
    'wav' => 'audio/wav',
    'aif' || 'aiff' => 'audio/aiff',
    'webm' => 'audio/webm',
    _ => 'application/octet-stream',
  };
}

class SmbClient {
  SmbClient(this.server, this._password);

  final MediaServer server;
  final String _password;
  Smb2Connection? _connection;
  Future<Smb2Connection>? _connecting;

  ({String host, String path}) get _address {
    final parsed = parseSmbUrl(server.url);
    if (parsed == null) throw const FormatException('smb');
    return parsed;
  }

  /// La ruta inicial (`/recurso/carpeta`, o `/` para ver los recursos compartidos).
  String get rootPath => _address.path;

  Future<Smb2Connection> _connect() {
    final open = _connection;
    if (open != null && !open.isClosed) return Future.value(open);
    return _connecting ??= () async {
      try {
        // «DOMINIO\\usuario» o solo el usuario; sin usuario, como invitado.
        final at = server.username.indexOf('\\');
        final user = at < 0 ? server.username : server.username.substring(at + 1);
        return _connection = await Smb2Connection.connect(
          _address.host,
          user: user.isEmpty ? 'guest' : user,
          password: _password,
          domain: at < 0 ? '' : server.username.substring(0, at),
        );
      } finally {
        _connecting = null;
      }
    }();
  }

  /// [action] con la conexión abierta. Si se había cortado (el equipo durmió, el servidor cerró por inactividad), se
  /// vuelve a entrar y se prueba una vez más.
  Future<T> _withConnection<T>(Future<T> Function(Smb2Connection connection) action) async {
    final reused = _connection != null;
    try {
      return await action(await _connect());
    } on Object catch (error) {
      final lost = error is SocketException || (error is Smb2Exception && error.sessionLost);
      if (!reused || !lost) rethrow;
      debugPrint('=== SERVIDORES: la conexión SMB se había cortado; se entra otra vez ===');
      _connection?.close();
      return action(await _connect());
    }
  }

  static (String share, String path) _split(String path) {
    final parts = path.split('/').where((s) => s.isNotEmpty).toList();
    return (parts.first, parts.skip(1).join('/'));
  }

  /// Comprueba la conexión (lista la carpeta inicial).
  Future<void> ping() => list(rootPath);

  /// Lo que hay en [path]: carpetas primero y después archivos de audio, por nombre.
  Future<List<RemoteEntry>> list(String path) async {
    if (path == '/' || path.isEmpty) {
      final shares = await _withConnection((c) => c.listShares());
      return [for (final share in shares) RemoteEntry.folder(share, '/$share')];
    }
    final (share, inside) = _split(path);
    final files = await _withConnection((c) => c.listDirectory(share, inside));
    final folders = <RemoteEntry>[];
    final songs = <RemoteEntry>[];
    for (final file in files) {
      final name = file.name;
      if (name.startsWith('.')) continue;
      final clean = '${path.endsWith('/') ? path.substring(0, path.length - 1) : path}/$name';
      if (file.folder) {
        folders.add(RemoteEntry.folder(name, clean));
      } else if (isAudioFileName(name)) {
        songs.add(RemoteEntry.song(fileTrack(clean, songs.length, sizeBytes: file.size)));
      }
    }
    folders.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    songs.sort((a, b) => a.track!.audioUrl.toLowerCase().compareTo(b.track!.audioUrl.toLowerCase()));
    return [...folders, ...songs];
  }

  Track fileTrack(String path, int index, {int? sizeBytes}) {
    final parts = path.split('/').where((s) => s.isNotEmpty).toList();
    return Track(
      id: serverTrackId(ServerKind.smb, server.id, path),
      title: titleFromFileName(parts.last),
      artist: parts.length >= 3 ? parts[parts.length - 3] : tx.artistaDesconocido,
      album: parts.length >= 2 ? parts[parts.length - 2] : null,
      coverColor: Color(_colors[index % _colors.length]),
      audioUrl: path,
      source: TrackSource.remote,
      sizeBytes: sizeBytes,
    );
  }

  /// La fuente de audio de [path]: lee por partes, así se puede adelantar sin bajarlo entero.
  Future<StreamAudioSource> source(String path) async {
    final (share, inside) = _split(path);
    final file = await _withConnection((c) => c.openFile(share, inside));
    unawaited(file.close());
    return SmbAudioSource(
      length: file.size,
      contentType: audioMimeFor(path),
      read: (start, end) async => _read(share, inside, start, end),
    );
  }

  /// De [start] a [end]. Si la conexión se corta a mitad de la canción, sigue desde donde iba.
  Stream<Uint8List> _read(String share, String path, int start, int end) async* {
    var at = start;
    for (var failures = 0; at < end;) {
      try {
        final file = await _withConnection((c) => c.openFile(share, path));
        await for (final part in file.read(at, end)) {
          at += part.length;
          failures = 0;
          yield part;
        }
      } on SocketException catch (error) {
        if (++failures > 2) rethrow;
        debugPrint('=== SERVIDORES: la lectura SMB se cortó (${error.runtimeType}); sigue desde $at ===');
      }
    }
  }

  Future<void> close() async {
    _connection?.close();
    _connection = null;
  }
}

/// Audio leído por partes desde una fuente cualquiera ([read] devuelve los bytes de `start` a `end`).
class SmbAudioSource extends StreamAudioSource {
  SmbAudioSource({required this.length, required this.contentType, required this.read});

  final int length;
  final String contentType;
  final Future<Stream<Uint8List>> Function(int start, int end) read;

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final from = start ?? 0;
    final to = (end ?? length).clamp(from, length);
    return StreamAudioResponse(
      sourceLength: length,
      contentLength: to - from,
      offset: from,
      stream: await read(from, to),
      contentType: contentType,
    );
  }
}
