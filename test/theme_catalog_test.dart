import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/style/data/kiji_theme.dart';
import 'package:kiji_player/features/style/data/theme_catalog.dart';
import 'package:kiji_player/theme/kiji_tokens.dart';

/// Tienda de estilos (1.0): el formato `.kijitheme`, el catálogo del repo y la revisión de cada tema.
void main() {
  Map<String, Object?> good() => {
    'kiji_theme': 2,
    'name': 'Bruma Inventada',
    'author': 'Glass Harbor',
    'style': 'marea',
    'font': 'inter',
    'colors': {'background': '#101820', 'text': '#f4f7fb', 'muted': '#a7b4c4', 'accent': '#46c2ff'},
  };
  Uint8List bytesOf(Map<String, Object?> json) => Uint8List.fromList(utf8.encode(jsonEncode(json)));

  group('El archivo .kijitheme', () {
    test('Un tema de texto se lee, con su paleta, y va y vuelve igual', () {
      final theme = KijiTheme.decode(bytesOf(good()))!;
      expect((theme.name, theme.author, theme.style, theme.font), ('Bruma Inventada', 'Glass Harbor', 'marea', 'inter'));
      expect(theme.palette.background, const Color(0xFF101820));
      expect(theme.palette.readabilityProblems, isEmpty);
      final again = KijiTheme.decode(theme.encode())!;
      expect(again.name, theme.name);
      expect(again.colors, theme.colors);
      // Sin imagen, el archivo es el JSON (se puede leer y revisar en un PR).
      expect(utf8.decode(theme.encode()).trimLeft(), startsWith('{'));
    });

    test('Con imagen de fondo es un ZIP, y también se lee', () {
      final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3]);
      final json = utf8.encode(jsonEncode({...good(), 'background': 'fondo.png'}));
      final archive = Archive()
        ..addFile(ArchiveFile('tema.json', json.length, json))
        ..addFile(ArchiveFile('fondo.png', png.length, png));
      final theme = KijiTheme.decode(Uint8List.fromList(ZipEncoder().encodeBytes(archive)))!;
      expect(theme.imageBytes, png);
      expect(theme.isCommunity, isTrue);
    });

    test('Aplicarlo guarda sus colores para su estilo; un .kiji viejo los quita', () {
      final applied = KijiTheme.decode(bytesOf(good()))!.applyTo(const AppSettings());
      expect(applied.style, 'marea');
      expect(applied.themeColors?.name, 'Bruma Inventada');
      expect(applied.themeColors?.colors['accent'], 0xFF46C2FF);
      // Se guarda y se vuelve a leer.
      expect(AppSettings.fromJson(applied.toJson()).themeColors, applied.themeColors);
      final old = KijiTheme.fromSettings(const AppSettings()).encode();
      expect(KijiTheme.decode(old)!.applyTo(applied).themeColors, isNull);
    });

    test('Lo que no es un tema, o trae algo de más, no se aplica', () {
      for (final bad in <Map<String, Object?>>[
        {...good(), 'kiji_theme': 3},
        {...good(), 'name': ''},
        {...good(), 'name': 'x' * 41},
        {...good(), 'name': 'Con\nsalto'},
        {...good(), 'style': 'otro'},
        {...good(), 'font': 'ComicSans'},
        {...good(), 'script': 'alert(1)'},
        {...good(), 'colors': {'background': '#101820', 'text': '#f4f7fb', 'muted': '#a7b4c4'}},
        {...good(), 'colors': {'background': 'red', 'text': '#f4f7fb', 'muted': '#a7b4c4', 'accent': '#46c2ff'}},
        {...good(), 'colors': {'background': '#101820', 'text': '#f4f7fb', 'muted': '#a7b4c4', 'accent': '#46c2ff', 'shader': '#000000'}},
        // Sin ZIP no hay imagen.
        {...good(), 'background': 'fondo.png'},
      ]) {
        final result = KijiTheme.inspect(bytesOf(bad));
        expect(result.theme, isNull, reason: '$bad');
        expect(result.problem, ThemeProblem.notATheme, reason: '$bad');
      }
      expect(KijiTheme.inspect(Uint8List.fromList([1, 2, 3])).problem, ThemeProblem.notATheme);
    });

    test('Un tema cuyo texto no se leería se rechaza (no se aplica)', () {
      final gray = {
        ...good(),
        'colors': {'background': '#777777', 'text': '#888888', 'muted': '#999999', 'accent': '#46c2ff'},
      };
      final result = KijiTheme.inspect(bytesOf(gray));
      expect(result.theme, isNull);
      expect(result.problem, ThemeProblem.unreadable);
    });
  });

  group('El catálogo', () {
    test('Las entradas raras se saltan y un catálogo roto da una lista vacía', () {
      final sha = 'a' * 64;
      final list = ThemeCatalog.parse(jsonEncode({
        'kiji_themes': 1,
        'themes': [
          {'id': 'bien', 'file': 'bien.kijitheme', 'size': 10, 'sha256': sha},
          {'id': 'bien', 'file': 'bien.kijitheme', 'size': 10, 'sha256': sha}, // repetido
          {'id': '../fuera', 'file': '../fuera.kijitheme', 'size': 10, 'sha256': sha},
          {'id': 'otro', 'file': 'otro.js', 'size': 10, 'sha256': sha},
          {'id': 'grande', 'file': 'grande.kijitheme', 'size': 1 << 30, 'sha256': sha},
          {'id': 'sinhash', 'file': 'sinhash.kijitheme', 'size': 10, 'sha256': 'nope'},
        ],
      }));
      expect(list.map((e) => e.id), ['bien']);
      expect(ThemeCatalog.parse('{'), isEmpty);
      expect(ThemeCatalog.parse(jsonEncode({'kiji_themes': 9, 'themes': []})), isEmpty);
    });

    test('Un archivo que no coincide con su SHA-256 no se abre', () {
      final bytes = bytesOf(good());
      final entry = CatalogTheme(id: 'bruma', file: 'bruma.kijitheme', sha256: sha256.convert(bytes).toString(), size: bytes.length);
      expect(ThemeCatalog.verify(entry, bytes)?.name, 'Bruma Inventada');
      final changed = Uint8List.fromList([...bytes]..[bytes.length - 2] = 0x20);
      expect(ThemeCatalog.verify(entry, changed), isNull);
    });

    test('Baja el catálogo y la vista previa de los temas de texto; sin conexión da null', () async {
      final bytes = bytesOf(good());
      final catalog = jsonEncode({
        'kiji_themes': 1,
        'themes': [
          {'id': 'bruma', 'file': 'bruma.kijitheme', 'size': bytes.length, 'sha256': sha256.convert(bytes).toString()},
          {'id': 'falso', 'file': 'falso.kijitheme', 'size': bytes.length, 'sha256': 'b' * 64},
        ],
      });
      final asked = <String>[];
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((path) {
          asked.add(path);
          return switch (path) {
            '/themes/catalog.json' => utf8.encode(catalog),
            '/themes/bruma.kijitheme' || '/themes/falso.kijitheme' => bytes,
            _ => null,
          };
        });
      final list = await ThemeCatalog(dio: dio, baseUrl: 'https://example.invalid/themes/').load();
      expect(list!.map((e) => e.id), ['bruma'], reason: 'el falso no coincide con su SHA-256');
      expect(list.single.theme!.name, 'Bruma Inventada');
      expect(asked.first, '/themes/catalog.json');

      final offline = Dio()..httpClientAdapter = _FakeAdapter((_) => null);
      expect(await ThemeCatalog(dio: offline, baseUrl: 'https://example.invalid/themes/').load(), isNull);
    });
  });

  // Corre en el CI de cada PR: un tema propuesto que no cumple deja el CI en rojo.
  group('La carpeta themes/ del repo', () {
    final dir = Directory('themes');
    final catalog = ThemeCatalog.parse(File('themes/catalog.json').readAsStringSync());
    final files = dir.listSync().whereType<File>().map((f) => f.uri.pathSegments.last).toSet();

    test('Solo temas, el catálogo y la guía', () {
      for (final name in files) {
        expect(
          name.endsWith(KijiTheme.extension) || const {'catalog.json', 'README.md', 'README.en.md'}.contains(name),
          isTrue,
          reason: '$name no va en themes/',
        );
      }
      expect(dir.listSync().whereType<Directory>(), isEmpty, reason: 'sin subcarpetas');
    });

    test('El catálogo lista todos los temas y nada más (dart run tool/themes_catalog.dart)', () {
      final raw = jsonDecode(File('themes/catalog.json').readAsStringSync()) as Map;
      expect(catalog.length, (raw['themes'] as List).length, reason: 'todas las entradas son válidas');
      expect(catalog.map((e) => e.file).toSet(), files.where((f) => f.endsWith(KijiTheme.extension)).toSet());
      expect(catalog, isNotEmpty);
    });

    for (final entry in catalog) {
      test('${entry.id}: coincide con el catálogo, es un tema y se lee', () {
        final bytes = File('themes/${entry.file}').readAsBytesSync();
        final theme = ThemeCatalog.verify(entry, bytes);
        expect(theme, isNotNull, reason: 'tamaño, SHA-256 o formato');
        expect(theme!.palette.readabilityProblems, isEmpty);
        expect(KijiStyle.parse(theme.style).name, theme.style);
      });
    }
  });
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.answer);

  final List<int>? Function(String path) answer;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final body = answer(options.uri.path);
    if (body == null) {
      throw DioException.connectionError(requestOptions: options, reason: 'sin conexión');
    }
    return ResponseBody.fromBytes(body, 200);
  }

  @override
  void close({bool force = false}) {}
}
