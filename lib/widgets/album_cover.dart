import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../features/customize/data/artwork_cache.dart';
import '../features/customize/data/track_overrides.dart';
import '../features/local_library/data/group_covers.dart';
import '../features/local_library/domain/local_groups.dart' show albumKeyOf, folderKeyOf;
import '../features/system_media/data/cover_art.dart';
import '../models/track.dart';
import '../utils/file_exists_cache.dart';
import '../providers/downloads_provider.dart';
import '../theme/kiji_tokens.dart';
import 'kiji_logo.dart';
import '../features/downloads/presentation/download_status.dart';
import '../features/downloads/data/download_service.dart';

class AlbumCover extends StatelessWidget {
  const AlbumCover({
    super.key,
    required this.color,
    this.size = 48,
    this.borderRadius = 8,
    this.iconSize = 24,
    this.logo = false,
  });

  final Color color;
  final double size;
  final double borderRadius;
  final double iconSize;

  /// El logo de Kiji en lugar de la nota (respaldo de una canción sin portada).
  final bool logo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      // Grafito y Papel: color liso, sin degradado ni sombra.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KijiLook.cover(borderRadius)),
        color: KijiLook.flat ? Color.lerp(color, Colors.black, 0.25) : null,
        gradient: KijiLook.flat
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color,
                  Color.lerp(color, Colors.black, 0.45)!,
                ],
              ),
        boxShadow: KijiLook.flat
            ? null
            : [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: size * 0.16,
                  offset: Offset(0, size * 0.04),
                ),
              ],
      ),
      alignment: Alignment.center,
      child: logo
          ? ExcludeSemantics(child: KijiLogo(size: size * 0.5, opacity: 0.85))
          : Icon(
              Icons.music_note_rounded,
              color: Colors.white70,
              size: iconSize,
            ),
    );
  }
}

/// Carátula de una canción: la foto propia si el usuario eligió
/// una; si no, la imagen real (YouTube, en tamaño grande; guardada
/// en el dispositivo si se importó) y, si no hay o no carga (sin red), el
/// degradado de su color.
class TrackArtwork extends ConsumerWidget {
  const TrackArtwork({
    super.key,
    required this.track,
    this.size = 48,
    this.radius = 8,
    this.showDownloadState = true,
  });

  final Track track;
  final double size;
  final double radius;

  /// En las listas (carátulas chicas) se ve el estado de descarga.
  final bool showDownloadState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final art = _artwork(context, ref);
    final videoId = track.youtubeVideoId;
    if (!showDownloadState || videoId == null || size > 72) return art;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [art, DownloadStateOverlay(videoId: videoId, size: size)],
      ),
    );
  }

  Widget _artwork(BuildContext context, WidgetRef ref) {
    final fallback = AlbumCover(
      color: track.coverColor,
      size: size,
      borderRadius: radius,
      iconSize: size * 0.4,
      logo: true,
    );
    // Se pide (y se decodifica) al tamaño real en pantalla: en el reproductor, en alta resolución.
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final sources = trackImageSources(ref, track, pixels: pixels);
    if (sources.isEmpty) return fallback;
    final image = sources.first;
    // Si la de internet no llega (sin conexión), la guardada en el dispositivo, aunque sea más chica.
    final offline = sources.length > 1 ? sources[1] : null;
    // Se decodifica al alto en pantalla, no a la resolución de la foto (cuadradas o apaisadas: el
    // recorte de "cover" sigue nítido). En una lista, cada carátula ocupa mucha menos memoria.
    return ClipRRect(
      borderRadius: BorderRadius.circular(KijiLook.cover(radius)),
      child: _RetryingImage(
        image: ResizeImage(image, height: pixels, policy: ResizeImagePolicy.fit),
        size: size,
        fallback: offline == null
            ? fallback
            : Image(
                image: ResizeImage(offline, height: pixels, policy: ResizeImagePolicy.fit),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
        loading: image is NetworkImage ? fallback : null,
      ),
    );
  }
}

/// Una carátula que, si no llegó por falta de internet, se vuelve a pedir sola: al volver la conexión
/// aparece sin tener que cambiar de pantalla.
class _RetryingImage extends StatefulWidget {
  const _RetryingImage({required this.image, required this.size, required this.fallback, this.loading});

  final ImageProvider image;
  final double size;

  /// Lo que se ve si no llega.
  final Widget fallback;

  /// Lo que se ve mientras llega (null: nada).
  final Widget? loading;

  @override
  State<_RetryingImage> createState() => _RetryingImageState();
}

class _RetryingImageState extends State<_RetryingImage> {
  /// Cada vez más espaciado; después se deja (se pide de nuevo al volver a mostrarla).
  static const _waits = [10, 20, 40, 60, 120, 300];
  int _tries = 0;
  Timer? _timer;

  @override
  void didUpdateWidget(_RetryingImage old) {
    super.didUpdateWidget(old);
    if (old.image == widget.image) return;
    _timer?.cancel();
    _timer = null;
    _tries = 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _retryLater(Object error) {
    // Una portada que no existe (404) no se vuelve a pedir: solo la falta de conexión.
    if (error is! SocketException && error is! HttpException && error is! TimeoutException) return;
    if (_timer != null || _tries >= _waits.length) return;
    _timer = Timer(Duration(seconds: _waits[_tries]), () async {
      await widget.image.evict();
      _timer = null;
      if (mounted) setState(() => _tries++);
    });
  }

  @override
  Widget build(BuildContext context) => Image(
    key: ValueKey(_tries),
    image: widget.image,
    width: widget.size,
    height: widget.size,
    fit: BoxFit.cover,
    errorBuilder: (_, error, _) {
      _retryLater(error);
      return widget.fallback;
    },
    frameBuilder: widget.loading == null ? null : (_, child, frame, _) => frame == null ? widget.loading! : child,
  );
}

/// La imagen de la carátula de [track], en este orden: la foto elegida por el
/// usuario, la incluida en el archivo, la descargada junto al audio (sirve sin
/// conexión), la guardada en caché, la de internet y, para YouTube sin miniatura
/// (descargas, importadas, radio), la del video por su id.
/// null si no tiene (se usa el degradado de su color). También la usa el
/// reproductor para sacar el color real del halo. [pixels]: el lado en pantalla
/// (en píxeles reales), para pedir la foto de internet a esa resolución.
ImageProvider? trackImageProvider(WidgetRef ref, Track track, {int pixels = 544}) =>
    trackImageSources(ref, track, pixels: pixels).firstOrNull;

/// Como [trackImageProvider], pero con la de respaldo: la primera es la mejor para ese tamaño y
/// la segunda (si hay) es la guardada en el dispositivo, para cuando la de internet no llega. En
/// grande, una portada guardada chica (descargas y caché de antes de la 0.8.0) no gana a la de
/// internet en alta calidad.
List<ImageProvider> trackImageSources(WidgetRef ref, Track track, {int pixels = 544}) {
  final custom = ref.watch(trackOverridesProvider.select((all) => all[track.id]?.coverFile));
  final covers = ref.watch(coversFolderProvider).valueOrNull;
  if (custom != null && covers != null) return [FileImage(File(p.join(covers.path, custom)))];
  // La portada elegida para su álbum o su carpeta ("Elegir portada"): manda sobre la del archivo.
  if (track.source == TrackSource.local && covers != null) {
    final chosen = ref.watch(groupCoversProvider);
    final group = chosen[albumKeyOf(track)] ?? chosen[folderKeyOf(track)];
    if (group != null) return [FileImage(File(p.join(covers.path, group)))];
  }
  final url = track.thumbnailUrl;
  final network = url != null && url.startsWith('http') ? NetworkImage(thumbnailUrlForPixels(url, pixels)) : null;
  // Una guardada chica sirve en las listas; en grande, solo si no hay otra mejor.
  List<ImageProvider> small(File file) =>
      pixels <= 544 || network == null || fullThumbnailUrl(url!) == url ? [FileImage(file)] : [network, FileImage(file)];

  final cache = ref.watch(artworkFolderProvider).valueOrNull;
  if (track.source == TrackSource.local) {
    // Carátula incluida en el archivo (guardada al escanear o al importar), en su tamaño original.
    if (cache != null) {
      final embedded = File(p.join(cache.path, artworkCacheName(ArtworkCache.fileKey(track.audioUrl))));
      if (fileExistsCache.exists(embedded.path)) return [FileImage(embedded)];
    }
    // Si no trae, la imagen de su carpeta (cover.jpg, folder.jpg…); si no, la generada de Kiji.
    if (url != null && !url.startsWith('http') && fileExistsCache.exists(url)) return [FileImage(File(url))];
  }
  // Remotas: la portada guardada en el dispositivo (Subsonic, Música libre bajada).
  if (track.source == TrackSource.remote && url != null && !url.startsWith('http') && fileExistsCache.exists(url)) {
    return [FileImage(File(url))];
  }
  final videoId = track.youtubeVideoId;
  if (videoId != null) {
    final downloaded = ref.watch(downloadsProvider.select((s) {
      final thumb = s.completed[videoId]?.thumbnailFileName;
      return thumb == null || s.directoryPath == null ? null : p.join(s.directoryPath!, thumb);
    }));
    if (downloaded != null) {
      final file = File(downloaded);
      final hq = downloaded.endsWith(DownloadService.hqThumbnailSuffix) && pixels <= fullCoverPixels;
      return hq ? [FileImage(file)] : small(file);
    }
  }
  if (network == null) return videoId == null ? const [] : [NetworkImage(youtubeThumbnailUrl(videoId))];
  if (cache != null) {
    // Guardada en alta calidad (0.8.0 en adelante) o la vieja, chica.
    final full = File(p.join(cache.path, artworkCacheName(fullThumbnailUrl(url!))));
    if (fileExistsCache.exists(full.path)) return pixels <= fullCoverPixels ? [FileImage(full)] : [network, FileImage(full)];
    final legacy = File(p.join(cache.path, artworkCacheName(url)));
    if (fileExistsCache.exists(legacy.path)) return small(legacy);
  }
  return [network];
}
