import 'package:flutter/foundation.dart';

import '../../models/track.dart';
import 'listening_stats.dart';

/// Qué periodo resume «Tu resumen» (1.0): la semana, un mes o un año. Todo se calcula en el
/// dispositivo con [ListeningLog]; nada sale de ahí.
@immutable
class WrappedPeriod {
  const WrappedPeriod._(this.kind, this.from, this.to);

  /// Los últimos 7 días (hoy incluido).
  factory WrappedPeriod.week(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return WrappedPeriod._(WrappedKind.week, today.subtract(const Duration(days: 6)), today);
  }

  factory WrappedPeriod.month(int year, int month) =>
      WrappedPeriod._(WrappedKind.month, DateTime(year, month), DateTime(year, month + 1, 0));

  factory WrappedPeriod.year(int year) => WrappedPeriod._(WrappedKind.year, DateTime(year), DateTime(year, 12, 31));

  final WrappedKind kind;

  /// Primer y último día (incluidos).
  final DateTime from, to;

  @override
  bool operator ==(Object other) => other is WrappedPeriod && other.kind == kind && other.from == from;

  @override
  int get hashCode => Object.hash(kind, from);
}

enum WrappedKind { week, month, year }

/// El resumen de un periodo.
@immutable
class WrappedStats {
  const WrappedStats({
    required this.seconds,
    required this.activeDays,
    required this.topArtists,
    required this.topTracks,
    required this.hours,
    required this.artistCount,
    required this.trackCount,
    this.bestDay,
  });

  final int seconds;
  final int activeDays;

  /// (artista, segundos), de más a menos.
  final List<(String, int)> topArtists;

  /// (canción, segundos), de más a menos. Solo las que se saben (desde la 1.0).
  final List<(Track, int)> topTracks;

  /// Segundos por hora del día (24).
  final List<int> hours;
  final int artistCount;
  final int trackCount;

  /// El día con más música (solo con el detalle por día).
  final (DateTime, int)? bestDay;

  int get minutes => seconds ~/ 60;
  bool get isEmpty => seconds < 60;

  /// La hora con más música, o null.
  int? get peakHour {
    var best = -1, at = -1;
    for (var h = 0; h < hours.length; h++) {
      if (hours[h] > best) (best, at) = (hours[h], h);
    }
    return best > 0 ? at : null;
  }

  /// Madrugada, mañana, tarde o noche según [peakHour].
  DayPart? get dayPart => switch (peakHour) {
    null => null,
    final h when h < 6 => DayPart.lateNight,
    final h when h < 12 => DayPart.morning,
    final h when h < 19 => DayPart.afternoon,
    _ => DayPart.night,
  };
}

enum DayPart { lateNight, morning, afternoon, night }

/// Junta el detalle por día y los meses resumidos que caen enteros dentro del periodo.
WrappedStats wrappedFor(ListeningLog log, WrappedPeriod period) {
  final from = ListeningLog.dayKey(period.from), to = ListeningLog.dayKey(period.to);
  bool inside(String day) => day.compareTo(from) >= 0 && day.compareTo(to) <= 0;
  final artists = <String, int>{};
  final tracks = <String, int>{};
  final hours = List.filled(24, 0);
  var seconds = 0, activeDays = 0;
  (DateTime, int)? bestDay;
  void addAll(Map<String, int> into, Map<String, int> from) {
    for (final e in from.entries) {
      into[e.key] = (into[e.key] ?? 0) + e.value;
    }
  }

  for (final e in log.days.entries.where((e) => inside(e.key))) {
    final daySeconds = e.value.values.fold<int>(0, (a, b) => a + b);
    if (daySeconds <= 0) continue;
    seconds += daySeconds;
    activeDays++;
    addAll(artists, e.value);
    if (bestDay == null || daySeconds > bestDay.$2) bestDay = (DateTime.parse(e.key), daySeconds);
  }
  for (final e in log.tracks.entries.where((e) => inside(e.key))) {
    addAll(tracks, e.value);
  }
  for (final e in log.hours.entries.where((e) => inside(e.key))) {
    for (var h = 0; h < 24; h++) {
      hours[h] += e.value[h];
    }
  }
  final fromMonth = ListeningLog.monthKey(period.from), toMonth = ListeningLog.monthKey(period.to);
  final wholeMonths = period.kind != WrappedKind.week;
  for (final e in log.months.entries) {
    if (!wholeMonths || e.key.compareTo(fromMonth) < 0 || e.key.compareTo(toMonth) > 0) continue;
    seconds += e.value.seconds;
    activeDays += e.value.activeDays;
    addAll(artists, e.value.artists);
    addAll(tracks, e.value.tracks);
    for (var h = 0; h < e.value.hours.length; h++) {
      hours[h] += e.value.hours[h];
    }
  }
  final rankedArtists = artists.entries.where((e) => e.key != '?').toList()..sort((a, b) => b.value.compareTo(a.value));
  final rankedTracks = tracks.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  return WrappedStats(
    seconds: seconds,
    activeDays: activeDays,
    topArtists: [for (final e in rankedArtists.take(10)) (e.key, e.value)],
    topTracks: [
      for (final e in rankedTracks.take(20))
        if (log.trackFor(e.key) case final track?) (track, e.value),
    ].take(10).toList(),
    hours: hours,
    artistCount: rankedArtists.length,
    trackCount: rankedTracks.length,
    bestDay: bestDay,
  );
}

/// Los periodos con datos, del más nuevo al más viejo: meses y años (para el historial).
List<WrappedPeriod> wrappedHistory(ListeningLog log, DateTime now) {
  final months = <String>{for (final day in log.days.keys) day.substring(0, 7), ...log.months.keys}.toList()
    ..sort((a, b) => b.compareTo(a));
  final years = {for (final m in months) m.substring(0, 4)}.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final m in months) WrappedPeriod.month(int.parse(m.substring(0, 4)), int.parse(m.substring(5, 7))),
    for (final y in years) WrappedPeriod.year(int.parse(y)),
  ].where((p) => !wrappedFor(log, p).isEmpty).toList();
}
