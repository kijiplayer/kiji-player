import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/track.dart';
import '../../providers/playback_provider.dart';
import '../../utils/secret_store.dart';
import 'lastfm.dart';
import 'listenbrainz.dart';

final listenBrainzClientProvider = Provider<ListenBrainzClient>((ref) => ListenBrainzClient());
final scrobbleSecretsProvider = Provider<SecretStore>((ref) => createSecretStore());

/// ListenBrainz conectado: el nombre de usuario, o null (de fábrica, sin conectar).
class ListenBrainzNotifier extends Notifier<String?> {
  String? _token;

  @override
  String? build() {
    unawaited(Future.microtask(_load));
    return null;
  }

  Future<void> _load() async {
    try {
      final saved = jsonDecode(await ref.read(scrobbleSecretsProvider).read(listenBrainzSecret) ?? 'null');
      if (saved is Map && saved['token'] is String) {
        _token = saved['token'] as String;
        state = saved['user'] as String? ?? '?';
      }
    } catch (error) {
      // Nunca se registra el token: solo que no se pudo leer.
      debugPrint('=== LISTENBRAINZ: no se pudo leer la conexión guardada (${error.runtimeType}) ===');
    }
  }

  String? get token => _token;

  /// Comprueba el token con ListenBrainz y, si sirve, lo guarda cifrado. Devuelve si se conectó.
  Future<bool> connect(String token) async {
    final clean = token.trim();
    if (clean.isEmpty) return false;
    final user = await ref.read(listenBrainzClientProvider).validate(clean);
    if (user == null) return false;
    final saved = await ref.read(scrobbleSecretsProvider).write(
      listenBrainzSecret,
      jsonEncode({'token': clean, 'user': user}),
    );
    if (!saved) debugPrint('=== LISTENBRAINZ: el token no se pudo guardar (solo vale mientras Kiji esté abierta) ===');
    _token = clean;
    state = user;
    return true;
  }

  /// Desconectar: se borra el token del dispositivo.
  Future<void> disconnect() async {
    _token = null;
    state = null;
    await ref.read(scrobbleSecretsProvider).delete(listenBrainzSecret);
  }
}

final listenBrainzProvider = NotifierProvider<ListenBrainzNotifier, String?>(ListenBrainzNotifier.new);

final lastFmClientProvider = Provider<LastFmClient>((ref) => LastFmClient());

/// Last.fm: con qué claves y con quién está conectado (null: sin conectar, de fábrica).
@immutable
class LastFmState {
  const LastFmState({this.user, this.ownKeys});
  final String? user;

  /// La clave propia del usuario, si la puso (manda sobre la de Kiji).
  final LastFmKeys? ownKeys;

  LastFmKeys get keys => ownKeys ?? LastFmKeys.builtIn;
  bool get canConnect => keys.usable;
}

class LastFmNotifier extends Notifier<LastFmState> {
  String? _session;

  @override
  LastFmState build() {
    unawaited(Future.microtask(_load));
    return const LastFmState();
  }

  SecretStore get _secrets => ref.read(scrobbleSecretsProvider);

  Future<void> _load() async {
    try {
      LastFmKeys? own;
      final keys = jsonDecode(await _secrets.read(lastFmOwnKeysSecret) ?? 'null');
      if (keys is Map && keys['key'] is String && keys['secret'] is String) {
        own = LastFmKeys(keys['key'] as String, keys['secret'] as String, own: true);
      }
      final saved = jsonDecode(await _secrets.read(lastFmSessionSecret) ?? 'null');
      String? user;
      if (saved is Map && saved['key'] is String) {
        _session = saved['key'] as String;
        user = saved['user'] as String? ?? '?';
      }
      state = LastFmState(user: user, ownKeys: own);
    } catch (error) {
      // Nunca se registra la sesión ni la clave: solo que no se pudo leer.
      debugPrint('=== LASTFM: no se pudo leer la conexión guardada (${error.runtimeType}) ===');
    }
  }

  String? get session => _session;

  /// Paso 1: pide un token y devuelve la página para autorizar (null si Last.fm no respondió).
  Future<({String token, Uri url})?> startAuth() async {
    final keys = state.keys;
    if (!keys.usable) return null;
    try {
      final token = await ref.read(lastFmClientProvider).getToken(keys);
      return (token: token, url: LastFmClient.authUrl(keys, token));
    } catch (error) {
      debugPrint('=== LASTFM: no se pudo pedir el token (${error.runtimeType}) ===');
      return null;
    }
  }

  /// Paso 2: después de autorizar en la página. Devuelve si quedó conectado.
  Future<bool> finishAuth(String token) async {
    try {
      final session = await ref.read(lastFmClientProvider).getSession(state.keys, token);
      final saved = await _secrets.write(lastFmSessionSecret, jsonEncode({'key': session.key, 'user': session.user}));
      if (!saved) debugPrint('=== LASTFM: la sesión no se pudo guardar (solo vale mientras Kiji esté abierta) ===');
      _session = session.key;
      state = LastFmState(user: session.user, ownKeys: state.ownKeys);
      return true;
    } catch (error) {
      debugPrint('=== LASTFM: la autorización no terminó (${error.runtimeType}) ===');
      return false;
    }
  }

  /// Desconectar: se borra la sesión del dispositivo.
  Future<void> disconnect() async {
    _session = null;
    state = LastFmState(ownKeys: state.ownKeys);
    await _secrets.delete(lastFmSessionSecret);
  }

  /// La clave propia (vacía: se quita y vuelve la de Kiji). Cambiar de clave desconecta.
  Future<void> setOwnKeys(String key, String secret) async {
    await disconnect();
    if (key.trim().isEmpty || secret.trim().isEmpty) {
      await _secrets.delete(lastFmOwnKeysSecret);
      state = const LastFmState();
      return;
    }
    await _secrets.write(lastFmOwnKeysSecret, jsonEncode({'key': key.trim(), 'secret': secret.trim()}));
    state = LastFmState(ownKeys: LastFmKeys(key.trim(), secret.trim(), own: true));
  }

  /// Manda una escucha; si Last.fm dice que la sesión ya no vale, desconecta.
  Future<void> submit(Track track, DateTime startedAt) async {
    final session = _session;
    if (session == null) return;
    try {
      await ref.read(lastFmClientProvider).scrobble(state.keys, session, track, startedAt);
    } on LastFmError catch (error) {
      debugPrint('=== LASTFM: escucha rechazada ($error) ===');
      if (error.sessionInvalid) await disconnect();
    }
  }
}

final lastFmProvider = NotifierProvider<LastFmNotifier, LastFmState>(LastFmNotifier.new);

/// Cuenta cuánto se escuchó de verdad cada canción (no los saltos) y, al llegar a la mitad o a 4
/// minutos, manda la escucha a ListenBrainz y/o Last.fm (una vez por reproducción). Sin conectar, no hace nada.
class ScrobbleTracker {
  Track? _track;
  DateTime? _startedAt;
  Duration _played = Duration.zero;
  Duration? _last;
  bool _sent = false;

  /// Una canción nueva empieza a sonar.
  void start(Track? track, DateTime now) {
    _track = track;
    _startedAt = now;
    _played = Duration.zero;
    _last = null;
    _sent = false;
  }

  /// La posición avanzó. Devuelve la canción a mandar cuando corresponde (una sola vez).
  ({Track track, DateTime startedAt})? tick(Duration position, {required bool playing}) {
    final last = _last;
    _last = position;
    final track = _track;
    if (track == null || _sent || !playing || last == null) return null;
    final delta = position - last;
    // Solo lo que avanzó al sonar (no los saltos hacia adelante ni atrás).
    if (delta > Duration.zero && delta <= const Duration(seconds: 2)) _played += delta;
    if (!shouldScrobble(played: _played, length: Duration(milliseconds: track.durationMs))) return null;
    _sent = true;
    return (track: track, startedAt: _startedAt!);
  }
}

/// Engancha el scrobbling al reproductor (se llama una vez, desde la app).
void watchScrobble(WidgetRef ref) {
  final tracker = ScrobbleTracker();
  ref.listenManual(playbackProvider.select((p) => p.track?.id), (_, _) {
    tracker.start(ref.read(playbackProvider).track, DateTime.now());
  }, fireImmediately: true);
  ref.listenManual(playbackProvider.select((p) => p.position), (_, position) {
    final token = ref.read(listenBrainzProvider.notifier).token;
    final lastFm = ref.read(lastFmProvider.notifier);
    if (token == null && lastFm.session == null) return;
    final due = tracker.tick(position, playing: ref.read(playbackProvider).isPlaying);
    if (due == null) return;
    if (token != null) unawaited(ref.read(listenBrainzClientProvider).submit(token, due.track, due.startedAt));
    if (lastFm.session != null) unawaited(lastFm.submit(due.track, due.startedAt));
  });
}
