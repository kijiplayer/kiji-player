import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'kiji_theme.dart';

/// Un tema del catálogo de la tienda de estilos (`themes/catalog.json` del repo oficial).
@immutable
class CatalogTheme {
  const CatalogTheme({
    required this.id,
    required this.file,
    required this.sha256,
    required this.size,
    this.theme,
  });

  /// Solo minúsculas, números y guiones (también es el nombre del archivo).
  final String id;
  final String file;

  /// SHA-256 del archivo, en hexadecimal: lo bajado tiene que coincidir antes de abrirlo.
  final String sha256;
  final int size;

  /// El tema ya bajado y revisado (los de texto se bajan al abrir la tienda, para la vista previa;
  /// los que traen imagen, recién al instalarlos).
  final KijiTheme? theme;

  CatalogTheme withTheme(KijiTheme theme) => CatalogTheme(id: id, file: file, sha256: sha256, size: size, theme: theme);
}

/// El catálogo de la tienda de estilos: una lista de temas (solo datos, `.kijitheme`) en la carpeta
/// `themes/` del repo oficial, revisados en cada PR por `test/theme_catalog_test.dart`.
///
/// Kiji solo lo pide cuando se abre la tienda (nunca solo): una descarga simple de GitHub, sin
/// identificadores ni nada del usuario. Cada archivo se comprueba con su SHA-256 del catálogo y se
/// vuelve a revisar como cualquier `.kijitheme` (contraste incluido) antes de aplicarlo.
class ThemeCatalog {
  ThemeCatalog({Dio? dio, String? baseUrl})
    : _dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 30))),
      baseUrl = baseUrl ?? defaultBaseUrl;

  /// Para probar contra un catálogo propio (por ejemplo, `http://127.0.0.1:8787/themes/`).
  static const _override = String.fromEnvironment('KIJI_THEMES_URL');
  static const defaultBaseUrl = _override == ''
      ? 'https://raw.githubusercontent.com/kijiplayer/kiji-player/master/themes/'
      : _override;
  static const catalogFile = 'catalog.json';
  static const catalogVersion = 1;

  /// Topes: cuántos temas se listan y cuánto puede pesar uno con imagen.
  static const maxThemes = 200;
  static const maxFileBytes = KijiTheme.maxImageBytes + 1024 * 1024;

  final Dio _dio;
  final String baseUrl;

  static final _id = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');
  static final _sha = RegExp(r'^[0-9a-f]{64}$');

  /// Lee `catalog.json`. Las entradas raras se saltan; un catálogo roto da una lista vacía.
  static List<CatalogTheme> parse(String text) {
    try {
      final json = jsonDecode(text);
      if (json is! Map || json['kiji_themes'] != catalogVersion || json['themes'] is! List) return const [];
      final seen = <String>{};
      return [
        for (final entry in (json['themes'] as List).take(maxThemes))
          if (entry is Map &&
              entry['id'] is String &&
              _id.hasMatch(entry['id'] as String) &&
              entry['id'].length <= 48 &&
              entry['file'] == '${entry['id']}${KijiTheme.extension}' &&
              entry['sha256'] is String &&
              _sha.hasMatch(entry['sha256'] as String) &&
              entry['size'] is int &&
              (entry['size'] as int) > 0 &&
              (entry['size'] as int) <= maxFileBytes &&
              seen.add(entry['id'] as String))
            CatalogTheme(
              id: entry['id'] as String,
              file: entry['file'] as String,
              sha256: entry['sha256'] as String,
              size: entry['size'] as int,
            ),
      ];
    } catch (error) {
      debugPrint('=== TIENDA: el catálogo no se pudo leer: ${error.runtimeType} ===');
      return const [];
    }
  }

  /// Comprueba [bytes] contra la entrada del catálogo y los abre como tema (null si algo no cuadra).
  static KijiTheme? verify(CatalogTheme entry, Uint8List bytes) {
    if (bytes.length != entry.size || sha256.convert(bytes).toString() != entry.sha256) {
      debugPrint('=== TIENDA: ${entry.id} no coincide con el catálogo ===');
      return null;
    }
    final theme = KijiTheme.decode(bytes);
    if (theme == null || !theme.isCommunity) return null;
    return theme;
  }

  Future<Uint8List> _get(String name, int limit) async {
    final response = await _dio.get<List<int>>(
      '$baseUrl$name',
      options: Options(responseType: ResponseType.bytes, headers: const {'Accept': '*/*'}),
    );
    final data = response.data ?? const <int>[];
    if (data.length > limit) throw const FormatException('demasiado grande'); // l10n-ignore
    return Uint8List.fromList(data);
  }

  /// El catálogo con la vista previa de los temas de texto (los chicos). null si no se pudo bajar.
  Future<List<CatalogTheme>?> load() async {
    try {
      final list = parse(utf8.decode(await _get(catalogFile, 512 * 1024)));
      final out = <CatalogTheme>[];
      for (final entry in list) {
        if (entry.size > KijiTheme.maxJsonBytes) {
          out.add(entry);
          continue;
        }
        try {
          final theme = verify(entry, await _get(entry.file, KijiTheme.maxJsonBytes));
          if (theme != null) out.add(entry.withTheme(theme));
        } catch (error) {
          debugPrint('=== TIENDA: no se pudo bajar ${entry.id}: ${error.runtimeType} ===');
        }
      }
      debugPrint('=== TIENDA: catálogo con ${out.length} temas ===');
      return out;
    } catch (error) {
      debugPrint('=== TIENDA: el catálogo no se pudo bajar: ${error.runtimeType} ===');
      return null;
    }
  }

  /// Baja (si hace falta) y comprueba un tema para instalarlo. null si no se pudo o no cuadra.
  Future<KijiTheme?> fetch(CatalogTheme entry) async {
    if (entry.theme != null) return entry.theme;
    try {
      return verify(entry, await _get(entry.file, maxFileBytes));
    } catch (error) {
      debugPrint('=== TIENDA: no se pudo bajar ${entry.id}: ${error.runtimeType} ===');
      return null;
    }
  }
}
