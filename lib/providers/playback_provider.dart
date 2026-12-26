import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter/widgets.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../features/equalizer/data/equalizer_notifier.dart';
import '../features/history/listening_history.dart';
import '../features/playback_extras/domain/playback_rules.dart';
import '../features/playback_memory/data/playback_memory_store.dart';
import '../features/playback_memory/domain/playback_snapshot.dart';
import '../features/queue/domain/queue_operations.dart';
import '../features/settings/data/settings_store.dart';
import '../features/extractor/data/alternatives.dart';
import '../features/extractor/data/engines.dart';
import '../features/extractor/data/path_health.dart';
import '../features/extractor/data/stream_resolver.dart';
import '../features/reports/data/error_reporter.dart';
import '../features/extractor/domain/resolved_stream.dart';
import '../features/extractor/data/ytdlp_engine.dart';
import '../features/extractor/domain/extraction_failure.dart';
import '../features/stream_cache/data/chunked_source.dart';
import '../features/stream_cache/data/stream_cache.dart';
import '../utils/app_visible.dart';
import '../utils/duration_formatter.dart';
import '../utils/startup_log.dart';
import '../features/desktop/startup_entry.dart' show KijiLaunch;
import '../features/system_media/data/device_cover.dart';
import '../features/system_media/domain/system_media_controls.dart';
import '../features/yt_music/data/ytm_client.dart';
import '../features/yt_music/domain/subtitle_parser.dart';
import '../models/track.dart';
import 'downloads_provider.dart';
import 'system_media_provider.dart';
import '../features/account/data/account_store.dart';
import '../features/sleep_timer/sleep_timer_provider.dart';
import '../features/audio_quality/data/yt_audio_info_store.dart';
import '../features/loudness/data/loudness_analyzer.dart';
import '../features/loudness/domain/loudness.dart';
import '../features/account/domain/yt_session.dart';
import '../features/remote/data/remote_audio.dart';
import 'player_opener.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Nombrado "PlaybackRepeatMode" (no "RepeatMode" a secas) porque Flutter
/// ya expone su propio `RepeatMode` en material.dart (usado por animaciones
/// repetitivas) — usar el mismo nombre genera un import ambiguo.
enum PlaybackRepeatMode { off, all, one }

class PlaybackState {
  const PlaybackState({
    required this.track,
    required this.isPlaying,
    required this.position,
    required this.duration,
    required this.shuffleEnabled,
    required this.isInitialized,
    required this.queue,
    required this.currentIndex,
    required this.repeatMode,
    this.volume = 1.0,
    this.isLoading = false,
  });

  /// Volumen de Kiji, de 0 a 1 (independiente del volumen del sistema).
  final double volume;

  /// Pista actual, o null si todavía no se eligió ninguna (app recién
  /// instalada o sin guardado).
  final Track? track;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final bool shuffleEnabled;
  final bool isInitialized;

  /// Se tocó play y la canción todavía se está preparando (YouTube tarda unos segundos): el play lo muestra, para que
  /// no parezca que el toque no hizo nada.
  final bool isLoading;

  /// Lista de pistas de la cola actual (por ejemplo, toda la Biblioteca
  /// visible al momento de tocar una canción).
  final List<Track> queue;

  /// Índice de [track] dentro de [queue].
  final int currentIndex;
  final PlaybackRepeatMode repeatMode;

  factory PlaybackState.initial() {
    return const PlaybackState(
      track: null,
      isPlaying: false,
      position: Duration.zero,
      duration: Duration.zero,
      shuffleEnabled: false,
      isInitialized: false,
      queue: [],
      currentIndex: 0,
      repeatMode: PlaybackRepeatMode.off,
    );
  }

  double get progress => duration.inMilliseconds == 0 ? 0 : position.inMilliseconds / duration.inMilliseconds;

  PlaybackState copyWith({
    Track? track,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    bool? shuffleEnabled,
    bool? isInitialized,
    List<Track>? queue,
    int? currentIndex,
    PlaybackRepeatMode? repeatMode,
    double? volume,
    bool? isLoading,
  }) {
    return PlaybackState(
      track: track ?? this.track,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      isInitialized: isInitialized ?? this.isInitialized,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      repeatMode: repeatMode ?? this.repeatMode,
      volume: volume ?? this.volume,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Avisos cortos para el usuario (sin detalles técnicos). La pantalla
/// principal los muestra como SnackBar y los limpia.
final playbackNoticeProvider = StateProvider<PlaybackNotice?>((ref) => null);

enum NoticeAction { openDownloads }

/// Aviso corto para el usuario, con una acción opcional.
class PlaybackNotice {
  const PlaybackNotice(this.message, {this.action});

  final String message;
  final NoticeAction? action;
}

/// Formas de abrir una URL de YouTube, de la preferida a la de respaldo.
enum _SourceMode { cached, withHeaders, plain }

/// Cómo terminó un intento de cargar una canción.
/// [contentBlocked]: la canción tiene un problema propio (edad, no disponible…); se salta sin
/// contar como falla del extractor.
/// [unplayable]: YouTube no la deja sonar ahora. [failed]: no se pudo abrir, y no es culpa de YouTube ni de internet
/// (un archivo del dispositivo, un servidor propio, el reproductor).
enum LoadResult { loaded, cancelled, offline, unplayable, failed, contentBlocked }

/// Cuándo reiniciar el reproductor solo (autocuración, 0.8.2). Un error del reproductor mismo
/// (del plugin nativo o de los efectos: `PlatformException`, o un `StateError`), no de internet ni
/// del archivo, es lo que antes dejaba a Kiji sin sonar hasta forzar la detención. También una carga
/// «interrumpida» que nadie interrumpió, si [PlayerOpener] no la pudo destrabar. Se reinicia como
/// mucho una vez cada [cooldown]: si vuelve a fallar enseguida, no se insiste (se salta la canción
/// como siempre).
class PlayerHealer {
  PlayerHealer({this.cooldown = const Duration(seconds: 30)});

  final Duration cooldown;
  DateTime? _last;

  static bool isPlayerFault(Object error) =>
      error is PlatformException || error is StateError || error is PlayerInterruptedException;

  bool shouldHeal(Object error, DateTime now) {
    final last = _last;
    if (!isPlayerFault(error) || (last != null && now.difference(last) < cooldown)) return false;
    _last = now;
    return true;
  }
}

class PlaybackNotifier extends Notifier<PlaybackState> {
  AudioPlayer? _player;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  final _random = Random();
  late final _memory = PlaybackMemoryStore();
  late final _ytClient = YtMusicClient();

  /// Motores de extracción: en Android A (InnerTubeX) → B (Kiji); en PC, B.
  late final StreamResolver _resolver = StreamResolver(
    engines: [InnerTubeXEngine(), KijiEngine(_ytClient), ref.read(ytDlpEngineProvider)],
  );

  /// Problema de contenido de la última canción que no se pudo cargar (para el aviso).
  ContentProblem? _lastContentProblem;
  Timer? _saveTimer;
  AppLifecycleListener? _lifecycleListener;

  /// Se incrementa en cada carga: si el usuario elige otra canción mientras
  /// una carga anterior sigue en curso, la anterior se descarta.
  int _loadToken = 0;
  StreamSubscription<int?>? _sessionSubscription;
  EqualizerNotifier? _equalizer;

  /// Velocidad y tono de "Sonido" en el reproductor (y en la cola de la mezcla, si suena).
  Future<void> _applyRate(({double speed, double pitch}) rate) async {
    for (final player in [?_player, ?_tail]) {
      try {
        await player.setSpeed(rate.speed);
        await player.setPitch(rate.pitch);
      } catch (error) {
        debugPrint('=== SONIDO: no se pudo cambiar velocidad/tono: $error ===');
      }
    }
    // La notificación calcula la barra con la velocidad: sin avisarle, se desfasaba.
    _pushSystemState();
  }

  bool _wasPlaying = false;

  /// Pone las canciones en [_player] sin que quede trabado.
  var _opener = PlayerOpener();

  /// Lo último que se pidió: música (true) o pausa. Una carga que termina, un corte que se recupera o el Modo de Gracia
  /// solo hacen sonar algo si se quería escuchar: en pausa nada suena solo (Cero Sorpresas).
  bool _wantsMusic = false;

  /// La carga en curso (su número es el de [_loadToken]).
  ({int token, DateTime since})? _loading;
  Timer? _loadingTimer;

  /// Mover la barra mientras la canción se prepara: empieza desde ahí.
  Duration? _seekOnLoad;

  /// Una canción del dispositivo está al instante: recién pasado este tiempo se muestra que está cargando.
  static const loadingShownAfter = Duration(milliseconds: 400);

  /// Cada cuánto se avisa el avance de la canción.
  static const positionStep = Duration(milliseconds: 200);

  /// Si una carga lleva más que esto, tocar play otra vez empieza de nuevo en lugar de seguir esperándola.
  static const loadPatience = Duration(seconds: 10);

  /// Notificación, pantalla de bloqueo y auriculares.
  late SystemMediaControls _controls;

  /// La notificación aparece recién cuando el usuario reproduce algo en esta
  /// sesión: abrir la app con una canción restaurada en pausa no muestra nada
  /// (Cero Sorpresas).
  bool _shownInSystem = false;

  /// Caché de lo escuchado.
  late final _cache = StreamCache();

  /// Cliente de YouTube de la canción que suena (para reintentar con otro).
  String? _currentClient;
  Duration _lastPlayedPosition = Duration.zero;

  /// Cuándo se mostró el último avance.
  DateTime _stepShownAt = DateTime(0);

  /// El archivo guardado por Kiji (descarga o caché) que está sonando.
  File? _savedFile;

  /// Archivos guardados que resultaron estar a medias, con su fecha: con internet, esas canciones suenan por internet
  /// hasta que se bajen de nuevo (el archivo cambia).
  final _halfFiles = <String, DateTime>{};
  bool _recovering = false;
  int _consecutiveFailures = 0;
  int _consecutiveBlocked = 0;

  /// Canciones pedidas con "Reproducir a continuación" que todavía no
  /// sonaron. Ganan sobre el aleatorio.
  final Set<String> _requestedNext = {};

  /// Con aleatorio: el orden original de la cola (ids), para volver a él al apagarlo.
  List<String>? _unshuffledIds;

  /// Por qué se pausó (para el registro).
  String? _pauseReason;
  static const _userPause = 'botón de pausa'; // l10n-ignore

  /// Esperando que vuelva la salida de audio (ver [pause]).
  Timer? _outputWait;

  @override
  PlaybackState build() {
    // Las pausas por desconexión e interrupciones las maneja PlaybackAutomation (con su motivo).
    // Sin efectos en el AudioPipeline: el ecualizador (Android) va por SoundEffects.kt, enganchado
    // a la sesión de audio. Si no se puede crear, la canción carga y suena igual (0.8.2).
    _player = _newPlayer();
    ref.read(equalizerProvider);
    // "Sonido": margen de seguridad cuando el ecualizador o los bajos suben mucho (no satura).
    _headroom = ref.read(equalizerProvider).playerHeadroom;
    ref.listen(equalizerProvider.select((s) => s.playerHeadroom), (_, gain) {
      _headroom = gain;
      unawaited(_applyVolume());
    });
    _tailHeadroom = ref.read(equalizerProvider).headroom;
    ref.listen(equalizerProvider.select((s) => s.headroom), (_, gain) {
      _tailHeadroom = gain;
      final tail = _tail;
      if (tail != null && _crossfading) unawaited(tail.setVolume(state.volume * _fade * gain * _level));
    });
    // «Volumen parejo» (1.0): al prenderlo o apagarlo, vale para la que ya suena.
    ref.listen(settingsProvider.select((s) => s.normalizeVolume), (_, _) {
      final track = state.track;
      if (track != null) _watchLevel(track);
    });
    // "Sonido": velocidad y tono (con "Efectos" apagado, siempre lo normal), en vivo.
    ref.listen(equalizerProvider.select((s) => s.playbackRate), (_, rate) => unawaited(_applyRate(rate)));
    // Salida bit-perfect: volumen entero, sin nada de Kiji en el medio.
    ref.listen(equalizerProvider.select((s) => s.bypassed), (_, _) => unawaited(_applyVolume()));
    // Android: el ecualizador, los bajos y la reverb se enganchan a la sesión de audio del reproductor.
    _equalizer = ref.read(equalizerProvider.notifier);
    _listenToSession();
    ref.onDispose(_dispose);

    _controls = ref.read(systemMediaControlsProvider);

    _listenToPlayer();
    unawaited(PathHealth.instance.load());
    // Paga los costos en frío del motor A (config, solver, BotGuard) fuera del primer play.
    // Sin red (p. ej. el teléfono recién sale del reposo) no se intenta: fallaría y no sirve.
    // Espera a que la canción restaurada termine de cargar: crea WebViews en el hilo principal y,
    // si coincide, la canción de la descarga tardaba segundos en estar lista.
    unawaited(
      _restored.future.then((_) => Future<void>.delayed(const Duration(milliseconds: 1500))).then((_) async {
        final online = await _isOnline();
        if (_player == null) return; // se cerró mientras tanto
        if (online) {
          await _resolver.prewarm();
        } else {
          debugPrint('=== EXTRACTOR: sin conexión al abrir; no se precalienta ===');
        }
      }),
    );

    // Guardado periódico mientras suena y al pasar a segundo plano.
    _saveTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (state.isPlaying) unawaited(_saveState());
    });
    _lifecycleListener = AppLifecycleListener(
      onStateChange: (lifecycle) {
        if (lifecycle == AppLifecycleState.hidden ||
            lifecycle == AppLifecycleState.paused ||
            lifecycle == AppLifecycleState.detached) {
          unawaited(_saveState());
        }
      },
    );

    // IMPORTANTE: no tocamos `state` de forma síncrona dentro de build():
    // Riverpod todavía no guardó el estado inicial y revienta con
    // "Bad state: Tried to read the state of an uninitialized provider".
    // El microtask lo difiere hasta después de que build() retorne.
    // La interfaz primero (bug de Windows): la cola se restaura después del primer cuadro, porque
    // cargar la canción crea el motor de audio (libmpv en la PC), que puede tardar.
    unawaited(_restoreAfterFirstFrame());

    return PlaybackState.initial();
  }

  /// Se completa cuando la cola guardada ya se restauró (o no había nada): recién entonces arranca
  /// lo que puede esperar (el precalentamiento del extractor).
  final _restored = Completer<void>();

  Future<void> _restoreAfterFirstFrame() async {
    try {
      await SchedulerBinding.instance.endOfFrame.timeout(const Duration(seconds: 3));
    } on TimeoutException {
      StartupLog.mark('el primer cuadro tardó; se restaura la cola igual'); // l10n-ignore
    }
    await StartupLog.guard('restaurar la cola', _restoreState, limit: const Duration(seconds: 30)); // l10n-ignore
    if (!_restored.isCompleted) _restored.complete();
    // Los botones del sistema se conectan con la cola ya restaurada: un play de los auriculares
    // que despertó a Kiji espera hasta acá en vez de perderse.
    _controls.attach(
      MediaCommands(
        play: play,
        pause: () => pause(reason: 'notificación, pantalla de bloqueo o auriculares'), // l10n-ignore
        next: nextTrack,
        previous: previousTrack,
        seek: seekTo,
        stop: () => pause(reason: 'el sistema pidió detener'), // l10n-ignore
      ),
    );
    // Windows: la canción restaurada (en pausa) queda en los controles del sistema, así las teclas
    // multimedia la arrancan aunque Kiji esté minimizada. En Android la notificación espera al
    // primer play (Cero Sorpresas).
    final track = state.track;
    if (Platform.isWindows && track != null && !_shownInSystem) {
      _shownInSystem = true;
      await _showInSystem(track, duration: _player?.duration);
      _pushSystemState();
    }
  }

  // Las cabeceras (WebDAV con contraseña, el modo de YouTube con encabezados) las manda el propio motor
  // (media_kit en la PC, ExoPlayer en Android): el proxy de just_audio fallaba al cambiar de canción
  // («Headers already sent»).
  AudioPlayer _newPlayer() => AudioPlayer(handleInterruptions: false, useProxyForRequestHeaders: false);

  void _listenToSession() {
    final equalizer = _equalizer;
    if (equalizer == null) return;
    _sessionSubscription = _audioPlayer.androidAudioSessionIdStream.listen(
      equalizer.audioSessionChanged,
      onError: (Object error) => debugPrint('=== SONIDO: sin sesión de audio: $error ==='),
    );
  }

  final _healer = PlayerHealer();

  /// Autocuración: tira el reproductor (y sus efectos) y crea uno nuevo, con el mismo volumen,
  /// velocidad y tono, y la canción se vuelve a cargar (ver [PlayerHealer]).
  Future<bool> _healPlayer(Object error) async {
    if (!_healer.shouldHeal(error, DateTime.now())) return false;
    debugPrint('=== REPRODUCCION: el reproductor falló (${error.runtimeType}); se reinicia solo ===');
    await _stopTail();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _sessionSubscription?.cancel();
    _equalizer?.audioSessionChanged(null);
    final old = _player;
    _player = _newPlayer();
    _opener = PlayerOpener();
    try {
      await old?.dispose();
    } catch (disposeError) {
      debugPrint('=== REPRODUCCION: el reproductor viejo no se cerró bien: ${disposeError.runtimeType} ===');
    }
    _listenToSession();
    _listenToPlayer();
    await _applyVolume();
    await _applyRate(ref.read(equalizerProvider).playbackRate);
    return true;
  }

  AudioPlayer get _audioPlayer {
    final player = _player;
    if (player == null) {
      throw StateError('AudioPlayer no disponible');
    }
    return player;
  }

  void _listenToPlayer() {
    final player = _audioPlayer;

    _subscriptions
      ..add(
        player.playerStateStream.listen((playerState) {
          state = state.copyWith(isPlaying: playerState.playing);

          // Guardar al pausar (solo en la transición, no en cada evento).
          if (_wasPlaying && !playerState.playing) {
            debugPrint('=== PAUSA: ${_pauseReason ?? 'el reproductor o el sistema'} ===');
            _pauseReason = null;
            unawaited(_saveState());
          }
          _wasPlaying = playerState.playing;

          if (playerState.processingState == ProcessingState.completed) {
            unawaited(_handleTrackCompleted());
          }
          _pushSystemState();
        }),
      )
      ..add(
        player.playbackEventStream.listen(
          (_) => _pushSystemState(),
          onError: (Object error) => unawaited(_onPlaybackError(error)),
        ),
      )
      // just_audio 0.10 informa los errores de reproducción por aquí (no
      // como error de playbackEventStream).
      ..add(player.errorStream.listen((error) => unawaited(_onPlaybackError(error))))
      ..add(
        // Cinco veces por segundo alcanzan. `positionStream` divide la canción en 800 pasos: en una de 20 segundos
        // avisaba 40 veces por segundo, y cada aviso vuelve a dibujar la pantalla (batería).
        player.createPositionStream(minPeriod: positionStep, maxPeriod: positionStep).listen((_) {
          // Sin fuente cargada (p. ej. YouTube restaurado sin red), el
          // reproductor informa 0: conservamos la posición restaurada.
          // Leemos `player.position` y no el valor del evento: un evento
          // emitido durante la carga (con 0) puede llegar tarde y pisar la
          // posición restaurada.
          if (state.isInitialized) {
            final position = player.position;
            // En la PC, mpv manda la posición en cada aviso del motor (unas 40 veces por segundo): se muestra al mismo
            // paso que en el teléfono, salvo un salto (mover la barra) o en pausa.
            final now = DateTime.now();
            final jump = (position - state.position).abs();
            if (now.difference(_stepShownAt) >= positionStep * 0.75 ||
                jump > const Duration(seconds: 1) ||
                (!player.playing && jump > Duration.zero)) {
              _stepShownAt = now;
              state = state.copyWith(position: position);
            }
            // Última posición real mientras suena: al "terminar", just_audio
            // informa la duración completa aunque el audio se haya cortado.
            if (player.processingState != ProcessingState.completed) {
              _lastPlayedPosition = player.position;
            }
            _updateTransition(player.position);
            _maybeQueueGapless(player.position);
          }
        }),
      )
      // Sin silencios (1.0): el reproductor pasó solo a la siguiente que se le agregó.
      ..add(
        player.currentIndexStream.listen((index) {
          if (index == 1 && _gapless != null) unawaited(_onGaplessTransition());
        }),
      )
      ..add(
        player.durationStream.listen((duration) {
          // En la PC, mpv avisa «0» mientras abre el archivo: se deja la duración que ya se sabía.
          if (duration != null && duration > Duration.zero) {
            state = state.copyWith(duration: duration);
            final track = state.track;
            if (_shownInSystem && track != null) {
              unawaited(_showInSystem(track, duration: duration));
            }
          }
        }),
      );
  }

  /// Muestra [track] en la notificación / pantalla de bloqueo con la portada guardada en el
  /// dispositivo si la hay (descarga, música local, portada elegida): así se ve también sin
  /// internet. La de internet queda solo para lo que suena por streaming.
  Future<void> _showInSystem(Track track, {Duration? duration}) async {
    final cover = await deviceCoverFor(ref, track);
    await _controls.showTrack(track, duration: duration, coverFile: cover);
  }

  /// Informa al sistema (notificación, pantalla de bloqueo) qué está pasando.
  void _pushSystemState() {
    final player = _player;
    final track = state.track;
    if (player == null || track == null) return;
    if (!_shownInSystem) {
      if (!player.playing && !state.isLoading) return;
      _shownInSystem = true;
      unawaited(_showInSystem(track, duration: player.duration));
    }
    final waiting = _outputWait != null;
    // Mientras se busca la canción, el reproductor todavía tiene la anterior: su avance no es el de esta.
    final opening = state.isLoading;
    _controls.updatePlayback(
      // Cargando cuenta como sonando: la notificación responde al toque, y Android no congela a Kiji en segundo plano
      // antes de que la canción esté lista.
      playing: player.playing || waiting || opening,
      processing: waiting
          ? MediaProcessing.buffering
          : opening
          ? MediaProcessing.loading
          : switch (player.processingState) {
              // Mientras se crea (o se suelta para crearlo de nuevo) no está detenido: con «idle» Android cierra la
              // notificación.
              ProcessingState.idle => _loading != null ? MediaProcessing.loading : MediaProcessing.idle,
              ProcessingState.loading => MediaProcessing.loading,
              ProcessingState.buffering => MediaProcessing.buffering,
              ProcessingState.ready => MediaProcessing.ready,
              ProcessingState.completed => MediaProcessing.completed,
            },
      position: opening ? state.position : player.position,
      bufferedPosition: opening ? state.position : player.bufferedPosition,
      speed: player.speed,
    );
  }

  Future<void> _handleTrackCompleted() async {
    // Si se corta la red, el proxy de la caché entrega el audio incompleto y
    // el reproductor lo da por terminado. Si "terminó" lejos del final real,
    // es un corte: lo maneja el Modo de Gracia (y no se pierde la posición).
    final duration = state.duration;
    final position = _lastPlayedPosition;
    final early = duration > Duration.zero && position < duration - const Duration(seconds: 5);
    if ((_currentClient != null && (early || !await _isOnline())) || (_savedFile != null && early && await _isOnline())) {
      await _onPlaybackError(tx.terminoAntesDeTiempoEnS(position.inSeconds, duration.inSeconds), at: position);
      return;
    }

    // En pausa y con la barra llevada hasta el final: se queda ahí. Al tocar play, sigue con la siguiente.
    if (!_wantsMusic) return;

    // Terminó sola: la siguiente entra con la transición suave (si está activa).
    _fadeInPending = true;
    if (state.repeatMode == PlaybackRepeatMode.one) {
      _fadeInPending = false;
      _fadeInToken = _loadToken;
      await _audioPlayer.seek(Duration.zero);
      _startPlaying();
      return;
    }
    await nextTrack();
  }

  /// Carga [track] (índice [index] de la cola) en el reproductor, en este
  /// orden: archivo local → descarga → caché de lo escuchado → streaming de
  /// YouTube (con reintento por cliente). No decide qué hacer si falla: eso
  /// lo hace [_loadOrRecover] con el Modo de Gracia.
  Future<LoadResult> _loadTrack(
    Track track,
    int index, {
    bool autoPlay = true,
    Duration initialPosition = Duration.zero,
    Set<String> skipClients = const {},
  }) async {
    final token = ++_loadToken;
    _wantsMusic = autoPlay;
    _seekOnLoad = null;
    _loading = (token: token, since: DateTime.now());
    // Cargar otra fuente reemplaza la lista del reproductor: la que se había agregado ya no está.
    _gapless = null;
    // Otra canción (no un reintento de la misma): la velocidad y el tono vuelven a lo normal,
    // salvo que se haya elegido mantenerlos.
    if (state.track?.id != track.id) unawaited(ref.read(equalizerProvider.notifier).trackChanged());
    _fadeInToken = _fadeInPending ? token : -1;
    _fadeInPending = false;
    _requestedNext.remove(track.id);
    _currentClient = null;
    _savedFile = null;
    _lastPlayedPosition = initialPosition;
    state = state.copyWith(
      track: track,
      currentIndex: index,
      isInitialized: false,
      position: initialPosition,
      duration: Duration(milliseconds: track.durationMs),
      isLoading: state.isLoading && autoPlay,
    );
    if (autoPlay) _showLoadingSoon(token);
    if (_shownInSystem) unawaited(_showInSystem(track));
    _watchLevel(track);

    try {
      final loading = Stopwatch()..start();
      final result = await _setSource(track, initialPosition, token, skipClients);
      if (token != _loadToken) return LoadResult.cancelled;
      if (result != LoadResult.loaded) {
        state = state.copyWith(isInitialized: false, position: initialPosition);
        // Que la UI no siga mostrando "Reproduciendo" sobre una carga fallida.
        await _pausePlayer('no se pudo cargar la canción', keepWish: true); // l10n-ignore
        return result;
      }

      _consecutiveFailures = 0;
      _consecutiveBlocked = 0;
      if (_seekOnLoad case final seek?) {
        await _audioPlayer.seek(seek);
        if (token != _loadToken) return LoadResult.cancelled;
      }
      state = state.copyWith(isInitialized: true, position: _audioPlayer.position);
      debugPrint(
        '=== REPRODUCCION: "${track.title}" cargada en ${loading.elapsedMilliseconds} ms, '
        'desde ${formatDuration(_audioPlayer.position)} ===',
      );
      unawaited(_saveState());
      // No [autoPlay]: mientras cargaba pudieron tocar play (la restaurada al abrir) o pausa.
      if (_wantsMusic) {
        _startPlaying();
        // Historial local (Inicio: "Escuchado recientemente", "Para ti").
        // Restaurar al abrir (autoPlay: false) no cuenta como escuchar.
        ref.read(listeningHistoryProvider.notifier).record(track);
      }
      return LoadResult.loaded;
    } catch (error, stackTrace) {
      if (token != _loadToken) return LoadResult.cancelled;
      debugPrint('=== ERROR AL CARGAR "${track.title}" ===');
      debugPrint('$error');
      debugPrint('$stackTrace');
      // El reproductor mismo falló: se reinicia una vez, solo, y se vuelve a cargar la canción.
      if (await _healPlayer(error) && token == _loadToken) {
        return _loadTrack(
          track,
          index,
          autoPlay: _wantsMusic,
          initialPosition: _seekOnLoad ?? initialPosition,
          skipClients: skipClients,
        );
      }
      state = state.copyWith(isInitialized: false);
      await _pausePlayer('error al cargar la canción', keepWish: true); // l10n-ignore
      // Un archivo del equipo que no se puede reproducir (formato raro, dañado): se salta a la
      // siguiente con un aviso simple; no es culpa de internet ni de YouTube.
      if (track.source == TrackSource.local) {
        _lastContentProblem = null;
        return LoadResult.contentBlocked;
      }
      return await _isAvailableOffline(track) || await _isOnline() ? LoadResult.failed : LoadResult.offline;
    } finally {
      if (_loading?.token == token) _loadingEnded();
    }
  }

  /// Tocaron play y la canción [token] todavía no está: en un momento se ve que está cargando.
  void _showLoadingSoon(int token) {
    _loadingTimer?.cancel();
    _loadingTimer = Timer(loadingShownAfter, () {
      if (_loading?.token != token || !_wantsMusic || state.isLoading) return;
      state = state.copyWith(isLoading: true);
      _pushSystemState();
    });
  }

  void _loadingEnded() {
    _loading = null;
    _hideLoading();
  }

  void _hideLoading() {
    _loadingTimer?.cancel();
    if (_player == null || !state.isLoading) return; // ya cerrado, o no se llegó a mostrar
    state = state.copyWith(isLoading: false);
    _pushSystemState();
  }

  /// Pone una fuente en el reproductor sin que quede trabado (ver [PlayerOpener]).
  Future<void> _open(int token, Future<void> Function(AudioPlayer player) load) {
    final player = _audioPlayer;
    return _opener.open(player, () => load(player), current: () => token == _loadToken);
  }

  /// Abre un archivo guardado por Kiji (descarga o caché). false: está dañado y no se puede abrir.
  Future<bool> _openFile(File file, Duration initialPosition, int token) async {
    try {
      await _open(token, (player) => player.setFilePath(file.path, initialPosition: initialPosition));
      return true;
    } on PlayerException catch (error) {
      debugPrint('=== REPRODUCCION: un archivo guardado no se pudo abrir (${error.code}) ===');
      return false;
    }
  }

  /// [file] ya se cortó a la mitad una vez. Sin internet se usa igual: al menos suena esa parte.
  Future<bool> _isHalf(File file) async {
    final when = _halfFiles[file.path];
    return when != null && when == await file.lastModified() && await _isOnline();
  }

  void _setOrigin(Track track, AudioOrigin origin) {
    try {
      ref.read(audioOriginProvider.notifier).state = (trackId: track.id, origin: origin);
    } catch (error) {
      debugPrint('=== REPRODUCCION: no se pudo anotar el origen (${error.runtimeType}) ===');
    }
  }

  void _setPlayingFrom(String? name) {
    try {
      ref.read(playingFromProvider.notifier).state = (name == null || name.trim().isEmpty) ? null : name.trim();
    } catch (error) {
      debugPrint('=== REPRODUCCION: no se pudo anotar de dónde sale la cola (${error.runtimeType}) ===');
    }
  }

  Future<LoadResult> _setSource(Track track, Duration initialPosition, int token, Set<String> skipClients) async {
    final videoId = track.youtubeVideoId;
    if (track.source == TrackSource.remote) {
      // Música libre (bajada o del Internet Archive) y servidores del usuario.
      final RemoteSource remote;
      try {
        remote = await ref.read(remoteAudioProvider).sourceFor(track);
      } on RemoteUnavailable catch (error) {
        debugPrint('=== REPRODUCCION: "${track.title}" sin su servidor ($error); se salta ===');
        _lastContentProblem = null;
        return LoadResult.contentBlocked;
      }
      if (token != _loadToken) return LoadResult.cancelled;
      if (!remote.onDevice && !await _isOnline()) return LoadResult.offline;
      try {
        // Un servidor que no contesta (o un nodo del Internet Archive caído) no deja la carga colgada.
        await _open(
          token,
          (player) => player.setAudioSource(remote.source, initialPosition: initialPosition).timeout(remoteLoadTimeout),
        );
      } on TimeoutException {
        debugPrint('=== REPRODUCCION: "${track.title}" no respondió en ${remoteLoadTimeout.inSeconds} s; se salta ===');
        if (token != _loadToken) return LoadResult.cancelled;
        await _audioPlayer.stop();
        return LoadResult.failed;
      }
      _setOrigin(track, remote.onDevice ? AudioOrigin.download : AudioOrigin.stream);
      return LoadResult.loaded;
    }
    if (videoId == null) {
      await _open(token, (player) => player.setFilePath(track.audioUrl, initialPosition: initialPosition));
      _setOrigin(track, AudioOrigin.local);
      return LoadResult.loaded;
    }

    // Descargada: suena desde el disco (funciona en modo avión).
    final downloaded = await ref.read(downloadsRepositoryProvider).fileFor(videoId);
    if (token != _loadToken) return LoadResult.cancelled;
    if (downloaded != null && !await _isHalf(downloaded)) {
      debugPrint('=== REPRODUCCION: "${track.title}" desde la descarga ===');
      if (await _openFile(downloaded, initialPosition, token)) {
        _savedFile = downloaded;
        _setOrigin(track, AudioOrigin.download);
        return LoadResult.loaded;
      }
      // Dañada: no se borra nada; suena por internet y se avisa.
      if (token != _loadToken) return LoadResult.cancelled;
    }

    // Ya sonó entera antes: está en la caché, no se vuelve a bajar.
    final cached = await _cache.completeFile(videoId);
    if (token != _loadToken) return LoadResult.cancelled;
    if (cached != null && !await _isHalf(cached)) {
      debugPrint('=== REPRODUCCION: "${track.title}" desde la caché ===');
      unawaited(_cache.touch(cached));
      if (await _openFile(cached, initialPosition, token)) {
        _savedFile = cached;
        _setOrigin(track, AudioOrigin.cache);
        return LoadResult.loaded;
      }
      // Dañada: es solo una copia, se vuelve a bajar.
      await _cache.discard(cached);
      if (token != _loadToken) return LoadResult.cancelled;
    }

    // Sin red no tiene sentido probar los clientes (cada uno espera su
    // tiempo de conexión): el Modo de Gracia responde en el acto.
    if (!await _isOnline()) return downloaded == null ? LoadResult.offline : LoadResult.failed;

    // Canción con restricción de edad o bloqueada: se usa su versión "Canción" si ya se
    // encontró antes; si se sabe que no tiene, se salta enseguida.
    final alternatives = AlternativeFinder.of(_ytClient);
    final known = await alternatives.known(videoId);
    // Con la cuenta opcional se vuelve a probar una canción con restricción de edad.
    final accountMayHelp = known.blocked == ContentProblem.ageRestricted && YtSessionHolder.signedIn;
    if (known.blocked != null && known.swap == null && !accountMayHelp) {
      _lastContentProblem = known.blocked;
      return LoadResult.contentBlocked;
    }
    var sourceId = known.swap ?? videoId;
    var searchedAlternative = known.swap != null;

    final tried = {...skipClients};
    while (true) {
      final lowQuality = await _useLowQuality();
      final outcome = await _resolver.resolve(sourceId, lowQuality: lowQuality, skipPaths: tried);
      if (token != _loadToken) return LoadResult.cancelled;
      final stream = outcome.stream;
      if (stream == null) {
        if (outcome.problem != null) {
          if (!searchedAlternative) {
            searchedAlternative = true;
            final alternative = await alternatives.find(track);
            if (token != _loadToken) return LoadResult.cancelled;
            if (alternative != null && alternative != sourceId) {
              debugPrint(
                '=== REPRODUCCION: $videoId tiene un problema propio; se prueba la versión Canción $alternative ===',
              );
              sourceId = alternative;
              tried.clear();
              continue;
            }
          }
          _lastContentProblem = outcome.problem;
          alternatives.markBlocked(videoId, outcome.problem!);
          debugPrint('=== REPRODUCCION: $videoId tiene un problema propio: ${outcome.problem!.name} ===');
          return LoadResult.contentBlocked;
        }
        final offline = outcome.offline || !await _isOnline();
        debugPrint(
          '=== REPRODUCCION: sin audio para $videoId '
          '(${offline ? "sin conexión" : tx.caminosAgotados}) ===',
        );
        if (!offline) ErrorReporter.instance.unplayable(videoId);
        return offline ? LoadResult.offline : LoadResult.unplayable;
      }

      // Primero con la fuente por pedazos (renueva la URL si la rechazan y guarda la caché);
      // si no abre, la URL directa con sus encabezados.
      for (final mode in _SourceMode.values) {
        try {
          final AudioSource source;
          if (stream.isHls) {
            if (mode != _SourceMode.cached) continue;
            source = HlsAudioSource(Uri.parse(stream.url), headers: stream.headers);
          } else if (mode == _SourceMode.cached) {
            source = ChunkedYtSource(
              stream: stream,
              cacheFile: await _cache.targetFor(videoId, stream.extension),
              refresh: (refused) async {
                await _resolver.refused(refused);
                tried.add(refused.path);
                final again = await _resolver.resolve(sourceId, lowQuality: lowQuality, skipPaths: tried);
                if (again.stream != null) _currentClient = again.stream!.path;
                return again.stream;
              },
            );
          } else if (mode == _SourceMode.withHeaders) {
            source = AudioSource.uri(Uri.parse(stream.url), headers: stream.headers);
          } else {
            continue;
          }
          await _open(token, (player) => player.setAudioSource(source, initialPosition: initialPosition));
          if (token != _loadToken) return LoadResult.cancelled;
          _currentClient = stream.path;
          _currentStream = stream;
          unawaited(YtAudioInfoStore.instance.rememberStream(videoId, stream));
          if (stream.loudnessDb != null) _youTubeLevel(track, stream.loudnessDb!);
          _setOrigin(track, AudioOrigin.stream);
          if (sourceId != videoId && known.swap == null) {
            alternatives.remember(videoId, sourceId);
            _notify(PlaybackNotice(tx.elVideoTieneRestriccionOEsta(track.title)));
          } else if (downloaded != null) {
            _notify(PlaybackNotice(tx.descargaDanadaSuenaPorInternet(track.title)));
          }
          if (mode != _SourceMode.cached) {
            debugPrint('=== REPRODUCCION: "${track.title}" sin la fuente por pedazos (${mode.name}) ===');
          }
          unawaited(_cache.evict(limitBytes: ref.read(settingsProvider).streamCacheLimitBytes, keepVideoId: videoId));
          return LoadResult.loaded;
        } on PlayerInterruptedException {
          if (token != _loadToken) return LoadResult.cancelled;
          rethrow; // nadie eligió otra: el reproductor quedó trabado y se reinicia (ver [PlayerHealer])
        } on PlayerException catch (error) {
          debugPrint(
            '=== REPRODUCCION: [${stream.path}] modo ${mode.name} '
            'falló: ${error.code} ${error.message} ===',
          );
        }
      }
      PathHealth.instance.recordFormFailure(stream.path, tx.elAudioNoSePudoAbrir);
      tried.add(stream.path);
    }
  }

  /// Olvida la cola guardada (al apagar "Recordar la cola al cerrar").
  Future<void> forgetSavedQueue() => _memory.clear();

  /// Vacía la caché de lo escuchado (Configuración → Almacenamiento).
  Future<void> clearStreamCache() => _cache.clear();

  /// Arranca la música sin esperar: en just_audio, play() termina recién
  /// cuando la música se pausa, y quien llamó (la búsqueda, el botón de la
  /// notificación) quedaría "cargando" todo ese tiempo.
  void _startPlaying() {
    _wantsMusic = true;
    unawaited(
      _audioPlayer.play().catchError((Object error) => debugPrint('=== REPRODUCCION: play() falló: $error ===')),
    );
  }

  /// Ahorro de datos: calidad baja con datos móviles.
  Future<bool> _useLowQuality() async {
    final dataSaver = ref.read(settingsProvider).dataSaver;
    if (!dataSaver) return false;
    try {
      final low = useLowQuality(dataSaver: true, connection: await Connectivity().checkConnectivity());
      if (low) debugPrint('=== REPRODUCCION: ahorro de datos, calidad baja ===');
      return low;
    } catch (error) {
      debugPrint('=== REPRODUCCION: no se pudo ver el tipo de conexión: $error ===');
      return false;
    }
  }

  Future<bool> _isOnline() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return !result.every((r) => r == ConnectivityResult.none);
    } catch (error) {
      debugPrint('=== REPRODUCCION: no se pudo saber si hay conexión: $error ===');
      return true;
    }
  }

  /// Puede sonar sin internet: local que existe, descargada o en caché completa.
  Future<bool> _isAvailableOffline(Track track) async {
    // De un servidor o del Internet Archive: solo si está bajada. Antes contaban todas, y una cola de un servidor sin
    // conexión daba vueltas para siempre.
    if (track.source == TrackSource.remote) return ref.read(remoteAudioProvider).onDevice(track);
    final videoId = track.youtubeVideoId;
    if (videoId == null) return _isAvailable(track);
    return await ref.read(downloadsRepositoryProvider).fileFor(videoId) != null ||
        await _cache.completeFile(videoId) != null;
  }

  /// Carga y, si falla, aplica el Modo de Gracia. En pausa no: queda elegida, y al tocar play se intenta otra vez.
  Future<void> _loadOrRecover(
    Track track,
    int index, {
    Duration initialPosition = Duration.zero,
    bool autoPlay = true,
  }) async {
    final result = await _loadTrack(track, index, initialPosition: initialPosition, autoPlay: autoPlay);
    if (result == LoadResult.loaded || result == LoadResult.cancelled || !_wantsMusic) return;
    await _grace(track, index, result, initialPosition);
  }

  /// Modo de Gracia: la música no se traba ni muestra errores
  /// técnicos. Sin conexión, sigue con lo que está guardado en el teléfono; si
  /// YouTube no deja reproducir una canción, pasa a la siguiente.
  Future<void> _grace(Track track, int index, LoadResult result, Duration position) async {
    final queue = state.queue;

    if (result == LoadResult.offline) {
      for (var step = 1; step < queue.length; step++) {
        final candidate = (index + step) % queue.length;
        if (await _isAvailableOffline(queue[candidate])) {
          _notify(PlaybackNotice(tx.sinConexionSeguimosConQueEsta(queue[candidate].title)));
          await _loadOrRecover(queue[candidate], candidate);
          return;
        }
      }
      // Nada para escuchar sin red: queda en pausa en el mismo punto, y al
      // tocar play se reintenta desde ahí.
      await _pausePlayer('sin conexión'); // l10n-ignore
      state = state.copyWith(track: track, currentIndex: index, position: position, isInitialized: false);
      _notify(PlaybackNotice(tx.sinConexionLaMusicaQuedoEn, action: NoticeAction.openDownloads));
      return;
    }

    if (result == LoadResult.contentBlocked) {
      // No es culpa del extractor: se salta sin contar como falla. Si ya se probaron todas (con «repetir», un servidor
      // apagado), se detiene en vez de dar vueltas para siempre.
      final problem = _lastContentProblem;
      final next = ++_consecutiveBlocked >= queue.length
          ? null
          : index + 1 < queue.length
          ? index + 1
          : (state.repeatMode == PlaybackRepeatMode.off ? null : 0);
      _notify(
        PlaybackNotice(
          '«${track.title}»: ${problem == null ? tx.noSePuedeReproducir : contentProblemText(problem)}. '
          '${next == null || next == index ? '' : tx.pasamosALaSiguiente}',
        ),
      );
      // Solo una cuenta lo resuelve: se ofrece iniciar sesión (una vez por canción como mucho).
      final videoId = track.youtubeVideoId;
      if (problem == ContentProblem.ageRestricted &&
          videoId != null &&
          !YtSessionHolder.signedIn &&
          !ref.read(settingsProvider).accountPromptsOff &&
          askedForAccount.add(videoId)) {
        ref.read(accountOfferProvider.notifier).state = AccountOffer(track: track);
      }
      if (next == null || next == index) {
        _consecutiveBlocked = 0;
        await _pausePlayer('contenido bloqueado y no hay otra canción'); // l10n-ignore
        state = state.copyWith(position: position, isInitialized: false);
        return;
      }
      await _loadOrRecover(queue[next], next);
      return;
    }

    _consecutiveFailures++;
    final next = index + 1 < queue.length ? index + 1 : (state.repeatMode == PlaybackRepeatMode.off ? null : 0);
    if (next == null || next == index || _consecutiveFailures >= 3) {
      _consecutiveFailures = 0;
      await _pausePlayer('no se pudo reproducir'); // l10n-ignore
      state = state.copyWith(position: position, isInitialized: false);
      // Ni YouTube ni internet tuvieron que ver: el aviso no les echa la culpa.
      if (result == LoadResult.failed) {
        _notify(PlaybackNotice(tx.noSePudoReproducirTocaPlay));
        return;
      }
      final suggestC = YtDlpEngine.platformSupported && !ref.read(settingsProvider).ytDlpAccepted;
      _notify(
        PlaybackNotice(
          suggestC ? tx.youtubeNoDejaProbarMotorC : tx.youtubeNoEstaDejandoReproducirAhora,
          action: NoticeAction.openDownloads,
        ),
      );
      return;
    }
    _notify(PlaybackNotice(tx.noSePudoReproducirPasamosA(track.title)));
    await _loadOrRecover(queue[next], next);
  }

  /// Error a mitad de canción (se cortó la red, la URL venció...).
  Future<void> _onPlaybackError(Object error, {Duration? at}) async {
    final track = state.track;
    // Durante una carga los errores los maneja el propio _setSource (prueba
    // otro modo u otro cliente); aquí solo llegan los de una canción que ya
    // estaba sonando.
    if (track == null || _recovering || !state.isInitialized) {
      debugPrint('=== REPRODUCCION: error durante la carga (lo maneja la carga): $error ===');
      return;
    }
    _recovering = true;
    try {
      final position = at ?? _lastPlayedPosition;
      final index = state.currentIndex;
      debugPrint(
        '=== REPRODUCCION: error a mitad de "${track.title}" en '
        '${position.inSeconds} s: $error ===',
      );
      // En pausa (se cortó mientras guardaba lo que falta): nada suena solo. Al tocar play sigue desde ahí.
      if (!_wantsMusic) {
        state = state.copyWith(isInitialized: false, position: position);
        return;
      }

      // Una descarga (o la copia en caché) a medias: sigue por internet desde donde se cortó. No se borra nada.
      final saved = _savedFile;
      final early = state.duration == Duration.zero || position < state.duration - const Duration(seconds: 5);
      if (saved != null && early && await _isOnline()) {
        debugPrint('=== REPRODUCCION: el archivo guardado de "${track.title}" está a medias; sigue por internet ===');
        try {
          _halfFiles[saved.path] = await saved.lastModified();
        } on FileSystemException {
          // Ya no está: por internet igual.
        }
        final result = await _loadTrack(track, index, initialPosition: position);
        if (result == LoadResult.loaded || result == LoadResult.cancelled || !_wantsMusic) return;
        await _grace(track, index, result, position);
        return;
      }

      final client = _currentClient;
      if (client != null && await _isOnline()) {
        // Reintentar con el siguiente camino.
        PathHealth.instance.recordFormFailure(client, tx.seCortoDuranteLaReproduccion);
        final result = await _loadTrack(track, index, initialPosition: position, skipClients: {client});
        if (result == LoadResult.loaded || result == LoadResult.cancelled || !_wantsMusic) return;
        await _grace(track, index, result, position);
        return;
      }
      final online = await _isOnline();
      await _grace(track, index, online ? LoadResult.unplayable : LoadResult.offline, position);
    } finally {
      _recovering = false;
    }
  }

  /// Reproduce una única pista suelta, convirtiéndola en una cola de un
  /// solo elemento. [startAt]: desde qué segundo (un "Momento").
  Future<void> playTrack(Track track, {Duration startAt = Duration.zero}) async {
    await _stopTail();
    _setPlayingFrom(null);
    _requestedNext.clear();
    _unshuffledIds = null;
    state = state.copyWith(queue: [track], currentIndex: 0);
    await _loadOrRecover(track, 0, initialPosition: startAt);
  }

  /// Reproduce [tracks] como cola completa, empezando en [startIndex].
  /// Esto es lo que usa la Biblioteca al tocar una canción: toda la lista
  /// visible se vuelve la cola, para que Siguiente/Anterior tengan sentido.
  /// [from]: nombre de la playlist, álbum o artista de donde sale la cola («Reproduciendo desde»).
  Future<void> playQueue(List<Track> tracks, {int startIndex = 0, String? from}) async {
    await _stopTail();
    if (tracks.isEmpty) return;
    _setPlayingFrom(from);
    var queue = QueueSnapshot(tracks, startIndex.clamp(0, tracks.length - 1));
    _requestedNext.clear();
    _unshuffledIds = null;
    if (state.shuffleEnabled) {
      _unshuffledIds = [for (final track in tracks) track.id];
      queue = queue.shuffled(_random);
    }
    state = state.copyWith(queue: queue.tracks, currentIndex: queue.currentIndex);
    await _loadOrRecover(queue.current!, queue.currentIndex);
  }

  // ---------------------------------------------------------------------
  // Cola
  // ---------------------------------------------------------------------

  QueueSnapshot get _queueSnapshot => QueueSnapshot(state.queue, state.currentIndex);

  void _applyQueue(QueueSnapshot queue) {
    state = state.copyWith(queue: queue.tracks, currentIndex: queue.currentIndex);
    unawaited(_saveState());
  }

  /// Reordena la cola (índices finales, ya ajustados).
  void moveInQueue(int from, int to) => _applyQueue(_queueSnapshot.move(from, to));

  /// Salta a la canción [index] de la cola.
  Future<void> playFromQueue(int index) async {
    await _stopTail();
    await _playAtIndex(index);
  }

  /// Quita la canción [index]. Devuelve lo necesario para deshacerlo.
  Future<RemovedFromQueue?> removeFromQueue(int index) async {
    if (index < 0 || index >= state.queue.length) return null;
    final removed = RemovedFromQueue(
      track: state.queue[index],
      index: index,
      wasCurrent: index == state.currentIndex,
      position: _audioPlayer.position,
      wasPlaying: _audioPlayer.playing,
    );
    final queue = _queueSnapshot.remove(index);

    if (queue.tracks.isEmpty) {
      // Cola vacía: se detiene y se olvida el guardado (si no, al reabrir
      // volvería la cola que el usuario acaba de vaciar).
      ++_loadToken;
      await _audioPlayer.stop();
      state = PlaybackState(
        track: null,
        isPlaying: false,
        position: Duration.zero,
        duration: Duration.zero,
        shuffleEnabled: state.shuffleEnabled,
        isInitialized: false,
        queue: const [],
        currentIndex: 0,
        repeatMode: state.repeatMode,
        volume: state.volume,
      );
      _unshuffledIds = null;
      await _memory.clear();
      return removed;
    }

    _applyQueue(queue);
    if (removed.wasCurrent) {
      await _loadOrRecover(queue.current!, queue.currentIndex, autoPlay: removed.wasPlaying);
    }
    return removed;
  }

  /// Deshace [removeFromQueue]: la canción vuelve a su lugar y, si era la que
  /// sonaba, vuelve al mismo segundo.
  Future<void> undoRemove(RemovedFromQueue removed) async {
    if (state.queue.isEmpty) {
      state = state.copyWith(queue: [removed.track], currentIndex: 0);
      await _loadOrRecover(removed.track, 0, initialPosition: removed.position, autoPlay: removed.wasPlaying);
      return;
    }
    final queue = _queueSnapshot.insert(removed.index, removed.track, wasCurrent: removed.wasCurrent);
    _applyQueue(queue);
    if (removed.wasCurrent) {
      await _loadOrRecover(
        removed.track,
        queue.currentIndex,
        initialPosition: removed.position,
        autoPlay: removed.wasPlaying,
      );
    }
  }

  /// "Reproducir a continuación". Si no suena nada, la reproduce ya.
  Future<void> playNext(Track track) async {
    if (state.track == null) return playTrack(track);
    _applyQueue(_queueSnapshot.playNext(track));
    _requestedNext.add(track.id);
  }

  /// "Agregar a la cola" (al final). Si no suena nada, la reproduce ya.
  Future<void> addToQueue(Track track) async {
    if (state.track == null) return playTrack(track);
    _applyQueue(_queueSnapshot.addToEnd(track));
  }

  /// Selección múltiple: varias "a continuación", en el orden en que vienen. Si no suena
  /// nada, empiezan a sonar (igual que con una sola).
  Future<void> playNextAll(List<Track> tracks) async {
    if (tracks.isEmpty) return;
    if (state.track == null) return playQueue(tracks);
    var queue = _queueSnapshot;
    // Al revés: cada una se pone justo después de la que suena, así la primera queda primera.
    for (final track in tracks.reversed) {
      queue = queue.playNext(track);
      _requestedNext.add(track.id);
    }
    _applyQueue(queue);
  }

  /// Selección múltiple: varias al final de la cola (las que ya estaban no se repiten).
  Future<void> addAllToQueue(List<Track> tracks) async {
    if (tracks.isEmpty) return;
    if (state.track == null) return playQueue(tracks);
    var queue = _queueSnapshot;
    for (final track in tracks) {
      queue = queue.addToEnd(track);
    }
    _applyQueue(queue);
  }

  Future<void> _playAtIndex(int index) async {
    final queue = state.queue;
    if (index < 0 || index >= queue.length) return;

    // Archivo local borrado desde que se armó la cola: avisar y pasar a la
    // siguiente que exista, en vez de quedar trabado en un error.
    if (!await _isAvailable(queue[index])) {
      final missing = queue[index];
      final next = await _nextAvailableIndex(queue, index);
      if (next == null) {
        _notify(PlaybackNotice(tx.lasCancionesDeEstaColaYa));
        await _pausePlayer('las canciones de la cola ya no están'); // l10n-ignore
        return;
      }
      _notify(PlaybackNotice(tx.yaNoEstaEnElDispositivo(missing.title)));
      index = next;
    }
    await _loadOrRecover(queue[index], index);
  }

  // ---------------------------------------------------------------------
  // Memoria de reproducción
  // ---------------------------------------------------------------------

  /// Guarda ya la cola y la posición (al cerrar la ventana en la PC, antes de apagar todo).
  Future<void> saveNow() => _saveState();

  Future<void> _saveState() async {
    final queue = state.queue;
    if (queue.isEmpty || !ref.read(settingsProvider).rememberQueue) return;
    final position = state.isInitialized ? _audioPlayer.position : state.position;
    await _memory.save(
      PlaybackSnapshot(
        queue: queue,
        currentIndex: state.currentIndex,
        positionMs: position.inMilliseconds,
        repeatMode: state.repeatMode.name,
        shuffleEnabled: state.shuffleEnabled,
        unshuffledIds: _unshuffledIds,
      ),
    );
  }

  /// Recupera la cola guardada y deja la canción EN PAUSA en su posición
  /// (Cero Sorpresas: nunca reproducir sola al abrir).
  Future<void> _restoreState() async {
    // Configuración → "Recordar la cola al cerrar".
    final settings = await ref.read(settingsProvider.notifier).loaded;
    if (!settings.rememberQueue) {
      debugPrint('=== MEMORIA: "recordar la cola" está apagado, se arranca vacío ===');
      return;
    }
    // Arrancó con la PC y se eligió no seguir donde se dejó: vacío (lo guardado no se borra).
    if (KijiLaunch.atStartup && !settings.startupResume) {
      debugPrint('=== MEMORIA: arrancó con la PC sin «Seguir donde lo dejé», se arranca vacío ===');
      return;
    }
    final snapshot = await _memory.load();
    if (snapshot == null) {
      debugPrint('=== MEMORIA: nada guardado, se arranca vacío ===');
      return;
    }
    // Si el usuario ya eligió algo mientras leíamos el disco, no lo pisamos.
    if (state.queue.isNotEmpty) return;

    // Colas guardadas antes del arreglo del artista ("Canción • Daft Punk").
    var queue = [
      for (final track in snapshot.queue)
        track.source == TrackSource.youtube ? track.copyWith(artist: cleanArtistText(track.artist)) : track,
    ];
    var index = snapshot.currentIndex;
    _unshuffledIds = snapshot.unshuffledIds;
    // Guardada antes de que el aleatorio mezclara la cola de verdad: se mezcla ahora.
    if (snapshot.shuffleEnabled && _unshuffledIds == null) {
      _unshuffledIds = [for (final track in queue) track.id];
      final mixed = QueueSnapshot(queue, index).shuffled(_random);
      queue = mixed.tracks;
      index = mixed.currentIndex;
    }
    var position = Duration(milliseconds: snapshot.positionMs);

    // Local: si el archivo ya no existe, saltar a la siguiente que exista.
    if (!await _isAvailable(queue[index])) {
      final missing = queue[index];
      final next = await _nextAvailableIndex(queue, index);
      if (next == null) {
        debugPrint('=== MEMORIA: ningún archivo de la cola existe ===');
        _notify(PlaybackNotice(tx.lasCancionesDeTuUltimaCola));
        return;
      }
      _notify(PlaybackNotice(tx.yaNoEstaEnElDispositivo(missing.title)));
      index = next;
      position = Duration.zero;
    }
    if (state.queue.isNotEmpty) return;

    state = state.copyWith(
      queue: queue,
      currentIndex: index,
      repeatMode: PlaybackRepeatMode.values.asNameMap()[snapshot.repeatMode] ?? PlaybackRepeatMode.off,
      shuffleEnabled: snapshot.shuffleEnabled,
    );
    debugPrint('=== MEMORIA: restaurada "${queue[index].title}", posición ${formatDuration(position)} ===');
    // Arranque rápido: la canción y la posición se ven ya; el audio se prepara después, con Kiji ya
    // a la vista y quieta (crear el reproductor y saltar a la posición tarda ~1,5 s). Si se toca
    // play antes, play() la carga en ese momento.
    final track = queue[index];
    state = state.copyWith(
      track: track,
      currentIndex: index,
      isInitialized: false,
      position: position,
      duration: Duration(milliseconds: track.durationMs),
    );
    unawaited(_preloadRestored(track, index));
  }

  /// Prepara el audio de la canción restaurada (en pausa), si nadie la tocó mientras tanto.
  Future<void> _preloadRestored(Track track, int index) async {
    final token = _loadToken;
    await whenAppVisible();
    await Future<void>.delayed(restoredPreloadDelay);
    // Si ya empezó otra carga (tocaron play apenas abrió Kiji), esa gana aunque no haya terminado: volver a cargar
    // encima la dejaba en pausa, o el reproductor trabado (24/12/2026).
    if (token != _loadToken || _player == null) return;
    debugPrint('=== MEMORIA: se prepara el audio de la canción restaurada ===');
    await _loadOrRecover(track, index, autoPlay: false, initialPosition: state.position);
  }

  /// Cuánto espera una canción remota (servidor o Internet Archive) antes de darse por perdida.
  static const remoteLoadTimeout = Duration(seconds: 30);

  /// Cuánto espera el audio de la cola restaurada después de que Kiji se ve.
  static const restoredPreloadDelay = Duration(seconds: 2);

  Future<bool> _isAvailable(Track track) async {
    if (track.source != TrackSource.local) return true;
    return File(track.audioUrl).exists();
  }

  Future<int?> _nextAvailableIndex(List<Track> queue, int from) async {
    for (var step = 1; step < queue.length; step++) {
      final candidate = (from + step) % queue.length;
      if (await _isAvailable(queue[candidate])) return candidate;
    }
    return null;
  }

  void _notify(PlaybackNotice notice) {
    ref.read(playbackNoticeProvider.notifier).state = notice;
  }

  Future<void> _dispose() async {
    await _stopTail();
    _levelWatch?.close();
    _quickLevelWatch?.close();
    _levelFallback?.cancel();
    _levelGlide?.cancel();
    _saveTimer?.cancel();
    _duckTimer?.cancel();
    _loadingTimer?.cancel();
    unawaited(_sessionSubscription?.cancel());
    // Sin reproductor, los efectos de su sesión se sueltan.
    _equalizer?.audioSessionChanged(null);
    _outputWait?.cancel();
    _lifecycleListener?.dispose();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _player?.dispose();
    _player = null;
  }

  // ---------------------------------------------------------------------
  // Controles
  // ---------------------------------------------------------------------

  Future<void> togglePlayPause() async {
    if (_audioPlayer.playing) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> play() async {
    final track = state.track;
    if (track == null) return;
    _outputWait?.cancel();
    _outputWait = null;
    if (state.isInitialized) {
      // En pausa y con la barra llevada hasta el final: Android avisa que terminó al tocar play; mpv (PC) se queda
      // callado en el último segundo, así que se pasa a la siguiente desde aquí.
      final length = _audioPlayer.duration ?? state.duration;
      if (!_audioPlayer.playing &&
          _audioPlayer.processingState == ProcessingState.ready &&
          length > Duration.zero &&
          _audioPlayer.position >= length - const Duration(milliseconds: 50)) {
        _lastPlayedPosition = _audioPlayer.position;
        _wantsMusic = true;
        return _handleTrackCompleted();
      }
      return _startPlaying();
    }
    // Ya se está preparando (la restaurada al abrir, o un segundo toque): suena apenas esté. Empezar de nuevo la
    // demoraba más.
    final loading = _loading;
    if (loading != null && DateTime.now().difference(loading.since) < loadPatience) {
      _wantsMusic = true;
      _showLoadingSoon(loading.token);
      return;
    }
    // Pista restaurada que no se pudo cargar al abrir (p. ej. YouTube sin
    // red): reintentar ahora, desde la posición guardada.
    await _loadOrRecover(track, state.currentIndex, initialPosition: state.position);
  }

  /// [reason] queda en el registro. Con [keepAliveFor] (se cortó el Bluetooth), el sistema sigue
  /// viendo "cargando" ese tiempo: Kiji queda en primer plano y Android no la congela antes de
  /// que vuelva la salida.
  Future<void> pause({String reason = _userPause, Duration? keepAliveFor}) async {
    _outputWait?.cancel();
    // Antes de pausar, para que el sistema nunca vea "en pausa" y saque a Kiji del primer plano.
    _outputWait = keepAliveFor == null
        ? null
        : Timer(keepAliveFor, () {
            _outputWait = null;
            debugPrint('=== PAUSA: la salida no volvió en ${keepAliveFor.inSeconds} s; queda en pausa ===');
            _pushSystemState();
          });
    // Pausa mientras carga: la canción queda lista, sin sonar.
    _wantsMusic = false;
    _hideLoading();
    await _stopTail();
    await _pausePlayer(reason);
  }

  /// [keepWish]: falló una carga; si se quería escuchar, lo decide el Modo de Gracia.
  Future<void> _pausePlayer(String reason, {bool keepWish = false}) {
    if (!keepWish) _wantsMusic = false;
    if (_audioPlayer.playing) _pauseReason = reason;
    return _audioPlayer.pause();
  }

  Future<void> seekTo(Duration position) async {
    await _stopTail();
    if (!state.isInitialized) return _startFrom(position);
    await _audioPlayer.seek(position);
  }

  /// Todavía no está lista: al sonar, empieza desde [position].
  void _startFrom(Duration position) {
    if (state.track == null) return;
    _seekOnLoad = position;
    state = state.copyWith(position: position);
  }

  /// Al prender el aleatorio la cola se mezcla de verdad (la que suena queda primera): lo que se
  /// ve en la cola es el orden en que van a sonar. Al apagarlo vuelve al orden original.
  void toggleShuffle() {
    final QueueSnapshot queue;
    if (state.shuffleEnabled) {
      final original = _unshuffledIds;
      queue = original == null ? _queueSnapshot : _queueSnapshot.unshuffled(original);
      _unshuffledIds = null;
    } else {
      _unshuffledIds = [for (final track in state.queue) track.id];
      queue = _queueSnapshot.shuffled(_random);
    }
    state = state.copyWith(
      shuffleEnabled: !state.shuffleEnabled,
      queue: queue.tracks,
      currentIndex: queue.currentIndex,
    );
    unawaited(_saveState());
  }

  void toggleRepeatMode() {
    final next = switch (state.repeatMode) {
      PlaybackRepeatMode.off => PlaybackRepeatMode.all,
      PlaybackRepeatMode.all => PlaybackRepeatMode.one,
      PlaybackRepeatMode.one => PlaybackRepeatMode.off,
    };
    state = state.copyWith(repeatMode: next);
    unawaited(_saveState());
  }

  /// Adelanta (o retrocede, si [offset] es negativo) dentro de la canción.
  Future<void> seekBy(Duration offset) async {
    if (!state.isInitialized) return;
    final target = _audioPlayer.position + offset;
    final duration = state.duration;
    await seekTo(
      target < Duration.zero ? Duration.zero : (duration > Duration.zero && target > duration ? duration : target),
    );
  }

  /// Sube o baja el volumen de Kiji ([delta] entre -1 y 1).
  Future<void> changeVolume(double delta) async {
    final volume = (state.volume + delta).clamp(0.0, 1.0);
    state = state.copyWith(volume: volume);
    await _applyVolume();
  }

  /// Desvanecimiento del temporizador: multiplica el volumen de Kiji
  /// sin cambiarlo (al terminar, vuelve a 1 y suena como antes).
  double _fade = 1;

  Future<void> setFadeFactor(double factor) async {
    final clamped = factor.clamp(0.0, 1.0);
    if (clamped == _fade) return;
    _fade = clamped;
    await _applyVolume();
  }

  /// Transición suave entre canciones: otro multiplicador del
  /// volumen, que baja al final de la canción y sube al empezar la siguiente
  /// (solo si la anterior terminó sola).
  double _transition = 1;

  /// Margen de seguridad de "Sonido" (1 = nada; menos si el ecualizador o los bajos suben mucho).
  double _headroom = 1;

  /// El de la cola de una mezcla: en Android no lleva los efectos, así que siempre va en su volumen.
  double _tailHeadroom = 1;

  /// «Volumen parejo» (1.0): cuánto se baja la canción que suena (1 = nada). Sale de su análisis de
  /// volumen (el mismo de la onda); mientras no lo hay (por ejemplo, por streaming), 1.
  double _level = 1;
  ProviderSubscription<AsyncValue<Loudness?>>? _levelWatch;
  String? _levelTrack;
  bool _levelKnown = false;
  Timer? _levelFallback;

  /// La idea rápida del volumen, mientras termina el análisis entero.
  ProviderSubscription<AsyncValue<Uint8List?>>? _quickLevelWatch;
  bool _levelGuessed = false;

  /// Ya pasó la espera: si no se sabe nada de la canción, va a su volumen normal.
  bool _levelWaited = false;

  void _watchLevel(Track track) {
    _levelWatch?.close();
    _levelWatch = null;
    _quickLevelWatch?.close();
    _quickLevelWatch = null;
    if (!ref.read(settingsProvider).normalizeVolume) {
      _levelTrack = null;
      _setLevel(1);
      return;
    }
    // La canción nueva sigue con el nivel de la anterior hasta saber el suyo (así nunca entra de golpe más
    // fuerte); si a los 5 s no se sabe y nadie lo está averiguando, vuelve a lo normal. Antes volvía igual, y como en
    // un teléfono el análisis tarda más, la canción fuerte subía a todo volumen y recién después bajaba.
    if (_levelTrack != track.id) {
      _levelKnown = _levelGuessed = _levelWaited = false;
      _levelFallback?.cancel();
      _levelFallback = Timer(const Duration(seconds: 5), () {
        _levelWaited = true;
        if (_levelTrack == track.id && !ref.read(loudnessProvider(track.id)).isLoading) _levelUnknown();
      });
    }
    _levelTrack = track.id;
    // De YouTube: el volumen que YouTube ya dijo de la canción (guardado en el dispositivo) manda,
    // también si suena desde la caché o la descarga. Si todavía no se sabe, el análisis del archivo.
    final videoId = track.youtubeVideoId;
    if (videoId != null) {
      unawaited(
        YtAudioInfoStore.instance.get(videoId).then((info) {
          final db = info?.loudnessDb;
          if (db != null) _youTubeLevel(track, db);
        }),
      );
    }
    _levelWatch = ref.listen(loudnessProvider(track.id), (_, next) {
      final loudness = next.value;
      if (_levelTrack != track.id) return;
      if (loudness != null) {
        _levelKnown = true;
        _setLevel(normalizationGain(loudness.levels));
      } else if (_levelWaited && !next.isLoading) {
        _levelUnknown();
      }
    }, fireImmediately: true);
    _quickLevelWatch = ref.listen(quickLoudnessProvider(track.id), (_, next) {
      final levels = next.value;
      if (levels == null || _levelTrack != track.id || _levelKnown) return;
      _levelGuessed = true;
      _setLevel(normalizationGain(levels));
    }, fireImmediately: true);
  }

  void _levelUnknown() {
    if (!_levelKnown && !_levelGuessed) _setLevel(1);
  }

  /// «Volumen parejo» con el dato de YouTube: reemplaza al análisis del archivo.
  void _youTubeLevel(Track track, double loudnessDb) {
    if (_levelTrack != track.id || !ref.read(settingsProvider).normalizeVolume) return;
    _levelWatch?.close();
    _levelWatch = null;
    _levelKnown = true;
    _setLevel(youTubeNormalizationGain(loudnessDb));
  }

  /// Adónde va [_level]: si la canción ya se oye, llega de a poco (un salto de volumen se nota más que la diferencia).
  double _levelGoal = 1;
  Timer? _levelGlide;

  void _setLevel(double level) {
    if (level == _levelGoal) return;
    _levelGoal = level;
    _levelGlide?.cancel();
    debugPrint('=== SONIDO: volumen parejo ${level.toStringAsFixed(2)} ===');
    if (!state.isPlaying || state.position < const Duration(milliseconds: 300)) {
      _level = level;
      unawaited(_applyVolume());
      return;
    }
    final from = _level;
    var step = 0;
    _levelGlide = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      step++;
      final t = step / 24; // 1,2 s, parejo para el oído (en dB)
      _level = t >= 1 ? level : from * pow(level / from, t);
      if (t >= 1) timer.cancel();
      unawaited(_applyVolume());
    });
  }

  bool _fadeInPending = false;
  int _fadeInToken = -1;

  // ---------------------------------------------------------------------
  // Mezcla real entre canciones: un segundo reproductor, la "cola", toca el final de
  // esta canción mientras el principal arranca la siguiente. Suenan las dos y, de paso, se tapa
  // el tiempo de carga de la siguiente.
  // ---------------------------------------------------------------------

  AudioPlayer? _tail;
  bool _tailReady = false;
  bool _tailPreparing = false;
  bool _crossfading = false;
  Timer? _tailFade;

  /// Para pruebas: la cola está sonando.
  @visibleForTesting
  bool get debugTailPlaying => _tail?.playing ?? false;

  /// El camino del audio que suena ahora ("A/WEB_REMIX"), para las herramientas de Kiji Dev.
  String? get debugCurrentPath => _currentClient;

  /// El audio que suena ahora (con su calidad), para las herramientas de Kiji Dev.
  String? get debugCurrentStream => _currentStream?.toString();

  /// El audio de la canción actual (para que la cola lo pida igual).
  ResolvedStream? _currentStream;

  // ---------------------------------------------------------------------
  // Sin silencios entre canciones (1.0): unos segundos antes del final, la siguiente se agrega a la
  // misma lista del reproductor (just_audio). ExoPlayer y mpv (con precarga de la lista) pasan a
  // ella sin cortar. Solo sin mezcla entre canciones, sin «Repetir una» y sin temporizador.

  /// La siguiente ya agregada a la lista del reproductor (en el lugar 1).
  ({int index, Track track, AudioOrigin origin, ResolvedStream? stream, File? file})? _gapless;
  bool _gaplessPreparing = false;

  /// Para pruebas: hay una siguiente agregada sin silencios.
  @visibleForTesting
  bool get debugGaplessQueued => _gapless != null;

  /// Cuántos segundos antes del final se agrega la siguiente.
  static const gaplessLead = Duration(seconds: 12);

  /// La mezcla elegida; con la salida bit-perfect no hay (dos canciones a la vez son una mezcla).
  int get _crossfadeSeconds => ref.read(equalizerProvider).bypassed ? 0 : ref.read(settingsProvider).crossfadeSeconds;

  int? _nextIndexForGapless() {
    final queue = state.queue;
    if (queue.length <= 1 || state.repeatMode == PlaybackRepeatMode.one) return null;
    final requested = _queueSnapshot.nextRequestedIndex(_requestedNext);
    if (requested != null) return requested;
    final next = state.currentIndex + 1;
    if (next < queue.length) return next;
    return state.repeatMode == PlaybackRepeatMode.all ? 0 : null;
  }

  void _maybeQueueGapless(Duration position) {
    if (_gapless != null || _gaplessPreparing || !state.isPlaying) return;
    final settings = ref.read(settingsProvider);
    if (!settings.gapless || _crossfadeSeconds > 0) return;
    final duration = state.duration;
    if (duration <= gaplessLead || duration - position > gaplessLead) return;
    if (ref.read(sleepTimerProvider) != null) return;
    final index = _nextIndexForGapless();
    if (index == null) return;
    unawaited(_queueGapless(index));
  }

  Future<void> _queueGapless(int index) async {
    _gaplessPreparing = true;
    final token = _loadToken;
    final track = state.queue[index];
    try {
      final prepared = await _gaplessSource(track);
      if (prepared == null || token != _loadToken || _gapless != null) return;
      if (_nextIndexForGapless() != index || _audioPlayer.sequence.length != 1) return;
      await _audioPlayer.addAudioSource(prepared.source);
      if (token != _loadToken) return;
      _gapless = (index: index, track: track, origin: prepared.origin, stream: prepared.stream, file: prepared.file);
      debugPrint('=== SIN SILENCIOS: "${track.title}" lista para entrar sin corte ===');
    } catch (error) {
      debugPrint('=== SIN SILENCIOS: no se pudo agregar la siguiente (${error.runtimeType}); entra como siempre ===');
    } finally {
      _gaplessPreparing = false;
    }
  }

  /// La fuente de [track] para agregarla a la lista, o null si no se puede sin esperar de más.
  Future<({AudioSource source, AudioOrigin origin, ResolvedStream? stream, File? file})?> _gaplessSource(Track track) async {
    final videoId = track.youtubeVideoId;
    if (track.source == TrackSource.remote) {
      final remote = await ref.read(remoteAudioProvider).sourceFor(track);
      if (!remote.onDevice && !await _isOnline()) return null;
      return (source: remote.source, origin: remote.onDevice ? AudioOrigin.download : AudioOrigin.stream, stream: null, file: null);
    }
    if (videoId == null) {
      if (!await File(track.audioUrl).exists()) return null;
      return (source: AudioSource.file(track.audioUrl), origin: AudioOrigin.local, stream: null, file: null);
    }
    final downloaded = await ref.read(downloadsRepositoryProvider).fileFor(videoId);
    if (downloaded != null && !await _isHalf(downloaded)) {
      return (source: AudioSource.file(downloaded.path), origin: AudioOrigin.download, stream: null, file: downloaded);
    }
    final cached = await _cache.completeFile(videoId);
    if (cached != null && !await _isHalf(cached)) {
      return (source: AudioSource.file(cached.path), origin: AudioOrigin.cache, stream: null, file: cached);
    }
    if (!await _isOnline()) return null;
    // Con restricción o bloqueada: entra por el camino de siempre (busca la versión Canción).
    final known = await AlternativeFinder.of(_ytClient).known(videoId);
    if (known.blocked != null || known.swap != null) return null;
    final lowQuality = await _useLowQuality();
    final outcome = await _resolver.resolve(videoId, lowQuality: lowQuality, skipPaths: const {});
    final stream = outcome.stream;
    if (stream == null || stream.isHls) return null;
    final tried = <String>{};
    final source = ChunkedYtSource(
      stream: stream,
      cacheFile: await _cache.targetFor(videoId, stream.extension),
      refresh: (refused) async {
        await _resolver.refused(refused);
        tried.add(refused.path);
        final again = await _resolver.resolve(videoId, lowQuality: lowQuality, skipPaths: tried);
        if (again.stream != null) _currentClient = again.stream!.path;
        return again.stream;
      },
    );
    return (source: source, origin: AudioOrigin.stream, stream: stream, file: null);
  }

  /// El reproductor ya suena la siguiente: Kiji se pone al día sin volver a cargar nada.
  Future<void> _onGaplessTransition() async {
    final next = _gapless!;
    _gapless = null;
    final queue = state.queue;
    // La cola cambió después de agregarla: entra la que corresponde, como siempre.
    if (next.index >= queue.length || queue[next.index].id != next.track.id || state.repeatMode == PlaybackRepeatMode.one) {
      debugPrint('=== SIN SILENCIOS: la cola cambió; se carga la que corresponde ===');
      await _advance();
      return;
    }
    final track = next.track;
    final token = ++_loadToken;
    unawaited(ref.read(equalizerProvider.notifier).trackChanged());
    _fadeInToken = token;
    _fadeInPending = false;
    _transition = 1;
    _requestedNext.remove(track.id);
    _currentClient = next.stream?.path;
    _savedFile = next.file;
    _currentStream = next.stream;
    _lastPlayedPosition = Duration.zero;
    state = state.copyWith(
      track: track,
      currentIndex: next.index,
      isInitialized: true,
      position: Duration.zero,
      // Las de una carpeta en red no traen la duración: la del reproductor, que ya abrió el archivo. Con 0, la
      // barra quedaba vacía y la siguiente volvía a entrar con un corte.
      duration: track.durationMs > 0 ? Duration(milliseconds: track.durationMs) : _audioPlayer.duration ?? Duration.zero,
    );
    _setOrigin(track, next.origin);
    if (_shownInSystem) unawaited(_showInSystem(track, duration: _audioPlayer.duration));
    final stream = next.stream;
    if (stream != null) {
      unawaited(YtAudioInfoStore.instance.rememberStream(track.youtubeVideoId!, stream));
    }
    _watchLevel(track);
    if (stream?.loudnessDb != null) _youTubeLevel(track, stream!.loudnessDb!);
    unawaited(_applyVolume());
    ref.read(listeningHistoryProvider.notifier).record(track);
    debugPrint('=== SIN SILENCIOS: "${track.title}" entró sin corte ===');
    unawaited(_saveState());
    // La anterior sale de la lista del reproductor (la que suena pasa al lugar 0).
    try {
      if (_audioPlayer.sequence.length > 1) await _audioPlayer.removeAudioSourceAt(0);
    } catch (error) {
      debugPrint('=== SIN SILENCIOS: no se pudo quitar la anterior de la lista (${error.runtimeType}) ===');
    }
  }

  bool get _hasNextForCrossfade {
    final queue = state.queue;
    if (queue.length <= 1 || state.repeatMode == PlaybackRepeatMode.one) return false;
    return state.currentIndex + 1 < queue.length || state.repeatMode == PlaybackRepeatMode.all;
  }

  Future<void> _prepareTail() async {
    final track = state.track;
    if (track == null || _tailPreparing) return;
    _tailPreparing = true;
    final tail = AudioPlayer(useProxyForRequestHeaders: false);
    try {
      final videoId = track.youtubeVideoId;
      AudioSource? source;
      if (track.source == TrackSource.remote) {
        source = (await ref.read(remoteAudioProvider).sourceFor(track)).source;
      } else if (videoId == null) {
        source = AudioSource.file(track.audioUrl);
      } else {
        final downloaded = await ref.read(downloadsRepositoryProvider).fileFor(videoId);
        final cached = downloaded ?? await _cache.completeFile(videoId);
        if (cached != null) {
          source = AudioSource.file(cached.path);
        } else if (_currentStream != null && !_currentStream!.isHls) {
          source = ChunkedYtSource(stream: _currentStream!, refresh: (_) async => null);
        }
      }
      if (source == null || state.track?.id != track.id) {
        await tail.dispose();
        return;
      }
      await tail.setAudioSource(source, initialPosition: _audioPlayer.position).timeout(const Duration(seconds: 8));
      await tail.setVolume(0);
      final rate = ref.read(equalizerProvider).playbackRate;
      await tail.setSpeed(rate.speed);
      await tail.setPitch(rate.pitch);
      if (state.track?.id != track.id) {
        await tail.dispose();
        return;
      }
      _tail = tail;
      _tailReady = true;
      debugPrint('=== MEZCLA: cola lista para "${track.title}" ===');
    } catch (error) {
      debugPrint('=== MEZCLA: no se pudo preparar la cola (${error.runtimeType}); queda el fundido simple ===');
      await tail.dispose();
    } finally {
      _tailPreparing = false;
    }
  }

  Future<void> _startCrossfade(int seconds) async {
    final tail = _tail;
    if (tail == null || _crossfading) return;
    _crossfading = true;
    final volume = state.volume * _fade * _tailHeadroom * _level;
    try {
      await tail.seek(_audioPlayer.position);
      await tail.setVolume(volume);
      unawaited(tail.play());
    } catch (error) {
      debugPrint('=== MEZCLA: la cola no arrancó (${error.runtimeType}) ===');
      await _stopTail();
      return;
    }
    debugPrint('=== MEZCLA: empieza ($seconds s), suenan las dos ===');
    final watch = Stopwatch()..start();
    _tailFade = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      final gain = crossfadeOutGain(watch.elapsed, seconds);
      unawaited(tail.setVolume(volume * gain));
      if (gain <= 0.001) {
        debugPrint('=== MEZCLA: terminó ===');
        unawaited(_stopTail());
      }
    });
    // El principal calla ya (la cola sigue con el final) y la siguiente entra subiendo.
    _transition = 0;
    await _applyVolume();
    _fadeInPending = true;
    await _advance();
  }

  /// Corta la cola en el acto (pausa, salto, cambio de canción…).
  Future<void> _stopTail() async {
    _tailFade?.cancel();
    _tailFade = null;
    final tail = _tail;
    _tail = null;
    _tailReady = false;
    _crossfading = false;
    if (tail != null) {
      try {
        await tail.dispose();
      } catch (error) {
        debugPrint('=== MEZCLA: no se pudo cerrar la cola: $error ===');
      }
    }
  }

  void _updateTransition(Duration position) {
    final seconds = _crossfadeSeconds;
    switch (crossfadeStep(
      position: position,
      duration: state.duration,
      seconds: seconds,
      hasNext: _hasNextForCrossfade && state.isPlaying,
      prepared: _tailReady,
      started: _crossfading,
    )) {
      case CrossfadeStep.prepare:
        unawaited(_prepareTail());
      case CrossfadeStep.start:
        unawaited(_startCrossfade(seconds));
        return;
      case CrossfadeStep.none:
        break;
    }
    // Con la cola preparada, el principal no baja (la cola hace el final); ya mezclando, el
    // principal calla hasta que carga la siguiente (si no, el mismo final sonaría doble).
    final waitingNext = _fadeInToken != _loadToken;
    final gain = _crossfading && waitingNext
        ? 0.0
        : _tailReady && waitingNext
        ? 1.0
        : transitionGain(
            position: position,
            duration: state.duration,
            seconds: seconds,
            fadeIn: _fadeInToken == _loadToken,
          );
    if ((gain - _transition).abs() < 0.01 && !(gain == 1 && _transition != 1)) return;
    if (_transition == 1 && gain < 1) {
      debugPrint('=== TRANSICION: empieza a ${position.inMilliseconds < 1000 ? 'subir' : 'bajar'} ($seconds s) ===');
    } else if (gain == 1 && _transition < 1) {
      debugPrint('=== TRANSICION: volumen completo otra vez ===');
    }
    _transition = gain;
    unawaited(_applyVolume());
  }

  Future<void> _applyVolume() => _audioPlayer.setVolume(
    ref.read(equalizerProvider).bypassed ? 1 : state.volume * _fade * _transition * _headroom * _level * _duck,
  );

  /// La música baja un poco mientras suena algo encima (la ovación del teatro), para que la suma no
  /// sature, y vuelve sola.
  double _duck = 1;
  Timer? _duckTimer;

  /// Baja la música a [level] durante [duration] (la ovación: 0,7 por 3,2 s).
  void duck({double level = 0.7, required Duration duration}) {
    _duckTimer?.cancel();
    _duck = level.clamp(0.0, 1.0);
    unawaited(_applyVolume());
    _duckTimer = Timer(duration, () {
      _duck = 1;
      unawaited(_applyVolume());
    });
  }

  Future<void> seekToProgress(double progress) async {
    final duration = state.duration;
    if (duration.inMilliseconds <= 0) return;

    final position = Duration(milliseconds: (duration.inMilliseconds * progress.clamp(0.0, 1.0)).round());
    if (!state.isInitialized) return _startFrom(position);
    await _audioPlayer.seek(position);
  }

  /// Va a la pista anterior de la cola. Si ya pasaron 3 segundos o más de
  /// la canción actual, reinicia la canción en vez de saltar (comportamiento
  /// estándar de la mayoría de los reproductores).
  Future<void> previousTrack() async {
    await _stopTail();
    if (state.queue.isEmpty) return;
    if (state.position.inSeconds >= 3 || state.queue.length <= 1) {
      await _audioPlayer.seek(Duration.zero);
      return;
    }

    final previousIndex = state.currentIndex - 1;
    if (previousIndex >= 0) {
      await _playAtIndex(previousIndex);
    } else if (state.repeatMode != PlaybackRepeatMode.off) {
      await _playAtIndex(state.queue.length - 1);
    } else {
      await _audioPlayer.seek(Duration.zero);
    }
  }

  /// Avanza a la siguiente pista de la cola. Respeta Aleatorio (elige una
  /// pista al azar distinta de la actual) y Repetir (al llegar al final,
  /// vuelve al principio si Repetir está activo; si no, se detiene).
  Future<void> nextTrack() async {
    await _stopTail();
    await _advance();
  }

  /// Pasa a la siguiente sin cambiar play/pausa: sonando sigue sonando; en pausa queda en pausa
  /// (un tomate nunca arranca la música). En la última de la cola, en pausa, no hace nada.
  Future<void> skipKeepingPause() async {
    if (state.isPlaying) return nextTrack();
    final queue = state.queue;
    final next = _queueSnapshot.nextRequestedIndex(_requestedNext) ?? state.currentIndex + 1;
    if (next < 0 || next >= queue.length) return;
    await _stopTail();
    // Sin el Modo de Gracia (que seguiría con otra y la haría sonar): si no carga (sin conexión),
    // queda elegida y en pausa, y al tocar play se reintenta como siempre.
    await _loadTrack(queue[next], next, autoPlay: false);
  }

  /// Pasa a la siguiente canción (también desde la mezcla, sin cortar la cola).
  Future<void> _advance() async {
    final queue = state.queue;
    if (queue.isEmpty) return;

    if (queue.length == 1) {
      if (state.repeatMode == PlaybackRepeatMode.off) {
        await _pausePlayer('terminó la canción'); // l10n-ignore
        await _audioPlayer.seek(Duration.zero);
      } else {
        await _audioPlayer.seek(Duration.zero);
        _startPlaying();
      }
      return;
    }

    // "Reproducir a continuación" siempre se respeta, aun con aleatorio
    // (decisión del proyecto, igual que en Echo).
    final requested = _queueSnapshot.nextRequestedIndex(_requestedNext);
    if (requested != null) {
      await _playAtIndex(requested);
      return;
    }

    // Con aleatorio la cola ya está mezclada: se sigue en orden.
    final next = state.currentIndex + 1;
    if (next < queue.length) {
      await _playAtIndex(next);
      return;
    }

    // Llegamos al final de la cola.
    if (state.repeatMode == PlaybackRepeatMode.off) {
      await _pausePlayer('terminó la cola'); // l10n-ignore
      await _audioPlayer.seek(Duration.zero);
    } else {
      await _playAtIndex(0);
    }
  }
}

/// Lo que hace falta para deshacer "quitar de la cola".
class RemovedFromQueue {
  const RemovedFromQueue({
    required this.track,
    required this.index,
    required this.wasCurrent,
    required this.position,
    required this.wasPlaying,
  });

  final Track track;
  final int index;
  final bool wasCurrent;
  final Duration position;
  final bool wasPlaying;
}

final playbackProvider = NotifierProvider<PlaybackNotifier, PlaybackState>(PlaybackNotifier.new);

/// De dónde se cargó el audio de la canción que suena.
enum AudioOrigin { local, download, cache, stream }

/// De dónde empezó a sonar la canción actual ("Reproduciendo desde"). No cambia si la canción se
/// descarga sola a mitad (antes pasaba de "YouTube Music" a "Descargadas" sin cambiar nada).
final audioOriginProvider = StateProvider<({String trackId, AudioOrigin origin})?>((ref) => null);

/// Nombre de la playlist, álbum o artista desde donde se armó la cola («Reproduciendo desde»).
/// Null si la cola no sale de una colección (búsqueda, una canción suelta…): ahí se muestra el
/// origen del audio (tu biblioteca, descargadas, YouTube Music).
final playingFromProvider = StateProvider<String?>((ref) => null);
