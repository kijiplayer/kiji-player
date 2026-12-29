// 1.0: el reproductor inmersivo es el de fábrica en el teléfono, solo en instalaciones nuevas; quien ya
// tenía ajustes guardados conserva su modo.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';

void main() {
  test('instalación nueva: inmersivo en el teléfono, clásico en la PC', () {
    expect(firstRunSettings(const AppSettings(), phone: true).playerMode, 'immersive');
    expect(firstRunSettings(const AppSettings(), phone: false).playerMode, 'normal');
  });

  test('con ajustes guardados se conserva el modo (también el clásico)', () async {
    for (final mode in ['normal', 'compact']) {
      final dir = Directory.systemTemp.createTempSync('kiji_modo_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/settings.json')
          .writeAsStringSync(jsonEncode(const AppSettings().copyWith(playerMode: mode).toJson()));
      final container = ProviderContainer(
        overrides: [settingsProvider.overrideWith(() => SettingsNotifier(directory: () async => dir))],
      );
      addTearDown(container.dispose);
      container.read(settingsProvider);
      final loaded = await container.read(settingsProvider.notifier).loaded;
      expect(loaded.playerMode, mode);
    }
  });

  test('ajustes viejos sin el campo: queda el clásico', () {
    final json = const AppSettings().toJson()..remove('playerMode');
    expect(AppSettings.fromJson(json).playerMode, 'normal');
  });
}
