// l10n-ignore-file: nombres de campos (no se muestran).
import 'dart:math';

import '../../../models/track.dart';
import '../../listening_stats/listening_stats.dart';
import '../../playlists/domain/playlist.dart';
import '../../settings/domain/app_settings.dart';
import '../../streaks/streaks.dart';

/// Cómo se juntan los datos del teléfono y de la PC. La regla: **sincronizar nunca borra**.
/// - Playlists: las que falten se agregan; si están en los dos, queda la que se cambió último.
///   Las vinculadas con YouTube Music no van (se sincronizan con YouTube).
/// - Favoritas: se suman (quitar una en un lado no la quita en el otro).
/// - Rachas: se juntan los días; la mejor racha, la más alta.
/// - Estadísticas: día por día, lo más alto de los dos (así repetir la sincronización no suma dos
///   veces lo mismo).
/// - Ajustes elegidos: por grupo, los que se cambiaron último.

/// Grupos de ajustes que se pueden sincronizar, con sus claves en `settings.json`.
const syncSettingGroups = <String, List<String>>{
  'appearance': ['style', 'theme', 'accent', 'customAccent', 'font', 'themeColors', 'liveTheme'],
  'playback': ['crossfadeSeconds', 'gapless', 'normalizeVolume'],
};

/// Lo que se intercambia en una sincronización.
class SyncSnapshot {
  const SyncSnapshot({
    this.playlists = const [],
    this.favorites = const [],
    this.streaks = const StreakData(),
    this.stats = const ListeningLog(),
    this.settings = const {},
  });

  final List<Playlist> playlists;
  final List<Track> favorites;
  final StreakData streaks;
  final ListeningLog stats;

  /// Grupo → (cuándo se cambió, sus valores). Solo los grupos elegidos.
  final Map<String, (DateTime, Map<String, Object?>)> settings;

  static bool _onDevice(Track t) => t.source == TrackSource.local;

  /// true si trae canciones guardadas en el otro equipo (sus rutas acá no existen).
  bool get hasDeviceFiles => favorites.any(_onDevice) || playlists.any((p) => p.tracks.any(_onDevice));

  /// Las canciones que son archivos del otro equipo, cambiadas por la misma canción de este ([here]).
  /// Si acá no está: en una playlist queda como vino (así la playlist no pierde nada al volver);
  /// en Favoritas no se agrega.
  SyncSnapshot adaptedTo(List<Track> here) {
    String key(Track t) => '${t.title.trim().toLowerCase()}|${t.artist.trim().toLowerCase()}';
    final byKey = <String, List<Track>>{};
    for (final t in here) {
      byKey.putIfAbsent(key(t), () => []).add(t);
    }
    Track? find(Track t) {
      if (!_onDevice(t)) return t;
      return byKey[key(t)]
          ?.where((h) => h.durationMs == 0 || t.durationMs == 0 || (h.durationMs - t.durationMs).abs() <= 3000)
          .firstOrNull;
    }

    return SyncSnapshot(
      playlists: [for (final p in playlists) p.copyWith(tracks: [for (final t in p.tracks) find(t) ?? t])],
      favorites: [for (final t in favorites) ?find(t)],
      streaks: streaks,
      stats: stats,
      settings: settings,
    );
  }

  Map<String, Object?> toJson() => {
    'playlists': [for (final p in playlists) p.toJson()],
    'favorites': [for (final t in favorites) t.toJson()],
    'streaks': streaks.toJson(),
    'stats': stats.toJson(),
    'settings': {
      for (final e in settings.entries) e.key: {'at': e.value.$1.millisecondsSinceEpoch, 'values': e.value.$2},
    },
  };

  /// Lo que no se entienda se ignora (un equipo con otra versión no rompe nada).
  static SyncSnapshot fromJson(Map<String, Object?> json) {
    List<T> list<T>(Object? raw, T Function(Map<String, dynamic>) read) => [
      if (raw is List)
        for (final item in raw)
          if (item is Map)
            ?_try(() => read(Map<String, dynamic>.from(item))),
    ];
    final rawSettings = json['settings'];
    return SyncSnapshot(
      playlists: list(json['playlists'], Playlist.fromJson),
      favorites: list(json['favorites'], Track.fromJson),
      streaks: StreakData.fromJson(json['streaks']),
      stats: ListeningLog.fromJson(json['stats']),
      settings: {
        if (rawSettings is Map)
          for (final e in rawSettings.entries)
            if (syncSettingGroups.containsKey(e.key) && e.value is Map && (e.value as Map)['at'] is int && (e.value as Map)['values'] is Map)
              e.key as String: (
                DateTime.fromMillisecondsSinceEpoch((e.value as Map)['at'] as int),
                {
                  for (final v in ((e.value as Map)['values'] as Map).entries)
                    if (syncSettingGroups[e.key]!.contains(v.key)) v.key as String: v.value,
                },
              ),
      },
    );
  }
}

T? _try<T>(T Function() read) {
  try {
    return read();
  } on Object {
    return null;
  }
}

/// Playlists juntas, y cuántas cambiaron acá.
(List<Playlist>, int) mergePlaylists(List<Playlist> local, List<Playlist> incoming) {
  final byId = {for (final p in local) p.id: p};
  var changed = 0;
  for (final remote in incoming) {
    if (remote.yt != null) continue;
    final mine = byId[remote.id];
    if (mine == null) {
      // La foto propia es un archivo del otro equipo: acá no existe.
      byId[remote.id] = remote.copyWith(coverFile: null);
      changed++;
    } else if (mine.yt == null && remote.updatedAt.isAfter(mine.updatedAt)) {
      byId[remote.id] = remote.copyWith(coverFile: mine.coverFile);
      changed++;
    }
  }
  final order = [for (final p in local) p.id, for (final p in incoming) if (!local.any((l) => l.id == p.id)) p.id];
  return ([for (final id in order) ?byId[id]], changed);
}

/// Las favoritas que faltan acá.
List<Track> missingFavorites(Map<String, Track> local, List<Track> incoming) => [
  for (final t in incoming)
    if (!local.containsKey(t.id)) t,
];

StreakData mergeStreaks(StreakData a, StreakData b) {
  final achievements = {...a.achievements};
  for (final e in b.achievements.entries) {
    final mine = achievements[e.key];
    if (mine == null || e.value.compareTo(mine) < 0) achievements[e.key] = e.value;
  }
  final days = {...a.days, ...b.days};
  return StreakData(days: days, best: max(max(a.best, b.best), longestStreak(days)), achievements: achievements);
}

ListeningLog mergeStats(ListeningLog a, ListeningLog b) {
  Map<String, Map<String, int>> counts(Map<String, Map<String, int>> x, Map<String, Map<String, int>> y) => {
    for (final day in {...x.keys, ...y.keys})
      day: {
        for (final key in {...?x[day]?.keys, ...?y[day]?.keys}) key: max(x[day]?[key] ?? 0, y[day]?[key] ?? 0),
      },
  };
  return ListeningLog(
    counts(a.days, b.days),
    counts(a.tracks, b.tracks),
    {
      for (final day in {...a.hours.keys, ...b.hours.keys})
        day: [for (var h = 0; h < 24; h++) max(a.hours[day]?[h] ?? 0, b.hours[day]?[h] ?? 0)],
    },
    {...b.trackInfo, ...a.trackInfo},
    {
      for (final month in {...a.months.keys, ...b.months.keys})
        month: (a.months[month]?.seconds ?? -1) >= (b.months[month]?.seconds ?? -1) ? a.months[month]! : b.months[month]!,
    },
  );
}

/// Los valores de [group] en [settings].
Map<String, Object?> settingsGroup(AppSettings settings, String group) {
  final json = settings.toJson();
  return {
    for (final key in syncSettingGroups[group] ?? const <String>[])
      if (json.containsKey(key)) key: json[key],
  };
}

/// [settings] con los valores de [values] (revisados como al leer `settings.json`).
AppSettings applySettingsGroup(AppSettings settings, String group, Map<String, Object?> values) {
  final allowed = syncSettingGroups[group] ?? const <String>[];
  final json = settings.toJson();
  for (final key in allowed) {
    if (values.containsKey(key)) {
      json[key] = values[key];
    } else {
      json.remove(key);
    }
  }
  return AppSettings.fromJson(json);
}
