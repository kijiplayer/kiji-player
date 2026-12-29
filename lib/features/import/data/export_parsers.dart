// l10n-ignore-file: nombres de campos y de archivos de las exportaciones (no se muestran).
//
// Archivos que exportan las propias apps (sin claves, sin iniciar sesión en ningún lado):
// - Spotify, «Descargar tus datos» (Privacidad de la cuenta): `Playlist1.json` (playlists) y
//   `YourLibrary.json` (canciones guardadas → me gusta), sueltos o dentro del zip.
// - Apple Music / iTunes: «Exportar playlist» o «Exportar biblioteca» (`.xml`, plist) y el `.txt` (texto
//   separado por tabulaciones, a veces en UTF-16); también `Apple Music Library Tracks.json` del pedido
//   de datos a Apple (privacy.apple.com).
// - Google Takeout de YouTube Music en zip: cada `.csv` de `playlists/` es una playlist.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../domain/imported.dart';

/// Texto de un archivo: UTF-8 (con o sin BOM) o UTF-16 con BOM (el `.txt` de Apple Music en Windows).
String decodeExportText(Uint8List bytes) {
  if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) return _utf16(bytes.sublist(2), little: true);
  if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) return _utf16(bytes.sublist(2), little: false);
  final start = bytes.length >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF ? 3 : 0;
  try {
    return utf8.decode(bytes.sublist(start));
  } on FormatException {
    return latin1.decode(bytes.sublist(start));
  }
}

String _utf16(Uint8List bytes, {required bool little}) {
  final data = ByteData.sublistView(bytes);
  final units = [for (var i = 0; i + 1 < bytes.length; i += 2) data.getUint16(i, little ? Endian.little : Endian.big)];
  return String.fromCharCodes(units);
}

String? _clean(Object? value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty ? null : text;
}

// ---------------------------------------------------------------------------
// Spotify
// ---------------------------------------------------------------------------

/// Si [json] es un archivo de «Descargar tus datos» de Spotify.
bool isSpotifyDataJson(Object? json) =>
    json is Map && ((json['playlists'] is List) || (json['tracks'] is List && json.containsKey('albums')));

/// Lee `Playlist1.json` y/o `YourLibrary.json` (ya decodificados) en un solo paquete.
ImportBundle parseSpotifyData(List<Object?> files) {
  final playlists = <ImportedPlaylist>[];
  final liked = <ImportedSong>[];
  for (final json in files) {
    if (json is! Map) continue;
    for (final playlist in (json['playlists'] as List? ?? const []).whereType<Map>()) {
      final songs = <ImportedSong>[];
      for (final item in (playlist['items'] as List? ?? const []).whereType<Map>()) {
        // Canciones; los episodios de pódcast y los archivos locales de Spotify no se importan.
        final track = item['track'];
        if (track is! Map) continue;
        final song = ImportedSong(
          title: _clean(track['trackName']),
          artist: _clean(track['artistName']),
          album: _clean(track['albumName']),
        );
        if (song.isUsable) songs.add(song);
      }
      final name = _clean(playlist['name']) ?? 'Spotify';
      if (songs.isNotEmpty) playlists.add(ImportedPlaylist(name, songs));
    }
    for (final track in (json['tracks'] as List? ?? const []).whereType<Map>()) {
      final song = ImportedSong(
        title: _clean(track['track']),
        artist: _clean(track['artist']),
        album: _clean(track['album']),
      );
      if (song.isUsable) liked.add(song);
    }
  }
  return ImportBundle(source: 'Spotify (Descargar tus datos)', playlists: playlists, liked: liked);
}

// ---------------------------------------------------------------------------
// Apple Music / iTunes
// ---------------------------------------------------------------------------

/// Un valor de plist (dict, array, string, integer, true/false…).
Object? _plistValue(XmlElement element) {
  switch (element.localName) {
    case 'dict':
      final map = <String, Object?>{};
      String? key;
      for (final child in element.childElements) {
        if (child.localName == 'key') {
          key = child.innerText;
        } else if (key != null) {
          map[key] = _plistValue(child);
          key = null;
        }
      }
      return map;
    case 'array':
      return [for (final child in element.childElements) _plistValue(child)];
    case 'integer':
      return int.tryParse(element.innerText.trim());
    case 'real':
      return double.tryParse(element.innerText.trim());
    case 'true':
      return true;
    case 'false':
      return false;
    default:
      return element.innerText;
  }
}

/// Si [text] es un plist de Apple Music/iTunes.
bool isApplePlist(String text) => text.contains('<plist') && text.contains('<key>Tracks</key>');

/// La exportación `.xml` de Apple Music / iTunes: sus playlists (sin las automáticas del sistema). Si no
/// trae playlists propias (se exportó la biblioteca), toda la biblioteca como una playlist [name].
ImportBundle parseApplePlist(String text, {required String name}) {
  final document = XmlDocument.parse(text);
  final root = document.rootElement.childElements.firstOrNull;
  final plist = root == null ? null : _plistValue(root);
  if (plist is! Map) return const ImportBundle(source: 'Apple Music (.xml)');
  final tracks = <String, ImportedSong>{};
  final order = <String>[];
  for (final entry in (plist['Tracks'] as Map? ?? const {}).entries) {
    final track = entry.value;
    if (track is! Map) continue;
    final song = ImportedSong(
      title: _clean(track['Name']),
      artist: _clean(track['Artist']) ?? _clean(track['Album Artist']),
      album: _clean(track['Album']),
      durationMs: track['Total Time'] is int ? track['Total Time'] as int : null,
    );
    if (!song.isUsable) continue;
    tracks['${entry.key}'] = song;
    order.add('${entry.key}');
  }
  final playlists = <ImportedPlaylist>[];
  for (final playlist in (plist['Playlists'] as List? ?? const []).whereType<Map>()) {
    // «Biblioteca», «Música», «Comprado»… las arma Apple: no son del usuario.
    if (playlist['Master'] == true || playlist['Distinguished Kind'] != null || playlist['Folder'] == true) continue;
    final songs = [
      for (final item in (playlist['Playlist Items'] as List? ?? const []).whereType<Map>())
        ?tracks['${item['Track ID']}'],
    ];
    if (songs.isNotEmpty) playlists.add(ImportedPlaylist(_clean(playlist['Name']) ?? name, songs));
  }
  if (playlists.isEmpty && order.isNotEmpty) playlists.add(ImportedPlaylist(name, [for (final id in order) tracks[id]!]));
  return ImportBundle(source: 'Apple Music (.xml)', playlists: playlists);
}

int? _columnOf(List<String> header, List<String> names) {
  final normalized = [for (final h in header) h.trim().toLowerCase()];
  for (final name in names) {
    final i = normalized.indexOf(name);
    if (i != -1) return i;
  }
  return null;
}

/// Si [text] es el `.txt` de Apple Music (tabulaciones, con Nombre/Name y Artista/Artist).
bool isAppleText(String text) {
  final header = text.split(RegExp(r'\r?\n|\r')).first.split('\t');
  return header.length >= 3 &&
      _columnOf(header, ['name', 'nombre', 'nom', 'título']) != null &&
      _columnOf(header, ['artist', 'artista', 'artiste']) != null;
}

/// El `.txt` de «Exportar playlist» de Apple Music / iTunes.
ImportBundle parseAppleText(String text, {required String name}) {
  final lines = text.split(RegExp(r'\r?\n|\r')).where((l) => l.trim().isNotEmpty).toList();
  final header = lines.first.split('\t');
  final titleCol = _columnOf(header, ['name', 'nombre', 'nom', 'título']);
  final artistCol = _columnOf(header, ['artist', 'artista', 'artiste']);
  final albumCol = _columnOf(header, ['album', 'álbum']);
  final timeCol = _columnOf(header, ['time', 'duración', 'tiempo', 'durée']);
  String? cell(List<String> row, int? col) => col == null || col >= row.length ? null : _clean(row[col]);
  final songs = <ImportedSong>[];
  for (final line in lines.skip(1)) {
    final row = line.split('\t');
    final seconds = int.tryParse(cell(row, timeCol) ?? '');
    final song = ImportedSong(
      title: cell(row, titleCol),
      artist: cell(row, artistCol),
      album: cell(row, albumCol),
      durationMs: seconds == null ? null : seconds * 1000,
    );
    if (song.isUsable) songs.add(song);
  }
  return ImportBundle(
    source: 'Apple Music (.txt)',
    playlists: songs.isEmpty ? const [] : [ImportedPlaylist(name, songs)],
  );
}

/// Si [json] es `Apple Music Library Tracks.json` (pedido de datos a Apple).
bool isAppleLibraryJson(Object? json) =>
    json is List && json.whereType<Map>().take(5).any((m) => m.containsKey('Title') && m.containsKey('Artist'));

ImportBundle parseAppleLibraryJson(List<Object?> json, {required String name}) {
  final songs = <ImportedSong>[];
  for (final track in json.whereType<Map>()) {
    final duration = track['Track Duration'];
    final song = ImportedSong(
      title: _clean(track['Title']),
      artist: _clean(track['Artist']),
      album: _clean(track['Album']),
      durationMs: duration is int ? duration : null,
    );
    if (song.isUsable) songs.add(song);
  }
  return ImportBundle(
    source: 'Apple Music (privacy.apple.com)',
    playlists: songs.isEmpty ? const [] : [ImportedPlaylist(name, songs)],
  );
}

// ---------------------------------------------------------------------------
// Zip: «Descargar tus datos» de Spotify y Google Takeout
// ---------------------------------------------------------------------------

/// Lo que se puede leer de un zip que no es un `.backup`: los JSON de Spotify o los CSV de Takeout.
/// null si no trae nada de eso. [csv] lee un CSV de playlist (el lector de siempre).
ImportBundle? parseExportZip(Archive archive, {required ImportBundle Function(String text, String name) csv}) {
  final files = archive.files.where((f) => f.isFile).toList();
  final spotify = <Object?>[];
  for (final file in files) {
    final base = p.basename(file.name);
    if (!base.toLowerCase().endsWith('.json')) continue;
    if (!RegExp(r'^(Playlist\d*|YourLibrary)\.json$', caseSensitive: false).hasMatch(base)) continue;
    try {
      final json = jsonDecode(decodeExportText(Uint8List.fromList(file.content as List<int>)));
      if (isSpotifyDataJson(json)) spotify.add(json);
    } on FormatException {
      continue;
    }
  }
  if (spotify.isNotEmpty) return parseSpotifyData(spotify);

  final playlists = <ImportedPlaylist>[];
  for (final file in files) {
    final path = file.name.replaceAll('\\', '/').toLowerCase();
    if (!path.endsWith('.csv') || !path.contains('/playlists/')) continue;
    try {
      // «Mi lista-videos.csv» / «Mi lista videos.csv» → «Mi lista».
      final name = p
          .basenameWithoutExtension(file.name)
          .replaceAll(RegExp(r'[-\s]+(videos|vídeos|video)$', caseSensitive: false), '')
          .trim();
      final bundle = csv(decodeExportText(Uint8List.fromList(file.content as List<int>)), name);
      playlists.addAll(bundle.playlists);
    } on ImportFormatException {
      continue; // Un CSV vacío (playlist sin canciones) no frena el resto.
    }
  }
  if (playlists.isNotEmpty) return ImportBundle(source: 'Google Takeout (.zip)', playlists: playlists);
  return null;
}
