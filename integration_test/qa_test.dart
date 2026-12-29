// QA de la 1.0 en la app real de Windows (solo en la PC). Se corre en partes a la vez con:
//   dart run tool/qa_windows.dart controles | visual | integracion
// Modos (variable QA_MODO):
// - controles: abre cada pantalla de [qaScreens], toca cada botón, fila, interruptor, deslizador y campo, y anota
//   qué cambió (pantalla, ajuste, reproducción, archivo o algo fuera de Kiji, simulado). Sin efecto = problema.
// - visual: cada pantalla en una combinación de tamaño, estilo, tema, idioma y tamaño de texto; busca textos cortados,
//   encimados o fuera de la ventana y deja capturas.
// Datos inventados en una carpeta temporal (nunca los de Kiji de la PC).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/features/lyrics/presentation/lyrics_fullscreen.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/desktop/mini_mode.dart';
import 'package:kiji_player/features/sleep_timer/sleep_timer_provider.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/shell_provider.dart';
import 'package:window_manager/window_manager.dart';

import 'support/demo_app.dart';
import 'support/qa_app.dart';
import 'support/qa_env.dart';

final _env = qaEnv;
final _out = _env['QA_SALIDA'] ?? '${Directory.systemTemp.path}/kiji_qa';

/// La parte que le toca a este proceso: «2/4».
(int, int) get _part {
  final parts = (_env['QA_PARTE'] ?? '0/1').split('/').map(int.parse).toList();
  return (parts[0], parts[1]);
}

void _write(String name, Object json) => File('$_out/$name')
  ..parent.createSync(recursive: true)
  ..writeAsStringSync(const JsonEncoder.withIndent(' ').convert(json));

// --- Controles --------------------------------------------------------------------------------

/// Lo que puede cambiar al tocar algo.
class _Snapshot {
  _Snapshot(QaApp app)
    : text = screenText(app.tester),
      settings = jsonEncode(app.settings.toJson()),
      top = app.topRoute,
      out = outside.length,
      full = '${app.container.read(playerFullscreenProvider)}${app.container.read(lyricsFullscreenProvider)}',
      mini = app.container.read(miniModeProvider),
      tab = app.container.read(shellTabProvider),
      play = _playback(app),
      files = _files(app.support);
  final Set<String> text;
  final String settings;
  final Route<dynamic> top;
  final int out;
  final String full;
  final bool mini;
  final ShellTab tab;
  final String play;
  final Map<String, String> files;

  static String _playback(QaApp app) {
    final s = app.container.read(playbackProvider);
    return '${s.isPlaying}|${s.track?.id}|${s.queue.map((t) => t.id).join(',')}|${s.shuffleEnabled}|${s.repeatMode}|'
        '${s.volume}|${s.isPlaying ? '' : s.position.inMilliseconds}';
  }

  static Map<String, String> _files(Directory dir) => {
    for (final f in dir.listSync(recursive: true).whereType<File>())
      if (!f.path.contains('logs') && !f.path.endsWith('playback_state.json') && !f.path.endsWith('.tmp'))
        f.path: '${f.statSync().size}',
  };
}

/// Los efectos entre [a] y [b]; [noise] son textos que cambian solos (el tiempo de la canción).
List<String> _effects(_Snapshot a, _Snapshot b, Set<String> noise) => [
  if (!identical(a.top, b.top)) b.top is PopupRoute ? 'abre una hoja o un diálogo' : 'cambia de pantalla',
  if (a.settings != b.settings) 'cambia un ajuste',
  if (a.play != b.play) 'reproducción',
  if (b.out > a.out) outside.sublist(a.out).toSet().join(', '),
  if (a.full != b.full) 'pantalla completa',
  if (a.mini != b.mini) 'modo mini',
  if (a.tab != b.tab) 'cambia de pestaña',
  if (!_same(a.files, b.files)) 'guarda datos',
  if (a.text.difference(b.text).union(b.text.difference(a.text)).difference(noise).isNotEmpty) 'cambia lo que se ve',
];

bool _same(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

/// Las hojas y los diálogos que este proceso ya recorrió.
final _sheets = <String>{};

/// Filas que se repiten (canciones de una lista): con la primera de cada tipo alcanza.
String _kind(QaControl c) {
  var label = c.label.replaceFirst('Ahora: ', '');
  for (final s in [...demoSongs]) {
    label = label.replaceAll(s.$1, '♪').replaceAll(s.$2, '♪').replaceAll(s.$3, '♪');
  }
  return '${c.role}|${label.replaceAll(RegExp(r'[\d:.,]+'), '#')}';
}

const _typed = 'pap';
const _number = '25';

class _Crawler {
  _Crawler(this.app, this.screen, this.report);
  final QaApp app;
  final QaScreen screen;
  final List<Map<String, Object?>> report;
  final _done = <String>{};
  late AppSettings _base;

  WidgetTester get t => app.tester;

  Future<bool> _open(List<QaControl> path) async {
    if (app.container.read(miniModeProvider)) {
      await t.runAsync(() => app.container.read(miniModeProvider.notifier).exit());
    }
    await t.runAsync(() => app.player.pause());
    await t.runAsync(() => app.container.read(sleepTimerProvider.notifier).cancel());
    if (jsonEncode(app.settings.toJson()) != jsonEncode(_base.toJson())) await app.setSettings((_) => _base);
    await app.home(screen.tab);
    await app.open(screen);
    await app.settle(screen.online ? 14 : 9);
    // Buscar recuerda la última pestaña: se vuelve a «Todo», donde están los géneros.
    final all = screen.name == 'buscar' ? controlsOf(t).where((c) => c.label == 'Todo').firstOrNull : null;
    if (all != null) {
      await t.tapAt(all.rect.center);
      await app.settle(14);
    }
    // Lo que se escribió en una vuelta anterior no queda filtrando la pantalla.
    for (final field in find.byType(EditableText).hitTestable().evaluate().toList()) {
      final widget = field.widget as EditableText;
      if (widget.controller.text != _typed && widget.controller.text != _number) continue;
      await t.enterText(find.byWidget(widget), '');
      FocusManager.instance.primaryFocus?.unfocus();
      await app.settle(screen.online ? 14 : 6);
    }
    for (final step in path) {
      final again = _find(step);
      if (again == null) return false;
      await _touch(again, step.data.hasAction(SemanticsAction.tap) ? 'tocar' : 'mantener');
      await app.settle(8);
    }
    return true;
  }

  QaControl? _find(QaControl c) {
    final now = controlsOf(t);
    return now.where((x) => x.key == c.key).firstOrNull ?? now.where((x) => _kind(x) == _kind(c)).firstOrNull;
  }

  Future<void> _touch(QaControl c, String how) async {
    switch (how) {
      case 'mantener':
        await t.longPressAt(c.rect.center);
      case 'mover':
        // Lo que lee el lector de pantalla es solo la perilla: el deslizador entero es más ancho.
        final box = find
            .byWidgetPredicate((w) => w is Slider || w is RangeSlider)
            .evaluate()
            .map((e) => t.getRect(find.byElementPredicate((x) => x == e)))
            .where((r) => r.contains(c.rect.center))
            .firstOrNull;
        if (box == null) {
          // Un control propio (el arco del reproductor inmersivo): se arrastra por el borde.
          final start = Offset(c.rect.left + 14, c.rect.center.dy);
          await t.dragFrom(start, Offset(c.rect.width * 0.2, -c.rect.height * 0.4));
          return;
        }
        final left = c.rect.center.dx > box.center.dx;
        await t.tapAt(Offset(box.left + box.width * (left ? 0.23 : 0.77), box.center.dy));
      case 'escribir':
        await t.tapAt(c.rect.center);
        await app.settle(3);
        final field = find.byWidgetPredicate((w) => w is EditableText && w.focusNode.hasFocus);
        if (field.evaluate().isNotEmpty) {
          final keyboard = t.widget<EditableText>(field.first).keyboardType;
          await t.enterText(field.first, keyboard.index == TextInputType.number.index ? _number : _typed);
        }
      default:
        // En una fila con interruptor, el mouse va al interruptor.
        final box = c.role != 'interruptor'
            ? null
            : find
                  .byWidgetPredicate((w) => w is Switch || w is Checkbox)
                  .evaluate()
                  .map((e) => t.getRect(find.byElementPredicate((x) => x == e)))
                  .where((r) => c.rect.contains(r.center))
                  .firstOrNull;
        await t.tapAt((box ?? c.rect).center);
    }
  }

  Future<void> run() async {
    _base = app.settings;
    await _visit(const [], screen.name);
  }

  /// Lo que ya no estaba porque un paso anterior cambió los datos (borró la playlist, quitó la canción…).
  final missing = <(QaControl, String, List<QaControl>, String, Map<String, Object?>)>[];

  /// Usa [c] de la forma [how] y anota el efecto. Devuelve la hoja o el diálogo que abrió, para recorrerlo.
  Future<Route<dynamic>?> _try(
    QaControl c,
    String how,
    List<QaControl> path,
    String place,
    Map<String, Object?> entry,
  ) async {
    app.where = '$place › ${c.label} ($how)';
    if (!await _open(path)) return null;
    final now = _find(c);
    if (now == null) {
      entry[how] = 'ya no está';
      missing.add((c, how, path, place, entry));
      return null;
    }
    if (!now.enabled) {
      // Un paso anterior vació la lista: el botón se apagó.
      entry['estado'] = 'desactivado';
      return null;
    }
    final before = _Snapshot(app);
    await app.settle(4);
    final idle = _Snapshot(app);
    final noise = before.text.difference(idle.text).union(idle.text.difference(before.text));
    final errors = app.errors.length;
    await _touch(now, how);
    var effects = <String>[];
    for (var wait = 0; wait < 5 && effects.isEmpty; wait++) {
      await app.settle(wait == 0 ? 7 : 8);
      effects = _effects(idle, _Snapshot(app), noise);
    }
    // Una acción que solo existe para el lector de pantalla (la barrita de una hoja) o que el mouse no alcanzó.
    if (effects.isEmpty && how == 'tocar') {
      final node = _find(c);
      if (node != null) semanticsOwner(t).performAction(node.id, SemanticsAction.tap);
      await app.settle(12);
      effects = _effects(idle, _Snapshot(app), noise);
      if (effects.isNotEmpty) entry['aviso'] = 'solo responde al lector de pantalla (${now.rect})';
    }
    final flags = now.data.flagsCollection;
    final chosen =
        flags.isSelected == Tristate.isTrue || (flags.isInMutuallyExclusiveGroup && flags.isChecked == CheckedState.isTrue);
    entry[how] = effects.isEmpty ? (chosen ? 'ya está elegido' : 'SIN EFECTO') : effects.join(' + ');
    if (app.errors.length > errors) entry['errores'] = app.errors.sublist(errors);
    final top = app.topRoute;
    // Una hoja nueva encima (no la de antes, que vuelve a verse al cerrar otra).
    final opened = how == 'tocar' && !identical(top, idle.top) && idle.top.isActive && top is PopupRoute;
    return opened && path.length < 3 ? top : null;
  }

  /// Repite, con la app recién abierta, lo que en [first] ya no estaba.
  Future<void> retry(_Crawler first) async {
    _base = app.settings;
    for (final (c, how, path, place, entry) in first.missing) {
      await _try(c, how, path, place, entry);
    }
  }

  Future<void> _visit(List<QaControl> path, String place) async {
    app.where = place;
    if (!await _open(path)) {
      report.add({'lugar': place, 'estado': 'no se pudo volver a abrir'});
      return;
    }
    await app.shot('$_out/controles', place.replaceAll(RegExp(r'[^\w-]+'), '_'), scale: 0.6);
    final all = controlsOf(t);
    // Una hoja igual a otra ya recorrida (por ejemplo, la de playlists) no se repite.
    if (path.isNotEmpty && !_sheets.add(({for (final c in all) _kind(c)}.toList()..sort()).join('\n'))) return;
    for (final c in all) {
      if (!_done.add('${path.length}|${_kind(c)}')) continue;
      final entry = <String, Object?>{'lugar': place, 'control': c.label, 'tipo': c.role};
      report.add(entry);
      if (c.label.isEmpty) entry['aviso'] = 'sin nombre';
      if (!c.enabled) {
        entry['estado'] = 'desactivado';
        continue;
      }
      final ways = [
        if (c.role == 'campo')
          'escribir'
        else if (c.role == 'deslizador')
          'mover'
        else if (c.data.hasAction(SemanticsAction.tap))
          'tocar',
        if (c.data.hasAction(SemanticsAction.longPress)) 'mantener',
      ];
      Route<dynamic>? opened;
      for (final how in ways) {
        opened = await _try(c, how, path, place, entry) ?? opened;
      }
      if (opened != null) await _visit([...path, c], '$place › ${c.label.split(' ').take(5).join(' ')}');
    }
  }
}

// --- Visual -----------------------------------------------------------------------------------

/// En Android: celular chico, el de siempre, acostado, pantalla dividida y tableta.
final _sizes = Platform.isAndroid ? _phoneSizes : _windowSizes;

const _phoneSizes = {
  '360x740': Size(360, 740),
  '412x915': Size(412, 915),
  '915x412': Size(915, 412),
  '412x440': Size(412, 440),
  '800x1280': Size(800, 1280),
};

const _windowSizes = {
  'minima': Size(360, 560),
  '800x600': Size(800, 600),
  '1280x720': Size(1280, 720),
  '1920x1080': Size(1920, 1080),
  '2560x1440': Size(2560, 1440),
};

/// Cada tamaño con cada estilo; tema, idioma y texto grande van rotando para que se crucen todos con todos.
final visualCombos = [
  for (final (i, size) in _sizes.keys.indexed)
    for (final (j, style) in AppSettings.styles.indexed)
      (
        size: size,
        style: style,
        theme: (i + j).isEven ? 'dark' : 'light',
        language: ((i + 1) * (j + 1) ~/ 2 + j).isEven ? 'es' : 'en',
        // En Android la letra del sistema llega al 200 %.
        scale: (i * 2 + j) % 3 == 0 ? (Platform.isAndroid ? 2.0 : 1.3) : 1.0,
      ),
  // En el teléfono, además, todos los cruces: vertical y acostado, cada estilo, claro y oscuro, letra normal y grande.
  if (Platform.isAndroid)
    for (final size in ['412x915', '915x412'])
      for (final (j, style) in AppSettings.styles.indexed)
        for (final theme in ['dark', 'light'])
          for (final scale in [1.0, 2.0])
            (size: size, style: style, theme: theme, language: j.isEven == (theme == 'dark') ? 'es' : 'en', scale: scale),
];

Future<void> _visual(WidgetTester tester, int index) async {
  final c = visualCombos[index];
  final tag = '${c.size}_${c.style}_${c.theme}_${c.language}_${(c.scale * 100).round()}';
  final app = await QaApp.start(
    tester,
    'visual-$tag',
    size: _sizes[c.size]!,
    textScale: c.scale,
    // Barra de estado y barra de gestos; acostado, la cámara queda a la izquierda.
    padding: !Platform.isAndroid
        ? EdgeInsets.zero
        : _sizes[c.size]!.aspectRatio > 1.5
        ? const EdgeInsets.only(left: 36, top: 24, bottom: 20)
        : const EdgeInsets.only(top: 36, bottom: 24),
    settings: (s) => s.copyWith(style: c.style, theme: c.theme, language: c.language, phoneMusic: 'on'),
  );
  final user = {
    for (final s in demoSongs) ...[s.$1, s.$2, s.$3],
    'Late Night Drive',
    'Sunday Morning',
    demoRoot.path,
  };
  final found = <String, List<String>>{};
  final base = app.settings;
  for (final screen in qaScreens) {
    app.where = screen.name;
    if (app.settings != base) await app.setSettings((_) => base);
    await app.home(screen.tab);
    await app.open(screen);
    await app.settle(12);
    final problems = visualProblems(tester, user);
    if (problems.isNotEmpty) found[screen.name] = problems;
    await app.shot(
      '$_out/visual/$tag',
      screen.name,
      scale: c.size.startsWith('2') || c.size.startsWith('19') ? 0.5 : 0.8,
    );
  }
  final errors = await app.close();
  _write('visual/$tag.json', {'errores': errors, 'problemas': found});
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.prefetchPlaylist = true;
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);
  if (!Platform.isAndroid) setUpAll(windowManager.ensureInitialized);
  demoRoot = Directory('${Directory.systemTemp.path}/kiji_qa_datos');
  final (part, parts) = _part;
  final only = _env['QA_SOLO']?.split(',');

  if (_env['QA_MODO'] == 'visual') {
    for (var i = 0; i < visualCombos.length; i++) {
      if (i % parts != part) continue;
      testWidgets(
        'visual ${visualCombos[i]}',
        (tester) => _visual(tester, i),
        timeout: const Timeout(Duration(minutes: 8)),
      );
    }
    return;
  }

  final screens = [
    for (final s in qaScreens)
      // Las opciones de la playlist se abren desde la playlist, con sus acciones de verdad.
      if (s.name != 'playlist-opciones' && (only == null || only.contains(s.name))) s,
  ];
  for (var i = part; i < screens.length; i += parts) {
    final screen = screens[i];
    testWidgets('controles ${screen.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      Future<QaApp> start(String name) => QaApp.start(
        tester,
        name,
        // Muy alta: así casi todo lo que hay en la pantalla está a la vista sin desplazar.
        size: Size(Platform.isAndroid ? 412 : 1280, 2600),
        online: screen.online,
        settings: (s) => s.copyWith(phoneMusic: 'on', batteryAsked: screen.name != 'reproductor-normal'),
      );
      final report = <Map<String, Object?>>[];
      final errors = <String>[];
      _Crawler? first;
      // Dos vueltas: la segunda, con datos nuevos, solo para lo que la primera borró o cambió.
      for (final round in ['controles', 'repaso']) {
        if (round == 'repaso' && first!.missing.isEmpty) break;
        final app = await start('$round-${screen.name}');
        final crawler = _Crawler(app, screen, report);
        try {
          await (first == null ? crawler.run() : crawler.retry(first));
        } catch (error, stack) {
          report.add({
            'lugar': app.where,
            'estado': 'la prueba se cortó: $error',
            'pila': '$stack'.split('\n').take(6).toList(),
          });
        }
        first ??= crawler;
        errors.addAll(await app.close());
      }
      semantics.dispose();
      _write('controles/${screen.name}.json', {'errores': errors, 'controles': report});
    }, timeout: const Timeout(Duration(minutes: 15)));
  }
}
