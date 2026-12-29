import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/track.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../utils/byte_formatter.dart';
import '../../../utils/duration_formatter.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../customize/presentation/track_text.dart';
import '../data/audio_quality_source.dart';
import '../domain/audio_quality.dart';
import '../domain/xray.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../../widgets/bar_title.dart';

/// Etiqueta de calidad (1.0): «24-bit / 44,1 kHz», «Opus 133 kbps». Tocarla abre la ficha.
class QualityBadge extends ConsumerWidget {
  const QualityBadge({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quality = ref.watch(trackAudioFactsProvider(trackKey(track))).valueOrNull?.quality;
    if (quality == null) return const SizedBox.shrink();
    final color = quality.hiRes ? KijiColors.cyan : KijiColors.muted;
    return Semantics(
      container: true,
      button: true,
      label: '${tx.fichaCalidad}: ${quality.label}',
      child: InkWell(
        key: const Key('quality-badge'),
        borderRadius: BorderRadius.circular(KijiRadii.pill),
        onTap: () => TrackInfoScreen.open(context, track),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KijiRadii.pill),
            border: Border.all(color: color.withValues(alpha: 0.6)),
          ),
          child: Text(quality.label, style: KijiText.mono(size: 11, color: color)),
        ),
      ),
    );
  }
}

/// Ficha de la pista (1.0): formato, bitrate, frecuencia, fuente y Rayos X. Todo se calcula en el dispositivo.
class TrackInfoScreen extends ConsumerWidget {
  const TrackInfoScreen({super.key, required this.track});

  final Track track;

  static Future<void> open(BuildContext context, Track track) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TrackInfoScreen(track: track)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facts = ref.watch(trackAudioFactsProvider(trackKey(track)));
    return Scaffold(
      appBar: AppBar(title: BarTitle(tx.fichaDeLaPista)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          TrackTitleText(track, maxLines: 2, style: KijiText.title(size: 20)),
          const SizedBox(height: 2),
          TrackArtistText(track, maxLines: 1, style: TextStyle(color: KijiColors.muted)),
          const SizedBox(height: 16),
          switch (facts) {
            AsyncData(:final value) => _Facts(facts: value, track: track),
            AsyncError() => Text(tx.rayosXNoSePudo, style: TextStyle(color: KijiColors.muted)),
            _ => const Center(
              child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
            ),
          },
          // Rayos X solo con un archivo propio (del dispositivo o descargado); por streaming no se muestra.
          if (facts.value case final value? when value.origin != TrackAudioOrigin.youtube && value.path != null) ...[
            const SizedBox(height: 20),
            Text(tx.rayosX, style: KijiText.section()),
            const SizedBox(height: 4),
            Text(tx.rayosXNota, style: TextStyle(color: KijiColors.muted, fontSize: 13)),
            const SizedBox(height: 12),
            _XRayPanel(facts: value),
          ],
          const SizedBox(height: 20),
          Text(tx.fichaCalculadoAqui, style: TextStyle(color: KijiColors.muted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.facts, required this.track});

  final TrackAudioFacts facts;
  final Track track;

  @override
  Widget build(BuildContext context) {
    final q = facts.quality;
    final duration = q?.durationMs ?? (track.durationMs > 0 ? track.durationMs : null);
    final rows = <(String, String)>[
      (
        tx.fichaFuente,
        switch (facts.origin) {
          TrackAudioOrigin.local => tx.fichaFuenteLocal,
          TrackAudioOrigin.download => tx.fichaFuenteDescarga,
          TrackAudioOrigin.youtube => tx.fichaFuenteYoutube,
        },
      ),
      if (q != null) ...[
        (tx.fichaCalidad, q.label),
        (tx.formato, q.codec),
        if (q.kbps != null) (tx.fichaBitrate, '${q.kbps} kbps'), // l10n-ignore
        if (q.sampleRate != null) (tx.fichaFrecuencia, AudioQuality.formatKhz(q.sampleRate!)),
        if (q.bitDepth != null && q.lossless) (tx.fichaBits, '${q.bitDepth} bits'), // l10n-ignore
        if (q.channels != null && q.channels! > 0)
          (
            tx.fichaCanales,
            switch (q.channels!) {
              1 => tx.canalMono,
              2 => tx.canalEstereo,
              final n => tx.nCanales(n),
            },
          ),
      ],
      if (duration != null) (tx.duracion, formatDuration(Duration(milliseconds: duration))),
      if (facts.sizeBytes != null) (tx.fichaTamano, formatBytes(facts.sizeBytes!)),
      if (facts.origin == TrackAudioOrigin.local && facts.path != null) (tx.fichaUbicacion, facts.path!),
    ];
    return Glass(
      blur: false,
      radius: KijiRadii.tile,
      child: Column(
        children: [
          for (final (label, value) in rows)
            // Una fila propia y no un ListTile: su «trailing» cortaba los valores de dos renglones.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(label, style: TextStyle(color: KijiColors.muted, fontSize: 13)),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    // Nunca más de la mitad: con una ruta larga, la etiqueta quedaba de una letra por renglón.
                    constraints: BoxConstraints(maxWidth: (MediaQuery.sizeOf(context).width / 2).clamp(120.0, 260.0)),
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: KijiText.mono(size: 12, color: KijiColors.text),
                    ),
                  ),
                ],
              ),
            ),
          if (q == null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(tx.fichaSinDatos, style: TextStyle(color: KijiColors.muted)),
            ),
        ],
      ),
    );
  }
}

class _XRayPanel extends StatefulWidget {
  const _XRayPanel({required this.facts});

  final TrackAudioFacts facts;

  @override
  State<_XRayPanel> createState() => _XRayPanelState();
}

class _XRayPanelState extends State<_XRayPanel> {
  bool _running = false;
  bool _failed = false;
  XRay? _xray;
  ui.Image? _image;

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final path = widget.facts.path;
    if (path == null) return;
    setState(() {
      _running = true;
      _failed = false;
    });
    try {
      final xray = await xrayOf(path);
      if (!mounted) return;
      if (xray == null) {
        setState(() => _failed = true);
        return;
      }
      final image = await _toImage(xray);
      if (!mounted) {
        image.dispose();
        return;
      }
      setState(() {
        _xray = xray;
        _image?.dispose();
        _image = image;
      });
    } catch (error) {
      debugPrint('=== RAYOS X: no se pudo analizar (${error.runtimeType}) ===');
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  /// La intensidad pasa por los colores del estilo: fondo → violeta → cian → texto.
  Future<ui.Image> _toImage(XRay xray) {
    final stops = [KijiColors.surface, KijiColors.violet, KijiColors.cyan, KijiColors.text];
    final palette = List<Color>.generate(256, (v) {
      final t = v / 255 * (stops.length - 1);
      final i = t.floor().clamp(0, stops.length - 2);
      return Color.lerp(stops[i], stops[i + 1], t - i)!;
    });
    final rgba = Uint8List(xray.pixels.length * 4);
    for (var i = 0; i < xray.pixels.length; i++) {
      final c = palette[xray.pixels[i]];
      rgba[i * 4] = (c.r * 255).round();
      rgba[i * 4 + 1] = (c.g * 255).round();
      rgba[i * 4 + 2] = (c.b * 255).round();
      rgba[i * 4 + 3] = 255;
    }
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(rgba, xray.columns, xray.rows, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }

  @override
  Widget build(BuildContext context) {
    final facts = widget.facts;
    if (facts.path == null) return Text(tx.rayosXSinArchivo, style: TextStyle(color: KijiColors.muted));
    final xray = _xray;
    final image = _image;
    if (xray == null || image == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: _running
            ? Row(
                children: [
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(tx.rayosXAnalizando, style: TextStyle(color: KijiColors.muted)),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FilledButton.icon(
                    key: const Key('xray-run'),
                    onPressed: _run,
                    icon: const Icon(Icons.graphic_eq_rounded),
                    label: Text(tx.verRayosX),
                  ),
                  if (_failed) ...[
                    const SizedBox(height: 8),
                    Text(tx.rayosXNoSePudo, style: TextStyle(color: KijiColors.muted)),
                  ],
                ],
              ),
      );
    }
    final cutoff = AudioQuality.formatKhz(xray.cutoffHz.round());
    final verdict = xrayVerdict(xray, lossless: facts.quality?.lossless ?? false);
    final text = switch (verdict) {
      XRayVerdict.genuine => tx.rayosXGenuino,
      XRayVerdict.likelyLossySource => tx.rayosXFalso(cutoff),
      XRayVerdict.lossyFile => tx.rayosXConPerdida(cutoff),
      XRayVerdict.unsure => tx.rayosXDudoso(cutoff),
    };
    final color = switch (verdict) {
      XRayVerdict.genuine => KijiColors.cyan,
      XRayVerdict.likelyLossySource => KijiColors.like,
      _ => KijiColors.text,
    };
    return Column(
      key: const Key('xray-result'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(KijiRadii.tile),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: CustomPaint(
              foregroundPainter: _AxisPainter(nyquist: xray.nyquist, cutoff: xray.cutoffHz),
              child: RawImage(image: image, fit: BoxFit.fill),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(tx.rayosXLlegaHasta(cutoff), style: KijiText.mono(size: 12, color: KijiColors.muted)),
        const SizedBox(height: 4),
        Text(
          text,
          key: Key('xray-verdict-${verdict.name}'),
          style: TextStyle(color: color, fontSize: 15),
        ),
        const SizedBox(height: 4),
        Text(tx.rayosXEstimacion, style: TextStyle(color: KijiColors.muted, fontSize: 12)),
      ],
    );
  }
}

/// Marcas de frecuencia (cada 4 kHz) y la línea del corte.
class _AxisPainter extends CustomPainter {
  _AxisPainter({required this.nyquist, required this.cutoff});

  final double nyquist;
  final double cutoff;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double hz) => size.height * (1 - hz / nyquist);
    final line = Paint()
      ..color = KijiColors.text.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    for (var khz = 4; khz * 1000 < nyquist; khz += 4) {
      final at = y(khz * 1000.0);
      canvas.drawLine(Offset(0, at), Offset(size.width, at), line);
      final label = TextPainter(
        text: TextSpan(
          text: '$khz kHz', // l10n-ignore
          style: KijiText.mono(size: 10, color: KijiColors.text),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(6, at - label.height - 1));
    }
    final cut = y(cutoff);
    canvas.drawLine(
      Offset(0, cut),
      Offset(size.width, cut),
      Paint()
        ..color = KijiColors.like
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_AxisPainter old) => old.nyquist != nyquist || old.cutoff != cutoff;
}
