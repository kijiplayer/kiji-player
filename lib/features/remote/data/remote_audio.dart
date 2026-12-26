// l10n-ignore-file: textos de logs (no se muestran).
//
// De dónde suena una canción remota: el FLAC bajado (Música libre) o, si no, el servidor. Las
// credenciales se agregan recién aquí, al sonar: nunca quedan en la canción guardada ni en logs.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../models/track.dart';
import '../domain/media_server.dart';
import 'archive_downloads.dart';
import 'server_store.dart';
import 'smb_client.dart';
import 'subsonic_client.dart';
import 'webdav_client.dart';

/// La fuente para el reproductor y si es un archivo del dispositivo (suena sin red).
typedef RemoteSource = ({AudioSource source, bool onDevice});

/// El servidor de la canción ya no existe (se quitó) o falta algo para pedirla.
class RemoteUnavailable implements Exception {
  const RemoteUnavailable(this.reason);
  final String reason;
  @override
  String toString() => 'RemoteUnavailable($reason)';
}

class RemoteAudio {
  RemoteAudio(this._ref);

  final Ref _ref;
  final Map<String, SmbClient> _smb = {};

  /// La fuente de [track] (una canción con `source == remote`). Lanza [RemoteUnavailable] si no hay cómo.
  Future<RemoteSource> sourceFor(Track track) async {
    final ref = remoteRefOf(track);
    switch (ref) {
      case null:
        throw const RemoteUnavailable('id');
      case ArchiveRef():
        final file = await _ref.read(archiveDownloadsProvider.notifier).fileFor(track.id);
        if (file != null) return (source: AudioSource.file(file.path), onDevice: true);
        return (source: AudioSource.uri(Uri.parse(track.audioUrl)), onDevice: false);
      case ServerRef(:final kind, :final serverId, :final path):
        final servers = _ref.read(serversProvider.notifier);
        await servers.ready();
        final server = servers.byId(serverId);
        if (server == null) throw const RemoteUnavailable('server');
        final password = await servers.password(server);
        switch (kind) {
          case ServerKind.subsonic:
            final client = SubsonicClient(server, password);
            return (source: AudioSource.uri(client.streamUri(path)), onDevice: false);
          case ServerKind.webdav:
            final client = WebDavClient(server, password);
            return (source: AudioSource.uri(client.fileUri(path), headers: client.headers), onDevice: false);
          case ServerKind.smb:
            final client = _smb.putIfAbsent(server.id, () => SmbClient(server, password));
            return (source: await client.source(path), onDevice: false);
        }
    }
  }

  /// Si [track] está bajada (suena sin red).
  Future<bool> onDevice(Track track) async =>
      remoteRefOf(track) is ArchiveRef && await _ref.read(archiveDownloadsProvider.notifier).fileFor(track.id) != null;

  /// Cierra las conexiones SMB (al quitar o cambiar un servidor).
  Future<void> forget(String serverId) async {
    final client = _smb.remove(serverId);
    await client?.close();
  }

  Future<void> dispose() async {
    for (final client in _smb.values) {
      await client.close();
    }
    _smb.clear();
    debugPrint('=== SERVIDORES: conexiones cerradas ===');
  }
}

final remoteAudioProvider = Provider<RemoteAudio>((ref) {
  final audio = RemoteAudio(ref);
  ref.onDispose(audio.dispose);
  return audio;
});

