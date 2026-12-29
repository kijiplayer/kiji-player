// l10n-ignore-file: métodos, cabeceras y XML de WebDAV (no se muestran).
//
// Carpetas en red por WebDAV (Nextcloud, ownCloud, un NAS, rclone…). Las credenciales van en la cabecera
// `Authorization` (nunca en la dirección ni en logs), y solo al servidor que agregó el usuario.
import 'dart:convert';
import 'dart:ui' show Color;

import 'package:dio/dio.dart';
import 'package:xml/xml.dart';

import '../../../l10n/l10n.dart';
import '../../../models/track.dart';
import '../domain/media_server.dart';

const _colors = [0xFF7C5CFF, 0xFF22D3EE, 0xFFE8335F, 0xFFE8C26A, 0xFF2E9B3A, 0xFF8E1B2B];

class WebDavClient {
  WebDavClient(this.server, this._password, {Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 20)));

  final MediaServer server;
  final String _password;
  final Dio _dio;

  /// La cabecera con las credenciales (vacía si el servidor no pide usuario).
  Map<String, String> get headers => server.username.isEmpty
      ? const {}
      : {'Authorization': 'Basic ${base64.encode(utf8.encode('${server.username}:$_password'))}'};

  Uri get _base => Uri.parse(normalizeHttpUrl(server.url));

  /// La dirección de [path] (relativa a la carpeta del servidor, empieza con `/`).
  Uri fileUri(String path) {
    final base = _base;
    final segments = [
      ...base.pathSegments.where((s) => s.isNotEmpty),
      ...path.split('/').where((s) => s.isNotEmpty),
    ];
    return base.replace(pathSegments: segments);
  }

  static const _propfind = '<?xml version="1.0" encoding="utf-8"?>'
      '<d:propfind xmlns:d="DAV:"><d:prop><d:resourcetype/><d:getcontentlength/><d:displayname/></d:prop></d:propfind>';

  /// Lo que hay en la carpeta [path]: carpetas primero y después archivos de audio, por nombre.
  Future<List<RemoteEntry>> list(String path) async {
    final folder = path.endsWith('/') ? path : '$path/';
    final response = await _dio.requestUri<String>(
      fileUri(folder).replace(path: '${fileUri(folder).path}/'),
      data: _propfind,
      options: Options(
        method: 'PROPFIND',
        headers: {...headers, 'Depth': '1', 'Content-Type': 'application/xml; charset=utf-8'},
        responseType: ResponseType.plain,
      ),
    );
    return parseMultistatus(response.data ?? '', basePath: _base.path, folder: folder);
  }

  /// Comprueba la conexión (lista la carpeta raíz).
  Future<void> ping() => list('/');

  /// Lee la respuesta de PROPFIND (separado para las pruebas).
  List<RemoteEntry> parseMultistatus(String xmlText, {required String basePath, required String folder}) {
    final document = XmlDocument.parse(xmlText);
    final base = Uri.decodeFull(basePath.endsWith('/') ? basePath.substring(0, basePath.length - 1) : basePath);
    final folders = <RemoteEntry>[];
    final songs = <RemoteEntry>[];
    for (final response in document.descendants.whereType<XmlElement>().where((e) => e.localName == 'response')) {
      final href = response.descendants.whereType<XmlElement>().where((e) => e.localName == 'href').firstOrNull?.innerText;
      if (href == null) continue;
      var full = Uri.decodeFull(Uri.parse(href.trim()).path);
      if (full.startsWith(base)) full = full.substring(base.length);
      if (!full.startsWith('/')) full = '/$full';
      final isFolder = response.descendants.whereType<XmlElement>().any((e) => e.localName == 'collection');
      final clean = full.endsWith('/') && full.length > 1 ? full.substring(0, full.length - 1) : full;
      // La propia carpeta viene primero en la respuesta.
      final own = folder.endsWith('/') && folder.length > 1 ? folder.substring(0, folder.length - 1) : folder;
      if (clean == own || clean.isEmpty) continue;
      final name = clean.split('/').last;
      if (isFolder) {
        folders.add(RemoteEntry.folder(name, clean));
      } else if (isAudioFileName(name)) {
        final size = response.descendants
            .whereType<XmlElement>()
            .where((e) => e.localName == 'getcontentlength')
            .firstOrNull
            ?.innerText;
        songs.add(RemoteEntry.song(fileTrack(clean, songs.length, sizeBytes: int.tryParse(size ?? ''))));
      }
    }
    int byName(RemoteEntry a, RemoteEntry b) =>
        (a.track?.audioUrl ?? a.name).toLowerCase().compareTo((b.track?.audioUrl ?? b.name).toLowerCase());
    folders.sort(byName);
    songs.sort(byName);
    return [...folders, ...songs];
  }

  /// Un archivo de audio como [Track]. `audioUrl` es la ruta (sin servidor ni credenciales).
  Track fileTrack(String path, int index, {int? sizeBytes}) {
    final parts = path.split('/').where((s) => s.isNotEmpty).toList();
    return Track(
      id: serverTrackId(ServerKind.webdav, server.id, path),
      title: titleFromFileName(parts.last),
      artist: parts.length >= 3 ? parts[parts.length - 3] : tx.artistaDesconocido,
      album: parts.length >= 2 ? parts[parts.length - 2] : null,
      coverColor: Color(_colors[index % _colors.length]),
      audioUrl: path,
      source: TrackSource.remote,
      sizeBytes: sizeBytes,
    );
  }
}
