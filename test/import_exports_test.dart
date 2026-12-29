// Importar playlists desde los archivos que exportan Spotify, Apple Music y Google Takeout. Datos inventados.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/import/data/import_parsers.dart';
import 'package:kiji_player/features/import/domain/imported.dart';

Future<ImportBundle> _read(List<int> bytes, String name) =>
    parseImportBytes(Uint8List.fromList(bytes), name, tempDir: Directory.systemTemp);

const _playlistJson = {
  'playlists': [
    {
      'name': 'Para correr',
      'lastModifiedDate': '2026-10-01',
      'items': [
        {
          'track': {'trackName': 'Marea baja', 'artistName': 'Glass Harbor', 'albumName': 'Faro de vidrio', 'trackUri': 'spotify:track:1'},
          'episode': null,
          'localTrack': null,
        },
        {'track': null, 'episode': {'episodeName': 'Un pódcast'}, 'localTrack': null},
        {
          'track': {'trackName': 'Terciopelo', 'artistName': 'The Velvet Tides', 'albumName': 'Mareas'},
        },
      ],
    },
    {'name': 'Vacía', 'items': []},
  ],
};

const _libraryJson = {
  'tracks': [
    {'artist': 'Paper Lanterns', 'album': 'Linternas', 'track': 'Papel y luz', 'uri': 'spotify:track:2'},
  ],
  'albums': [],
  'shows': [],
};

const _plist = '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Major Version</key><integer>1</integer>
  <key>Tracks</key>
  <dict>
    <key>101</key>
    <dict><key>Track ID</key><integer>101</integer><key>Name</key><string>Marea baja</string><key>Artist</key><string>Glass Harbor</string><key>Album</key><string>Faro de vidrio</string><key>Total Time</key><integer>200500</integer></dict>
    <key>102</key>
    <dict><key>Track ID</key><integer>102</integer><key>Name</key><string>Linternas</string><key>Album Artist</key><string>Paper Lanterns</string></dict>
  </dict>
  <key>Playlists</key>
  <array>
    <dict><key>Name</key><string>Biblioteca</string><key>Master</key><true/><key>Playlist Items</key><array><dict><key>Track ID</key><integer>101</integer></dict></array></dict>
    <dict><key>Name</key><string>Música</string><key>Distinguished Kind</key><integer>4</integer><key>Playlist Items</key><array><dict><key>Track ID</key><integer>101</integer></dict></array></dict>
    <dict><key>Name</key><string>Noche</string><key>Playlist Items</key><array><dict><key>Track ID</key><integer>102</integer></dict><dict><key>Track ID</key><integer>101</integer></dict></array></dict>
  </array>
</dict>
</plist>''';

void main() {
  test('Spotify: Playlist1.json (sin pódcast ni playlists vacías)', () async {
    final bundle = await _read(utf8.encode(jsonEncode(_playlistJson)), 'Playlist1.json');
    expect(bundle.playlists.map((p) => p.name), ['Para correr']);
    final songs = bundle.playlists.single.songs;
    expect(songs.map((s) => s.title), ['Marea baja', 'Terciopelo']);
    expect(songs.first.artist, 'Glass Harbor');
    expect(songs.first.album, 'Faro de vidrio');
  });

  test('Spotify: YourLibrary.json son me gusta', () async {
    final bundle = await _read(utf8.encode(jsonEncode(_libraryJson)), 'YourLibrary.json');
    expect(bundle.liked.single.title, 'Papel y luz');
    expect(bundle.liked.single.artist, 'Paper Lanterns');
  });

  test('Spotify: el zip de «Descargar tus datos» junta playlists y me gusta', () async {
    final archive = Archive()
      ..addFile(ArchiveFile.bytes('Spotify Account Data/Playlist1.json', utf8.encode(jsonEncode(_playlistJson))))
      ..addFile(ArchiveFile.bytes('Spotify Account Data/YourLibrary.json', utf8.encode(jsonEncode(_libraryJson))))
      ..addFile(ArchiveFile.bytes('Spotify Account Data/Userdata.json', utf8.encode('{"username":"x"}')));
    final bundle = await _read(ZipEncoder().encodeBytes(archive), 'my_spotify_data.zip');
    expect(bundle.playlists.single.songs.length, 2);
    expect(bundle.liked.length, 1);
  });

  test('Apple Music: .xml con sus playlists, sin las del sistema', () async {
    final bundle = await _read(utf8.encode(_plist), 'Noche.xml');
    expect(bundle.playlists.map((p) => p.name), ['Noche']);
    final songs = bundle.playlists.single.songs;
    expect(songs.map((s) => s.title), ['Linternas', 'Marea baja']);
    expect(songs.first.artist, 'Paper Lanterns', reason: 'sin Artist, usa Album Artist');
    expect(songs.last.durationMs, 200500);
  });

  test('Apple Music: biblioteca sin playlists propias → una playlist con todo', () async {
    final library = _plist.replaceAll(RegExp(r'<dict><key>Name</key><string>Noche</string>.*?</array></dict>', dotAll: true), '');
    final bundle = await _read(utf8.encode(library), 'Biblioteca.xml');
    expect(bundle.playlists.single.name, 'Biblioteca');
    expect(bundle.playlists.single.songs.length, 2);
  });

  test('Apple Music: .txt en UTF-16 (Windows) y en español', () async {
    const text = 'Nombre\tArtista\tCompositor\tÁlbum\tGrupo\tObra\tDuración\r\n'
        'Marea baja\tGlass Harbor\t\tFaro de vidrio\t\t\t200\r\n'
        'Linternas\tPaper Lanterns\t\tLinternas\t\t\t185\r\n';
    final bytes = <int>[0xFF, 0xFE];
    for (final unit in text.codeUnits) {
      bytes
        ..add(unit & 0xFF)
        ..add(unit >> 8);
    }
    final bundle = await _read(bytes, 'Noche.txt');
    expect(bundle.playlists.single.name, 'Noche');
    expect(bundle.playlists.single.songs.map((s) => s.title), ['Marea baja', 'Linternas']);
    expect(bundle.playlists.single.songs.first.album, 'Faro de vidrio');
    expect(bundle.playlists.single.songs.first.durationMs, 200000);
  });

  test('Apple Music: Apple Music Library Tracks.json', () async {
    final json = [
      {'Title': 'Terciopelo', 'Artist': 'The Velvet Tides', 'Album': 'Mareas', 'Track Duration': 190000},
    ];
    final bundle = await _read(utf8.encode(jsonEncode(json)), 'Apple Music Library Tracks.json');
    expect(bundle.playlists.single.songs.single.title, 'Terciopelo');
  });

  test('Google Takeout en zip: cada CSV de playlists es una playlist', () async {
    final archive = Archive()
      ..addFile(
        ArchiveFile.bytes(
          'Takeout/YouTube and YouTube Music/playlists/Noche-videos.csv',
          utf8.encode('Video ID,Playlist Video Creation Timestamp\nabcdefghijk,2026-01-01T00:00:00+00:00\n'),
        ),
      )
      ..addFile(
        ArchiveFile.bytes('Takeout/YouTube and YouTube Music/playlists/Vacía-videos.csv', utf8.encode('Video ID\n')),
      )
      ..addFile(ArchiveFile.bytes('Takeout/archive_browser.html', utf8.encode('<html></html>')));
    final bundle = await _read(ZipEncoder().encodeBytes(archive), 'takeout-20261217.zip');
    expect(bundle.playlists.map((p) => p.name), ['Noche']);
    expect(bundle.playlists.single.songs.single.videoId, 'abcdefghijk');
  });

  test('Un zip cualquiera sigue diciendo que no es una copia', () async {
    final archive = Archive()..addFile(ArchiveFile.bytes('nada.txt', utf8.encode('hola')));
    expect(() => _read(ZipEncoder().encodeBytes(archive), 'x.zip'), throwsA(isA<ImportFormatException>()));
  });

  test('Un JSON que no es de ninguna app no se acepta', () async {
    expect(() => _read(utf8.encode('{"a":1}'), 'x.json'), throwsA(isA<ImportFormatException>()));
  });
}
