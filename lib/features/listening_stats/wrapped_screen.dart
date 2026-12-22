import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../providers/playback_provider.dart';
import '../../theme/kiji_tokens.dart';
import '../../utils/share_image.dart';
import '../../widgets/album_cover.dart';
import '../../widgets/kiji_logo.dart';
import '../../widgets/nocturne/kiji_sheet.dart';
import '../lyrics/presentation/lyrics_share.dart' show renderToPng;
import '../share_cards/now_playing_card.dart' show kijiCardUrl;
import 'listening_stats.dart';
import 'wrapped.dart';
import '../../widgets/bar_title.dart';

/// «Tu resumen» (1.0): lo que escuchaste en la semana, un mes o un año, en tarjetas que se pasan
/// como historias, y un póster para compartir. Todo se calcula en el dispositivo; el póster nunca
/// lleva letras.
class WrappedScreen extends ConsumerStatefulWidget {
  const WrappedScreen({super.key, this.period});

  /// null: la semana.
  final WrappedPeriod? period;

  static Future<void> open(BuildContext context, {WrappedPeriod? period}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => WrappedScreen(period: period)));

  @override
  ConsumerState<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends ConsumerState<WrappedScreen> {
  late WrappedPeriod _period = widget.period ?? WrappedPeriod.week(ref.read(listeningClockProvider)());
  final _pages = PageController();
  final _posterKey = GlobalKey();
  int _page = 0;
  bool _sharing = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _choose(WrappedPeriod period) {
    setState(() {
      _period = period;
      _page = 0;
    });
    if (_pages.hasClients) _pages.jumpToPage(0);
  }

  void _go(int delta, int count) {
    final next = (_page + delta).clamp(0, count - 1);
    if (next == _page) return;
    final calm = MediaQuery.of(context).disableAnimations;
    calm
        ? _pages.jumpToPage(next)
        : _pages.animateToPage(next, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
  }

  Future<void> _share(WrappedStats stats) async {
    setState(() => _sharing = true);
    final file = await renderToPng(_posterKey, 'kiji-resumen');
    if (!mounted) return;
    setState(() => _sharing = false);
    await KijiShare.shareImage(
      context,
      file,
      name: 'kiji-resumen',
      text: tx.resumenTexto(periodLabel(context, _period), stats.minutes),
    );
  }

  Future<void> _history() async {
    final log = ref.read(listeningStatsProvider);
    final periods = wrappedHistory(log, ref.read(listeningClockProvider)());
    final chosen = await showKijiSheet<WrappedPeriod>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
          children: [
            ListTile(title: Text(tx.resumenHistorial, style: KijiText.section())),
            if (periods.isEmpty)
              ListTile(
                title: Text(tx.todaviaNoHayDatos, style: TextStyle(color: KijiColors.muted)),
              )
            else
              for (final p in periods)
                ListTile(
                  key: Key('wrapped-history-${p.kind.name}-${ListeningLog.dayKey(p.from)}'),
                  leading: Icon(
                    p.kind == WrappedKind.year ? Icons.auto_awesome_rounded : Icons.calendar_month_rounded,
                    color: KijiColors.cyan,
                  ),
                  title: Text(periodLabel(context, p)),
                  trailing: Text(
                    tx.minutosCorto(wrappedFor(log, p).minutes),
                    style: KijiText.mono(size: 12, color: KijiColors.muted),
                  ),
                  onTap: () => Navigator.of(context).pop(p),
                ),
          ],
        ),
      ),
    );
    if (chosen != null) _choose(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final log = ref.watch(listeningStatsProvider);
    final now = ref.watch(listeningClockProvider)();
    final stats = wrappedFor(log, _period);
    final label = periodLabel(context, _period);
    final cards = stats.isEmpty
        ? <Widget>[_EmptyCard(label: label)]
        : [
            _MinutesCard(stats: stats, label: label),
            if (stats.topArtists.isNotEmpty) _ArtistsCard(stats: stats),
            if (stats.topTracks.isNotEmpty) _TracksCard(stats: stats, from: label),
            if (stats.peakHour != null) _MomentCard(stats: stats),
            RepaintBoundary(
              key: _posterKey,
              child: WrappedPoster(stats: stats, label: label),
            ),
          ];
    final last = cards.length - 1;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(1, cards.length),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(-1, cards.length),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: BarTitle(tx.tuResumen),
            actions: [
              IconButton(
                key: const Key('wrapped-history'),
                tooltip: tx.resumenHistorial,
                icon: const Icon(Icons.history_rounded),
                onPressed: _history,
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Los tres enteros: si no entran en el ancho, se achican.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        for (final (key, text, period) in [
                          ('week', tx.resumenSemana, WrappedPeriod.week(now)),
                          ('month', tx.resumenMes, WrappedPeriod.month(now.year, now.month)),
                          ('year', tx.resumenAno, WrappedPeriod.year(now.year)),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              key: Key('wrapped-$key'),
                              label: Text(text),
                              selected: _period == period,
                              onSelected: (_) => _choose(period),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Stack(
                    children: [
                      PageView(
                        key: const Key('wrapped-pages'),
                        controller: _pages,
                        onPageChanged: (i) => setState(() => _page = i),
                        children: [
                          for (final card in cards)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Center(child: FittedBox(child: card)),
                            ),
                        ],
                      ),
                      // Flechas para la PC (con el mouse no se desliza).
                      if (_page > 0)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            tooltip: tx.anterior,
                            onPressed: () => _go(-1, cards.length),
                            icon: const Icon(Icons.chevron_left_rounded, size: 36),
                          ),
                        ),
                      if (_page < last)
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            key: const Key('wrapped-next'),
                            tooltip: tx.siguiente,
                            onPressed: () => _go(1, cards.length),
                            icon: const Icon(Icons.chevron_right_rounded, size: 36),
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < cards.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.all(3),
                        width: i == _page ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == _page ? KijiColors.cyan : KijiColors.muted.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(KijiRadii.pill),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(tx.soloEnEsteDispositivo, style: TextStyle(color: KijiColors.muted, fontSize: 12)),
                      ),
                      const SizedBox(width: 12),
                      if (!stats.isEmpty)
                        FilledButton.icon(
                          key: const Key('wrapped-share'),
                          onPressed: _sharing
                              ? null
                              : () async {
                                  if (_page != last) {
                                    _go(last - _page, cards.length);
                                    await Future<void>.delayed(const Duration(milliseconds: 320));
                                  }
                                  if (mounted) await _share(stats);
                                },
                          icon: const Icon(Icons.ios_share_rounded),
                          label: Text(tx.compartirPoster),
                        ),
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

/// «Esta semana», «diciembre de 2026» o «2026».
String periodLabel(BuildContext context, WrappedPeriod period) => switch (period.kind) {
  WrappedKind.week => tx.resumenSemana,
  WrappedKind.month => MaterialLocalizations.of(context).formatMonthYear(period.from),
  WrappedKind.year => '${period.from.year}',
};

/// Las tarjetas son siempre oscuras con el degradado de Kiji (como las de compartir): se ven
/// igual en los tres estilos y el texto blanco tiene contraste alto.
class _StoryCard extends StatelessWidget {
  const _StoryCard({super.key, required this.child, this.colors});

  final Widget child;
  final List<Color>? colors;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 360,
    height: 640,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors ?? const [Color(0xFF2A1F5C), Color(0xFF0B0B14), Color(0xFF0E3440)],
        ),
      ),
      child: Padding(padding: const EdgeInsets.fromLTRB(28, 36, 28, 24), child: child),
    ),
  );
}

const _white = Colors.white;
Color get _soft => Colors.white.withValues(alpha: 0.72);

TextStyle _big(double size) => KijiText.display(size: size).copyWith(color: _white, height: 1.02);

class _Kicker extends StatelessWidget {
  const _Kicker(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: KijiText.mono(size: 12, color: _soft));
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => _StoryCard(
    key: const Key('wrapped-empty'),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.graphic_eq_rounded, size: 72, color: _white),
        const SizedBox(height: 20),
        Text(label, style: _big(30), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text(
          tx.resumenVacio,
          textAlign: TextAlign.center,
          style: TextStyle(color: _soft, fontSize: 16),
        ),
      ],
    ),
  );
}

class _MinutesCard extends StatelessWidget {
  const _MinutesCard({required this.stats, required this.label});
  final WrappedStats stats;
  final String label;
  @override
  Widget build(BuildContext context) => _StoryCard(
    key: const Key('wrapped-minutes'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Kicker(label),
        const Spacer(),
        Text(tx.resumenEscuchaste, style: TextStyle(color: _soft, fontSize: 20)),
        FittedBox(child: Text('${stats.minutes}', style: _big(110))),
        Text(tx.resumenMinutos, style: _big(32)),
        const SizedBox(height: 24),
        Text(
          tx.resumenDiasYArtistas(stats.activeDays, stats.artistCount),
          style: TextStyle(color: _soft, fontSize: 16, height: 1.4),
        ),
        const Spacer(),
      ],
    ),
  );
}

class _ArtistsCard extends StatelessWidget {
  const _ArtistsCard({required this.stats});
  final WrappedStats stats;
  @override
  Widget build(BuildContext context) {
    final (top, seconds) = stats.topArtists.first;
    return _StoryCard(
      key: const Key('wrapped-artists'),
      colors: const [Color(0xFF3B1F5C), Color(0xFF0B0B14), Color(0xFF3A1430)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Kicker(tx.resumenTuArtista),
          const SizedBox(height: 18),
          Text(top, maxLines: 2, overflow: TextOverflow.ellipsis, style: _big(42)),
          const SizedBox(height: 6),
          Text(tx.minutosCorto(seconds ~/ 60), style: KijiText.mono(size: 14, color: _soft)),
          const Spacer(),
          for (final (i, (name, s)) in stats.topArtists.skip(1).take(4).indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 34,
                    child: Text('${i + 2}', style: KijiText.mono(size: 18, color: _soft)),
                  ),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KijiText.title(size: 20).copyWith(color: _white),
                    ),
                  ),
                  Text(tx.minutosCorto(s ~/ 60), style: KijiText.mono(size: 12, color: _soft)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TracksCard extends ConsumerWidget {
  const _TracksCard({required this.stats, required this.from});
  final WrappedStats stats;
  final String from;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = [for (final (t, _) in stats.topTracks) t];
    return _StoryCard(
      key: const Key('wrapped-tracks'),
      colors: const [Color(0xFF0E3440), Color(0xFF0B0B14), Color(0xFF2A1F5C)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Kicker(tx.resumenTusCanciones),
          const SizedBox(height: 20),
          for (final (i, (track, _)) in stats.topTracks.take(5).indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text('${i + 1}', style: KijiText.mono(size: 16, color: _soft)),
                  ),
                  TrackArtwork(track: track, size: 56, radius: 10, showDownloadState: false),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KijiText.title(size: 17).copyWith(color: _white),
                        ),
                        Text(
                          track.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _soft, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const Spacer(),
          FilledButton.icon(
            key: const Key('wrapped-play-top'),
            style: FilledButton.styleFrom(backgroundColor: _white, foregroundColor: Colors.black),
            onPressed: () => ref.read(playbackProvider.notifier).playQueue(tracks, from: tx.resumenTopDe(from)),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(tx.resumenEscucharTop),
          ),
        ],
      ),
    );
  }
}

class _MomentCard extends StatelessWidget {
  const _MomentCard({required this.stats});
  final WrappedStats stats;
  @override
  Widget build(BuildContext context) {
    final part = stats.dayPart!;
    final peak = stats.hours.fold<int>(1, (a, b) => b > a ? b : a);
    final (icon, text) = switch (part) {
      DayPart.lateNight => (Icons.nights_stay_rounded, tx.resumenMadrugada),
      DayPart.morning => (Icons.wb_twilight_rounded, tx.resumenManana),
      DayPart.afternoon => (Icons.wb_sunny_rounded, tx.resumenTarde),
      DayPart.night => (Icons.bedtime_rounded, tx.resumenNoche),
    };
    final best = stats.bestDay;
    return _StoryCard(
      key: const Key('wrapped-moment'),
      colors: const [Color(0xFF1B2A5C), Color(0xFF0B0B14), Color(0xFF14303A)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Kicker(tx.resumenTuMomento),
          const SizedBox(height: 24),
          Icon(icon, size: 64, color: _white),
          const SizedBox(height: 12),
          Text(text, style: _big(34)),
          const SizedBox(height: 8),
          Text(
            tx.resumenHoraPico('${stats.peakHour!.toString().padLeft(2, '0')}:00'),
            style: TextStyle(color: _soft, fontSize: 16),
          ),
          const Spacer(),
          // Las 24 horas, como barras.
          SizedBox(
            height: 90,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var h = 0; h < 24; h++)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      height: 4 + 86 * stats.hours[h] / peak,
                      decoration: BoxDecoration(
                        color: h == stats.peakHour ? const Color(0xFF22D3EE) : _white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final h in ['00', '06', '12', '18', '23']) Text(h, style: KijiText.mono(size: 10, color: _soft)),
            ],
          ),
          if (best != null) ...[
            const SizedBox(height: 20),
            Text(
              tx.resumenMejorDia(MaterialLocalizations.of(context).formatMediumDate(best.$1), best.$2 ~/ 60),
              style: TextStyle(color: _soft, fontSize: 14),
            ),
          ],
        ],
      ),
    );
  }
}

/// El póster para compartir: minutos, artista y canciones top. Sin letras, sin datos personales.
class WrappedPoster extends StatelessWidget {
  const WrappedPoster({super.key, required this.stats, required this.label});

  final WrappedStats stats;
  final String label;

  @override
  Widget build(BuildContext context) => _StoryCard(
    key: const Key('wrapped-poster'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Kicker(tx.resumenPosterTitulo(label)),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${stats.minutes}', style: _big(64)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(tx.resumenMinutos, style: TextStyle(color: _soft, fontSize: 18)),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (stats.topArtists.isNotEmpty) ...[
          _Kicker(tx.resumenTuArtista),
          const SizedBox(height: 4),
          Text(stats.topArtists.first.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: _big(30)),
          const SizedBox(height: 18),
        ],
        if (stats.topTracks.isNotEmpty) ...[
          _Kicker(tx.resumenTusCanciones),
          const SizedBox(height: 8),
          for (final (i, (track, _)) in stats.topTracks.take(3).indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  TrackArtwork(track: track, size: 44, radius: 8, showDownloadState: false),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${i + 1}. ${track.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KijiText.title(size: 15).copyWith(color: _white),
                    ),
                  ),
                ],
              ),
            ),
        ],
        const Spacer(),
        Text(
          tx.resumenDiasYArtistas(stats.activeDays, stats.artistCount),
          style: TextStyle(color: _soft, fontSize: 13),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const KijiLogo(size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(kijiCardUrl, style: KijiText.mono(size: 11, color: _soft)),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
