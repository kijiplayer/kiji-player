import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';

/// Un motor de audio simulado (sin sonido) para las pruebas de reproducción: tarda en crearse y en cargar como el de
/// verdad, y una carga nueva interrumpe a la anterior. Un archivo con «lenta» en el nombre tarda [slowLoad]; uno con
/// «danada», no abre; una «corta» dura 20 segundos.
class FakeJustAudio extends JustAudioPlatform {
  FakeJustAudio({
    this.create = const Duration(milliseconds: 40),
    this.load = const Duration(milliseconds: 20),
    this.slowLoad = const Duration(seconds: 4),
  });

  final Duration create;
  final Duration load;
  final Duration slowLoad;

  /// Los reproductores abiertos ahora.
  final players = <String, FakePlayer>{};

  /// Las canciones que se pidieron, en orden.
  final loads = <String>[];

  /// Lo pone en lugar del motor de verdad (y una sesión de audio que siempre dice que sí).
  static FakeJustAudio install({Duration? create, Duration? load, Duration? slowLoad}) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.ryanheise.audio_session'),
      (call) async => null,
    );
    final fake = FakeJustAudio(
      create: create ?? const Duration(milliseconds: 40),
      load: load ?? const Duration(milliseconds: 20),
      slowLoad: slowLoad ?? const Duration(seconds: 4),
    );
    JustAudioPlatform.instance = fake;
    return fake;
  }

  /// La canción que está sonando de verdad (null: ninguna).
  String? get sounding {
    for (final player in players.values) {
      if (player.playing && player.state == ProcessingStateMessage.ready) return player.current;
    }
    return null;
  }

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async {
    await Future<void>.delayed(create);
    return players[request.id] = FakePlayer(this, request.id);
  }

  @override
  Future<DisposePlayerResponse> disposePlayer(DisposePlayerRequest request) async {
    await players.remove(request.id)?.release();
    return DisposePlayerResponse();
  }

  @override
  Future<DisposeAllPlayersResponse> disposeAllPlayers(DisposeAllPlayersRequest request) async {
    for (final id in [...players.keys]) {
      await players.remove(id)?.release();
    }
    return DisposeAllPlayersResponse();
  }
}

class FakePlayer extends AudioPlayerPlatform {
  FakePlayer(this._engine, super.id);

  final FakeJustAudio _engine;
  final _events = StreamController<PlaybackEventMessage>.broadcast();
  ProcessingStateMessage state = ProcessingStateMessage.idle;
  bool playing = false;
  String? current;
  Duration position = Duration.zero;
  Duration get length => current!.contains('corta') ? const Duration(seconds: 20) : const Duration(minutes: 3);
  Completer<void>? _loading;

  @override
  Stream<PlaybackEventMessage> get playbackEventMessageStream => _events.stream;

  void _emit({int? errorCode, String? errorMessage}) {
    if (_events.isClosed) return;
    _events.add(
      PlaybackEventMessage(
        processingState: state,
        updateTime: DateTime.now(),
        updatePosition: position,
        bufferedPosition: position,
        duration: state == ProcessingStateMessage.ready ? length : null,
        icyMetadata: null,
        currentIndex: 0,
        androidAudioSessionId: null,
        errorCode: errorCode,
        errorMessage: errorMessage,
      ),
    );
  }

  void _abort() {
    final pending = _loading;
    _loading = null;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(PlatformException(code: 'abort', message: 'Loading interrupted'));
    }
  }

  static String _name(AudioSourceMessage source) => switch (source) {
    ConcatenatingAudioSourceMessage(:final children) when children.isNotEmpty => _name(children.first),
    UriAudioSourceMessage(:final uri) => Uri.parse(uri).pathSegments.last,
    _ => '?',
  };

  @override
  Future<LoadResponse> load(LoadRequest request) async {
    _abort();
    final loading = _loading = Completer<void>();
    final name = _name(request.audioSourceMessage);
    _engine.loads.add(name);
    current = name;
    state = ProcessingStateMessage.loading;
    _emit();
    Timer(name.contains('lenta') ? _engine.slowLoad : _engine.load, () {
      if (!loading.isCompleted) loading.complete();
    });
    await loading.future;
    if (name.contains('danada')) {
      state = ProcessingStateMessage.idle;
      _emit(errorCode: 3003, errorMessage: 'no se puede abrir');
      throw PlatformException(code: '3003', message: 'no se puede abrir');
    }
    position = request.initialPosition ?? Duration.zero;
    state = ProcessingStateMessage.ready;
    _emit();
    return LoadResponse(duration: length);
  }

  /// Un aviso suelto con la posición, como los que manda mpv en la PC decenas de veces por segundo.
  void tick(Duration at) {
    position = at;
    _emit();
  }

  /// Corta lo que suena con un error (se fue internet, el archivo se terminó antes).
  void fail() {
    state = ProcessingStateMessage.idle;
    _emit(errorCode: 2001, errorMessage: 'sin red');
  }

  Future<void> release() async {
    _abort();
    state = ProcessingStateMessage.idle;
    await _events.close();
  }

  @override
  Future<PlayResponse> play(PlayRequest request) async {
    playing = true;
    return PlayResponse();
  }

  @override
  Future<PauseResponse> pause(PauseRequest request) async {
    playing = false;
    return PauseResponse();
  }

  @override
  Future<SeekResponse> seek(SeekRequest request) async {
    position = request.position ?? Duration.zero;
    _emit();
    return SeekResponse();
  }

  @override
  Future<SetVolumeResponse> setVolume(SetVolumeRequest request) async => SetVolumeResponse();
  @override
  Future<SetSpeedResponse> setSpeed(SetSpeedRequest request) async => SetSpeedResponse();
  @override
  Future<SetPitchResponse> setPitch(SetPitchRequest request) async => SetPitchResponse();
  @override
  Future<SetSkipSilenceResponse> setSkipSilence(SetSkipSilenceRequest request) async => SetSkipSilenceResponse();
  @override
  Future<SetLoopModeResponse> setLoopMode(SetLoopModeRequest request) async => SetLoopModeResponse();
  @override
  Future<SetShuffleModeResponse> setShuffleMode(SetShuffleModeRequest request) async => SetShuffleModeResponse();
  @override
  Future<SetShuffleOrderResponse> setShuffleOrder(SetShuffleOrderRequest request) async => SetShuffleOrderResponse();
  @override
  Future<SetAndroidAudioAttributesResponse> setAndroidAudioAttributes(
    SetAndroidAudioAttributesRequest request,
  ) async => SetAndroidAudioAttributesResponse();
  @override
  Future<SetAutomaticallyWaitsToMinimizeStallingResponse> setAutomaticallyWaitsToMinimizeStalling(
    SetAutomaticallyWaitsToMinimizeStallingRequest request,
  ) async => SetAutomaticallyWaitsToMinimizeStallingResponse();
  @override
  Future<ConcatenatingInsertAllResponse> concatenatingInsertAll(ConcatenatingInsertAllRequest request) async =>
      ConcatenatingInsertAllResponse();
  @override
  Future<ConcatenatingRemoveRangeResponse> concatenatingRemoveRange(ConcatenatingRemoveRangeRequest request) async =>
      ConcatenatingRemoveRangeResponse();
}
