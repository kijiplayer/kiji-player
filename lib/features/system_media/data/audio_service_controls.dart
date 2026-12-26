// Inspirado en Echo Music (https://github.com/EchoMusicApp/Echo-Music), GPL-3.0.
// Archivos de referencia: app/src/main/kotlin/.../playback/MusicService.kt y
// MediaLibrarySessionCallback.kt (sesión multimedia, notificación y botones del sistema).

import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import '../../../utils/app_visible.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../models/track.dart';
import '../domain/system_media_controls.dart';
import 'cover_art.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Android / iOS / macOS: notificación, pantalla de bloqueo y auriculares
/// mediante `audio_service`. El reproductor sigue siendo `PlaybackNotifier`;
/// esto solo traduce en las dos direcciones.
class AudioServiceControls implements SystemMediaControls {
  AudioServiceControls._(this._handler);

  final _KijiAudioHandler _handler;
  bool _askedNotificationPermission = false;

  static Future<AudioServiceControls> init() async {
    final handler = await AudioService.init(
      builder: _KijiAudioHandler.new,
      config: AudioServiceConfig(
        androidNotificationChannelId: 'io.github.kijiplayer.kiji.playback',
        androidNotificationChannelName: tx.reproduccion2,
        androidNotificationChannelDescription: tx.controlesDeLaMusicaQueEsta,
        // El logo de Kiji en blanco (res/drawable/ic_stat_kiji.xml); el de la app sale como un círculo.
        androidNotificationIcon: 'drawable/ic_stat_kiji',
        // En pausa, la notificación se puede descartar deslizándola.
        androidStopForegroundOnPause: true,
      ),
    );
    return AudioServiceControls._(handler);
  }

  @override
  void attach(MediaCommands commands) => _handler.commands = commands;

  @override
  Future<void> showTrack(Track track, {Duration? duration, String? coverFile}) async {
    _handler.mediaItem.add(
      MediaItem(
        id: track.id,
        title: track.title,
        artist: track.artist,
        album: track.album,
        duration: duration ?? (track.durationMs > 0 ? Duration(milliseconds: track.durationMs) : null),
        artUri: await coverArtFor(track, deviceCover: coverFile),
      ),
    );
  }

  @override
  void updatePlayback({
    required bool playing,
    required MediaProcessing processing,
    required Duration position,
    required Duration bufferedPosition,
    double speed = 1,
  }) {
    if (playing) _askNotificationPermissionOnce();
    _handler.playbackState.add(
      kijiPlaybackState(
        playing: playing,
        processing: processing,
        position: position,
        bufferedPosition: bufferedPosition,
        speed: speed,
      ),
    );
  }

  /// Android 13+ pide permiso para mostrar notificaciones. Se pregunta la
  /// primera vez que el usuario reproduce algo, que es cuando tiene sentido.
  /// Si lo niega, la música igual sigue en segundo plano.
  void _askNotificationPermissionOnce() {
    if (_askedNotificationPermission || defaultTargetPlatform != TargetPlatform.android) return;
    _askedNotificationPermission = true;
    unawaited(_askNotificationPermission());
  }

  /// Se pide con la pantalla ya lista: al abrir Kiji (cola restaurada) todavía no hay Activity y
  /// el pedido fallaba ("Unable to detect current Android Activity"). Si igual falla, se vuelve a
  /// intentar la próxima vez que suene algo.
  Future<void> _askNotificationPermission() async {
    try {
      await whenAppVisible();
      if (await Permission.notification.isGranted) return;
      final status = await Permission.notification.request();
      debugPrint('=== CONTROLES: permiso de notificaciones: $status ===');
    } catch (error) {
      debugPrint('=== CONTROLES: el permiso de notificaciones se pide después (${error.runtimeType}) ===');
      _askedNotificationPermission = false;
    }
  }
}

/// Lo que la sesión de medios y la notificación anuncian en cada cambio.
///
/// - Siempre los mismos 3 controles en el mismo orden (anterior, play/pausa, siguiente), también en
///   la primera o la última canción de la cola, y los 3 marcados como compactos: en Android 12 y
///   anteriores la notificación cerrada y la de la pantalla de bloqueo solo muestran esos.
/// - Desde Android 13 los botones del sistema salen de las acciones de la sesión, no de la
///   notificación: por eso se declaran todas siempre, aunque ya estén en los controles.
@visibleForTesting
PlaybackState kijiPlaybackState({
  required bool playing,
  required MediaProcessing processing,
  required Duration position,
  required Duration bufferedPosition,
  double speed = 1,
}) {
  return PlaybackState(
    controls: [
      MediaControl.skipToPrevious,
      playing ? MediaControl.pause : MediaControl.play,
      MediaControl.skipToNext,
    ],
    systemActions: kijiSystemActions,
    androidCompactActionIndices: const [0, 1, 2],
    processingState: switch (processing) {
      MediaProcessing.idle => AudioProcessingState.idle,
      MediaProcessing.loading => AudioProcessingState.loading,
      MediaProcessing.buffering => AudioProcessingState.buffering,
      MediaProcessing.ready => AudioProcessingState.ready,
      MediaProcessing.completed => AudioProcessingState.completed,
    },
    playing: playing,
    updatePosition: position,
    bufferedPosition: bufferedPosition,
    speed: speed,
  );
}

/// Acciones que la sesión de medios declara siempre (pantalla de bloqueo, auriculares, Android 13+).
const kijiSystemActions = {
  MediaAction.play,
  MediaAction.pause,
  MediaAction.playPause,
  MediaAction.skipToNext,
  MediaAction.skipToPrevious,
  MediaAction.seek,
  MediaAction.seekForward,
  MediaAction.seekBackward,
  MediaAction.stop,
};

class _KijiAudioHandler extends BaseAudioHandler with SeekHandler {
  MediaCommands? _commands;

  /// Lo que se pidió (p. ej. play en los auriculares) mientras Kiji arrancaba: se hace al conectar.
  Future<void> Function(MediaCommands)? _pending;

  set commands(MediaCommands value) {
    _commands = value;
    final pending = _pending;
    _pending = null;
    if (pending != null) {
      debugPrint('=== CONTROLES: reproductor listo, se hace lo pedido al arrancar ===');
      unawaited(pending(value));
    }
  }

  Future<void> _run(Future<void> Function(MediaCommands) command, String name) async {
    final commands = _commands;
    if (commands == null) {
      debugPrint('=== CONTROLES: "$name" antes de conectar el reproductor; queda para cuando esté listo ===');
      _pending = command;
      return;
    }
    await command(commands);
  }

  @override
  Future<void> play() => _run((c) => c.play(), 'play');

  @override
  Future<void> pause() => _run((c) => c.pause(), 'pause');

  @override
  Future<void> skipToNext() => _run((c) => c.next(), 'siguiente');

  @override
  Future<void> skipToPrevious() => _run((c) => c.previous(), 'anterior');

  @override
  Future<void> seek(Duration position) async {
    final seek = _commands?.seek;
    if (seek != null) await seek(position);
  }

  @override
  Future<void> stop() => _run((c) => c.stop(), 'stop');
}
