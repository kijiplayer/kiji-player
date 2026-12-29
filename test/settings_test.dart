import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/settings/domain/setting_search.dart';
import 'package:kiji_player/features/settings/presentation/credits_screen.dart';
import 'package:kiji_player/features/settings/presentation/settings_screen.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/providers/appearance_provider.dart';
import 'package:kiji_player/providers/playback_provider.dart';

/// Assets de mentira para la pantalla de créditos.
class _TextBundle extends CachingAssetBundle {
  _TextBundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    final text = files[key];
    if (text == null) throw FlutterError('no existe $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }
}

class _EmptyPlayback extends PlaybackNotifier {
  @override
  PlaybackState build() => PlaybackState.initial();
}

void main() {
  group('AppSettings', () {
    test('Valores de fábrica', () {
      const s = AppSettings();
      expect(s.rememberQueue, isTrue);
      expect(s.reduceMotion, isFalse);
      expect(s.streamCacheLimitBytes, AppSettings.defaultCacheLimit);
      expect(s.hideShortAudios, isFalse);
    });

    test('Se guarda y se lee igual', () {
      const s = AppSettings(
        rememberQueue: false,
        reduceMotion: true,
        streamCacheLimitBytes: 1024 * 1024 * 1024,
        hideShortAudios: true,
      );
      final r = AppSettings.fromJson(s.toJson());
      expect(r.rememberQueue, isFalse);
      expect(r.reduceMotion, isTrue);
      expect(r.streamCacheLimitBytes, 1024 * 1024 * 1024);
      expect(r.hideShortAudios, isTrue);
    });

    // Cada ajuste, sin excepción: uno nuevo que se guarde pero no se lea (o al revés) falla acá.
    test('Todos los ajustes sobreviven a cerrar y abrir', () {
      const special = <String, Object>{
        'version': 1,
        'streamCacheLimitBytes': 1024 * 1024 * 1024,
        'style': 'graphite',
        'playerMode': 'compact',
        'librarySort': 'title',
        'libraryView': 'grid',
        'libraryStyle': 'shelves',
        'playlistsSort': 'name',
        'libraryTab': 'albums',
        'libraryFilter': 'downloaded',
        'phoneMusic': 'on',
        'density': 'compact',
        'language': 'en',
        'timeFormat': '24',
        'accent': 'mint',
        'theme': 'light',
        'font': 'inter',
        'lyricsSize': 'large',
        'lyricsAlign': 'center',
        'lyricsLayout': 'double',
        'lyricsPanel': 'simple',
        'closeAction': 'exit',
        'appIcon': 'paper',
        'translationTarget': 'en',
        'backgroundKind': 'video',
        'backgroundBlur': 7.0,
        'backgroundOpacity': 0.5,
        'crossfadeSeconds': 5,
        'updateChannel': 'beta',
        'surpriseFilters': {'decade': '80', 'unheard': true},
      };
      final defaults = const AppSettings().toJson();
      final lost = <String>[];
      for (final MapEntry(:key, :value) in defaults.entries) {
        // Los atajos se prueban en desktop_tray_hotkeys_test.
        if (key == 'version' || key == 'hotkeys') continue;
        final Object changed;
        if (value is bool) {
          changed = !value;
        } else if (value is List) {
          if (value.isEmpty) continue;
          changed = value.reversed.toList();
        } else if (special[key] case final other?) {
          changed = other;
        } else {
          lost.add('$key: falta un valor de prueba (de fábrica: $value)');
          continue;
        }
        if ('$changed' == '$value') lost.add('$key: el valor de prueba es el de fábrica');
        final json = jsonDecode(jsonEncode({...defaults, key: changed})) as Map<String, dynamic>;
        final back = AppSettings.fromJson(json).toJson()[key];
        if ('$back' != '$changed') lost.add('$key: se guardó $changed y volvió $back');
      }
      expect(lost, isEmpty);
    });

    test('Datos raros o de otra versión vuelven a los de fábrica', () {
      final r = AppSettings.fromJson({
        'rememberQueue': 'sí',
        'reduceMotion': 1,
        'streamCacheLimitBytes': 12345,
        'opcionDelFuturo': true,
      });
      expect(r.rememberQueue, isTrue);
      expect(r.reduceMotion, isFalse);
      expect(r.streamCacheLimitBytes, AppSettings.defaultCacheLimit);
    });

    test('Ocultar audios cortos: solo si está activado y se conoce la duración', () {
      expect(const AppSettings().hides(5000), isFalse);
      const on = AppSettings(hideShortAudios: true);
      expect(on.hides(5000), isTrue);
      expect(on.hides(45000), isFalse);
      expect(on.hides(0), isFalse, reason: 'duración desconocida: no se oculta');
    });
  });

  test('Las opciones se respetan al reabrir la app', () async {
    final dir = await Directory.systemTemp.createTemp('kiji_ajustes_');
    addTearDown(() => dir.delete(recursive: true));

    final first = ProviderContainer(overrides: [
      settingsProvider.overrideWith(() => SettingsNotifier(directory: () async => dir)),
    ]);
    first.read(settingsProvider);
    await first.read(settingsProvider.notifier).loaded;
    await first.read(settingsProvider.notifier).update((s) => s.copyWith(reduceMotion: true, rememberQueue: false));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    first.dispose();

    final second = ProviderContainer(overrides: [
      settingsProvider.overrideWith(() => SettingsNotifier(directory: () async => dir)),
    ]);
    addTearDown(second.dispose);
    second.read(settingsProvider);
    final loaded = await second.read(settingsProvider.notifier).loaded;
    expect(loaded.reduceMotion, isTrue);
    expect(loaded.rememberQueue, isFalse);
    expect(second.read(reduceMotionSettingProvider), isTrue);
  });

  test('Un archivo de ajustes dañado no rompe nada', () async {
    final dir = await Directory.systemTemp.createTemp('kiji_ajustes_');
    addTearDown(() => dir.delete(recursive: true));
    await File(p.join(dir.path, 'settings.json')).writeAsString('{"reduceMotion": tr');

    final container = ProviderContainer(overrides: [
      settingsProvider.overrideWith(() => SettingsNotifier(directory: () async => dir)),
    ]);
    addTearDown(container.dispose);
    container.read(settingsProvider);
    final loaded = await container.read(settingsProvider.notifier).loaded;
    expect(loaded.reduceMotion, isFalse);
  });

  group('Buscador de opciones', () {
    test('Sin tildes ni mayúsculas', () {
      expect(normalizeForSearch('Reducir ANIMACIÓN'), 'reducir animacion');
      expect(settingMatches('animacion', title: 'Reducir animaciones'), isTrue);
      expect(settingMatches('CACHÉ', title: 'Vaciar la caché'), isTrue);
    });

    test('Todas las palabras tienen que aparecer (en título, texto, sección o claves)', () {
      expect(settingMatches('wifi datos', title: 'Descargar solo con WiFi', keywords: ['datos']), isTrue);
      expect(settingMatches('wifi tema', title: 'Descargar solo con WiFi'), isFalse);
      expect(settingMatches('privacidad', title: 'Salud', section: 'Privacidad'), isTrue);
      expect(settingMatches('   ', title: 'Algo'), isFalse);
    });

    test('Sinónimos en español e inglés', () {
      expect(settingMatches('dark', title: 'Tema', subtitle: 'Oscuro, más oscuro o claro'), isTrue);
      expect(settingMatches('tema', title: 'Theme'), isTrue);
      expect(settingMatches('sleep', title: 'Temporizador'), isTrue);
      expect(settingMatches('descargas', title: 'Download what I like'), isTrue);
      expect(settingMatches('downl', title: 'Descargar solo con WiFi'), isTrue); // mientras se escribe
      expect(settingMatches('idioma', title: 'Language'), isTrue);
      expect(settingMatches('copia', title: 'Backup'), isTrue);
      expect(settingMatches('clock', title: 'Formato de hora'), isTrue);
    });

    test('Un sinónimo corto no encuentra pedazos de otras palabras', () {
      // "hora" trae "am"/"pm" como sinónimos: no tienen que encontrar "cambiar" ni "ampliar".
      expect(settingMatches('hora', title: 'Cambiar la carpeta', subtitle: 'Ampliar el espacio'), isFalse);
      expect(settingMatches('red', title: 'Reducir animaciones'), isTrue); // "red" escrito sí vale como texto
      expect(settingMatches('wifi', title: 'Reducir animaciones'), isFalse);
      // Lo escrito tiene que ser el comienzo de una palabra.
      expect(settingMatches('tema', title: 'Idioma', subtitle: 'Idioma del sistema'), isFalse);
      expect(settingMatches('tema', title: 'Tema'), isTrue);
    });
  });

  group('Créditos dentro de la app', () {
    test('Quita el formato de Markdown y no deja enlaces', () {
      expect(stripInlineMarkdown('[Echo Music](https://x.y) y **GPL**'), 'Echo Music y GPL');
      expect(stripInlineMarkdown('`lib/a.dart`'), 'lib/a.dart');
    });

    test('Lee el CREDITS.md real del proyecto', () {
      final blocks = parseCredits(File('CREDITS.md').readAsStringSync());
      expect(blocks.whereType<CreditsHeading>().first.text, 'Créditos');
      final rows = blocks.whereType<CreditsRow>().where((r) => !r.header).toList();
      expect(rows.any((r) => r.cells.first.contains('Echo Music')), isTrue);
      expect(rows.any((r) => r.cells.first.contains('Space Grotesk')), isTrue);
      expect(blocks.any((b) => b.text.contains('](')), isFalse, reason: 'sin enlaces crudos');
    });

    test('Hay créditos en inglés con las mismas secciones y filas que en español', () {
      final es = parseCredits(File('CREDITS.md').readAsStringSync());
      final en = parseCredits(File('CREDITS.en.md').readAsStringSync());
      expect(en.whereType<CreditsHeading>().first.text, 'Credits');
      expect(en.whereType<CreditsHeading>().length, es.whereType<CreditsHeading>().length);
      // Misma primera columna (proyecto, archivo, servicio o componente), fila por fila.
      String firstCell(CreditsRow r) => r.cells.first;
      final esRows = es.whereType<CreditsRow>().where((r) => !r.header).map(firstCell).toList();
      final enRows = en.whereType<CreditsRow>().where((r) => !r.header).map(firstCell).toList();
      expect(enRows.length, esRows.length, reason: 'al agregar una fila a CREDITS.md, va también en CREDITS.en.md');
      expect(creditsAssetFor('es'), 'CREDITS.md');
      expect(creditsAssetFor('en'), 'CREDITS.en.md');
    });

    test('Las líneas seguidas de un párrafo son un solo párrafo (no se corta la oración)', () {
      final blocks = parseCredits(
        [
          '# T',
          '',
          'Una oración que sigue',
          'en la línea de abajo.',
          '',
          'Otro párrafo.',
          '- Viñeta larga',
          '  que sigue.',
        ].join('\n'),
      );
      expect(blocks.whereType<CreditsParagraph>().map((b) => b.text), [
        'Una oración que sigue en la línea de abajo.',
        'Otro párrafo.',
      ]);
      expect(blocks.whereType<CreditsBullet>().single.text, 'Viñeta larga que sigue.');
      final en = parseCredits(File('CREDITS.en.md').readAsStringSync());
      expect(en.whereType<CreditsParagraph>().any((b) => b.text.contains('their code and reused ideas')), isTrue);
    });

    testWidgets('La pantalla de créditos sale en el idioma de la app', (tester) async {
      final bundle = _TextBundle({'CREDITS.md': '# Créditos\n\nHola', 'CREDITS.en.md': '# Credits\n\nHello'});
      addTearDown(() => setKijiLocale(const Locale('es')));
      for (final (language, title, body) in [('en', 'Credits', 'Hello'), ('es', 'Créditos', 'Hola')]) {
        setKijiLocale(Locale(language)); // como al elegirlo en Configuración → Idioma
        await tester.pumpWidget(MaterialApp(key: ValueKey(language), home: CreditsScreen(bundle: bundle)));
        await tester.pumpAndSettle();
        expect(find.text(title), findsWidgets, reason: language); // título de la barra y del texto
        expect(find.text(body), findsOneWidget, reason: language);
      }
    });
  });

  Future<Directory> noDisk() async => throw const FileSystemException('sin disco en el test');

  Future<void> pumpSettings(WidgetTester tester, Size size) async {
    // En testWidgets el tiempo es simulado y el disco real no responde: sin
    // carpeta, las preferencias quedan en memoria (mismo camino que un error).
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        settingsProvider.overrideWith(() => SettingsNotifier(directory: noDisk)),
        playbackProvider.overrideWith(_EmptyPlayback.new),
      ],
      child: const MaterialApp(home: SettingsScreen()),
    ));
    await tester.pump();
  }

  testWidgets('Configuración: secciones con descripción; buscar abre la sección y resalta el ajuste', (tester) async {
    await pumpSettings(tester, const Size(400, 1600));

    for (final section in ['Apariencia', 'Reproductor y audio', 'Letras', 'Descargas y almacenamiento',
        'Privacidad y datos', 'Acerca de']) {
      expect(find.text(section), findsOneWidget, reason: section);
    }
    expect(find.text('Ecualizador, transición, Bluetooth y batería'), findsOneWidget, reason: 'cada una con su descripción');

    await tester.enterText(find.byType(TextField), 'ANIMACION');
    await tester.pump();
    expect(find.text('Reducir animaciones'), findsOneWidget, reason: 'sin importar mayúsculas ni tildes');
    expect(find.text('Recordar la cola al cerrar'), findsNothing);
    // "Modo alto rendimiento" también habla de animaciones: aparece, pero se toca la de reducir.
    expect(find.text('Modo alto rendimiento'), findsOneWidget);

    await tester.tap(find.text('Reducir animaciones'));
    await tester.pumpAndSettle();
    // Se abrió Apariencia con el ajuste resaltado, y se puede activar ahí mismo.
    expect(find.byType(SettingHighlight), findsOneWidget);
    expect(find.descendant(of: find.byType(SettingHighlight), matching: find.text('Reducir animaciones')), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.widgetWithText(SwitchListTile, 'Reducir animaciones'), matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsSectionView)));
    expect(container.read(settingsProvider).reduceMotion, isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'xyz nada');
    await tester.pump();
    expect(find.text('No hay ninguna opción con ese nombre.'), findsOneWidget);
  });

  testWidgets('Configuración: sinónimos ("oscuro" → tema, "volumen" → sonido, "dark" en español)', (tester) async {
    await pumpSettings(tester, const Size(400, 1600));
    Future<void> search(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
    }

    await search('oscuro');
    expect(find.text('Tema'), findsOneWidget);
    await search('negro');
    expect(find.text('Tema'), findsOneWidget, reason: 'negro es como oscuro y noche');
    await search('volumen');
    expect(find.text('Sonido'), findsOneWidget, reason: 'el ecualizador está en Sonido');
    expect(find.text('Pausar al silenciar'), findsOneWidget);
    await search('dark');
    expect(find.text('Tema'), findsOneWidget, reason: 'en inglés también, con la app en español');
    await search('escaparate');
    expect(find.text('Vista'), findsOneWidget);
    // Acerca de → Página oficial (abre kijiplayer.github.io en el navegador).
    await search('pagina oficial');
    expect(find.text('Página oficial'), findsOneWidget);
  });

  testWidgets('Configuración en la PC: secciones a la izquierda y la elegida a la derecha', (tester) async {
    await pumpSettings(tester, const Size(1400, 900));
    expect(find.byType(SettingsSectionView), findsOneWidget, reason: 'Apariencia abierta de entrada');
    await tester.tap(find.text('Letras'));
    await tester.pumpAndSettle();
    expect(find.text('Tamaño de las letras'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'transicion');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('resultado-Transición suave entre canciones')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(SettingHighlight), matching: find.text('Transición suave entre canciones')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
