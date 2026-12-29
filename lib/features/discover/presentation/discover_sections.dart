import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../../providers/appearance_provider.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/bar_title.dart';
import '../../../widgets/centered_message.dart';
import '../../../widgets/nocturne/glow.dart';
import '../../../widgets/nocturne/kiji_sheet.dart';
import '../../../widgets/top_notice.dart';
import '../../recommendations/data/home_feed_provider.dart';
import '../../recommendations/presentation/home_sections.dart';
import '../../yt_music/data/ytm_browse_parser.dart';
import '../data/surprise.dart';
import '../domain/discover.dart';
import '../domain/surprise_filters.dart';
import 'dice.dart';
import 'genre_art.dart';
import 'surprise_filters_sheet.dart';

/// El título de una parte de Buscar, con «Ver todo» a la derecha.
class DiscoverTitle extends StatelessWidget {
  const DiscoverTitle(this.title, {super.key, this.onMore, this.moreKey});

  final String title;
  final VoidCallback? onMore;
  final Key? moreKey;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(KijiText.sectionText(title), style: KijiText.section(size: 18), maxLines: 2),
          ),
        ),
        if (onMore != null)
          TextButton.icon(
            key: moreKey,
            onPressed: onMore,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.chevron_right_rounded, size: 18),
            label: Text(tx.verTodo),
          ),
      ],
    ),
  );
}

/// La tarjeta grande «Sorpréndeme»: el dado, el botón y los atajos.
class SurpriseCard extends ConsumerStatefulWidget {
  const SurpriseCard({super.key});

  @override
  ConsumerState<SurpriseCard> createState() => _SurpriseCardState();
}

class _SurpriseCardState extends ConsumerState<SurpriseCard> with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  Future<void> _play(SurpriseFilters chosen) async {
    if (ref.read(surpriseProvider)) return;
    unawaited(HapticFeedback.lightImpact());
    if (!reduceMotion(context, ref)) unawaited(_spin.forward(from: 0));
    final result = await ref.read(surpriseProvider.notifier).play(chosen);
    if (mounted && result?.notice != null) showTopNotice(context, message: result!.notice!);
  }

  /// Los atajos: cada uno abre sus opciones; «Al azar» elige una.
  Future<void> _choose(String title, List<(String, SurpriseFilters)> options) async {
    if (options.isEmpty) return _play(const SurpriseFilters());
    final chosen = await showKijiSheet<SurpriseFilters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: KijiText.title()),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  key: const Key('surprise-random'),
                  avatar: Icon(Icons.casino_rounded, size: 18, color: KijiColors.cyan),
                  label: Text(tx.alAzar),
                  onPressed: () =>
                      Navigator.of(context).pop(options[ref.read(surpriseRandomProvider).nextInt(options.length)].$2),
                ),
                for (final (label, request) in options)
                  ActionChip(
                    key: Key('surprise-option-$label'),
                    label: Text(label),
                    onPressed: () => Navigator.of(context).pop(request),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) await _play(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(surpriseProvider);
    final moods = ref.watch(moodsProvider).valueOrNull ?? const <YtMood>[];
    List<(String, SurpriseFilters)> of(Iterable<YtMood> list) => [
      for (final m in list) (m.title, SurpriseFilters.of(m)),
    ];
    final shortcuts = <(String, IconData, String, VoidCallback)>[
      (
        'genre',
        Icons.library_music_rounded,
        tx.sorprendemeGenero,
        () => _choose(tx.sorprendemeGenero, of(featuredFirst(moods.where((m) => m.isGenre).toList()))),
      ),
      (
        'decade',
        Icons.history_rounded,
        tx.sorprendemeDecada,
        () => _choose(tx.sorprendemeDecada, [
          for (final d in decades)
            (tx.anosDecada(d), SurpriseFilters(decade: d)),
        ]),
      ),
      (
        'mood',
        Icons.mood_rounded,
        tx.sorprendemeAnimo,
        () => _choose(tx.sorprendemeAnimo, of(moods.where((m) => !m.isGenre))),
      ),
      (
        'place',
        Icons.public_rounded,
        tx.sorprendemePais,
        () => _choose(tx.sorprendemePais, [
          for (final p in musicPlaceCodes) (musicPlaceLabel(p), SurpriseFilters(place: p)),
        ]),
      ),
      (
        'unheard',
        Icons.new_releases_rounded,
        tx.sorprendemeNunca,
        () => unawaited(_play(const SurpriseFilters(unheard: true))),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlowPanel(key: const Key('surprise-card'), radius: 24, strength: 0.7, child: _card(context, busy)),
          const SizedBox(height: 10),
          const Align(alignment: AlignmentDirectional.centerStart, child: SurpriseFiltersButton()),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                for (final (key, icon, label, onTap) in shortcuts)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ActionChip(
                      key: Key('surprise-$key'),
                      shape: const StadiumBorder(),
                      avatar: Icon(icon, size: 18, color: KijiColors.cyan),
                      label: Text(label),
                      onPressed: busy ? null : onTap,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, bool busy) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final background = KijiColors.background;
    final vivid = !KijiLook.flat;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          // La izquierda, donde va el texto, casi del color de la pantalla.
          colors: [
            Color.lerp(background, KijiColors.violet, vivid ? 0.16 : 0.03)!,
            Color.lerp(background, KijiColors.violet, vivid ? 0.3 : 0.06)!,
            Color.lerp(background, Color.lerp(KijiColors.violet, KijiColors.cyan, 0.35), vivid ? 0.72 : 0.2)!,
          ],
          stops: const [0, 0.5, 1],
        ),
      ),
      child: CustomPaint(
        painter: _RibbonPainter(KijiColors.cyan, KijiColors.violet, vivid ? 1 : 0.35),
        child: LayoutBuilder(
          builder: (context, box) {
            // Con letra grande en un teléfono angosto, el dado cede lugar al texto.
            final dice = (box.maxWidth * 0.36).clamp(0.0, 230.0);
            final showDice = box.maxWidth / scale >= 270;
            return Stack(
              children: [
                if (showDice)
                  PositionedDirectional(
                    end: box.maxWidth > 700 ? 40 : 4,
                    top: 0,
                    bottom: 0,
                    width: dice,
                    child: SurpriseDice(spin: _spin, color: KijiColors.cyan),
                  ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(18, 18, showDice ? dice + 6 : 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome_rounded, size: 14, color: KijiColors.cyan),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              tx.sorprendemePregunta,
                              style: KijiText.mono(size: 11.5, color: KijiColors.text),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Semantics(
                          header: true,
                          child: Text(tx.sorprendeme, maxLines: 1, style: KijiText.title(size: 30)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(tx.sorprendemeDetalle, style: TextStyle(color: KijiColors.text, fontSize: 13.5)),
                      const SizedBox(height: 14),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: FilledButton.icon(
                          key: const Key('surprise-play'),
                          style: FilledButton.styleFrom(
                            backgroundColor: KijiColors.cyan,
                            foregroundColor: KijiColors.onAccent,
                            shape: const StadiumBorder(),
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            textStyle: KijiText.title(size: 16),
                          ),
                          onPressed: busy ? () {} : () => _play(const SurpriseFilters()),
                          iconAlignment: IconAlignment.end,
                          icon: busy
                              ? SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2.4, color: KijiColors.onAccent),
                                )
                              : const Icon(Icons.arrow_forward_rounded, size: 20),
                          label: Text(tx.sorprendemeBoton),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Las cintas de luz del fondo de la tarjeta.
class _RibbonPainter extends CustomPainter {
  const _RibbonPainter(this.a, this.b, this.alpha);

  final Color a;
  final Color b;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    for (final (i, y) in [0.98, 0.88, 0.8].indexed) {
      final path = Path()
        ..moveTo(w * 0.3, h * 1.05)
        ..cubicTo(w * 0.55, h * (y - 0.35), w * 0.72, h * (y + 0.2), w * 1.02, h * (y - 0.42));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10.0 - i * 4
          ..shader = LinearGradient(
            colors: [
              b.withValues(alpha: 0),
              Color.lerp(b, a, 0.5)!.withValues(alpha: 0.35 * alpha),
              a.withValues(alpha: 0.6 * alpha),
            ],
          ).createShader(Offset.zero & size),
      );
    }
  }

  @override
  bool shouldRepaint(_RibbonPainter old) => old.a != a || old.b != b || old.alpha != alpha;
}

/// «Accesos rápidos por ánimo»: seis círculos.
class MoodShortcuts extends ConsumerWidget {
  const MoodShortcuts({super.key, required this.onSearch});

  /// Si YouTube Music no tiene ese ánimo (o no llegó), se busca por su nombre.
  final ValueChanged<String> onSearch;

  static const _look = <KijiMood, (IconData, Color, Color)>{
    KijiMood.happy: (Icons.sentiment_very_satisfied_rounded, Color(0xFFFFC23D), Color(0xFFB55E00)),
    KijiMood.calm: (Icons.spa_rounded, Color(0xFF7CC8FF), Color(0xFF235C93)),
    KijiMood.energetic: (Icons.local_fire_department_rounded, Color(0xFFFF6B6B), Color(0xFF9E1737)),
    KijiMood.melancholic: (Icons.nights_stay_rounded, Color(0xFF8F8BFF), Color(0xFF352A9E)),
    KijiMood.focused: (Icons.menu_book_rounded, Color(0xFF56DC9A), Color(0xFF0B6B45)),
    KijiMood.romantic: (Icons.favorite_rounded, Color(0xFFFF7AC4), Color(0xFF8A2A8E)),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moods = ref.watch(moodsProvider).valueOrNull ?? const <YtMood>[];
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DiscoverTitle(tx.accesosPorAnimo, moreKey: const Key('moods-more'), onMore: () => GenresScreen.open(context)),
          LayoutBuilder(
            builder: (context, box) {
              // Los seis a lo ancho si entran; si no, se desplazan.
              final each = math.max(box.maxWidth / KijiMood.values.length, 58.0 + 40 * (scale - 1)).clamp(0.0, 132.0);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final mood in KijiMood.values)
                      SizedBox(
                        width: each,
                        child: _MoodButton(
                          key: Key('mood-${mood.name}'),
                          label: mood.label,
                          look: _look[mood]!,
                          onTap: () {
                            final real = mood.among(moods);
                            real == null ? onSearch(mood.label) : MoodScreen.open(context, real);
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MoodButton extends StatelessWidget {
  const _MoodButton({super.key, required this.label, required this.look, required this.onTap});

  final String label;
  final (IconData, Color, Color) look;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, light, dark) = look;
    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(center: const Alignment(-0.3, -0.5), radius: 1.1, colors: [light, dark]),
                  border: Border.all(color: Color.lerp(light, Colors.white, 0.35)!, width: 1.4),
                  boxShadow: KijiLook.nocturne
                      ? [BoxShadow(color: light.withValues(alpha: 0.35), blurRadius: 14)]
                      : null,
                ),
                child: SizedBox.square(dimension: 52, child: Icon(icon, size: 28, color: Colors.white)),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1, style: const TextStyle(fontSize: 12.5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Una tarjeta de género o ánimo con su dibujo.
class GenreCard extends StatelessWidget {
  const GenreCard({super.key, required this.mood});

  final YtMood mood;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: mood.title,
    excludeSemantics: true,
    onTap: () => MoodScreen.open(context, mood),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(KijiLook.cover(16)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          GenreArt(sceneFor(mood.title)),
          PositionedDirectional(
            start: 14,
            end: 50,
            bottom: 12,
            child: Text(
              mood.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: KijiText.title(size: 17, color: Colors.white),
            ),
          ),
          PositionedDirectional(
            end: 10,
            bottom: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.35),
                border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
              ),
              child: const SizedBox.square(
                dimension: 30,
                child: Icon(Icons.arrow_forward_rounded, size: 17, color: Colors.white),
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: () => MoodScreen.open(context, mood)),
          ),
        ],
      ),
    ),
  );
}

/// Cuántas columnas de tarjetas entran.
SliverGridDelegate genreGrid(BuildContext context) => SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 270,
  mainAxisExtent: 104 + 34 * (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0.0, 2.0),
  mainAxisSpacing: 10,
  crossAxisSpacing: 10,
);

/// «Explora por género»: los más conocidos, y «Ver todo».
class GenreSection extends ConsumerWidget {
  const GenreSection({super.key});

  static const shown = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moods = ref.watch(moodsProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DiscoverTitle(
            tx.exploraPorGenero,
            moreKey: const Key('genres-more'),
            onMore: (moods.valueOrNull?.isEmpty ?? true) ? null : () => GenresScreen.open(context),
          ),
          moods.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (_, _) => Text(tx.sinConexionLosGenerosAparecenCuando, style: TextStyle(color: KijiColors.muted)),
            data: (list) {
              final genres = featuredFirst(list.where((m) => m.isGenre).toList()).take(shown).toList();
              if (genres.isEmpty) {
                return Text(tx.sinConexionLosGenerosAparecenCuando, style: TextStyle(color: KijiColors.muted));
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: genreGrid(context),
                itemCount: genres.length,
                itemBuilder: (_, i) => GenreCard(key: Key('genre-${genres[i].title}'), mood: genres[i]),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Todos los ánimos y géneros de YouTube Music, con sus dibujos.
class GenresScreen extends ConsumerWidget {
  const GenresScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GenresScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moods = ref.watch(moodsProvider);
    Widget failed() => CenteredMessage(tx.sinConexionLosGenerosAparecenCuando);
    return Scaffold(
      appBar: AppBar(title: BarTitle(tx.animosYGeneros)),
      body: moods.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => failed(),
        data: (list) => list.isEmpty
            ? failed()
            : CustomScrollView(
                slivers: [
                  for (final (title, items) in [
                    (tx.estadosDeAnimo, list.where((m) => !m.isGenre).toList()),
                    (tx.generos, featuredFirst(list.where((m) => m.isGenre).toList())),
                  ])
                    if (items.isNotEmpty) ...[
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        sliver: SliverToBoxAdapter(child: DiscoverTitle(title)),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverGrid.builder(
                          gridDelegate: genreGrid(context),
                          itemCount: items.length,
                          itemBuilder: (_, i) => GenreCard(mood: items[i]),
                        ),
                      ),
                    ],
                  const SliverToBoxAdapter(child: SizedBox(height: 180)),
                ],
              ),
      ),
    );
  }
}
