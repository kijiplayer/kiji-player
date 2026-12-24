// l10n-ignore-file: rutas y tipos de archivo (no se muestran).
//
// Carpetas en red por SMB (Windows, Samba, un NAS), con `smb_connect` (Dart puro, Apache-2.0; SMB 2.0/2.1
// y 1.0). La contraseña va solo al servidor del usuario y nunca a logs.
// ignore_for_file: experimental_member_use
import 'dart:async';

import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:smb_connect/smb_connect.dart';

import '../../../l10n/l10n.dart';
import '../../../models/track.dart';
import '../domain/media_server.dart';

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
  SmbConnect? _connect;
  Future<SmbConnect>? _connecting;

  ({String host, String path}) get _address {
    final parsed = parseSmbUrl(server.url);
    if (parsed == null) throw const FormatException('smb');
    return parsed;
  }

  /// La ruta inicial (`/recurso/carpeta`, o `/` para ver los recursos compartidos).
  String get rootPath => _address.path;

  Future<SmbConnect> _connection() {
    final open = _connect;
    if (open != null) return Future.value(open);
    return _connecting ??= () async {
      try {
        final username = server.username.contains('\\') ? server.username.split('\\').last : server.username;
        final domain = server.username.contains('\\') ? server.username.split('\\').first : '';
        final connect = await SmbConnect.connectAuth(
          host: _address.host,
          username: username.isEmpty ? 'guest' : username,
          password: _password,
          domain: domain,
          onDisconnect: (_) => _connect = null,
        );
        return _connect = connect;
      } finally {
        _connecting = null;
      }
    }();
  }

  /// Comprueba la conexión (lista la carpeta inicial).
  Future<void> ping() => list(rootPath);

  /// Lo que hay en [path]: carpetas primero y después archivos de audio, por nombre.
  Future<List<RemoteEntry>> list(String path) async {
    final connect = await _connection();
    if (path == '/' || path.isEmpty) {
      final shares = await connect.listShares();
      return [
        for (final share in shares)
          if (!share.name.endsWith(r'$')) RemoteEntry.folder(share.name, '/${share.name}'),
      ];
    }
    final folder = await connect.file(path.endsWith('/') ? path : '$path/');
    final files = await connect.listFiles(folder);
    final folders = <RemoteEntry>[];
    final songs = <RemoteEntry>[];
    for (final file in files) {
      final name = file.name;
      if (name.startsWith('.')) continue;
      final clean = '${path.endsWith('/') ? path.substring(0, path.length - 1) : path}/$name';
      if (file.isDirectory()) {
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
    final connect = await _connection();
    final file = await connect.file(path);
    return SmbAudioSource(
      length: file.size,
      contentType: audioMimeFor(path),
      read: (start, end) async => (await _connection()).openRead(file, start, end),
    );
  }

  Future<void> close() async {
    final connect = _connect;
    _connect = null;
    try {
      await connect?.close();
    } catch (error) {
      debugPrint('=== SERVIDORES: no se pudo cerrar la conexión SMB (${error.runtimeType}) ===');
    }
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
