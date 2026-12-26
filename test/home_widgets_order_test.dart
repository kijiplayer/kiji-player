// El widget nunca se queda con la canción anterior: si algo cambia mientras se está actualizando, se manda otra vez.
// Datos inventados.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/system_media/data/home_widgets.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';

class _Settings extends SettingsNotifier {
  @override
  AppSettings build() => const AppSettings();
}

Track _track(String title) =>
    Track(id: 'local-$title', title: title, artist: 'The Velvet Tides', coverColor: const Color(0xFF3A6EA5), audioUrl: '', source: TrackSource.local);

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => PlaybackState(
    track: _track('Glass Harbor'),
    isPlaying: true,
    position: Duration.zero,
    duration: const Duration(minutes: 3),
    shuffleEnabled: false,
    isInitialized: true,
    queue: const [],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );

  void to(String title) => state = state.copyWith(track: _track(title));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Pasar canciones rápido: el widget termina con la que suena', () async {
    const channel = MethodChannel('kiji/widgets');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final sent = <String?>[];
    final slow = Completer<void>();
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'counts') return {'bar': 1};
      if (call.method == 'update') {
        sent.add((call.arguments as Map)['title'] as String?);
        if (sent.length == 1) await slow.future; // la primera tarda
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final playback = _Playback();
    final c = ProviderContainer(
      overrides: [settingsProvider.overrideWith(_Settings.new), playbackProvider.overrideWith(() => playback)],
    );
    addTearDown(c.dispose);
    c.listen(homeWidgetsProvider, (_, _) {});
    Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 300));
    await settle();
    expect(sent, ['Glass Harbor']);
    playback.to('Slow Comet');
    await settle();
    playback.to('Paper Lanterns');
    await settle();
    slow.complete();
    await settle();
    expect(sent.last, 'Paper Lanterns');
  });
}
