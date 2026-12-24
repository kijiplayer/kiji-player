import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../l10n/l10n.dart';
import '../../models/track.dart';
import '../../providers/playback_provider.dart';
import '../../utils/json_file.dart';

/// Cuánto se escuchó cada día: segundos en total y por artista, por canción y por hora. Solo en el
/// dispositivo (`listening_stats.json`), para «Tu semana», Estadísticas y el resumen («Tu año», 1.0).
/// El detalle se guarda [keepDays] días; lo más viejo se resume por mes en [months] y se guarda siempre.
class ListeningLog {
  const ListeningLog([
    this.days = const {},
    this.tracks = const {},
    this.hours = const {},
    this.trackInfo = const {},
    this.months = const {},
  ]);

  /// 'aaaa-mm-dd' → artista → segundos.
  final Map<String, Map<String, int>> days;

  /// 'aaaa-mm-dd' → id de la canción → segundos.
  final Map<String, Map<String, int>> tracks;

  /// 'aaaa-mm-dd' → segundos en cada hora del día (24).
  final Map<String, List<int>> hours;

  /// id → la canción (para mostrarla y volver a ponerla).
  final Map<String, Map<String, dynamic>> trackInfo;

  /// 'aaaa-mm' → resumen de los días que ya salieron del detalle.
  final Map<String, MonthArchive> months;

  static const keepDays = 120;

  static String dayKey(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  static String monthKey(DateTime t) => '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}';

  /// Suma [seconds] de [artist] (y de [track], si se sabe) al día y la hora de [now]. Lo de hace más
  /// de [keepDays] pasa al resumen del mes.
  ListeningLog add(String artist, int seconds, DateTime now, {Track? track}) {
    if (seconds <= 0) return this;
    final key = dayKey(now);
    final oldest = dayKey(now.subtract(const Duration(days: keepDays)));
    final nextDays = <String, Map<String, int>>{};
    final nextTracks = <String, Map<String, int>>{};
    final nextHours = <String, List<int>>{};
    final nextMonths = Map.of(months);
    final allDays = {...days.keys, ...tracks.keys, ...hours.keys};
    for (final day in allDays) {
      if (day.compareTo(oldest) > 0) {
        if (days[day] != null) nextDays[day] = Map.of(days[day]!);
        if (tracks[day] != null) nextTracks[day] = Map.of(tracks[day]!);
        if (hours[day] != null) nextHours[day] = List.of(hours[day]!);
      } else {
        final month = day.substring(0, 7);
        nextMonths[month] = (nextMonths[month] ?? const MonthArchive()).fold(
          artists: days[day] ?? const {},
          tracks: tracks[day] ?? const {},
          hours: hours[day],
        );
      }
    }
    final today = nextDays.putIfAbsent(key, () => {});
    final name = isKnownArtist(artist) ? artist.trim() : '?';
    today[name] = (today[name] ?? 0) + seconds;
    final hourRow = nextHours.putIfAbsent(key, () => List.filled(24, 0));
    hourRow[now.hour] += seconds;
    final info = Map.of(trackInfo);
    if (track != null) {
      final row = nextTracks.putIfAbsent(key, () => {});
      row[track.id] = (row[track.id] ?? 0) + seconds;
      info[track.id] = track.toJson();
    }
    // Solo las canciones que todavía se nombran en algún lado.
    if (info.length > 600) {
      final used = {
        for (final row in nextTracks.values) ...row.keys,
        for (final m in nextMonths.values) ...m.tracks.keys,
      };
      info.removeWhere((id, _) => !used.contains(id));
    }
    return ListeningLog(nextDays, nextTracks, nextHours, info, nextMonths);
  }

  Track? trackFor(String id) {
    final json = trackInfo[id];
    if (json == null) return null;
    try {
      return Track.fromJson(json);
    } catch (error) {
      debugPrint('=== ESCUCHA: canción guardada ilegible: $error ===');
      return null;
    }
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

  Map<String, Object?> toJson() => {
    'version': 2,
    'days': days,
    'tracks': tracks,
    'hours': hours,
    'trackInfo': trackInfo,
    'months': {for (final e in months.entries) e.key: e.value.toJson()},
  };

  factory ListeningLog.fromJson(Object? json) {
    if (json is! Map || json['days'] is! Map) return const ListeningLog();
    Map<String, Map<String, int>> counts(Object? raw) => {
      if (raw is Map)
        for (final e in raw.entries)
          if (e.value is Map)
            '${e.key}': {
              for (final a in (e.value as Map).entries)
                if (a.value is int) '${a.key}': a.value as int,
            },
    };
    final hours = json['hours'];
    final info = json['trackInfo'];
    final months = json['months'];
    return ListeningLog(
      counts(json['days']),
      counts(json['tracks']),
      {
        if (hours is Map)
          for (final e in hours.entries)
            if (e.value is List && (e.value as List).length == 24)
              '${e.key}': [for (final v in e.value as List) v is int ? v : 0],
      },
      {
        if (info is Map)
          for (final e in info.entries)
            if (e.value is Map) '${e.key}': Map<String, dynamic>.from(e.value as Map),
      },
      {
        if (months is Map)
          for (final e in months.entries) '${e.key}': MonthArchive.fromJson(e.value),
      },
    );
  }
}

/// Un mes que ya salió del detalle: total, días con música, artistas y canciones más escuchados y horas.
@immutable
class MonthArchive {
  const MonthArchive({
    this.seconds = 0,
    this.activeDays = 0,
    this.artists = const {},
    this.tracks = const {},
    this.hours = const [],
  });

  final int seconds;
  final int activeDays;
  final Map<String, int> artists;
  final Map<String, int> tracks;

  /// 24 valores (o vacío si no había datos por hora).
  final List<int> hours;

  static const keepTop = 30;

  MonthArchive fold({required Map<String, int> artists, required Map<String, int> tracks, List<int>? hours}) {
    final daySeconds = artists.values.fold<int>(0, (a, b) => a + b);
    Map<String, int> merge(Map<String, int> a, Map<String, int> b) {
      final all = Map.of(a);
      for (final e in b.entries) {
        all[e.key] = (all[e.key] ?? 0) + e.value;
      }
      final ranked = all.entries.toList()..sort((x, y) => y.value.compareTo(x.value));
      return {for (final e in ranked.take(keepTop)) e.key: e.value};
    }

    return MonthArchive(
      seconds: seconds + daySeconds,
      activeDays: activeDays + (daySeconds > 0 ? 1 : 0),
      artists: merge(this.artists, artists),
      tracks: merge(this.tracks, tracks),
      hours: [
        for (var h = 0; h < 24; h++)
          (this.hours.length == 24 ? this.hours[h] : 0) + (hours != null && hours.length == 24 ? hours[h] : 0),
      ],
    );
  }

  Map<String, Object?> toJson() => {
    'seconds': seconds,
    'activeDays': activeDays,
    'artists': artists,
    'tracks': tracks,
    'hours': hours,
  };

  factory MonthArchive.fromJson(Object? json) {
    if (json is! Map) return const MonthArchive();
    Map<String, int> counts(Object? raw) => {
      if (raw is Map)
        for (final e in raw.entries)
          if (e.value is int) '${e.key}': e.value as int,
    };
    final hours = json['hours'];
    return MonthArchive(
      seconds: json['seconds'] is int ? json['seconds'] as int : 0,
      activeDays: json['activeDays'] is int ? json['activeDays'] as int : 0,
      artists: counts(json['artists']),
      tracks: counts(json['tracks']),
      hours: hours is List && hours.length == 24 ? [for (final v in hours) v is int ? v : 0] : const [],
    );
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
  ListeningStatsNotifier({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;
  JsonFile? _file;
  Timer? _save;
  final _loaded = Completer<void>();

  /// Termina cuando se leyó lo guardado.
  Future<void> get loaded => _loaded.future;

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
    } finally {
      if (!_loaded.isCompleted) _loaded.complete();
    }
  }

  void add(String artist, int seconds, DateTime now, {Track? track}) {
    state = state.add(artist, seconds, now, track: track);
    // Se guarda como mucho una vez por minuto.
    _save ??= Timer(const Duration(minutes: 1), () {
      _save = null;
      unawaited(flush());
    });
  }

  /// Sincronización con el teléfono o la PC (1.0): el registro ya juntado.
  void replaceFromSync(ListeningLog merged) {
    state = merged;
    unawaited(flush());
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

/// Si se sabe quién es: «Artista desconocido» (archivos sin datos) suma minutos, pero no compite con
/// los artistas de verdad en los resúmenes, los logros ni la constelación.
bool isKnownArtist(String artist) => artist.trim().isNotEmpty && artist.trim() != tx.artistaDesconocido;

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
      ref.read(listeningStatsProvider.notifier).add(track.artist, 10, ref.read(listeningClockProvider)(), track: track);
    });
  }

  ref.listen(playbackProvider.select((p) => p.isPlaying), (_, playing) => update(playing), fireImmediately: true);
  ref.onDispose(() => timer?.cancel());
});

/// Se llama una vez desde la app.
void watchListeningStats(WidgetRef ref) => ref.read(listeningTickerProvider);
