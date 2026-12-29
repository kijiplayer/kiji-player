import 'package:kiji_player/l10n/l10n.dart';

import '../../../models/track.dart';
import '../../playlists/domain/playlist.dart';
import '../data/ytm_browse_parser.dart';
import '../data/ytm_client.dart';

/// Una fila de «Sugerencias mientras escribes»: algo tuyo, o una sugerencia de YouTube Music.
class SearchSuggestion {
  const SearchSuggestion.track(Track this.track) : playlist = null, remote = null, trending = false;
  const SearchSuggestion.playlist(Playlist this.playlist) : track = null, remote = null, trending = false;
  const SearchSuggestion.remote(YtSuggestion this.remote, {this.trending = false}) : track = null, playlist = null;

  /// Tuya: está en el dispositivo.
  final Track? track;

  /// Tuya, de Kiji.
  final Playlist? playlist;
  final YtSuggestion? remote;

  /// Está ahora en las listas de éxitos de YouTube Music.
  final bool trending;

  String get title =>
      track?.title ?? playlist?.name ?? remote!.query ?? remote!.song?.title ?? remote!.collection!.title;

  /// El tipo y un dato: «Canción · Luna Nova», «Álbum · Luna Nova · 2024», «En tu teléfono».
  String detail({required bool desktop}) {
    String withKind(String kind, String more) => more.isEmpty ? kind : tx.tipoConDetalle(kind, more);
    if (track case final t?) return withKind(desktop ? tx.enTuPc : tx.sugerenciaTelefono, t.artist);
    if (playlist != null) return withKind(tx.playlist, tx.nCanciones(playlist!.tracks.length));
    final r = remote!;
    if (r.song case final s?) return withKind(tx.cancion1, s.artist);
    if (r.collection case final c?) {
      return switch (c.kind) {
        YtCollectionKind.artist => tx.artista,
        YtCollectionKind.album => withKind(tx.album, c.subtitle),
        YtCollectionKind.playlist => withKind(tx.playlist, c.subtitle),
      };
    }
    return tx.busqueda;
  }

  /// Lo que se escribe al tocar la flecha: con el artista, para que la búsqueda dé justo con eso.
  String get completion => switch ((track, remote?.song)) {
    (final t?, _) => '${t.title} ${t.artist}',
    (_, final s?) => '${s.title} ${s.artist}',
    _ => title,
  };

  /// Junta todo, sin repetir. Lo tuyo va primero (aparece al instante y no se mueve cuando llega lo de YouTube);
  /// después lo que YouTube reconoce (artista, canción, álbum) y al final los textos para buscar.
  static List<SearchSuggestion> build({
    required String query,
    List<Track> mine = const [],
    List<Playlist> playlists = const [],
    List<YtSuggestion> remote = const [],
    YtTrends trends = const YtTrends(),
    int limit = 8,
  }) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final seen = <String>{};
    bool fresh(String kind, String title) => seen.add('$kind ${title.trim().toLowerCase()}');
    final own = [
      for (final p in playlists.where((p) => p.name.toLowerCase().contains(q)).take(1))
        if (fresh('p', p.name)) SearchSuggestion.playlist(p),
      for (final t in mine.where((t) => fresh('c ${t.artist.toLowerCase()}', t.title)).take(2))
        SearchSuggestion.track(t),
    ];
    final things = remote
        .where(
          (r) => switch ((r.song, r.collection)) {
            (final s?, _) => fresh('c ${s.artist.toLowerCase()}', s.title),
            (_, final c?) => fresh('${c.kind.name} ${c.subtitle}', c.title),
            _ => false,
          },
        )
        .take(4)
        .toList();
    final texts = [
      for (final r in remote)
        if (r.query case final text?)
          // Lo mismo que ya está escrito no ayuda.
          if (text.trim().toLowerCase() != q && fresh('q', text)) r,
    ];
    return [
      ...own,
      for (final r in [...things, ...texts]) SearchSuggestion.remote(r, trending: trends.isTrending(r)),
    ].take(limit).toList();
  }
}
