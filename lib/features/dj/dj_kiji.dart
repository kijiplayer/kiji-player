import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../models/track.dart';
import '../../providers/playback_provider.dart';
import '../../widgets/global_mini_player.dart' show kijiNavigatorKey;
import '../../widgets/top_notice.dart';
import '../history/listening_history.dart';
import '../listening_stats/listening_stats.dart';
import '../shuffle_wheel/data/wheel_pool.dart';

/// Los tramos de DJ Kiji. Cada uno se anuncia arriba al empezar.
enum DjSegment { favorites, rediscover, deepCut, fresh }

/// Una canción de la mezcla y el tramo al que pertenece.
typedef DjPick = ({Track track, DjSegment segment, String? artist});

/// DJ Kiji (1.0): una mezcla que se arma en el dispositivo con lo que escuchas, sin servidores.
/// Alterna tramos de 3 canciones: tus favoritas de estos días, algo para redescubrir (lo que no
/// suena hace semanas), más de tu artista del mes y algo distinto de tu biblioteca. Nunca el mismo
/// artista dos veces seguidas ni la misma canción dos veces.
List<DjPick> buildDjMix({
  required List<Track> library,
  required List<HistoryEntry> history,
  required ListeningLog log,
  required DateTime now,
  int length = 36,
  Random? random,
}) {
  final rng = random ?? Random();
  final month = log.summary(now, span: 30);
  final topArtists = [for (final (a, _) in month.topArtists) a];
  final artistMinutes = {for (final (a, m) in month.topArtists) a.toLowerCase(): m};
  final byId = <String, Track>{for (final t in library) t.id: t};
  for (final h in history) {
    byId.putIfAbsent(h.track.id, () => h.track);
  }
  // Lo más escuchado en 30 días (por canción, desde la 1.0) y lo que más veces sonó.
  final recentSeconds = <String, int>{};
  final since = ListeningLog.dayKey(now.subtract(const Duration(days: 30)));
  for (final day in log.tracks.entries.where((e) => e.key.compareTo(since) >= 0)) {
    for (final e in day.value.entries) {
      recentSeconds[e.key] = (recentSeconds[e.key] ?? 0) + e.value;
      if (log.trackFor(e.key) case final t?) byId.putIfAbsent(t.id, () => t);
    }
  }
  final lastPlayed = {for (final h in history) h.track.id: h.lastPlayed};
  List<Track> shuffled(Iterable<Track> tracks) => tracks.toList()..shuffle(rng);

  final favorites = [
    ...(recentSeconds.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((e) => byId[e.key]),
    ...([...history]..sort((a, b) => b.playCount.compareTo(a.playCount))).map((h) => h.track),
  ].whereType<Track>().take(30).toList()..shuffle(rng);
  final rediscover = shuffled(
    history.where((h) => now.difference(h.lastPlayed).inDays >= 21 && h.playCount >= 2).map((h) => h.track),
  );
  final deepCuts = <Track>[
    for (final artist in topArtists.take(3))
      ...shuffled(
        byId.values.where(
          (t) =>
              t.artist.toLowerCase() == artist.toLowerCase() &&
              !recentSeconds.containsKey(t.id) &&
              (lastPlayed[t.id] == null || now.difference(lastPlayed[t.id]!).inDays >= 7),
        ),
      ),
  ];
  final fresh = shuffled(
    library.where((t) => (artistMinutes[t.artist.toLowerCase()] ?? 0) < 5 && lastPlayed[t.id] == null),
  );

  final pools = {
    DjSegment.favorites: favorites,
    DjSegment.rediscover: rediscover,
    DjSegment.deepCut: deepCuts,
    DjSegment.fresh: fresh,
  };
  final order = [DjSegment.favorites, DjSegment.rediscover, DjSegment.deepCut, DjSegment.fresh];
  final used = <String>{};
  final mix = <DjPick>[];
  String? lastArtist;
  var idle = 0;
  for (var round = 0; mix.length < length && idle < order.length; round++) {
    final segment = order[round % order.length];
    final pool = pools[segment]!;
    var added = 0;
    for (var i = 0; i < pool.length && added < 3 && mix.length < length; i++) {
      final t = pool[i];
      if (used.contains(t.id) || t.artist.toLowerCase() == lastArtist) continue;
      used.add(t.id);
      lastArtist = t.artist.toLowerCase();
      mix.add((track: t, segment: segment, artist: segment == DjSegment.deepCut ? t.artist : null));
      added++;
    }
    idle = added == 0 ? idle + 1 : 0;
  }
  return mix;
}

/// Lo que se anuncia al empezar cada tramo.
String djLine(DjSegment segment, String? artist) => switch (segment) {
  DjSegment.favorites => tx.djTusFavoritas,
  DjSegment.rediscover => tx.djParaRedescubrir,
  DjSegment.deepCut => tx.djMasDe(artist ?? ''),
  DjSegment.fresh => tx.djAlgoDistinto,
};

/// La sesión de DJ que suena: id de la canción → (tramo, artista) en las que empiezan un tramo.
final djSessionProvider = NotifierProvider<DjSession, Map<String, (DjSegment, String?)>>(DjSession.new);

class DjSession extends Notifier<Map<String, (DjSegment, String?)>> {
  @override
  Map<String, (DjSegment, String?)> build() {
    // Al empezar cada tramo, DJ Kiji lo dice arriba (solo mientras suena su mezcla).
    ref.listen(playbackProvider.select((p) => p.track?.id), (_, id) {
      final cue = id == null ? null : state[id];
      final context = kijiNavigatorKey.currentContext;
      // Solo si lo que suena es la mezcla de DJ Kiji (la misma canción puede sonar desde otro lado).
      if (cue == null || ref.read(playingFromProvider) != tx.djKiji) return;
      if (context == null || !context.mounted) return;
      showTopNotice(context, message: '${tx.djKiji}: ${djLine(cue.$1, cue.$2)}');
    });
    return const {};
  }

  /// Arma la mezcla y la pone. false si no hay con qué (biblioteca e historial vacíos).
  Future<bool> start({Random? random}) async {
    final mix = buildDjMix(
      library: ref.read(wheelLibraryProvider),
      history: ref.read(listeningHistoryProvider),
      log: ref.read(listeningStatsProvider),
      now: ref.read(listeningClockProvider)(),
      random: random,
    );
    if (mix.isEmpty) return false;
    final cues = <String, (DjSegment, String?)>{};
    DjSegment? previous;
    for (final pick in mix) {
      if (pick.segment != previous) cues[pick.track.id] = (pick.segment, pick.artist);
      previous = pick.segment;
    }
    state = cues;
    await ref.read(playbackProvider.notifier).playQueue([for (final p in mix) p.track], from: tx.djKiji);
    return true;
  }
}

/// Empieza DJ Kiji desde un botón; si no hay con qué, lo dice.
Future<void> startDjKiji(BuildContext context, WidgetRef ref) async {
  final ok = await ref.read(djSessionProvider.notifier).start();
  if (!ok && context.mounted) showTopNotice(context, message: tx.djSinMusica);
}
