import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../models/track.dart';
import '../../utils/json_file.dart';
import '../downloads/data/auto_downloads.dart';
import '../settings/data/settings_store.dart';

/// Canciones con "me gusta", por id. Se guardan solo en el teléfono
/// (`<appSupportDir>/favorites.json`). Las playlists las usan como lista
/// automática.
class FavoritesNotifier extends Notifier<Map<String, Track>> {
  JsonFile? _file;
  final _loaded = Completer<void>();

  /// Termina cuando se leyó lo guardado.
  Future<void> get loaded => _loaded.future;

  Future<JsonFile> _jsonFile() async =>
      _file ??= JsonFile(p.join((await getApplicationSupportDirectory()).path, 'favorites.json'), logTag: 'FAVORITAS');

  @override
  Map<String, Track> build() {
    unawaited(Future.microtask(_load));
    return const {};
  }

  Future<void> _load() async {
    try {
      final json = await (await _jsonFile()).read();
      if (json is! List) return;
      state = {
        for (final item in json)
          if (item is Map<String, dynamic>) Track.fromJson(item).id: Track.fromJson(item),
      };
    } catch (error) {
      debugPrint('=== FAVORITAS: no se pudo leer: $error ===');
    } finally {
      if (!_loaded.isCompleted) _loaded.complete();
    }
  }

  void toggle(Track track) {
    final liked = !state.containsKey(track.id);
    state = liked ? {...state, track.id: track} : (Map.of(state)..remove(track.id));
    unawaited(_save());
    // Configuración → "Descargar lo que me gusta" (apagada de fábrica).
    if (liked && ref.read(settingsProvider).downloadLiked) {
      ref.read(autoDownloadsProvider.notifier).enqueue([track]);
    } else if (!liked && ref.exists(autoDownloadsProvider)) {
      // Si todavía esperaba para bajarse, ya no; lo bajado queda.
      ref.read(autoDownloadsProvider.notifier).remove(track.id);
    }
  }

  /// Importar: agrega las que no estaban. Nunca quita ni cambia
  /// nada. Devuelve los ids agregados (para poder deshacerlo).
  List<String> addAll(List<Track> tracks) {
    final added = <String>[];
    final next = {...state};
    for (final track in tracks) {
      if (!next.containsKey(track.id)) {
        next[track.id] = track;
        added.add(track.id);
      }
    }
    if (added.isNotEmpty) {
      state = next;
      unawaited(_save());
    }
    return added;
  }

  /// Deshacer una importación: quita solo estas.
  void removeIds(Iterable<String> ids) {
    final remove = ids.toSet();
    state = {
      for (final e in state.entries)
        if (!remove.contains(e.key)) e.key: e.value,
    };
    unawaited(_save());
  }

  Future<void> _save() async {
    try {
      await (await _jsonFile()).write([for (final t in state.values) t.toJson()]);
    } catch (error) {
      debugPrint('=== FAVORITAS: no se pudo guardar: $error ===');
    }
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, Map<String, Track>>(FavoritesNotifier.new);
