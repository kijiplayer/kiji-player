// l10n-ignore-file: rutas internas de navegación (no se muestran).
//
// Recorrer un servidor con una sola pantalla: cada tipo responde «qué hay en esta ruta».
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/media_server.dart';
import 'smb_client.dart';
import 'subsonic_client.dart';
import 'webdav_client.dart';

abstract class RemoteBrowser {
  /// La ruta de entrada.
  String get root;

  Future<List<RemoteEntry>> list(String path);

  /// Comprueba la conexión y las credenciales (lanza si fallan).
  Future<void> ping();

  /// Buscar (solo Subsonic; los demás devuelven null: no tienen búsqueda propia).
  Future<List<RemoteEntry>>? search(String text) => null;

  Future<void> close() async {}

  static Future<RemoteBrowser> of(MediaServer server, String password, {String? recentLabel, String? artistsLabel}) async {
    switch (server.kind) {
      case ServerKind.subsonic:
        final covers = Directory(p.join((await getApplicationSupportDirectory()).path, 'remote', 'covers'));
        return SubsonicBrowser(
          SubsonicClient(server, password, coversDir: covers),
          recentLabel: recentLabel ?? 'Recent',
          artistsLabel: artistsLabel ?? 'Artists',
        );
      case ServerKind.webdav:
        return _WebDavBrowser(WebDavClient(server, password));
      case ServerKind.smb:
        return _SmbBrowser(SmbClient(server, password));
    }
  }
}

class SubsonicBrowser extends RemoteBrowser {
  SubsonicBrowser(this.client, {required this.recentLabel, required this.artistsLabel});

  final SubsonicClient client;
  final String recentLabel;
  final String artistsLabel;

  @override
  String get root => '';

  @override
  Future<void> ping() => client.ping();

  @override
  Future<List<RemoteEntry>> list(String path) async {
    if (path.isEmpty) {
      return [RemoteEntry.folder(recentLabel, 'recent'), RemoteEntry.folder(artistsLabel, 'artists')];
    }
    if (path == 'recent') return client.recentAlbums();
    if (path == 'artists') return client.artists();
    if (path.startsWith('artist:')) return client.artistAlbums(path.substring(7));
    if (path.startsWith('album:')) {
      return [for (final track in await client.album(path.substring(6))) RemoteEntry.song(track)];
    }
    return const [];
  }

  @override
  Future<List<RemoteEntry>>? search(String text) => client.search(text);
}

class _WebDavBrowser extends RemoteBrowser {
  _WebDavBrowser(this.client);
  final WebDavClient client;

  @override
  String get root => '/';

  @override
  Future<void> ping() => client.ping();

  @override
  Future<List<RemoteEntry>> list(String path) => client.list(path);
}

class _SmbBrowser extends RemoteBrowser {
  _SmbBrowser(this.client);
  final SmbClient client;

  @override
  String get root => client.rootPath;

  @override
  Future<void> ping() => client.ping();

  @override
  Future<List<RemoteEntry>> list(String path) => client.list(path);

  @override
  Future<void> close() => client.close();
}
