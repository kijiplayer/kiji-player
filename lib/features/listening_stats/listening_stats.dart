import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../providers/playback_provider.dart';
import '../../utils/json_file.dart';

/// Cuánto se escuchó cada día: segundos en total y por artista. Solo en el dispositivo
/// (`listening_stats.json`), para «Tu semana» y Estadísticas (1.0). Se guardan 120 días.
class ListeningLog {
  const ListeningLog([this.days = const {}]);

  /// 'aaaa-mm-dd' → artista → segundos.
  final Map<String, Map<String, int>> days;

  static const keepDays = 120;

  static String dayKey(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  /// Suma [seconds] de [artist] al día de [now] y olvida lo de hace más de [keepDays].
  ListeningLog add(String artist, int seconds, DateTime now) {
    if (seconds <= 0) return this;
    final key = dayKey(now);
    final oldest = dayKey(now.subtract(const Duration(days: keepDays)));
    final next = <String, Map<String, int>>{
      for (final e in days.entries)
        if (e.key.compareTo(oldest) > 0) e.key: Map.of(e.value),
    };
    final today = next.putIfAbsent(key, () => {});
    final name = artist.trim().isEmpty ? '?' : artist.trim();
    today[name] = (today[name] ?? 0) + seconds;
    return ListeningLog(next);
  }

  /// Resumen de los últimos [span] días (hoy incluido).
  ListeningSummary summary(DateTime now, {int span = 7}) {
    final byArtist = <String, int>{};
    var total = 0;
    final perDay = <int>[];
    for (var i = span - 1; i >= 0; i--) {
      final day = days[dayKey(now.subtract(Duration(days: i)))] ?? const {};
      var daySeconds = 0;
      for (final e in day.entries) {
        byArtist[e.key] = (byArtist[e.key] ?? 0) + e.value;
        daySeconds += e.value;
      }
      perDay.add(daySeconds);
      total += daySeconds;
    }
    final ranked = byArtist.entries.where((e) => e.key != '?').toList()..sort((a, b) => b.value.compareTo(a.value));
    return ListeningSummary(
      minutes: total ~/ 60,
      perDayMinutes: [for (final s in perDay) s ~/ 60],
      topArtists: [for (final e in ranked.take(10)) (e.key, e.value ~/ 60)],
    );
  }

  Map<String, Object?> toJson() => {'days': days};

  factory ListeningLog.fromJson(Object? json) {
    if (json is! Map || json['days'] is! Map) return const ListeningLog();
    return ListeningLog({
      for (final e in (json['days'] as Map).entries)
        if (e.value is Map)
          '${e.key}': {
            for (final a in (e.value as Map).entries)
              if (a.value is int) '${a.key}': a.value as int,
          },
    });
  }
}

class ListeningSummary {
  const ListeningSummary({required this.minutes, required this.perDayMinutes, required this.topArtists});

  final int minutes;

  /// Del más viejo a hoy.
  final List<int> perDayMinutes;

  /// (artista, minutos), de más a menos.
  final List<(String, int)> topArtists;

  String? get topArtist => topArtists.isEmpty ? null : topArtists.first.$1;
}

class ListeningStatsNotifier extends Notifier<ListeningLog> {
  ListeningStatsNotifier({Future<Directory> Function()? directory}) : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;
  JsonFile? _file;
  Timer? _save;

  Future<JsonFile> _jsonFile() async =>
      _file ??= JsonFile(p.join((await _directory()).path, 'listening_stats.json'), logTag: 'ESCUCHA');

  @override
  ListeningLog build() {
    ref.onDispose(() => _save?.cancel());
    unawaited(Future.microtask(_load));
    return const ListeningLog();
  }

  Future<void> _load() async {
    try {
      final loaded = ListeningLog.fromJson(await (await _jsonFile()).read());
      // Lo que se sumó mientras se leía el archivo no se pierde.
      var merged = loaded;
      for (final day in state.days.entries) {
        for (final a in day.value.entries) {
          merged = merged.add(a.key, a.value, DateTime.parse(day.key));
        }
      }
      state = merged;
    } catch (error) {
      debugPrint('=== ESCUCHA: no se pudo leer el registro: $error ===');
    }
  }

  void add(String artist, int seconds, DateTime now) {
    state = state.add(artist, seconds, now);
    // Se guarda como mucho una vez por minuto.
    _save ??= Timer(const Duration(minutes: 1), () {
      _save = null;
      unawaited(flush());
    });
  }

  Future<void> flush() async {
    try {
      await (await _jsonFile()).write(state.toJson());
    } catch (error) {
      debugPrint('=== ESCUCHA: no se pudo guardar: $error ===');
    }
  }
}

final listeningStatsProvider = NotifierProvider<ListeningStatsNotifier, ListeningLog>(ListeningStatsNotifier.new);

/// Reloj (se cambia en las pruebas).
final listeningClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Suma el tiempo que suena algo, de a 10 s, al artista que suena. El temporizador se cancela
/// cuando se desecha el provider (al cerrar Kiji).
final listeningTickerProvider = Provider<void>((ref) {
  Timer? timer;
  void update(bool playing) {
    timer?.cancel();
    timer = null;
    if (!playing) return;
    timer = Timer.periodic(const Duration(seconds: 10), (_) {
      final playback = ref.read(playbackProvider);
      final track = playback.track;
      if (track == null || !playback.isPlaying) return;
      ref.read(listeningStatsProvider.notifier).add(track.artist, 10, ref.read(listeningClockProvider)());
    });
  }

  ref.listen(playbackProvider.select((p) => p.isPlaying), (_, playing) => update(playing), fireImmediately: true);
  ref.onDispose(() => timer?.cancel());
});

/// Se llama una vez desde la app.
void watchListeningStats(WidgetRef ref) => ref.read(listeningTickerProvider);