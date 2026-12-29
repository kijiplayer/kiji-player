import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/downloads/presentation/downloads_screen.dart';
import '../../features/equalizer/presentation/sound_screen.dart';
import '../../features/history/listening_history.dart';
import '../../features/listening_stats/constellation.dart';
import '../../features/listening_stats/listening_stats.dart';
import '../../features/listening_stats/wrapped_screen.dart';
import '../../features/dj/dj_kiji.dart';
import '../../features/listening_stats/achievements.dart';
import '../../features/playback_extras/car_mode.dart';
import '../../features/shuffle_wheel/data/wheel_pool.dart';
import '../../features/streaks/streaks.dart';
import '../../features/yt_music/presentation/extractor_health_screen.dart';
import '../../providers/appearance_provider.dart';
import '../../providers/playback_provider.dart';
import '../../features/customize/presentation/track_text.dart';
import '../player/player_screen.dart';
import '../../theme/kiji_tokens.dart';
import '../../widgets/album_cover.dart';
import '../../widgets/nocturne/glass.dart';
import '../../widgets/nocturne/kiji_sheet.dart';
import '../../widgets/nocturne/ornament_loop.dart';

import 'package:kiji_player/l10n/l10n.dart';
import '../../widgets/bar_title.dart';

/// Título de sección de Inicio (1.0): chico y con aire.
class HomeSectionTitle extends StatelessWidget {
  const HomeSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(KijiText.sectionText(text), style: KijiText.section(size: 17)),
  );
}

// ---------------------------------------------------------------------------
// Constelación de artistas
// ---------------------------------------------------------------------------

final constellationProvider = Provider<List<ConstellationStar>>(
  (ref) => constellationFor(ref.watch(listeningHistoryProvider), ref.watch(wheelYouTubeProvider)),
);

/// Círculos con la foto de los artistas que más escuchas (más grandes cuanto más los escuchas)
/// y algunos nuevos parecidos, con borde punteado. Tocar uno abre una ficha con «Reproducir».
class ArtistConstellation extends ConsumerWidget {
  const ArtistConstellation({super.key, this.height = 290});

  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stars = ref.watch(constellationProvider);
    if (stars.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionTitle(tx.constelacionDeArtistas),
        SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, box) {
              final sizes = [for (final star in stars) lerpDouble(52, 96, star.weight)!];
              final positions = constellationLayout(sizes, Size(box.maxWidth, height), [
                for (final (i, star) in stars.indexed) constellationLabelWidth(star.artist, sizes[i]),
              ]);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final (i, center) in positions.indexed) _Star(star: stars[i], center: center, size: sizes[i]),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Lo que ocupa el nombre bajo cada círculo.
const constellationLabel = 18.0;

/// Centros de los círculos de [sizes] dentro de [size], sin pisarse: empiezan en una espiral con el
/// ángulo dorado (el primero, el más escuchado, en el medio) y se apartan hasta que entran todos.
/// Siempre los mismos lugares para los mismos tamaños. [labels] es el ancho de cada nombre: tampoco
/// lo tapa el círculo de al lado (si no caben todos, vuelven menos centros).
List<Offset> constellationLayout(List<double> sizes, Size size, [List<double>? labels]) {
  const golden = 2.399963229728653; // radianes
  final count = sizes.length;
  final center = Offset(size.width / 2, (size.height - constellationLabel) / 2);
  final spread = (size.width / size.height).clamp(1.0, 2.4);
  final points = [
    for (var i = 0; i < count; i++)
      center +
          Offset(cos(i * golden) * spread, sin(i * golden)) *
              (min(size.width, size.height) / 2.6) *
              sqrt(i / max(count, 1)),
  ];
  Offset clampInside(Offset p, double d) =>
      Offset(p.dx.clamp(d / 2, size.width - d / 2), p.dy.clamp(d / 2, size.height - d / 2 - constellationLabel));
  // El nombre de [i] (debajo de su círculo) choca con el círculo o con el nombre de [j]: cuánto
  // correr a [j] para que se lea entero.
  Offset labelPush(int i, int j) {
    if (labels == null) return Offset.zero;
    Rect name(int k) => Rect.fromCenter(
      center: points[k] + Offset(0, sizes[k] / 2 + constellationLabel / 2),
      width: labels[k],
      height: constellationLabel,
    );
    final a = name(i);
    final near = Offset(points[j].dx.clamp(a.left, a.right), points[j].dy.clamp(a.top, a.bottom));
    final away = points[j] - near;
    final gap = sizes[j] / 2 + 2 - away.distance;
    if (gap > 0) return away.distance < 0.01 ? Offset(gap, 0) : away / away.distance * gap;
    final both = a.intersect(name(j));
    if (both.width <= 0 || both.height <= 0) return Offset.zero;
    return both.width < both.height * 2
        ? Offset(points[j].dx >= points[i].dx ? both.width + 1 : -both.width - 1, 0)
        : Offset(0, points[j].dy >= points[i].dy ? both.height + 1 : -both.height - 1);
  }

  for (var round = 0; round < 400; round++) {
    var moved = false;
    for (var i = 0; i < count; i++) {
      for (var j = i + 1; j < count; j++) {
        final need = (sizes[i] + sizes[j]) / 2 + 10 + constellationLabel / 2;
        for (final aside in [labelPush(i, j), -labelPush(j, i)]) {
          if (aside == Offset.zero) continue;
          points[i] -= aside / 2;
          points[j] += aside / 2;
          moved = true;
        }
        var delta = points[j] - points[i];
        var distance = delta.distance;
        if (distance >= need) continue;
        if (distance < 0.01) {
          delta = Offset(cos(j * golden), sin(j * golden));
          distance = 1;
        }
        final push = delta / distance * ((need - distance) / 2);
        points[i] -= push;
        points[j] += push;
        moved = true;
      }
    }
    for (var i = 0; i < count; i++) {
      points[i] = clampInside(points[i], sizes[i]);
    }
    if (!moved) return points;
  }
  // En un ancho chico pueden no caber todos: antes que tapar un nombre, sale el último (el menos
  // escuchado).
  if (labels != null && count > 1) {
    for (var i = 0; i < count; i++) {
      for (var j = 0; j < count; j++) {
        if (i != j && labelPush(i, j).distance > 3) {
          return constellationLayout(sizes.sublist(0, count - 1), size, labels.sublist(0, count - 1));
        }
      }
    }
  }
  return points;
}

/// Lo que ocupa el nombre de un artista bajo un círculo de [size]: nunca más de `size + 24`.
double constellationLabelWidth(String artist, double size) {
  final text = TextPainter(
    text: TextSpan(text: artist, style: KijiText.mono(size: 10)),
    maxLines: 1,
    textDirection: TextDirection.ltr,
  )..layout();
  final width = min(text.width, size + 24);
  text.dispose();
  return width;
}

class _Star extends ConsumerWidget {
  const _Star({required this.star, required this.center, required this.size});

  final ConstellationStar star;
  final Offset center;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned(
      left: center.dx - size / 2 - 12,
      top: center.dy - size / 2,
      child: Semantics(
        container: true,
        button: true,
        label: star.isNew ? '${star.artist} · ${tx.nuevoParaTi}' : star.artist,
        onTap: () => _open(context, ref),
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _open(context, ref),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: size,
                height: size,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: star.isNew ? KijiColors.cyan.withValues(alpha: 0.8) : KijiColors.glassBorder,
                    width: star.isNew ? 1.5 : 1,
                  ),
                ),
                child: ClipOval(
                  child: TrackArtwork(track: star.tracks.first, size: size - 4, radius: size, showDownloadState: false),
                ),
              ),
              SizedBox(
                width: size + 24,
                height: constellationLabel,
                child: Text(
                  star.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: KijiText.mono(size: 10, color: star.isNew ? KijiColors.cyan : KijiColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) => showKijiSheet<void>(
    context: context,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Row(
          children: [
            ClipOval(child: TrackArtwork(track: star.tracks.first, size: 64, radius: 64, showDownloadState: false)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(star.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: KijiText.title(size: 18)),
                  const SizedBox(height: 2),
                  Text(
                    star.isNew ? tx.nuevoParaTi : tx.nCanciones(star.tracks.length),
                    style: KijiText.mono(size: 11, color: KijiColors.muted),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              key: const Key('constellation-play'),
              onPressed: () {
                Navigator.of(sheet).pop();
                ref.read(playbackProvider.notifier).playQueue(star.tracks, from: star.artist);
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(tx.reproducir),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Accesos rápidos
// ---------------------------------------------------------------------------

/// Mosaicos de vidrio: Mezclar, DJ Kiji, Ecualizador, Estadísticas, Modo auto, Descargas y Red (1.0: en dos
/// filas de 4).
class QuickTiles extends ConsumerWidget {
  const QuickTiles({super.key, this.columns = 4});

  final int columns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tiles = [
      (
        Icons.shuffle_on_rounded,
        tx.mezclar,
        () {
          final all = [
            ...{for (final t in ref.read(wheelLibraryProvider)) t.id: t}.values,
          ]..shuffle();
          if (all.isNotEmpty) ref.read(playbackProvider.notifier).playQueue(all, from: tx.mezclar);
        },
      ),
      (Icons.album_rounded, tx.djKiji, () => startDjKiji(context, ref)),
      (Icons.equalizer_rounded, tx.ecualizador, () => SoundScreen.open(context)),
      (Icons.insights_rounded, tx.estadisticas, () => StatsScreen.open(context)),
      (Icons.directions_car_rounded, tx.modoAuto, () => CarModeScreen.open(context)),
      (Icons.download_done_rounded, tx.descargas, () => DownloadsScreen.open(context)),
      // «Red»: cómo está la conexión con YouTube (la Salud del Extractor).
      (Icons.wifi_tethering_rounded, tx.red, () => ExtractorHealthScreen.open(context)),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final width = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (icon, label, onTap) in tiles)
              SizedBox(
                width: width,
                child: Tooltip(
                  message: label,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(KijiRadii.card),
                      onTap: onTap,
                      child: Glass(
                        blur: false,
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                        child: Column(
                          children: [
                            Icon(icon, color: KijiColors.cyan),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(label, maxLines: 1, style: KijiText.mono(size: 10)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Tu semana
// ---------------------------------------------------------------------------

/// Resumen corto: minutos escuchados, artista top y racha. Calculado en el dispositivo.
class YourWeekCard extends ConsumerWidget {
  const YourWeekCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(listeningStatsProvider).summary(ref.watch(listeningClockProvider)());
    final streak = ref.watch(currentStreakProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionTitle(tx.tuSemana),
        // Tocarla abre «Tu resumen» de la semana (1.0).
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(KijiRadii.card),
            onTap: () => WrappedScreen.open(context),
            child: Glass(
              key: const Key('your-week'),
              blur: false,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _Figure(value: '${week.minutes}', label: tx.minutosEscuchados(week.minutes)),
                  _Figure(value: week.topArtist ?? '—', label: tx.artistaTop, small: true),
                  _Figure(value: '$streak', label: tx.diasDeRacha(streak)),
                  Icon(Icons.chevron_right_rounded, color: KijiColors.muted),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label, this.small = false});

  final String value;
  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: KijiText.title(size: small ? 15 : 22),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: KijiText.mono(size: 10, color: KijiColors.muted),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Estadísticas
// ---------------------------------------------------------------------------

/// Estadísticas (1.0): la semana día por día, el mes y los artistas que más escuchas. Todo sale
/// del registro del dispositivo; nada se manda a ningún lado.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StatsScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(listeningStatsProvider);
    final now = ref.watch(listeningClockProvider)();
    final week = log.summary(now);
    final month = log.summary(now, span: 30);
    final peak = max(1, week.perDayMinutes.fold<int>(0, max));
    return Scaffold(
      appBar: AppBar(title: BarTitle(tx.estadisticas)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(tx.soloEnEsteDispositivo, style: TextStyle(color: KijiColors.muted)),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            key: const Key('stats-open-wrapped'),
            onPressed: () => WrappedScreen.open(context),
            icon: const Icon(Icons.auto_awesome_rounded),
            label: Text(tx.tuResumen),
          ),
          const SizedBox(height: 20),
          HomeSectionTitle(tx.tuSemana),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, minutes) in week.perDayMinutes.indexed)
                  Expanded(
                    child: Semantics(
                      label: tx.minutosDelDia(minutes),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: max(3, 90 * minutes / peak),
                              decoration: BoxDecoration(
                                color: i == week.perDayMinutes.length - 1 ? KijiColors.cyan : KijiColors.violet,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('$minutes', style: KijiText.mono(size: 10, color: KijiColors.muted)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(tx.minutosEnSieteDias(week.minutes), style: KijiText.title(size: 16)),
          Text(tx.minutosEnTreintaDias(month.minutes), style: TextStyle(color: KijiColors.muted)),
          const SizedBox(height: 28),
          HomeSectionTitle(tx.logrosDeEscucha),
          AchievementsGrid(achievements: listeningAchievements(log)),
          const SizedBox(height: 28),
          HomeSectionTitle(tx.artistasDelMes),
          if (month.topArtists.isEmpty)
            Text(tx.todaviaNoHayDatos, style: TextStyle(color: KijiColors.muted))
          else
            for (final (i, (artist, minutes)) in month.topArtists.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Text('${i + 1}', style: KijiText.mono(size: 14, color: KijiColors.cyan)),
                title: Text(artist, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Text(tx.nMinutos(minutes), style: KijiText.mono(size: 11)),
              ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sonando (PC)
// ---------------------------------------------------------------------------

/// Lo que suena, para el Inicio ancho de la PC: un vinilo que gira con la portada al centro y
/// barras de ecualizador que se mueven mientras suena. Tocarla abre el reproductor. Sin nada
/// sonando, no ocupa lugar. Con «reducir animaciones», quieto.
class SonandoCard extends ConsumerStatefulWidget {
  const SonandoCard({super.key});

  @override
  ConsumerState<SonandoCard> createState() => _SonandoCardState();
}

class _SonandoCardState extends ConsumerState<SonandoCard> with SingleTickerProviderStateMixin {
  late final OrnamentLoop _spin = OrnamentLoop(vsync: this, period: const Duration(seconds: 6));

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playback = ref.watch(playbackProvider.select((p) => (track: p.track, playing: p.isPlaying)));
    final track = playback.track;
    if (track == null) return const SizedBox.shrink();
    final moving = playback.playing && !reduceMotion(context, ref);
    if (moving && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!moving && _spin.isAnimating) {
      _spin.stop();
    }
    return Semantics(
      container: true,
      button: true,
      label: '${tx.sonando}: ${track.title} · ${track.artist}',
      onTap: () => PlayerScreen.open(context),
      excludeSemantics: true,
      child: Glass(
        key: const Key('sonando-card'),
        blur: false,
        padding: const EdgeInsets.all(16),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => PlayerScreen.open(context),
            child: Row(
              children: [
                RotationTransition(
                  turns: _spin,
                  child: Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [Colors.black.withValues(alpha: 0.85), const Color(0xFF16161C)]),
                      border: Border.all(color: KijiColors.glassBorder),
                    ),
                    alignment: Alignment.center,
                    child: ClipOval(child: TrackArtwork(track: track, size: 42, radius: 42, showDownloadState: false)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tx.sonando.toUpperCase(), style: KijiText.mono(size: 10)),
                      const SizedBox(height: 4),
                      TrackTitleText(
                        track,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KijiText.title(size: 17),
                      ),
                      TrackArtistText(
                        track,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: KijiColors.muted, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      _EqBars(animation: _spin, moving: moving),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EqBars extends AnimatedWidget {
  const _EqBars({required Animation<double> animation, required this.moving}) : super(listenable: animation);

  final bool moving;

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value * 2 * pi * 6;
    return SizedBox(
      height: 18,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 5; i++)
            Container(
              width: 4,
              margin: const EdgeInsets.only(right: 3),
              height: moving ? 5 + 13 * (0.5 + 0.5 * sin(t * (1 + i * 0.37) + i)).abs() : 6.0 + (i % 3) * 3,
              decoration: BoxDecoration(
                color: Color.lerp(KijiColors.violet, KijiColors.cyan, i / 4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}
