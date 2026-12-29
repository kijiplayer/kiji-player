// Los controles del reproductor en columnas angostas: nunca se salen (en Android salía un desborde).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => PlaybackState.initial();
}

void main() {
  for (final compact in [true, false]) {
    for (final width in [235.9, 260.0, 279.8, 400.0]) {
      testWidgets('${compact ? 'compactos' : 'grandes'} en $width', (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              playbackProvider.overrideWith(_Playback.new),
              settingsProvider.overrideWith(
                () => SettingsNotifier(directory: () async => throw const FileSystemException('sin disco en el test')),
              ),
            ],
            child: MaterialApp(
              home: Center(
                child: SizedBox(width: width, child: Material(child: PlaybackControlsRow(compact: compact))),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
