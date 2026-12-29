import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../utils/json_file.dart';
import '../../customize/data/cover_store.dart';
import '../playlists_provider.dart';

/// De dónde sale la imagen grande de una cabecera.
enum HeaderImage { cover, photo, none }

/// Cómo se ve una playlist en este dispositivo: su cabecera y el orden de su lista.
@immutable
class PlaylistLook {
  const PlaylistLook({
    this.image = HeaderImage.cover,
    this.photo,
    this.large = true,
    this.blur = true,
    this.blurAmount = 0.5,
    this.sort = 'playlist', // l10n-ignore
    this.openedAt,
  });

  final HeaderImage image;

  /// Nombre del archivo en `<datos>/playlist_headers/`.
  final String? photo;
  final bool large;
  final bool blur;

  /// 0 a 1.
  final double blurAmount;
  final String sort;
  /// La última vez que se abrió: para «Recientes» en la Biblioteca.
  final DateTime? openedAt;
  static const sorts = ['playlist', 'recent', 'title', 'artist', 'duration']; // l10n-ignore

  PlaylistLook copyWith({
    HeaderImage? image,
    String? photo,
    bool? large,
    bool? blur,
    double? blurAmount,
    String? sort,
    DateTime? openedAt,
  }) => PlaylistLook(
    image: image ?? this.image,
    photo: photo ?? this.photo,
    large: large ?? this.large,
    blur: blur ?? this.blur,
    blurAmount: blurAmount ?? this.blurAmount,
    sort: sort ?? this.sort,
    openedAt: openedAt ?? this.openedAt,
  );

  Map<String, dynamic> toJson() => {
    'image': image.name,
    if (photo != null) 'photo': photo,
    'large': large,
    'blur': blur,
    'blurAmount': blurAmount,
    'sort': sort,
    if (openedAt != null) 'openedAt': openedAt!.millisecondsSinceEpoch,
  };

  static PlaylistLook fromJson(Object? json) {
    if (json is! Map) return const PlaylistLook();
    const d = PlaylistLook();
    final photo = json['photo'] is String ? json['photo'] as String : null;
    final image = HeaderImage.values.asNameMap()[json['image']] ?? d.image;
    return PlaylistLook(
      image: image == HeaderImage.photo && photo == null ? HeaderImage.cover : image,
      photo: photo,
      large: json['large'] is bool ? json['large'] as bool : d.large,
      blur: json['blur'] is bool ? json['blur'] as bool : d.blur,
      blurAmount: json['blurAmount'] is num ? (json['blurAmount'] as num).toDouble().clamp(0, 1) : d.blurAmount,
      sort: sorts.contains(json['sort']) ? json['sort'] as String : d.sort,
      openedAt: json['openedAt'] is int ? DateTime.fromMillisecondsSinceEpoch(json['openedAt'] as int) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PlaylistLook &&
      other.image == image &&
      other.photo == photo &&
      other.large == large &&
      other.blur == blur &&
      other.blurAmount == blurAmount &&
      other.sort == sort &&
      other.openedAt == openedAt;

  @override
  int get hashCode => Object.hash(image, photo, large, blur, blurAmount, sort, openedAt);
}

/// Las cabeceras personalizadas, por playlist (`<datos>/playlist_looks.json`, las fotos en `playlist_headers/`). Solo en
/// este dispositivo: no van en la copia de seguridad, ni a YouTube Music, ni al otro dispositivo al sincronizar.
class PlaylistLooksNotifier extends Notifier<Map<String, PlaylistLook>> {
  PlaylistLooksNotifier({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationSupportDirectory;

  static const photosFolder = 'playlist_headers';

  final Future<Directory> Function() _directory;
  late final photos = CoverStore(directory: _directory, folderName: photosFolder);
  JsonFile? _file;
  late Future<void> _loaded;

  Future<JsonFile> _jsonFile() async =>
      _file ??= JsonFile(p.join((await _directory()).path, 'playlist_looks.json'), logTag: 'CABECERAS');

  @override
  Map<String, PlaylistLook> build() {
    _loaded = Future.microtask(_load);
    return const {};
  }

  Future<void> _load() async {
    try {
      final json = await (await _jsonFile()).read();
      if (json is! Map) return;
      // Lo cambiado mientras se leía manda.
      state = {
        for (final e in json.entries)
          if (e.key is String) e.key as String: PlaylistLook.fromJson(e.value),
        ...state,
      };
      await _forgetDeleted();
    } catch (error) {
      debugPrint('=== CABECERAS: no se pudieron leer: ${error.runtimeType} ===');
    }
  }

  /// Las de playlists que ya no existen (y sus fotos). Al abrir Kiji, no al borrar: el borrado se puede deshacer.
  Future<void> _forgetDeleted() async {
    if (!state.keys.any((id) => id.startsWith('pl-'))) return;
    await ref.read(playlistsProvider.notifier).loaded;
    final existing = {for (final pl in ref.read(playlistsProvider)) pl.id};
    if (existing.isEmpty) return;
    final gone = [for (final id in state.keys) if (id.startsWith('pl-') && !existing.contains(id)) id];
    if (gone.isEmpty) return;
    for (final id in gone) {
      await photos.delete(state[id]?.photo);
    }
    state = {for (final e in state.entries) if (!gone.contains(e.key)) e.key: e.value};
    await _save();
  }

  PlaylistLook of(String id) => state[id] ?? const PlaylistLook();

  void update(String id, PlaylistLook Function(PlaylistLook) change) {
    state = {...state, id: change(of(id))};
    unawaited(_save());
  }

  /// Se abrió [id]. Espera a que termine la lectura: si no, pisaría lo personalizado.
  Future<void> opened(String id) async {
    await _loaded;
    update(id, (l) => l.copyWith(openedAt: DateTime.now()));
  }

  /// Usa [bytes] como imagen de la cabecera de [id] (y borra la foto anterior).
  Future<void> setPhoto(String id, Uint8List bytes) async {
    final file = await photos.save('cabecera-$id', bytes);
    final old = of(id).photo;
    update(id, (l) => l.copyWith(image: HeaderImage.photo, photo: file));
    await photos.delete(old);
  }

  Future<void> _save() async {
    try {
      await (await _jsonFile()).write({for (final e in state.entries) e.key: e.value.toJson()});
    } catch (error) {
      debugPrint('=== CABECERAS: no se pudieron guardar: ${error.runtimeType} ===');
    }
  }
}

final playlistLooksProvider = NotifierProvider<PlaylistLooksNotifier, Map<String, PlaylistLook>>(
  PlaylistLooksNotifier.new,
);

/// La carpeta de las fotos de cabecera.
final headerPhotosFolderProvider = FutureProvider<Directory>(
  (ref) => ref.read(playlistLooksProvider.notifier).photos.folder(),
);
