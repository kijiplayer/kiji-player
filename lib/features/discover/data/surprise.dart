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
import '../../settings/data/settings_store.dart';
import '../domain/discover.dart';
import '../domain/surprise_filters.dart';

/// Lo que se puso y, si no fue lo pedido, por qué.
typedef SurpriseResult = ({int count, String? notice});

/// Los filtros guardados (hoja «Filtros» de Buscar): valen en cada «Sorpréndeme».
final surpriseFiltersProvider = Provider<SurpriseFilters>(
  (ref) => SurpriseFilters.fromJson(ref.watch(settingsProvider.select((s) => s.surpriseFilters))),
);

/// Para las pruebas (sorpresas repetibles).
final surpriseRandomProvider = Provider<Random>((ref) => Random());

/// «Sorpréndeme» (1.0): pone a sonar una mezcla al azar. El estado dice si está buscando.
///
/// «Según tu momento» es la hora del dispositivo. Con conexión, una playlist pública de YouTube Music de ese ánimo;
/// sin conexión, tu música, empezando por lo que hace más que no suena. Nada sale del dispositivo salvo la búsqueda.
/// Los filtros guardados se respetan siempre: si nada los cumple, no suena otra cosa y se avisa.
final surpriseProvider = NotifierProvider<SurpriseNotifier, bool>(SurpriseNotifier.new);

class SurpriseNotifier extends Notifier<bool> {
  static const length = 50;

  @override
  bool build() => false;

  Random get _random => ref.read(surpriseRandomProvider);

  /// [chosen]: lo elegido en un atajo (vacío: el botón grande). Se suma a los filtros guardados. null: ya había una en
  /// camino.
  Future<SurpriseResult?> play([SurpriseFilters chosen = const SurpriseFilters()]) async {
    if (state) return null;
    state = true;
    try {
      final saved = ref.read(surpriseFiltersProvider);
      final (label, tracks, notice) = await _find(saved, chosen);
      if (tracks.isEmpty) return (count: 0, notice: notice);
      await ref
          .read(playbackProvider.notifier)
          .playQueue(tracks, from: label == null ? tx.sorprendeme : tx.sorprendemeDesde(label));
      debugPrint('=== SORPRÉNDEME: ${tracks.length} canciones, ${saved.count} filtros ===');
      return (count: tracks.length, notice: notice);
    } finally {
      state = false;
    }
  }

  Future<(String?, List<Track>, String?)> _find(SurpriseFilters saved, SurpriseFilters chosen) async {
    final wanted = saved.merge(chosen);
    if (wanted.downloaded) {
      // El ánimo y el país de un archivo no se saben: un atajo que los pide no tiene qué poner.
      final known = chosen.mood == null && chosen.place == null;
      final tracks = known ? _owned(wanted) : const <Track>[];
      final label = wanted.copyWith(mood: () => null, place: () => null).label;
      return (label, tracks, tracks.isEmpty ? tx.sorprendemeSinResultados : null);
    }
    String? notice;
    if (wanted.unheard && !wanted.searches) {
      final tracks = _unheard();
      if (tracks.isNotEmpty) return (wanted.label, tracks, null);
      notice = tx.sorprendemeTodoEscuchado;
    }
    if (await ref.read(homeOnlineCheckProvider)()) {
      try {
        final (label, tracks) = await _online(wanted);
        if (tracks.isNotEmpty) return (label, tracks, notice);
        if (!saved.isEmpty) return (null, tracks, tx.sorprendemeSinResultados);
      } catch (error) {
        debugPrint('=== SORPRÉNDEME: YouTube no respondió (${error.runtimeType}) ===');
      }
    }
    // Sin conexión, los guardados se cumplen en lo que se puede saber de cada canción; un atajo solo, si alcanza.
    if (saved.isEmpty) {
      final tracks = _owned(const SurpriseFilters());
      return (null, tracks, tracks.isEmpty ? tx.sorprendemeSinMusica : tx.sorprendemeSinRed);
    }
    var tracks = _owned(wanted);
    if (tracks.isEmpty) tracks = _owned(saved);
    if (tracks.isEmpty) return (null, tracks, tx.sorprendemeSinResultados);
    final unknown = wanted.mood != null || wanted.place != null;
    return (null, tracks, unknown ? tx.sorprendemeSinRedFiltros : tx.sorprendemeSinRed);
  }

  Future<(String, List<Track>)> _online(SurpriseFilters wanted) async {
    final client = ref.read(ytMusicClientProvider);
    final moment = KijiMood.forMoment(ref.read(listeningClockProvider)());
    // Un género o un ánimo solos (o el del momento) tienen su página; combinados, se buscan por texto.
    final combined = wanted.decade != null || wanted.place != null || (wanted.genre != null && wanted.mood != null);
    if (!combined) {
      final mood = wanted.genre ?? wanted.mood ?? moment.among(await ref.read(moodsProvider.future));
      if (mood != null) {
        final label = wanted.searches ? wanted.label : mood.title;
        final cards = [
          for (final shelf in await ref.read(moodCategoryProvider(mood.params).future)) ...shelf.playlists,
        ];
        for (final card in (cards..shuffle(_random)).take(3)) {
          final tracks = await _playlist(card.playlistId, unheard: wanted.unheard);
          if (tracks.isNotEmpty) return (label, tracks);
        }
      }
    }
    final label = wanted.searches ? wanted.label : moment.label;
    final query = wanted.searches ? wanted.query : moment.label;
    final found = await client.searchCollectionsPage(query, YtCollectionKind.playlist);
    for (final list in (found.items.take(8).toList()..shuffle(_random)).take(3)) {
      final tracks = await _playlist(list.browseId, unheard: wanted.unheard);
      if (tracks.isNotEmpty) return (label, tracks);
    }
    return (label, const <Track>[]);
  }

  /// Hasta [length] canciones de una playlist, al azar y sin las que abucheaste.
  Future<List<Track>> _playlist(String id, {required bool unheard}) async {
    final tracks = await ref.read(ytPlaylistTracksProvider(id).future);
    return _mix(unheard ? tracks.where(_neverPlayed()) : tracks);
  }

  /// Si una canción nunca sonó aquí.
  bool Function(Track) _neverPlayed() {
    final heard = {for (final h in ref.read(listeningHistoryProvider)) h.track.id};
    return (t) => !heard.contains(t.id);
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
    final never = _neverPlayed();
    final mine = _mix(ref.read(wheelLibraryProvider).where(never));
    return mine.isNotEmpty ? mine : _mix(ref.read(wheelYouTubeProvider).where(never));
  }

  /// Lo que suena sin conexión y cumple [filters] (género y década, por sus datos): primero lo que nunca sonó o hace más
  /// que no suena.
  List<Track> _owned(SurpriseFilters filters) {
    final last = {for (final h in ref.read(listeningHistoryProvider)) h.track.id: h.lastPlayed};
    final mine = [
      for (final t in ref.read(wheelLibraryProvider))
        if ((t.source == TrackSource.local || _downloaded(t)) &&
            filters.matchesTags(t) &&
            !(filters.unheard && last.containsKey(t.id)))
          t,
    ];
    final all = _mix(mine, limit: mine.length);
    final recent = ref.read(listeningClockProvider)().subtract(const Duration(days: 7));
    bool fresh(Track t) => last[t.id]?.isBefore(recent) ?? true;
    return [...all.where(fresh), ...all.where((t) => !fresh(t))].take(length).toList();
  }

  bool _downloaded(Track t) => ref.read(downloadsProvider).completed.containsKey(t.youtubeVideoId);
}
