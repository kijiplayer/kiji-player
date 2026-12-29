import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/track.dart';
import '../../../providers/downloads_provider.dart';
import '../../../providers/local_library_provider.dart';
import '../../favorites/favorites.dart';
import '../../playlists/playlists_provider.dart';
import '../../recommendations/data/home_feed_provider.dart';

/// Tu biblioteca para la ruleta: música del dispositivo, descargadas, «Me gusta» y tus playlists.
final wheelLibraryProvider = Provider<List<Track>>((ref) {
  final local = ref.watch(localTracksProvider).valueOrNull ?? const <Track>[];
  final downloaded = [for (final d in ref.watch(downloadsProvider.select((d) => d.completed)).values) d.toTrack()];
  final liked = ref.watch(favoritesProvider).values;
  final playlists = [for (final p in ref.watch(playlistsProvider)) ...p.tracks];
  return [...local, ...downloaded, ...liked, ...playlists];
});

/// Canciones de YouTube que Kiji ya trajo para Inicio («Para ti»). Si todavía no llegaron o no
/// hay conexión, ninguna: la ruleta sigue con la biblioteca.
final wheelYouTubeProvider = Provider<List<Track>>((ref) {
  final feed = ref.watch(homeFeedProvider).valueOrNull;
  if (feed == null) return const [];
  return [...feed.because, ...feed.mix, ...feed.discover];
});
