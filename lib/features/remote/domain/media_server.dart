// l10n-ignore-file: claves de JSON y prefijos de identificadores (no se muestran).
import '../../../models/track.dart';

/// Tipo de servidor o carpeta en red que agrega el usuario.
enum ServerKind { subsonic, webdav, smb }

/// Un servidor del usuario (Subsonic/OpenSubsonic/Navidrome, WebDAV o SMB). **Sin contraseña**: va
/// cifrada aparte, en el almacén de secretos del dispositivo (`server_<id>`), y nunca en logs.
class MediaServer {
  const MediaServer({
    required this.id,
    required this.kind,
    required this.name,
    required this.url,
    this.username = '',
  });

  final String id;
  final ServerKind kind;
  final String name;

  /// Subsonic y WebDAV: `http(s)://servidor[:puerto][/ruta]`. SMB: `smb://servidor/recurso[/carpeta]`
  /// (también se acepta `\\servidor\recurso`).
  final String url;
  final String username;

  /// Nombre del secreto con la contraseña.
  String get secretName => 'server_$id';

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'name': name,
    'url': url,
    if (username.isNotEmpty) 'username': username,
  };

  factory MediaServer.fromJson(Map<String, dynamic> json) => MediaServer(
    id: json['id'] as String,
    kind: ServerKind.values.byName(json['kind'] as String),
    name: json['name'] as String? ?? '',
    url: json['url'] as String? ?? '',
    username: json['username'] as String? ?? '',
  );

  MediaServer copyWith({String? name, String? url, String? username, ServerKind? kind}) => MediaServer(
    id: id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    url: url ?? this.url,
    username: username ?? this.username,
  );
}

/// La dirección de SMB, separada: servidor y ruta (`/recurso/carpeta`).
({String host, String path})? parseSmbUrl(String url) {
  var clean = url.trim().replaceAll('\\', '/');
  if (clean.toLowerCase().startsWith('smb://')) clean = clean.substring(6);
  while (clean.startsWith('/')) {
    clean = clean.substring(1);
  }
  if (clean.isEmpty) return null;
  final slash = clean.indexOf('/');
  final host = slash < 0 ? clean : clean.substring(0, slash);
  var path = slash < 0 ? '/' : clean.substring(slash);
  if (path.length > 1 && path.endsWith('/')) path = path.substring(0, path.length - 1);
  if (host.isEmpty) return null;
  return (host: host, path: path);
}

/// Normaliza la dirección de un servidor HTTP: con esquema y sin barra al final.
String normalizeHttpUrl(String url) {
  var clean = url.trim();
  if (clean.isEmpty) return clean;
  if (!clean.contains('://')) clean = 'http://$clean';
  while (clean.endsWith('/')) {
    clean = clean.substring(0, clean.length - 1);
  }
  return clean;
}

/// De dónde sale una canción remota (sale de su `Track.id`).
sealed class RemoteRef {
  const RemoteRef();
}

/// Internet Archive: `ia-<identificador>/<archivo>`.
class ArchiveRef extends RemoteRef {
  const ArchiveRef(this.identifier, this.file);
  final String identifier;
  final String file;
}

/// Subsonic (`sub-<servidor>:<id>`), WebDAV (`dav-<servidor>:<ruta>`) o SMB (`smb-<servidor>:<ruta>`).
class ServerRef extends RemoteRef {
  const ServerRef(this.kind, this.serverId, this.path);
  final ServerKind kind;
  final String serverId;

  /// Subsonic: el id de la canción. WebDAV y SMB: la ruta del archivo.
  final String path;
}

String archiveTrackId(String identifier, String file) => 'ia-$identifier/$file';

const _prefixes = {ServerKind.subsonic: 'sub-', ServerKind.webdav: 'dav-', ServerKind.smb: 'smb-'};

String serverTrackId(ServerKind kind, String serverId, String path) => '${_prefixes[kind]}$serverId:$path';

RemoteRef? remoteRefOf(Track track) {
  if (track.source != TrackSource.remote) return null;
  final id = track.id;
  if (id.startsWith('ia-')) {
    final rest = id.substring(3);
    final slash = rest.indexOf('/');
    if (slash <= 0) return null;
    return ArchiveRef(rest.substring(0, slash), rest.substring(slash + 1));
  }
  for (final entry in _prefixes.entries) {
    if (!id.startsWith(entry.value)) continue;
    final rest = id.substring(entry.value.length);
    final colon = rest.indexOf(':');
    if (colon <= 0) return null;
    return ServerRef(entry.key, rest.substring(0, colon), rest.substring(colon + 1));
  }
  return null;
}

/// Una entrada al recorrer un servidor: carpeta (o artista/álbum) o canción.
class RemoteEntry {
  const RemoteEntry.folder(this.name, this.path, {this.subtitle, this.coverUrl}) : track = null;
  const RemoteEntry.song(Track this.track) : name = '', path = '', subtitle = null, coverUrl = null;

  final String name;
  final String path;
  final String? subtitle;

  /// Portada para mostrar mientras se navega (puede llevar credenciales: nunca se guarda).
  final String? coverUrl;
  final Track? track;

  bool get isFolder => track == null;
}

/// Extensiones de audio que se muestran al recorrer carpetas en red.
const remoteAudioExtensions = {
  'flac', 'mp3', 'm4a', 'aac', 'ogg', 'oga', 'opus', 'wav', 'wma', 'alac', 'aiff', 'aif', 'ape', 'wv', 'mka', 'webm',
};

bool isAudioFileName(String name) {
  final dot = name.lastIndexOf('.');
  return dot > 0 && remoteAudioExtensions.contains(name.substring(dot + 1).toLowerCase());
}

/// Título a partir del nombre de archivo: sin extensión, sin «01 - » ni «01 » (con cero: «99 Luftballons»
/// queda igual) ni guiones bajos.
String titleFromFileName(String name) {
  var base = name.split('/').last;
  final dot = base.lastIndexOf('.');
  if (dot > 0) base = base.substring(0, dot);
  base = base.replaceAll('_', ' ').trim();
  final numbered = RegExp(r'^(\d{1,3}\s*[-.]\s*|0\d\s+)').firstMatch(base);
  if (numbered != null && numbered.end < base.length) base = base.substring(numbered.end);
  return base.trim().isEmpty ? name : base.trim();
}
