import 'dart:convert';
import 'dart:ui' show Color;

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';

import '../../../theme/kiji_tokens.dart';
import '../../settings/domain/app_settings.dart';

/// Por qué no se aplica un archivo de tema.
enum ThemeProblem {
  /// No es un tema de Kiji (o está roto, o trae algo que un tema no lleva).
  notATheme,

  /// Es un tema, pero con sus colores el texto no se leería (contraste menor a 4,5:1).
  unreadable,
}

/// Un tema de Kiji compartible. Solo datos (nunca código): al abrirlo se revisa todo y lo que no
/// sea válido no se aplica.
///
/// - `.kiji` (0.8, versión 1): un ZIP con `tema.json` (estilo, tema, acento, letra y fondo) y, si
///   se quiere, la imagen de fondo.
/// - `.kijitheme` (1.0, versión 2, la tienda de estilos): lo mismo más [name], [author] y
///   [colors] propios. Sin imagen es el `tema.json` solo (texto: fácil de revisar en el catálogo);
///   con imagen, un ZIP como el `.kiji`.
class KijiTheme {
  const KijiTheme({
    required this.style,
    required this.theme,
    required this.accent,
    required this.font,
    required this.blur,
    required this.opacity,
    this.customAccent,
    this.imageName,
    this.imageBytes,
    this.name,
    this.author,
    this.colors,
  });

  static const version = 1;

  /// Versión de los temas con nombre y colores propios (`.kijitheme`).
  static const communityVersion = 2;
  static const extension = '.kijitheme';

  /// Topes de un tema de la comunidad: nombre y autor cortos, `tema.json` chico.
  static const maxNameLength = 40;
  static const maxJsonBytes = 64 * 1024;
  static const fileName = 'tema.json';

  /// Tope de la imagen de fondo dentro del tema.
  static const maxImageBytes = 15 * 1024 * 1024;
  static const imageExtensions = ['.png', '.jpg', '.jpeg', '.webp', '.gif'];

  final String style;
  final String theme;
  final String accent;
  final int? customAccent;
  final String font;
  final double blur;
  final double opacity;

  /// La imagen de fondo (opcional; los videos no van en un tema).
  final String? imageName;
  final Uint8List? imageBytes;

  /// Nombre y autor (texto libre y corto; solo se muestran). Versión 2.
  final String? name;
  final String? author;

  /// Colores propios, ya revisados (ver [ThemeColors.keys]). Versión 2.
  final Map<String, int>? colors;

  bool get isCommunity => name != null;

  factory KijiTheme.fromSettings(AppSettings s, {String? imageName, Uint8List? imageBytes}) => KijiTheme(
    style: s.style,
    theme: s.theme,
    accent: s.accent,
    customAccent: s.customAccentColor?.toARGB32(),
    font: s.font,
    blur: s.backgroundBlur,
    opacity: s.backgroundOpacity,
    imageName: imageName,
    imageBytes: imageBytes,
  );

  /// Los ajustes con este tema aplicado (el fondo se copia aparte). Uno sin colores propios quita
  /// los de un tema de la comunidad anterior.
  AppSettings applyTo(AppSettings s) => s.copyWith(
    style: style,
    theme: theme,
    accent: accent,
    customAccent: customAccent,
    font: font,
    backgroundBlur: blur,
    backgroundOpacity: opacity,
    themeColors: colors == null ? null : ThemeColors(name: name ?? '', style: style, colors: colors!),
    clearThemeColors: colors == null,
  );

  /// La paleta con la que se vería (para la vista previa y para revisar que se lea).
  KijiPalette get palette {
    final base = KijiPalette.forStyle(
      KijiStyle.parse(style),
      theme: theme,
      accent: accent,
      custom: customAccent == null ? null : Color(customAccent!),
    );
    return colors == null ? base : KijiPalette.fromColors(base, colors!);
  }

  Map<String, dynamic> toJson() => {
    'kiji_theme': isCommunity ? communityVersion : version,
    'name': ?name,
    'author': ?author,
    'style': style,
    'theme': theme,
    'accent': accent,
    if (customAccent != null) 'customAccent': '#${(customAccent! & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
    'font': font,
    'backgroundBlur': blur,
    'backgroundOpacity': opacity,
    'background': ?imageName,
    if (colors != null)
      'colors': {
        for (final e in colors!.entries) e.key: '#${(e.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
      },
  };

  /// El archivo: un `.kijitheme` de texto si es de la comunidad y no trae imagen; si no, un ZIP.
  Uint8List encode() {
    if (isCommunity && imageBytes == null) {
      return Uint8List.fromList(utf8.encode('${const JsonEncoder.withIndent('  ').convert(toJson())}\n'));
    }
    final archive = Archive();
    final json = utf8.encode(const JsonEncoder.withIndent('  ').convert(toJson()));
    archive.addFile(ArchiveFile(fileName, json.length, json));
    if (imageName != null && imageBytes != null) {
      archive.addFile(ArchiveFile(imageName!, imageBytes!.length, imageBytes!));
    }
    return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
  }

  /// Lee un `.kiji` o un `.kijitheme`. null si no es un tema válido o no se leería (cualquier
  /// problema: se ignora, sin avisos técnicos).
  static KijiTheme? decode(Uint8List bytes) => inspect(bytes).theme;

  /// Lee y revisa un archivo de tema: el tema, o por qué no se aplica.
  static ({KijiTheme? theme, ThemeProblem? problem}) inspect(Uint8List bytes) {
    final theme = _read(bytes);
    if (theme == null) return (theme: null, problem: ThemeProblem.notATheme);
    final problems = theme.palette.readabilityProblems;
    if (theme.colors != null && problems.isNotEmpty) {
      debugPrint('=== TEMA: no se lee bien (${problems.join(', ')}) ===');
      return (theme: null, problem: ThemeProblem.unreadable);
    }
    return (theme: theme, problem: null);
  }

  static KijiTheme? _read(Uint8List bytes) {
    // Un `.kijitheme` sin imagen es el JSON solo (empieza con "{", quizás tras espacios o un BOM).
    final text = bytes.length <= maxJsonBytes ? _asJsonText(bytes) : null;
    if (text != null) {
      try {
        final json = jsonDecode(text);
        // Sin ZIP no hay dónde llevar una imagen.
        if (json is! Map || json['background'] != null) return null;
        return _fromJson(json, null);
      } catch (error) {
        debugPrint('=== TEMA: el archivo no es un tema de Kiji: ${error.runtimeType} ===');
        return null;
      }
    }
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      // Solo el tema y como mucho una imagen; nada de carpetas ni rutas.
      if (archive.files.length > 2 || archive.files.any((f) => !f.isFile || f.name.contains(RegExp(r'[\\/]')))) {
        return null;
      }
      final jsonFile = archive.findFile(fileName);
      if (jsonFile == null || jsonFile.size > maxJsonBytes) return null;
      final json = jsonDecode(utf8.decode(jsonFile.content));
      if (json is! Map) return null;
      return _fromJson(json, archive);
    } catch (error) {
      debugPrint('=== TEMA: el archivo no es un tema de Kiji: ${error.runtimeType} ===');
      return null;
    }
  }

  static String? _asJsonText(Uint8List bytes) {
    try {
      final text = utf8.decode(bytes).replaceFirst('\uFEFF', ''); // l10n-ignore
      return text.trimLeft().startsWith('{') ? text : null;
    } on FormatException {
      return null;
    }
  }

  static final _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

  /// Un texto corto, sin saltos ni caracteres de control (se muestra tal cual en la tienda).
  static String? _label(Object? value) {
    if (value is! String) return null;
    final clean = value.trim();
    if (clean.isEmpty || clean.length > maxNameLength || clean.contains(RegExp(r'[\x00-\x1F\x7F]'))) return null;
    return clean;
  }

  static KijiTheme? _fromJson(Map json, Archive? archive) {
    final v = json['kiji_theme'];
    if (v != version && v != communityVersion) return null;
    final community = v == communityVersion;
    {
      String? pick(String key, List<String> allowed) => allowed.contains(json[key]) ? json[key] as String : null;
      final style = pick('style', AppSettings.styles);
      // Versión 2: el tema y el acento se pueden omitir (los colores propios mandan).
      final theme = pick('theme', AppSettings.themes) ?? (community && json['theme'] == null ? 'dark' : null);
      final font = pick('font', AppSettings.fonts);
      final accentName = community && json['accent'] == null ? 'nocturne' : json['accent'];
      final customHex = json['customAccent'];
      final custom = customHex is String && RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(customHex)
          ? 0xFF000000 | int.parse(customHex.substring(1), radix: 16)
          : null;
      final accent = accentName == AppSettings.customAccentName && custom != null
          ? AppSettings.customAccentName
          : (AppSettings.accents.contains(accentName) ? accentName as String : null);
      final blur = json['backgroundBlur'] ?? (community ? 0 : null);
      final opacity = json['backgroundOpacity'] ?? (community ? 1 : null);
      if (style == null || theme == null || font == null || accent == null || blur is! num || opacity is! num) {
        return null;
      }
      String? name, author;
      Map<String, int>? colors;
      if (community) {
        name = _label(json['name']);
        author = json['author'] == null ? null : _label(json['author']);
        if (name == null || (json['author'] != null && author == null)) return null;
        // Solo claves conocidas; cada color en #RRGGBB.
        final raw = json['colors'];
        if (raw != null) {
          if (raw is! Map || raw.keys.any((k) => !ThemeColors.keys.contains(k))) return null;
          if (raw.values.any((c) => c is! String || !_hex.hasMatch(c))) return null;
          colors = {for (final e in raw.entries) e.key as String: 0xFF000000 | int.parse((e.value as String).substring(1), radix: 16)};
          if (!ThemeColors.required.every(colors.containsKey)) return null;
        }
        // Ninguna otra clave: un tema es esto y nada más.
        const allowed = {
          'kiji_theme', 'name', 'author', 'style', 'theme', 'accent', 'customAccent', 'font', //
          'backgroundBlur', 'backgroundOpacity', 'background', 'colors',
        };
        if (json.keys.any((k) => !allowed.contains(k))) return null;
      }
      String? imageName;
      Uint8List? imageBytes;
      final background = json['background'];
      if (background is String) {
        final image = archive?.findFile(background);
        final ext = background.contains('.') ? background.substring(background.lastIndexOf('.')).toLowerCase() : '';
        if (image == null || !imageExtensions.contains(ext) || image.size > maxImageBytes) return null;
        final content = Uint8List.fromList(image.content);
        if (!_looksLikeImage(content)) return null;
        imageName = background;
        imageBytes = content;
      }
      return KijiTheme(
        style: style,
        theme: theme,
        accent: accent,
        customAccent: accent == AppSettings.customAccentName ? custom : null,
        font: font,
        blur: blur.toDouble().clamp(0, AppSettings.maxBackgroundBlur),
        opacity: opacity.toDouble().clamp(AppSettings.minBackgroundOpacity, 1),
        imageName: imageName,
        imageBytes: imageBytes,
        name: name,
        author: author,
        colors: colors,
      );
    }
  }

  /// PNG, JPEG, WebP o GIF por sus primeros bytes (una imagen de verdad, no otra cosa renombrada).
  static bool _looksLikeImage(Uint8List b) {
    bool starts(List<int> sig) => b.length >= sig.length && List.generate(sig.length, (i) => b[i]).join() == sig.join();
    return starts(const [0x89, 0x50, 0x4E, 0x47]) || // PNG
        starts(const [0xFF, 0xD8, 0xFF]) || // JPEG
        starts(const [0x47, 0x49, 0x46, 0x38]) || // GIF
        (starts(const [0x52, 0x49, 0x46, 0x46]) && b.length > 12 && String.fromCharCodes(b.sublist(8, 12)) == 'WEBP');
  }
}
