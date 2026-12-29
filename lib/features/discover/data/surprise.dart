import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../../models/track.dart';
import '../../../providers/downloads_provider.dart';
import '../../../providers/playback_provider.dart';
import '../../history/listening_history.dart';
import '../../listening_stats/listening_stats.dart' show listeningClockProvider;
import '../../recommendations/data/home_feed_provider.dart';
import '../../shuffle_wheel/data/wheel_pool.dart';
import '../../theater/data/theater_store.dart';
import '../../yt_music/data/ytm_browse_parser.dart';
import '../../yt_music/presentation/collection_screens.dart' show ytMusicClientProvider;
import '../domain/discover.dart';

/// Qué sorpresa se pidió. [query]: lo que se busca en YouTube Music; [mood]: un ánimo o género suyo.
class SurpriseRequest {
  const SurpriseRequest.moment() : label = null, query = null, mood = null, unheard = false;
  const SurpriseRequest.unheard() : label = null, query = null, mood = null, unheard = true;
  const SurpriseRequest.search(String this.label, String this.query) : mood = null, unheard = false;
  SurpriseRequest.mood(YtMood this.mood) : label = mood.title, query = null, unheard = false;

  final String? label;
  final String? query;
  final YtMood? mood;
  final bool unheard;
}

/// Lo que se puso y, si no fue lo pedido, por qué.
typedef SurpriseResult = ({int count, String? notice});

/// Para las pruebas (sorpresas repetibles).
final surpriseRandomProvider = Provider<Random>((ref) => Random());

/// «Sorpréndeme» (1.0): pone a sonar una mezcla al azar. El estado dice si está buscando.
///
/// «Según tu momento» es la hora del dispositivo. Con conexión, una playlist pública de YouTube Music de ese ánimo;
/// sin conexión, tu música, empezando por lo que hace más que no suena. Nada sale del dispositivo salvo la búsqueda.
final surpriseProvider = NotifierProvider<SurpriseNotifier, bool>(SurpriseNotifier.new);

class SurpriseNotifier extends Notifier<bool> {
  static const length = 50;

  @override
  bool build() => false;

  Random get _random => ref.read(surpriseRandomProvider);

  /// null: ya había una en camino.
  Future<SurpriseResult?> play(SurpriseRequest request) async {
    if (state) return null;
    state = true;
    try {
      var label = request.label;
      String? notice;
      var tracks = const <Track>[];
      if (request.unheard) {
        label = tx.sorprendemeNunca;
        tracks = _unheard();
        if (tracks.isEmpty) notice = tx.sorprendemeTodoEscuchado;
      }
      if (tracks.isEmpty && await ref.read(homeOnlineCheckProvider)()) {
        try {
          (label, tracks) = await _online(request, label);
        } catch (error) {
          debugPrint('=== SORPRÉNDEME: YouTube no respondió (${error.runtimeType}) ===');
        }
      }
      if (tracks.isEmpty) {
        tracks = _library();
        label = tx.sorprendeme;
        notice = tracks.isEmpty ? tx.sorprendemeSinMusica : tx.sorprendemeSinRed;
      }
      if (tracks.isEmpty) return (count: 0, notice: notice);
      await ref
          .read(playbackProvider.notifier)
          .playQueue(tracks, from: label == tx.sorprendeme ? label : tx.sorprendemeDesde(label!));
      debugPrint('=== SORPRÉNDEME: ${tracks.length} canciones ===');
      return (count: tracks.length, notice: notice);
    } finally {
      state = false;
    }
  }

  Future<(String, List<Track>)> _online(SurpriseRequest request, String? label) async {
    final client = ref.read(ytMusicClientProvider);
    final moment = KijiMood.forMoment(ref.read(listeningClockProvider)());
    final query = request.query;
    if (query == null) {
      final mood = request.mood ?? moment.among(await ref.read(moodsProvider.future));
      if (mood != null) {
        final cards = [
          for (final shelf in await ref.read(moodCategoryProvider(mood.params).future)) ...shelf.playlists,
        ];
        for (final card in (cards..shuffle(_random)).take(3)) {
          final tracks = await _playlist(card.playlistId);
          if (tracks.isNotEmpty) return (label ?? mood.title, tracks);
        }
      }
    }
    final found = await client.searchCollectionsPage(query ?? moment.label, YtCollectionKind.playlist);
    for (final list in (found.items.take(8).toList()..shuffle(_random)).take(3)) {
      final tracks = await _playlist(list.browseId);
      if (tracks.isNotEmpty) return (label ?? moment.label, tracks);
    }
    return (label ?? moment.label, const <Track>[]);
  }

  /// Hasta [length] canciones de una playlist, al azar y sin las que abucheaste.
  Future<List<Track>> _playlist(String id) async {
    final tracks = await ref.read(ytPlaylistTracksProvider(id).future);
    return _mix(tracks);
  }

  List<Track> _mix(Iterable<Track> tracks, {int limit = length}) {
    final booed = ref.read(theaterProvider).booedOff;
    final seen = <String>{};
    final list = [
      for (final t in tracks)
        if (!booed.contains(t.id) && seen.add(t.id)) t,
    ]..shuffle(_random);
    return list.take(limit).toList();
  }

  /// Lo de tu biblioteca (y lo que Kiji te recomienda) que nunca sonó.
  List<Track> _unheard() {
    final heard = {for (final h in ref.read(listeningHistoryProvider)) h.track.id};
    final mine = _mix(ref.read(wheelLibraryProvider).where((t) => !heard.contains(t.id)));
    if (mine.isNotEmpty) return mine;
    return _mix(ref.read(wheelYouTubeProvider).where((t) => !heard.contains(t.id)));
  }

  /// Sin conexión: tu música, primero lo que nunca sonó o hace más que no suena.
  List<Track> _library() {
    final last = {for (final h in ref.read(listeningHistoryProvider)) h.track.id: h.lastPlayed};
    final mine = ref.read(wheelLibraryProvider).where((t) => t.source == TrackSource.local || _downloaded(t)).toList();
    final all = _mix(mine, limit: mine.length);
    final recent = ref.read(listeningClockProvider)().subtract(const Duration(days: 7));
    bool fresh(Track t) => last[t.id]?.isBefore(recent) ?? true;
    return [...all.where(fresh), ...all.where((t) => !fresh(t))].take(length).toList();
  }

  bool _downloaded(Track t) => ref.read(downloadsProvider).completed.containsKey(t.youtubeVideoId);
}
