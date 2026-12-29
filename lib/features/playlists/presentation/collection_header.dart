import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../theme/kiji_tokens.dart';
import '../../../utils/cover_image.dart';
import '../../../widgets/fit_text.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../../widgets/nocturne/glow.dart';
import '../../../widgets/nocturne/micro_motion.dart';
import '../data/playlist_looks.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Alto de la barra fija de arriba (sin el borde seguro).
const collectionBarHeight = 60.0;

/// La capa sobre la imagen, detrás del texto de la tarjeta: con ella, el texto y el gris secundario se leen a 4,5:1
/// aunque la imagen sea blanca (o negra, en los estilos claros). La vigila `test/playlist_header_test.dart`.
double collectionScrim(KijiPalette palette) => palette.isLight ? 0.9 : 0.86;

/// Una imagen difuminada para una cabecera. Se difumina una sola vez, en una copia chica: con el filtro en vivo, cada
/// cuadro al bajar volvía a difuminarla. [sigma] 0 = nítida.
class HeaderBackdrop extends StatefulWidget {
  const HeaderBackdrop({super.key, required this.image, required this.sigma, required this.tint});

  final ImageProvider? image;
  final double sigma;

  /// Mientras llega la imagen, si no hay o si no carga.
  final Color tint;

  @override
  State<HeaderBackdrop> createState() => _HeaderBackdropState();
}

class _HeaderBackdropState extends State<HeaderBackdrop> {
  ImageStream? _stream;
  late final _listener = ImageStreamListener(
    _onImage,
    onError: (error, _) {
      debugPrint('=== CABECERA: la imagen no cargó (${error.runtimeType}) ===');
    },
  );
  ImageInfo? _source;
  ui.Image? _blurred;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(HeaderBackdrop old) {
    super.didUpdateWidget(old);
    if (old.image != widget.image) _resolve();
    if (old.sigma != widget.sigma) _compose();
  }

  void _resolve() {
    final image = widget.image;
    if (image == null) {
      _stream?.removeListener(_listener);
      _stream = null;
      _source?.dispose();
      _source = null;
      _drop();
      return;
    }
    final side = widget.sigma > 0 ? 480 : 1080;
    final next = CoverImage(image, side: side).resolve(createLocalImageConfiguration(context));
    if (next.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = next..addListener(_listener);
  }

  void _onImage(ImageInfo info, bool sync) {
    _source?.dispose();
    _source = info;
    _compose();
    if (!sync && mounted) setState(() {});
  }

  void _drop() {
    _blurred?.dispose();
    _blurred = null;
  }

  void _compose() {
    _drop();
    final source = _source?.image;
    if (source == null || widget.sigma <= 0) return;
    final scale = math.min(1.0, 360 / math.max(source.width, source.height));
    final size = Size((source.width * scale).ceilToDouble(), (source.height * scale).ceilToDouble());
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      source,
      Offset.zero & Size(source.width.toDouble(), source.height.toDouble()),
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..imageFilter = ui.ImageFilter.blur(sigmaX: widget.sigma, sigmaY: widget.sigma, tileMode: TileMode.clamp),
    );
    final picture = recorder.endRecording();
    _blurred = picture.toImageSync(size.width.toInt(), size.height.toInt());
    picture.dispose();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _source?.dispose();
    _drop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.sigma > 0 ? _blurred : _source?.image;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(widget.tint, KijiColors.background, 0.25)!,
            Color.lerp(widget.tint, KijiColors.background, 0.75)!,
          ],
        ),
      ),
      child: image == null
          ? const SizedBox.expand()
          : RawImage(image: image, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
    );
  }
}

/// El botón grande de reproducir: un círculo del acento, con resplandor en los estilos de vidrio.
class BigPlayButton extends StatelessWidget {
  const BigPlayButton({super.key, required this.playing, required this.onPressed, this.size = 76});

  final bool playing;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final color = enabled ? KijiColors.cyan : KijiColors.surfaceHigh;
    final label = playing ? tx.pausar : tx.reproducir;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: PressScale(
          enabled: enabled,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: enabled && KijiLook.nocturne
                  ? [BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: size * 0.36)]
                  : null,
            ),
            child: Material(
              color: color,
              shape: CircleBorder(side: enabled ? BorderSide.none : BorderSide(color: KijiColors.glassBorder)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: size,
                  child: PopSwitcher(
                    child: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      key: ValueKey(playing),
                      size: size * 0.58,
                      color: enabled ? KijiColors.onAccent : KijiColors.muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Descargar toda la lista, con el estado como indicador: cuántas hay (12/165), un anillo mientras bajan y un check
/// cuando están todas.
class DownloadAllButton extends StatelessWidget {
  const DownloadAllButton({super.key, required this.done, required this.total, required this.onPressed, this.progress});

  final int done;
  final int total;
  final VoidCallback onPressed;

  /// Mientras se descarga la lista (0 a 1); null = no se está descargando.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final complete = total > 0 && done >= total;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            GlassIconButton(
              icon: complete ? Icons.download_done_rounded : Icons.download_rounded,
              tooltip: complete ? tx.descargadasDeTotal(done, total) : tx.descargarTodaLaPlaylist,
              active: complete,
              onPressed: onPressed,
            ),
            if (progress != null)
              IgnorePointer(
                child: SizedBox.square(
                  dimension: 48,
                  child: CircularProgressIndicator(value: progress, strokeWidth: 2.5, color: KijiColors.cyan),
                ),
              ),
          ],
        ),
        if (done > 0 || progress != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              '$done/$total',
              key: const Key('download-count'),
              // Completa, el botón ya lo dice.
              semanticsLabel: complete ? '' : tx.descargadasDeTotal(done, total),
              style: KijiText.mono(size: 10, color: complete ? KijiColors.cyan : KijiColors.muted),
            ),
          ),
      ],
    );
  }
}

/// La cabecera grande de una lista de canciones (1.0): la imagen arriba y, sobre ella, la tarjeta de vidrio con el
/// título, los datos y los botones. El play sobresale de la esquina.
class CollectionHeader extends StatelessWidget {
  const CollectionHeader({
    super.key,
    required this.look,
    required this.image,
    required this.tint,
    required this.cover,
    required this.kicker,
    required this.title,
    required this.info,
    this.description,
    this.footer,
    required this.playing,
    required this.onPlay,
    required this.onShuffle,
    this.download,
  });

  final PlaylistLook look;
  final ImageProvider? image;
  final Color tint;

  /// La portada nítida, al tamaño que se le pida.
  final Widget Function(double size) cover;
  final String kicker;
  final String title;
  final String info;
  final String? description;
  final Widget? footer;
  final bool playing;
  final VoidCallback? onPlay;
  final VoidCallback? onShuffle;
  final Widget? download;

  static const _play = 76.0;

  /// Alto de la imagen (sin lo que tapa la tarjeta).
  static double imageHeight(PlaylistLook look, double width, Size screen, double top, {double textScale = 1}) {
    final bar = top + collectionBarHeight;
    // En horizontal (o una ventana baja), lo justo: la lista tiene que verse.
    if (screen.height < 520) return bar + 4;
    if (look.image == HeaderImage.none) return bar + 26;
    if (!look.large) return bar + 40;
    // Ancha (PC) o con la letra del sistema grande: menos imagen y más canciones.
    final share = width >= 720 || textScale > 1.3 ? 0.27 : 0.4;
    return math.max(bar + 40, math.min((width * 0.62).clamp(230.0, 360.0), screen.height * share));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final sides = MediaQuery.paddingOf(context);
      final top = sides.top;
      final wide = box.maxWidth >= 720;
      final height = imageHeight(
        look,
        box.maxWidth,
        MediaQuery.sizeOf(context),
        top,
        textScale: MediaQuery.textScalerOf(context).scale(1),
      );
      final low = MediaQuery.sizeOf(context).height < 520;
      final background = KijiColors.background;
      // La portada nítida, cuando la imagen de atrás no la muestra bien: difuminada en una pantalla ancha, o compacta.
      final showCover = look.image != HeaderImage.none && (wide || !look.large);
      return Stack(
        children: [
          if (look.image != HeaderImage.none)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: height + 90,
              child: ExcludeSemantics(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Se desvanece de verdad (no hacia un color): detrás puede haber un fondo propio.
                    ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (rect) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.white, Colors.white, Colors.transparent],
                        stops: [0, 0.55, 0.98],
                      ).createShader(rect),
                      child: HeaderBackdrop(image: image, sigma: look.blur ? 4 + 26 * look.blurAmount : 0, tint: tint),
                    ),
                    // Arriba, para que se vean los botones; abajo, se funde con la pantalla.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            background.withValues(alpha: 0.5),
                            background.withValues(alpha: 0.12),
                            background.withValues(alpha: 0.12),
                            background.withValues(alpha: 0),
                          ],
                          stops: const [0, 0.35, 0.55, 1],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            // En horizontal, la imagen llega al borde pero la tarjeta deja libre la cámara.
            padding: EdgeInsets.fromLTRB(16 + sides.left, height - (low ? 0 : _play / 2), 16 + sides.right, 14),
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(top: low ? 0 : _play / 2),
                  child: GlowPanel(
                    radius: 24,
                    strength: 0.55,
                    fill: background.withValues(alpha: collectionScrim(KijiColors.palette)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showCover) ...[
                            cover(
                              !wide
                                  ? 72
                                  : low
                                  ? 92
                                  : 140,
                            ),
                            const SizedBox(width: 16),
                          ],
                          Expanded(child: _text(context, low: low)),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!low) Positioned(top: 0, right: 18, child: _playButton(_play)),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _playButton(double size) =>
      BigPlayButton(key: const Key('collection-play'), playing: playing, onPressed: onPlay, size: size);

  /// [low]: en horizontal el play va en la fila de los botones (arriba taparía los de la barra).
  Widget _text(BuildContext context, {required bool low}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        // El lugar del play.
        padding: EdgeInsets.only(right: low ? 0 : _play + 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KijiLook.cover(7)),
            border: Border.all(color: KijiColors.cyan.withValues(alpha: 0.45)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.music_note_rounded, size: 13, color: KijiColors.cyan),
                  const SizedBox(width: 6),
                  Text(kicker, maxLines: 1, style: KijiText.mono(size: 11, color: KijiColors.cyan)),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Semantics(
        header: true,
        child: FitText(
          title,
          key: const Key('collection-title'),
          style: KijiText.title(size: 28),
          minFontSize: 18,
          maxLines: 2,
        ),
      ),
      if (description != null) ...[
        const SizedBox(height: 6),
        Text(
          description!,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: KijiColors.text),
        ),
      ],
      const SizedBox(height: 6),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                info,
                key: const Key('collection-info'),
                style: TextStyle(color: KijiColors.muted, height: 1.35),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (low) ...[_playButton(52), const SizedBox(width: 10)],
          GlassIconButton(
            key: const Key('collection-shuffle'),
            icon: Icons.shuffle_rounded,
            tooltip: tx.aleatorio,
            onPressed: onShuffle,
          ),
          if (download != null) ...[const SizedBox(width: 10), download!],
        ],
      ),
      ?footer,
    ],
  );
}

/// La barra fija de arriba: volver, … y compartir. Al bajar aparece la portada, el título y el play, y la lista se queda
/// con el resto de la pantalla.
class CollectionBar extends StatelessWidget {
  const CollectionBar({
    super.key,
    required this.collapse,
    required this.cover,
    required this.title,
    required this.playing,
    required this.onPlay,
    required this.onMore,
    this.onShare,
  });

  /// 0 = la cabecera entera se ve; 1 = ya se fue.
  final ValueListenable<double> collapse;
  final Widget cover;
  final String title;
  final bool playing;
  final VoidCallback? onPlay;
  final VoidCallback? onMore;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final still = KijiEffects.still(context);
    return ValueListenableBuilder<double>(
      valueListenable: collapse,
      builder: (context, value, _) {
        final t = still ? (value < 0.5 ? 0.0 : 1.0) : value;
        final shown = t > 0.5;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: KijiColors.background.withValues(alpha: 0.96 * t),
            border: Border(
              bottom: BorderSide(color: KijiColors.glassBorder.withValues(alpha: KijiColors.glassBorder.a * t)),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: collectionBarHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    if (Navigator.of(context).canPop())
                      GlassIconButton(
                        key: const Key('collection-back'),
                        icon: Icons.arrow_back_ios_new_rounded,
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                        size: 44,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      // Escondida no se toca ni se lee: el título ya está en la tarjeta.
                      child: t == 0
                          ? const SizedBox.shrink()
                          : ExcludeSemantics(
                              excluding: !shown,
                              child: Opacity(
                                opacity: t,
                                child: Transform.translate(
                                  offset: Offset(0, 10 * (1 - t)),
                                  child: Row(
                                    children: [
                                      cover,
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: KijiText.title(size: 17),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 8),
                    if (shown)
                      BigPlayButton(key: const Key('bar-play'), playing: playing, onPressed: onPlay, size: 44)
                    else if (onShare != null)
                      GlassIconButton(
                        key: const Key('collection-share'),
                        icon: Icons.share_outlined,
                        tooltip: tx.compartir,
                        size: 44,
                        onPressed: onShare,
                      ),
                    if (onMore != null) ...[
                      const SizedBox(width: 8),
                      GlassIconButton(
                        key: const Key('collection-more'),
                        icon: Icons.more_horiz_rounded,
                        tooltip: tx.masOpciones,
                        size: 44,
                        onPressed: onMore,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
