// Pantallas nuevas de la 1.0: cada botón con nombre para los lectores de pantalla, 48 px para tocar y
// nada cortado con el texto al 130 % en un teléfono chico.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/desktop/mini_mode.dart';
import 'package:kiji_player/features/lyrics/data/screen_mode_impl.dart';
import 'package:kiji_player/features/lyrics/domain/screen_mode.dart';
import 'package:kiji_player/features/listening_stats/wrapped_screen.dart';
import 'package:kiji_player/features/phone_sync/presentation/phone_sync_screen.dart';
import 'package:kiji_player/features/playback_extras/car_mode.dart';
import 'package:kiji_player/features/remote/presentation/free_music_screen.dart';
import 'package:kiji_player/features/remote/presentation/servers_screen.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/shuffle_wheel/presentation/shuffle_wheel_card.dart';
import 'package:kiji_player/features/sleep_timer/sleep_timer_provider.dart';
import 'package:kiji_player/features/storage/storage_screen.dart';
import 'package:kiji_player/features/style/presentation/theme_store_screen.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';

const _track = Track(
  id: 'local-inventada',
  title: 'Una canción inventada con un título largo',
  artist: 'Grupo Inventado',
  coverColor: Color(0xFF3A6EA5),
  audioUrl: '',
  source: TrackSource.local,
);

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState(
    track: _track,
    isPlaying: false,
    position: Duration(seconds: 30),
    duration: Duration(minutes: 3),
    shuffleEnabled: false,
    isInitialized: true,
    queue: [_track],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );
}

class _Mode implements ScreenMode {
  @override
  Future<void> setFullScreen(bool on) async {}
}

Future<Directory> _noDisk() async => throw const FileSystemException('sin disco en el test');

void main() {
  final screens = <String, (Size, Widget Function())>{
    'reproductor inmersivo': (const Size(360, 720), () => const PlayerScreen()),
    'reproductor inmersivo bajo': (const Size(360, 670), () => const PlayerScreen()),
    'modo auto': (const Size(360, 720), () => const CarModeScreen()),
    'modo auto en horizontal': (const Size(720, 360), () => const CarModeScreen()),
    'ruleta': (const Size(360, 720), () => const Scaffold(body: ShuffleWheelCard())),
    'tu resumen': (const Size(360, 720), () => const WrappedScreen()),
    'almacenamiento': (const Size(360, 720), () => const StorageScreen()),
    'música libre': (const Size(360, 720), () => const FreeMusicScreen()),
    'servidores': (const Size(360, 720), () => const ServersScreen()),
    'tienda de estilos': (const Size(360, 720), () => const ThemeStoreScreen()),
    'sincronizar': (const Size(360, 720), () => const PhoneSyncScreen()),
    'modo mini': (const Size(360, 160), () => const MiniModeView()),
    // Con «Marcar en la onda» prendido, la guía no entra en la ventanita: ahí no aparece.
    'modo mini, marcando en la onda': (const Size(360, 160), () => const MiniModeView()),
  };
  for (final MapEntry(key: name, value: (size, build)) in screens.entries) {
    testWidgets('$name: con nombre, 48 px y sin desbordes con el texto al 130 %', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final errors = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exceptionAsString().split('\n').first);
      addTearDown(() => FlutterError.onError = previous);
      final container = ProviderContainer(
        overrides: [
          playbackProvider.overrideWith(_Playback.new),
          settingsProvider.overrideWith(() => SettingsNotifier(directory: _noDisk)),
          screenModeProvider.overrideWithValue(_Mode()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(settingsProvider.notifier).update((s) => s.copyWith(playerMode: 'immersive'));
      container.read(sleepTimerMarkingProvider.notifier).state = name.contains('marcando');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: Material(child: build()),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      FlutterError.onError = previous;
      expect(errors.where((e) => e.contains('overflowed')), isEmpty);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // El modo mini es solo de la PC (mouse).
      if (!name.startsWith('modo mini')) await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 40));
    });
  }

  // `excludeSemantics: true` descarta también la acción del InkWell de adentro: sin `onTap` en el propio
  // Semantics, el lector de pantalla lee «botón» y no lo puede activar.
  test('Ningún botón leído por los lectores de pantalla queda sin acción ni pegado a otro', () {
    final broken = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final text = file.readAsStringSync();
      for (final match in RegExp(r'\bSemantics\(').allMatches(text)) {
        final end = text.indexOf(RegExp(r'\bchild:'), match.end);
        final args = text.substring(match.end, end < 0 ? text.length : end);
        // Sin `container`, dos botones de una misma fila se juntan en uno solo del ancho de la fila.
        final joins = args.contains('button:') && !args.contains('container:');
        if (joins || args.contains('excludeSemantics: true') && args.contains('button:') && !args.contains('onTap:')) {
          broken.add('${file.path}:${'\n'.allMatches(text.substring(0, match.start)).length + 1}');
        }
      }
    }
    expect(broken, isEmpty);
  });
}
