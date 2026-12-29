import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/kiji_tokens.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../../widgets/side_scroller.dart';
import '../../customize/presentation/customize_sheets.dart' show PlaylistCover;
import '../../playlists/domain/playlist.dart';
import '../../playlists/presentation/playlist_screens.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// El rojo de YouTube, para reconocer sus playlists de un vistazo.
const _youtubeRed = Color(0xFFFF3B4E);

/// Título de una sección de la Biblioteca; con [onOpen], lleva a la lista completa («›»).
class LibraryHeading extends StatelessWidget {
  const LibraryHeading(this.title, {super.key, this.count, this.youtube = false, this.onOpen, this.actions = const []});

  final String title;
  final int? count;
  final bool youtube;
  final VoidCallback? onOpen;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Text.rich(
      TextSpan(
        text: title,
        children: [
          if (count != null)
            TextSpan(
              text: '  ($count)',
              style: TextStyle(color: KijiColors.muted, fontWeight: FontWeight.w400),
            ),
        ],
      ),
      style: KijiText.title(size: 18),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            if (youtube) ...[
              const Icon(Icons.smart_display_rounded, color: _youtubeRed, size: 24),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Semantics(
                header: true,
                container: true,
                button: onOpen != null,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onOpen,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Flexible(child: text),
                        if (onOpen != null) Icon(Icons.chevron_right_rounded, color: KijiColors.text),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// Un acceso de la Biblioteca: Me gusta, Momentos, Descargas…
typedef LibraryShortcut = ({String id, IconData icon, String label, VoidCallback onTap});

/// Los accesos, en cuadros iguales que llenan el ancho; si no entran (letra grande), se deslizan.
class LibraryShortcuts extends StatelessWidget {
  const LibraryShortcuts({super.key, required this.shortcuts});

  final List<LibraryShortcut> shortcuts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final gap = c.maxWidth < 400 ? 8.0 : 10.0;
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final double fit = (c.maxWidth - 32 - gap * (shortcuts.length - 1)) / shortcuts.length;
      final width = math.min<double>(150, math.max<double>(fit, 56 * math.max<double>(1, scale)));
      return SideScroller(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final (i, s) in shortcuts.indexed)
                Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : gap),
                  child: SizedBox(
                    width: width,
                    height: 50 + 18 * scale,
                    child: Semantics(
                      container: true,
                      button: true,
                      child: Glass(
                        radius: KijiLook.cover(20),
                        blur: false,
                        child: InkWell(
                          key: Key('library-shortcut-${s.id}'),
                          onTap: s.onTap,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(s.icon, color: KijiColors.text, size: 25),
                              const SizedBox(height: 4),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(s.label, style: TextStyle(fontSize: 12, color: KijiColors.text)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Las tarjetas grandes de «Tus playlists», con sus puntos de página (y flechas, si hay lugar).
class PlaylistCarousel extends StatefulWidget {
  const PlaylistCarousel({super.key, required this.playlists, required this.downloaded});

  final List<Playlist> playlists;
  final bool Function(Playlist playlist) downloaded;

  @override
  State<PlaylistCarousel> createState() => _PlaylistCarouselState();
}

class _PlaylistCarouselState extends State<PlaylistCarousel> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(double by) {
    final to = (_controller.offset + by).clamp(0.0, _controller.position.maxScrollExtent);
    if (KijiEffects.still(context)) return _controller.jumpTo(to);
    _controller.animateTo(to, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const gap = 12.0;
      final low = MediaQuery.sizeOf(context).height < 500;
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final width = low ? 138.0 : 168.0;
      final height = (low ? 158.0 : 214.0) + 44 * math.max(0, scale - 1);
      final content = widget.playlists.length * (width + gap) - gap + 32;
      final pages = (content / c.maxWidth).ceil();
      return Column(
        children: [
          SizedBox(
            height: height,
            child: SideScroller(
              child: ListView.separated(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: widget.playlists.length,
                separatorBuilder: (_, _) => const SizedBox(width: gap),
                itemBuilder: (context, i) => _CarouselCard(
                  playlist: widget.playlists[i],
                  downloaded: widget.downloaded(widget.playlists[i]),
                  width: width,
                  height: height,
                ),
              ),
            ),
          ),
          if (pages > 1)
            ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                final at = _controller.hasClients && _controller.position.hasContentDimensions
                    ? _controller.offset / math.max(1, _controller.position.maxScrollExtent)
                    : 0.0;
                final page = (at * (pages - 1)).round().clamp(0, pages - 1);
                final wide = c.maxWidth >= 700;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (wide)
                      IconButton(
                        key: const Key('carousel-back'),
                        tooltip: tx.moverALaIzquierda,
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: page == 0 ? null : () => _go(-c.maxWidth * 0.8),
                      ),
                    for (var i = 0; i < pages; i++)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == page ? KijiColors.cyan : KijiColors.muted.withValues(alpha: 0.45),
                          ),
                          child: SizedBox.square(dimension: i == page ? 8 : 6),
                        ),
                      ),
                    if (wide)
                      IconButton(
                        key: const Key('carousel-next'),
                        tooltip: tx.moverALaDerecha,
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: page == pages - 1 ? null : () => _go(c.maxWidth * 0.8),
                      ),
                  ],
                );
              },
            ),
        ],
      );
    },
  );
}

class _CarouselCard extends ConsumerWidget {
  const _CarouselCard({required this.playlist, required this.downloaded, required this.width, required this.height});

  final Playlist playlist;
  final bool downloaded;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radius = BorderRadius.circular(KijiLook.cover(18));
    // El texto va siempre sobre un velo oscuro: blanco en todos los estilos.
    const white = Color(0xFFFFFFFF);
    return Semantics(
      container: true,
      button: true,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                child: OverflowBox(
                  maxWidth: height,
                  maxHeight: height,
                  minWidth: height,
                  minHeight: height,
                  child: PlaylistCover(playlist: playlist, size: height, radius: 0),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x14000000), Color(0x00000000), Color(0xB3000000), Color(0xE6000000)],
                    stops: [0, 0.35, 0.72, 1],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playlist.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: KijiText.title(size: 16).copyWith(color: white, height: 1.15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tx.nCanciones(playlist.tracks.length),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFFE2E4EE), fontSize: 13),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Row(
                  children: [
                    if (playlist.pinned) _Badge(Icons.push_pin_rounded, white, tx.fijada),
                    if (downloaded) _Badge(Icons.download_done_rounded, white, tx.descargada),
                    if (playlist.yt != null)
                      _Badge(Icons.smart_display_rounded, _youtubeRed, tx.youtubeMusicNombre),
                  ],
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: Key('carousel-${playlist.id}'),
                  borderRadius: radius,
                  onTap: () => PlaylistScreen.open(context, playlist.id),
                  onLongPress: () => openPlaylistMenu(context, ref, playlist),
                  onSecondaryTap: () => openPlaylistMenu(context, ref, playlist),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, this.color, this.label);

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(left: 5),
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(color: const Color(0xB3101018), borderRadius: BorderRadius.circular(KijiLook.cover(9))),
    child: Icon(icon, size: 18, color: color, semanticLabel: label),
  );
}

/// Un estante: portadas paradas (algunas giradas, en perspectiva) sobre su repisa y, debajo, cómo se llama cada una.
class PlaylistShelf extends ConsumerWidget {
  const PlaylistShelf({super.key, required this.id, required this.playlists, this.turn = 0});

  final String id;
  final List<Playlist> playlists;

  /// Desde dónde empieza el ritmo de las giradas, para que los estantes no salgan iguales.
  final int turn;

  /// Cuánto gira cada una (radianes).
  static const _angles = [0.0, 0.0, 0.5, 0.62, 0.0, -0.5];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final low = MediaQuery.sizeOf(context).height < 500;
    final size = low ? 96.0 : 118.0;
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    const plank = 9.0;
    const gap = 10.0;
    return SizedBox(
      height: size + 8 + plank + 8 + 18 * scale,
      child: Stack(
        children: [
          Positioned(left: 10, right: 10, top: size + 8, height: plank, child: const _Plank()),
          SideScroller(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: playlists.length,
              separatorBuilder: (_, _) => const SizedBox(width: gap),
              itemBuilder: (context, i) {
                final playlist = playlists[i];
                final angle = _angles[(i + turn) % _angles.length];
                // Alturas apenas distintas, como discos en una repisa de verdad.
                final side = size * const [0.95, 1.0, 1.0, 0.92][(i + turn) % 4];
                final slot = math.max(72.0, side * math.cos(angle));
                return Semantics(
                  container: true,
                  button: true,
                  child: Tooltip(
                    message: playlist.name,
                    child: InkWell(
                      key: Key('shelf-$id-${playlist.id}'),
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => PlaylistScreen.open(context, playlist.id),
                      onLongPress: () => openPlaylistMenu(context, ref, playlist),
                      onSecondaryTap: () => openPlaylistMenu(context, ref, playlist),
                      child: SizedBox(
                        width: slot,
                        child: Column(
                          children: [
                            SizedBox(
                              height: size + 8,
                              child: OverflowBox(
                                alignment: Alignment.bottomCenter,
                                minWidth: 0,
                                minHeight: 0,
                                maxWidth: side,
                                maxHeight: side,
                                child: Transform(
                                  alignment: Alignment.bottomCenter,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, 0.0016)
                                    ..rotateY(angle),
                                  child: ExcludeSemantics(
                                    child: PlaylistCover(
                                      playlist: playlist,
                                      size: side,
                                      radius: KijiLook.cover(10),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: plank + 6),
                            Text(
                              playlist.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, height: 1.2, color: KijiColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// La repisa: metal con brillo en los estilos de vidrio; una tabla lisa en los demás.
class _Plank extends StatelessWidget {
  const _Plank();

  @override
  Widget build(BuildContext context) {
    Color mix(double t) => Color.lerp(KijiColors.surface, KijiColors.text, t)!;
    final shiny = KijiLook.nocturne;
    final light = KijiColors.palette.isLight;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(shiny ? 3 : KijiLook.cover(3)),
        color: shiny ? null : mix(light ? 0.28 : 0.24),
        gradient: shiny
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [mix(light ? 0.18 : 0.62), mix(light ? 0.34 : 0.34), mix(light ? 0.22 : 0.16)],
                stops: const [0, 0.35, 1],
              )
            : null,
        boxShadow: [
          BoxShadow(color: Color(light ? 0x26000000 : 0x73000000), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
    );
  }
}
