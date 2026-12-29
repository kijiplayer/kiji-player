import 'package:kiji_player/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/updates/update_checker.dart';
import 'package:kiji_player/features/updates/updates_screen.dart';

/// GitHub falso: cuenta las consultas y responde lo que diga el test.
class _FakeGitHub extends Interceptor {
  int calls = 0;
  bool beta = false;
  int status = 200;
  Object? body;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    calls++;
    expect(options.uri.toString(), 'https://api.github.com/repos/$kijiRepo/releases${beta ? '?per_page=20' : '/latest'}');
    expect(options.data, isNull, reason: 'no se manda nada');
    handler.resolve(Response(requestOptions: options, statusCode: status, data: body));
  }
}

void main() {
  test('kijiVersion coincide con pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(r'^version:\s*([^+\s]+)', multiLine: true).firstMatch(pubspec)!.group(1);
    expect(kijiVersion, version);
  });

  test('Con la release v1.0.0 publicada, la 1.0.0 es la última (y «Acerca de» dice 1.0.0)', () {
    expect(kijiVersion, '1.0.0');
    final release = Release.fromJson({
      'tag_name': 'v1.0.0',
      'name': 'Kiji Player 1.0.0',
      'draft': false,
      'prerelease': false,
      'html_url': 'https://github.com/kijiplayer/kiji-player/releases/tag/v1.0.0',
    })!;
    expect(release.version, '1.0.0');
    expect(compareVersions(release.version, kijiVersion), 0, reason: 'no hay una más nueva: «tienes la última»');
    expect(compareVersions('0.9.0', kijiVersion), lessThan(0));
  });

  test('Comparar versiones', () {
    expect(compareVersions('1.2.10', '1.2.9'), greaterThan(0));
    expect(compareVersions('1.0.0', '1.0.0'), 0);
    expect(compareVersions('1.0', '1.0.1'), lessThan(0));
    expect(compareVersions('2.0.0+5', '2.0.0'), 0);
  });

  test('Versión publicada: solo se abre la página del repositorio oficial', () {
    final ok = Release.fromJson({
      'tag_name': 'v1.2.0',
      'name': 'Kiji 1.2',
      'body': 'Novedades inventadas',
      'html_url': 'https://github.com/$kijiRepo/releases/tag/v1.2.0',
    })!;
    expect(ok.version, '1.2.0');
    expect(ok.url, 'https://github.com/$kijiRepo/releases/tag/v1.2.0');
    final raro = Release.fromJson({'tag_name': 'v9', 'html_url': 'https://otro-sitio.example/bajar'})!;
    expect(raro.url, kijiReleasesPage);
    expect(Release.fromJson({'tag_name': 'v2', 'prerelease': true}), isNull);
  });

  test('"Hace…" en palabras', () {
    final now = DateTime(2026, 10, 17, 12);
    expect(agoText(now.subtract(const Duration(seconds: 20)), now), 'recién');
    expect(agoText(now.subtract(const Duration(hours: 1)), now), 'hace 1 hora');
    expect(agoText(now.subtract(const Duration(days: 3)), now), 'hace 3 días');
  });

  group('Consultas', () {
    late Directory dir;
    late _FakeGitHub github;
    late DateTime now;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('kiji_upd');
      github = _FakeGitHub();
      now = DateTime(2026, 10, 17, 12);
    });
    tearDown(() async {
      // Que terminen las escrituras en segundo plano antes de borrar (Windows no deja).
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        try {
          dir.deleteSync(recursive: true);
          return;
        } on FileSystemException {
          continue;
        }
      }
    });

    ProviderContainer container({bool enabled = true}) {
      if (!enabled) File('${dir.path}/settings.json').writeAsStringSync('{"checkUpdates": false}');
      final c = ProviderContainer(overrides: [
        settingsProvider.overrideWith(() => SettingsNotifier(directory: () async => dir)),
        updateProvider.overrideWith(() => UpdateNotifier(
              dio: Dio()..interceptors.add(github),
              directory: () async => dir.path,
              now: () => now,
            )),
      ]);
      addTearDown(c.dispose);
      c.read(settingsProvider);
      return c;
    }

    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }

    test('Apagado: nunca consulta', () async {
      final c = container(enabled: false);
      await c.read(updateProvider.notifier).checkIfDue();
      expect(github.calls, 0);
    });

    test('Versión nueva: la muestra; y no vuelve a consultar el mismo día', () async {
      github.body = {'tag_name': 'v9.0.0', 'name': 'Kiji 9', 'body': 'Cambios', 'html_url': 'https://github.com/$kijiRepo/releases/tag/v9.0.0'};
      final c = container();
      await c.read(updateProvider.notifier).checkIfDue();
      expect(github.calls, 1);
      expect(c.read(updateProvider).latest?.version, '9.0.0');
      await settle();

      now = now.add(const Duration(hours: 5));
      await c.read(updateProvider.notifier).checkIfDue();
      expect(github.calls, 1, reason: 'una vez por día');

      now = now.add(const Duration(days: 1));
      await c.read(updateProvider.notifier).checkIfDue();
      expect(github.calls, 2);
    });

    Map<String, Object?> release(String version, {bool pre = false, bool draft = false}) => {
      'tag_name': 'v$version',
      'prerelease': pre,
      'draft': draft,
      'html_url': 'https://github.com/$kijiRepo/releases/tag/v$version',
    };

    test('Canal Beta: mira también las pre-releases y elige la más nueva, no la última de la lista', () async {
      github
        ..beta = true
        ..body = [
          release('9.0.1'),
          release('9.2.0-beta.1', pre: true, draft: true),
          release('9.1.0-beta.10', pre: true),
          release('9.1.0-beta.2', pre: true),
        ];
      final c = container();
      expect(c.read(settingsProvider).updateChannel, 'stable', reason: 'de fábrica');
      await c.read(settingsProvider.notifier).loaded;
      await c.read(updateProvider.notifier).setChannel('beta');
      expect(github.calls, 1, reason: 'al cambiar de canal se consulta');
      expect(c.read(updateProvider).latest?.version, '9.1.0-beta.10');

      // Sale la final: quien está en Beta también la recibe.
      github.body = [release('9.1.0'), release('9.1.0-beta.10', pre: true)];
      await c.read(updateProvider.notifier).checkNow();
      expect(c.read(updateProvider).latest?.version, '9.1.0');

      // De vuelta en Estable: lo de Beta se olvida.
      github
        ..beta = false
        ..body = release(kijiVersion);
      await c.read(updateProvider.notifier).setChannel('stable');
      expect((c.read(updateProvider).latest, c.read(updateProvider).note), (null, UpdateNote.upToDate));
      await settle();
    });

    test('Cambiar de canal con la búsqueda apagada no consulta', () async {
      final c = container(enabled: false);
      await c.read(settingsProvider.notifier).loaded;
      await c.read(updateProvider.notifier).setChannel('beta');
      expect((github.calls, c.read(settingsProvider).updateChannel), (0, 'beta'));
      await settle();
    });

    test('Misma versión o sin versiones publicadas: nada nuevo', () async {
      github.body = {'tag_name': 'v$kijiVersion', 'html_url': 'https://github.com/$kijiRepo/releases/tag/v$kijiVersion'};
      final c = container();
      await c.read(updateProvider.notifier).checkNow();
      expect(c.read(updateProvider).latest, isNull);
      expect(c.read(updateProvider).message, contains('última versión'));

      github.status = 404;
      github.body = null;
      await c.read(updateProvider.notifier).checkNow();
      expect(c.read(updateProvider).message, 'Todavía no hay versiones publicadas.');
    });
  });

  test('El aviso de la última consulta sigue al idioma (no queda en el de cuando se consultó)', () {
    addTearDown(() => setKijiLocale(const Locale('es')));
    const state = UpdateState(note: UpdateNote.upToDate, noteVersion: '9.9.9');
    setKijiLocale(const Locale('es'));
    expect(state.message, 'Tienes la última versión (9.9.9).');
    setKijiLocale(const Locale('en'));
    expect(state.message, 'You have the latest version (9.9.9).');
  });
}
