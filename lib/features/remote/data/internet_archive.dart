// l10n-ignore-file: direcciones, consultas y campos de la API del Internet Archive (no se muestran).
//
// «Música libre en FLAC»: discos del Internet Archive (https://archive.org) con una licencia que permite
// descargarlos y compartirlos (Creative Commons o dominio público). Sin cuenta ni datos del usuario: solo
// se consulta la búsqueda y los metadatos públicos cuando la persona abre la sección. Nunca otras tiendas
// ni conversiones de YouTube: solo los FLAC que el propio Internet Archive publica.
import 'dart:ui' show Color;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../models/track.dart';
import '../domain/media_server.dart';

/// La licencia de un disco. Solo existe si permite descargarlo y compartirlo.
class ArchiveLicense {
  const ArchiveLicense({required this.url, required this.code, required this.publicDomain});

  final String url;

  /// «CC BY-NC-ND 3.0», «CC0 1.0»… (vacío en dominio público).
  final String code;
  final bool publicDomain;

  /// La dirección en https, para abrirla.
  String get link => url.replaceFirst('http://', 'https://');
}

final _ccLicense = RegExp(r'creativecommons\.org/licenses/(by|by-sa|by-nd|by-nc|by-nc-sa|by-nc-nd)/(\d(?:\.\d)?)', caseSensitive: false);

/// La licencia de [url] si permite descargar y compartir: las seis Creative Commons (todas permiten
/// copiar la obra entera), CC0 y la marca de dominio público. Otra (o ninguna) → null: el disco no
/// se muestra.
ArchiveLicense? archiveLicense(String? url) {
  if (url == null || url.trim().isEmpty) return null;
  final clean = url.trim();
  final cc = _ccLicense.firstMatch(clean);
  if (cc != null) {
    return ArchiveLicense(url: clean, code: 'CC ${cc.group(1)!.toUpperCase()} ${cc.group(2)}', publicDomain: false);
  }
  if (RegExp(r'creativecommons\.org/publicdomain/zero/', caseSensitive: false).hasMatch(clean)) {
    return ArchiveLicense(url: clean, code: 'CC0 1.0', publicDomain: false);
  }
  if (RegExp(r'creativecommons\.org/publicdomain/mark/', caseSensitive: false).hasMatch(clean)) {
    return ArchiveLicense(url: clean, code: '', publicDomain: true);
  }
  return null;
}

/// Un disco en los resultados.
class ArchiveAlbum {
  const ArchiveAlbum({
    required this.identifier,
    required this.title,
    required this.creator,
    required this.license,
    this.year,
  });

  final String identifier;
  final String title;
  final String creator;
  final ArchiveLicense license;
  final String? year;

  String get coverUrl => 'https://archive.org/services/img/$identifier';
  String get pageUrl => 'https://archive.org/details/$identifier';
}

/// Un disco abierto: sus canciones en FLAC.
class ArchiveAlbumDetail {
  const ArchiveAlbumDetail({required this.album, required this.tracks, this.bitDepth24 = false});

  final ArchiveAlbum album;
  final List<Track> tracks;

  /// Trae FLAC de 24 bits.
  final bool bitDepth24;
}

const _colors = [0xFF7C5CFF, 0xFF22D3EE, 0xFFE8335F, 0xFFE8C26A, 0xFF2E9B3A, 0xFF8E1B2B];

/// El texto de un campo que puede venir como texto o como lista.
String? _text(Object? value) {
  if (value is String) return value.trim().isEmpty ? null : value.trim();
  if (value is List && value.isNotEmpty) return _text(value.first);
  if (value is num) return value.toString();
  return null;
}

/// «350.09» (segundos) o «05:50» / «1:02:03».
int parseArchiveLength(String? value) {
  if (value == null || value.isEmpty) return 0;
  if (value.contains(':')) {
    var seconds = 0.0;
    for (final part in value.split(':')) {
      seconds = seconds * 60 + (double.tryParse(part) ?? 0);
    }
    return (seconds * 1000).round();
  }
  return ((double.tryParse(value) ?? 0) * 1000).round();
}

/// «01», «3/12» → 1, 3.
int? parseArchiveTrackNumber(String? value) => value == null ? null : int.tryParse(value.split('/').first.trim());

class InternetArchiveClient {
  InternetArchiveClient({Dio? dio})
    : _dio = dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://archive.org',
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 20),
            ),
          );

  final Dio _dio;

  /// Solo audio con FLAC y una licencia Creative Commons o de dominio público.
  static const _base = 'mediatype:(audio) AND format:(Flac) AND licenseurl:(*creativecommons.org*)';

  /// Sin buscar nada: solo sellos de música. «Los más escuchados» de todo el archivo eran sermones, radio
  /// antigua y grabaciones policiales.
  static const _music = '$_base AND collection:(netlabels)';

  /// Lo hablado que el archivo también guarda como audio.
  static const _notSpoken = 'NOT collection:(radioprograms OR oldtimeradio OR podcasts OR audio_news OR audio_bookspoetry)';

  /// La consulta para [text]: solo letras, números y espacios (nada de sintaxis de búsqueda).
  static String queryFor(String text) {
    final words = text.replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ').trim();
    return words.isEmpty ? _music : '$_base AND $_notSpoken AND ($words)';
  }

  /// La dirección de la búsqueda (separada para las pruebas).
  static Uri searchUri(String text, {int rows = 40}) => Uri.https('archive.org', '/advancedsearch.php', {
    'q': queryFor(text),
    'fl[]': ['identifier', 'title', 'creator', 'licenseurl', 'year'],
    'sort[]': 'downloads desc',
    'rows': '$rows',
    'output': 'json',
  });

  /// Discos para [text] (vacío: los más escuchados). Ordenados por descargas.
  Future<List<ArchiveAlbum>> search(String text, {int rows = 40}) async {
    // La dirección se arma con Uri: Dio, con `fl[]`, agregaba otro par de corchetes y el archivo respondía 400.
    final response = await _dio.getUri<Map<String, dynamic>>(searchUri(text, rows: rows));
    final docs = (response.data?['response'] as Map?)?['docs'] as List? ?? const [];
    return [
      for (final doc in docs.whereType<Map>())
        if (archiveLicense(_text(doc['licenseurl'])) case final license?)
          ArchiveAlbum(
            identifier: doc['identifier'] as String,
            title: _text(doc['title']) ?? doc['identifier'] as String,
            creator: _text(doc['creator']) ?? '',
            license: license,
            year: _text(doc['year']),
          ),
    ];
  }

  /// El disco con sus canciones en FLAC. null si ya no tiene una licencia que permita descargarlo.
  Future<ArchiveAlbumDetail?> album(String identifier) async {
    final response = await _dio.get<Map<String, dynamic>>('/metadata/$identifier');
    return parseArchiveMetadata(identifier, response.data ?? const {});
  }

  /// Arma el disco desde la respuesta de `/metadata` (separado para las pruebas).
  static ArchiveAlbumDetail? parseArchiveMetadata(String identifier, Map<String, dynamic> data) {
    final meta = data['metadata'] as Map? ?? const {};
    final license = archiveLicense(_text(meta['licenseurl']));
    if (license == null) {
      debugPrint('=== MUSICA LIBRE: $identifier sin licencia que permita descargar; no se muestra ===');
      return null;
    }
    final album = ArchiveAlbum(
      identifier: identifier,
      title: _text(meta['title']) ?? identifier,
      creator: _text(meta['creator']) ?? '',
      license: license,
      year: _text(meta['year']) ?? _text(meta['date'])?.split('-').first,
    );
    final files = (data['files'] as List? ?? const []).whereType<Map>().toList();
    // Los datos (título, número, duración) a veces están en el MP3 derivado o en el original: por nombre base.
    String base(String name) {
      final dot = name.lastIndexOf('.');
      return dot > 0 ? name.substring(0, dot) : name;
    }

    final byBase = <String, List<Map>>{};
    for (final file in files) {
      final name = file['name'] as String? ?? '';
      byBase.putIfAbsent(base(name), () => []).add(file);
      final original = _text(file['original']);
      if (original != null && base(original) != base(name)) byBase.putIfAbsent(base(original), () => []).add(file);
    }
    String? field(Map file, String key) {
      final own = _text(file[key]);
      if (own != null) return own;
      for (final other in byBase[base(file['name'] as String)] ?? const <Map>[]) {
        final value = _text(other[key]);
        if (value != null) return value;
      }
      return null;
    }

    // Con FLAC de 24 bits (el original), solo esos: el «Flac» de 16 bits es una copia derivada.
    String format(Map f) => (f['format'] as String? ?? '').toLowerCase();
    final bit24 = files.any((f) => format(f) == '24bit flac');
    final flacs = files.where((f) => format(f) == (bit24 ? '24bit flac' : 'flac')).toList();
    final tracks = <Track>[];
    for (final (index, file) in flacs.indexed) {
      final name = file['name'] as String;
      final number = parseArchiveTrackNumber(field(file, 'track'));
      final encoded = name.split('/').map(Uri.encodeComponent).join('/');
      tracks.add(
        Track(
          id: archiveTrackId(identifier, name),
          title: field(file, 'title') ?? titleFromFileName(name.replaceAll(RegExp(r'^.*?_-_\d+_-_'), '')),
          artist: field(file, 'creator') ?? field(file, 'artist') ?? album.creator,
          album: album.title,
          coverColor: Color(_colors[index % _colors.length]),
          audioUrl: 'https://archive.org/download/$identifier/$encoded',
          source: TrackSource.remote,
          thumbnailUrl: album.coverUrl,
          durationMs: parseArchiveLength(field(file, 'length')),
          sizeBytes: int.tryParse(_text(file['size']) ?? ''),
          trackNumber: number,
          year: int.tryParse(album.year ?? ''),
        ),
      );
    }
    tracks.sort((a, b) {
      final byNumber = (a.trackNumber ?? 9999).compareTo(b.trackNumber ?? 9999);
      return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
    });
    return ArchiveAlbumDetail(album: album, tracks: tracks, bitDepth24: bit24);
  }
}
