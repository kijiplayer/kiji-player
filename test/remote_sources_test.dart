// Música libre en FLAC y servidores (Subsonic, WebDAV, SMB): sin red real. Datos inventados.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:kiji_player/features/remote/data/archive_downloads.dart';
import 'package:kiji_player/features/remote/data/internet_archive.dart';
import 'package:kiji_player/features/remote/data/remote_audio.dart';
import 'package:kiji_player/features/remote/data/server_store.dart';
import 'package:kiji_player/features/remote/data/subsonic_client.dart';
import 'package:kiji_player/features/remote/data/webdav_client.dart';
import 'package:kiji_player/features/remote/domain/media_server.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/utils/secret_store.dart';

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

const _sub = MediaServer(id: 'abc123', kind: ServerKind.subsonic, name: 'Casa', url: 'http://10.0.0.2:4533/', username: 'ana');
const _dav = MediaServer(id: 'dav999', kind: ServerKind.webdav, name: 'Nube', url: 'https://nube.test/dav/Música', username: 'ana');

Map<String, dynamic> _metadata({String license = 'http://creativecommons.org/licenses/by/4.0/'}) => {
  'metadata': {'title': 'Glass Harbor', 'creator': 'The Velvet Tides', 'licenseurl': license, 'date': '2019-05-01'},
  'files': [
    {'name': '02 Low Tide.flac', 'format': 'Flac', 'size': '1000'},
    {'name': '02 Low Tide.mp3', 'format': 'VBR MP3', 'title': 'Low Tide', 'track': '2', 'length': '03:10'},
    {'name': '01 First Light.flac', 'format': 'Flac', 'size': '2000', 'title': 'First Light', 'track': '1/2', 'length': '200.5'},
    {'name': 'cover.jpg', 'format': 'JPEG'},
  ],
};

void main() {
  group('Licencias del Internet Archive', () {
    test('Solo Creative Commons, CC0 y dominio público', () {
      expect(archiveLicense('http://creativecommons.org/licenses/by-nc-sa/3.0/')!.code, 'CC BY-NC-SA 3.0');
      expect(archiveLicense('https://creativecommons.org/publicdomain/zero/1.0/')!.code, 'CC0 1.0');
      expect(archiveLicense('http://creativecommons.org/publicdomain/mark/1.0/')!.publicDomain, isTrue);
      expect(archiveLicense('http://creativecommons.org/licenses/by/4.0/')!.link, startsWith('https://'));
      expect(archiveLicense('https://example.com/all-rights-reserved'), isNull);
      expect(archiveLicense(null), isNull);
    });

    test('La búsqueda no deja pasar sintaxis de consulta', () {
      final q = InternetArchiveClient.queryFor('jazz OR licenseurl:(*) "x"');
      expect(q, contains('licenseurl:(*creativecommons.org*)'));
      expect(q, isNot(contains('(*)')));
      expect(q, isNot(contains('"')));
      final uri = InternetArchiveClient.searchUri('piano').toString();
      expect(uri, contains('fl%5B%5D=identifier&fl%5B%5D=title'));
      expect(uri, isNot(contains('%5B%5D%5B%5D')));
    });

    test('Sin buscar nada, solo sellos de música; al buscar, sin radio, podcasts ni noticias', () {
      expect(InternetArchiveClient.queryFor('  '), contains('AND collection:(netlabels)'));
      expect(InternetArchiveClient.queryFor('piano'), allOf(contains('NOT collection:(radioprograms'), endsWith('(piano)')));
    });

    test('Un disco: FLAC ordenados, datos del MP3 hermano, enlace de descarga y licencia', () {
      final detail = InternetArchiveClient.parseArchiveMetadata('glass-harbor', _metadata())!;
      expect(detail.tracks.map((t) => t.title), ['First Light', 'Low Tide']);
      expect(detail.tracks.first.trackNumber, 1);
      expect(detail.tracks.first.durationMs, 200500);
      expect(detail.tracks.last.durationMs, 190000);
      expect(detail.tracks.first.audioUrl, 'https://archive.org/download/glass-harbor/01%20First%20Light.flac');
      expect(detail.tracks.first.source, TrackSource.remote);
      expect(detail.album.license.code, 'CC BY 4.0');
      expect(detail.album.year, '2019');
      expect(remoteRefOf(detail.tracks.first), isA<ArchiveRef>());
    });

    test('Con FLAC de 24 bits, solo esos', () {
      final data = _metadata();
      (data['files'] as List).add({'name': '01 First Light 24.flac', 'format': '24bit Flac', 'title': 'First Light (24)'});
      final detail = InternetArchiveClient.parseArchiveMetadata('x', data)!;
      expect(detail.bitDepth24, isTrue);
      expect(detail.tracks.map((t) => t.title), ['First Light (24)']);
    });

    test('Sin licencia libre: no se muestra', () {
      expect(InternetArchiveClient.parseArchiveMetadata('x', _metadata(license: 'https://example.com/')), isNull);
    });
  });

  group('Subsonic', () {
    test('Token y sal: la contraseña nunca viaja', () {
      final client = SubsonicClient(_sub, 'secreta');
      final uri = client.streamUri('song-7');
      final params = uri.queryParameters;
      expect(uri.toString(), isNot(contains('secreta')));
      expect(params['t'], md5.convert(utf8.encode('secreta${params['s']}')).toString());
      expect(params['format'], 'raw');
      expect(uri.path, '/rest/stream.view');
      expect(client.streamUri('song-7').queryParameters['s'], isNot(params['s']), reason: 'una sal nueva por pedido');
    });

    test('Una canción se guarda sin credenciales', () {
      final track = SubsonicClient(_sub, 'secreta').songToTrack(
        {'id': 'song-7', 'title': 'Low Tide', 'artist': 'The Velvet Tides', 'suffix': 'flac', 'duration': 190, 'track': 2},
        0,
      );
      final json = jsonEncode(track.toJson());
      expect(json, isNot(contains('secreta')));
      expect(json, isNot(contains('10.0.0.2')));
      final ref = remoteRefOf(Track.fromJson(jsonDecode(json) as Map<String, dynamic>))! as ServerRef;
      expect((ref.kind, ref.serverId, ref.path), (ServerKind.subsonic, 'abc123', 'song-7'));
    });

    test('Usuario o contraseña incorrectos se reconoce', () {
      expect(const SubsonicError(40, '').badCredentials, isTrue);
      expect(const SubsonicError(70, '').badCredentials, isFalse);
    });
  });

  group('WebDAV', () {
    const xml = '''<?xml version="1.0"?>
<d:multistatus xmlns:d="DAV:">
  <d:response><d:href>/dav/M%C3%BAsica/Velvet/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop></d:propstat></d:response>
  <d:response><d:href>/dav/M%C3%BAsica/Velvet/Glass%20Harbor/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop></d:propstat></d:response>
  <d:response><d:href>/dav/M%C3%BAsica/Velvet/02_Low_Tide.flac</d:href><d:propstat><d:prop><d:resourcetype/><d:getcontentlength>1234</d:getcontentlength></d:prop></d:propstat></d:response>
  <d:response><d:href>/dav/M%C3%BAsica/Velvet/notas.txt</d:href><d:propstat><d:prop><d:resourcetype/></d:prop></d:propstat></d:response>
</d:multistatus>''';

    test('Carpetas primero, solo audio, sin la propia carpeta', () {
      final client = WebDavClient(_dav, 'secreta');
      final entries = client.parseMultistatus(xml, basePath: '/dav/M%C3%BAsica', folder: '/Velvet');
      expect(entries.map((e) => e.isFolder), [true, false]);
      expect(entries.first.path, '/Velvet/Glass Harbor');
      final track = entries.last.track!;
      expect(track.title, 'Low Tide');
      expect(track.sizeBytes, 1234);
      expect(track.audioUrl, '/Velvet/02_Low_Tide.flac');
    });

    test('La contraseña va en la cabecera, no en la dirección', () {
      final client = WebDavClient(_dav, 'secreta');
      final uri = client.fileUri('/Velvet/02 Low Tide.flac');
      expect(uri.toString(), 'https://nube.test/dav/M%C3%BAsica/Velvet/02%20Low%20Tide.flac');
      expect(uri.userInfo, isEmpty);
      expect(utf8.decode(base64.decode(client.headers['Authorization']!.substring(6))), 'ana:secreta');
    });
  });

  test('Direcciones SMB', () {
    expect(parseSmbUrl(r'\\nas\Musica\Rock\'), (host: 'nas', path: '/Musica/Rock'));
    expect(parseSmbUrl('smb://192.168.1.20'), (host: '192.168.1.20', path: '/'));
    expect(parseSmbUrl('smb://'), isNull);
  });

  test('Títulos desde el nombre del archivo', () {
    expect(titleFromFileName('Velvet/01 - First_Light.flac'), 'First Light');
    expect(titleFromFileName('2049.mp3'), '2049');
    expect(titleFromFileName('07_Night_Bus.ogg'), 'Night Bus');
    expect(titleFromFileName('99 Red Kites.mp3'), '99 Red Kites');
  });

  group('Servidores guardados', () {
    late Directory dir;
    late _MemorySecrets secrets;
    late ProviderContainer container;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('kiji_servers_test');
      secrets = _MemorySecrets();
      container = ProviderContainer(
        overrides: [
          remoteSecretsProvider.overrideWithValue(secrets),
          remoteFolderProvider.overrideWithValue(() async => dir.path),
          freeMusicFolderProvider.overrideWithValue(() async => dir.path),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await dir.delete(recursive: true);
    });

    test('La lista se guarda sin contraseña; la contraseña va cifrada aparte y se borra al quitar', () async {
      final servers = container.read(serversProvider.notifier);
      expect(await servers.save(_sub, password: 'secreta'), isTrue);
      final saved = await File('${dir.path}/servers.json').readAsString();
      expect(saved, contains('Casa'));
      expect(saved, isNot(contains('secreta')));
      expect(secrets.values['server_abc123'], 'secreta');

      // Otra vez Kiji: se lee la lista y la contraseña.
      final again = ProviderContainer(
        overrides: [
          remoteSecretsProvider.overrideWithValue(secrets),
          remoteFolderProvider.overrideWithValue(() async => dir.path),
        ],
      );
      addTearDown(again.dispose);
      await again.read(serversProvider.notifier).ready();
      expect(again.read(serversProvider).single.name, 'Casa');
      expect(await again.read(serversProvider.notifier).password(_sub), 'secreta');

      await servers.remove('abc123');
      expect(secrets.values, isEmpty);
      expect(container.read(serversProvider), isEmpty);
    });

    test('Al sonar: Subsonic con token, WebDAV con cabecera; sin servidor, se avisa', () async {
      final servers = container.read(serversProvider.notifier);
      await servers.save(_sub, password: 'secreta');
      await servers.save(_dav, password: 'otra');
      final audio = container.read(remoteAudioProvider);

      Track remote(String id) => Track(id: id, title: 't', artist: 'a', coverColor: Colors.black, audioUrl: '', source: TrackSource.remote);

      final sub = await audio.sourceFor(remote(serverTrackId(ServerKind.subsonic, 'abc123', 'song-7')));
      final subUri = (sub.source as UriAudioSource).uri;
      expect(sub.onDevice, isFalse);
      expect(subUri.queryParameters['id'], 'song-7');
      expect(subUri.toString(), isNot(contains('secreta')));

      final dav = await audio.sourceFor(remote(serverTrackId(ServerKind.webdav, 'dav999', '/Velvet/a.flac')));
      final davSource = dav.source as UriAudioSource;
      expect(davSource.uri.toString(), endsWith('/Velvet/a.flac'));
      expect(davSource.headers!['Authorization'], startsWith('Basic '));

      await expectLater(
        audio.sourceFor(remote(serverTrackId(ServerKind.webdav, 'quitado', '/a.flac'))),
        throwsA(isA<RemoteUnavailable>()),
      );
    });

    test('Música libre: descarga con su licencia y suena desde el dispositivo', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) {
        request.response.add(request.uri.path.endsWith('.flac') ? List.filled(64, 7) : [1, 2, 3]);
        request.response.close();
      });
      final base = 'http://127.0.0.1:${server.port}';
      final album = ArchiveAlbum(
        identifier: 'glass-harbor',
        title: 'Glass Harbor',
        creator: 'The Velvet Tides',
        license: archiveLicense('http://creativecommons.org/licenses/by/4.0/')!,
      );
      final parsed = InternetArchiveClient.parseArchiveMetadata('glass-harbor', _metadata())!;
      // Las direcciones apuntan al servidor local de la prueba.
      final tracks = [for (final t in parsed.tracks) t.copyWith(audioUrl: t.audioUrl.replaceFirst('https://archive.org', base))];
      final detail = ArchiveAlbumDetail(album: album, tracks: tracks);

      final downloads = container.read(archiveDownloadsProvider.notifier);
      final count = await downloads.downloadAlbum(detail);
      expect(count, 2);
      final license = await File('${dir.path}/glass-harbor/LICENCIA.txt').readAsString();
      expect(license, contains('CC BY 4.0'));
      expect(license, contains('https://creativecommons.org/licenses/by/4.0/'));
      expect(license, contains('https://archive.org/details/glass-harbor'));
      final saved = container.read(archiveDownloadsProvider).saved[tracks.first.id]!;
      expect(saved.licenseCode, 'CC BY 4.0');
      expect(await File(saved.path).length(), 64);

      final source = await container.read(remoteAudioProvider).sourceFor(tracks.first);
      expect(source.onDevice, isTrue);
      expect(source.source, isA<UriAudioSource>());
      expect((source.source as UriAudioSource).uri.scheme, 'file');

      await downloads.removeAlbum('glass-harbor');
      expect(container.read(archiveDownloadsProvider).saved, isEmpty);
      expect(await Directory('${dir.path}/glass-harbor').exists(), isFalse);
    });
  });

}
