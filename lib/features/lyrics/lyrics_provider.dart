import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/track.dart';
import '../../providers/downloads_provider.dart';
import '../settings/data/settings_store.dart';
import 'data/lyrics_repository.dart';
import 'domain/lyrics.dart';

final lyricsRepositoryProvider = Provider<LyricsRepository>(
  (ref) => LyricsRepository(
    // La letra guardada con la descarga (sin internet), si la canción está descargada.
    offline: (request) async {
      if (!request.id.startsWith('yt-')) return null;
      final text = await ref.read(downloadsRepositoryProvider).lyricsFor(request.id.substring(3));
      return text == null ? null : lyricsFromLrcFile(text);
    },
  ),
);

/// Pedido de letra para [track].
LyricsRequest lyricsRequestFor(Track track) => (
      id: track.id,
      title: track.title,
      artist: track.artist,
      album: track.album,
      durationMs: track.durationMs,
      localPath: track.source == TrackSource.local ? track.audioUrl : null,
    );

/// Letra de una canción. Se pide solo cuando se abre la pantalla de letras o al descargar la
/// canción (con "Bajar la letra con las descargas", que se puede apagar): nada sale del teléfono
/// sin que el usuario lo pida.
final lyricsProvider = FutureProvider.autoDispose.family<Lyrics, LyricsRequest>(
  (ref, request) {
    final settled = Completer<bool>();
    Timer? timer;
    void settle(bool wanted) {
      timer?.cancel();
      if (!settled.isCompleted) settled.complete(wanted);
    }

    ref.onDispose(() => settle(false));
    return ref
        .watch(lyricsRepositoryProvider)
        .get(
          request,
          disabled: ref.watch(settingsProvider.select((s) => s.disabledLyricsSources)),
          order: ref.watch(settingsProvider.select((s) => s.lyricsSourceOrder)),
          // Pasando canciones rápido, solo se busca la de la canción en la que se queda: preguntar por
          // todas hacía que LRCLIB frenara a Kiji (429) y además mandaba títulos que nadie quiso ver.
          stillWanted: () {
            if (!settled.isCompleted) timer = Timer(lyricsSettleDelay, () => settle(true));
            return settled.future;
          },
        );
  },
);

/// Cuánto hay que quedarse en una canción para que se busque su letra en internet.
const lyricsSettleDelay = Duration(milliseconds: 500);

/// Desfase de la letra de una canción, guardado por canción.
final lyricsOffsetProvider = FutureProvider.autoDispose.family<Duration, String>(
  (ref, id) => ref.watch(lyricsRepositoryProvider).offset(id),
);
