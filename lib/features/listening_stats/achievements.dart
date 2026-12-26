import 'dart:math';

import 'package:flutter/material.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../theme/kiji_tokens.dart';
import '../../utils/share_image.dart';
import '../../widgets/kiji_logo.dart';
import '../lyrics/presentation/lyrics_share.dart' show renderToPng;
import '../share_cards/now_playing_card.dart' show kijiCardUrl;
import 'listening_stats.dart';
import '../../widgets/bar_title.dart';

/// Logros de escucha (1.0): horas de música, artistas distintos y días con música, de siempre.
/// Se calculan con el registro del dispositivo; los de racha siguen en Rachas.
enum AchievementKind { hours, artists, days }

@immutable
class ListeningAchievement {
  const ListeningAchievement(this.kind, this.goal, this.value);
  final AchievementKind kind;
  final int goal;
  final int value;
  bool get earned => value >= goal;

  IconData get icon => switch (kind) {
    AchievementKind.hours => Icons.headphones_rounded,
    AchievementKind.artists => Icons.diversity_3_rounded,
    AchievementKind.days => Icons.calendar_month_rounded,
  };

  String get title => switch (kind) {
    AchievementKind.hours => tx.logroHoras(goal),
    AchievementKind.artists => tx.logroArtistas(goal),
    AchievementKind.days => tx.logroDias(goal),
  };
}

const achievementGoals = {
  AchievementKind.hours: [1, 10, 50, 100, 250, 500, 1000],
  AchievementKind.artists: [10, 25, 50, 100, 250],
  AchievementKind.days: [7, 30, 100, 365],
};

/// Todos los logros con su avance (de siempre: el detalle por día y los meses resumidos).
List<ListeningAchievement> listeningAchievements(ListeningLog log) {
  var seconds = 0, days = 0;
  final artists = <String>{};
  for (final day in log.days.values) {
    final s = day.values.fold<int>(0, (a, b) => a + b);
    seconds += s;
    if (s > 0) days++;
    artists.addAll(day.keys.where((a) => a != '?').map((a) => a.toLowerCase()));
  }
  for (final m in log.months.values) {
    seconds += m.seconds;
    days += m.activeDays;
    artists.addAll(m.artists.keys.where((a) => a != '?').map((a) => a.toLowerCase()));
  }
  final values = {
    AchievementKind.hours: seconds ~/ 3600,
    AchievementKind.artists: artists.length,
    AchievementKind.days: days,
  };
  return [
    for (final e in achievementGoals.entries)
      for (final goal in e.value) ListeningAchievement(e.key, goal, values[e.key]!),
  ];
}

/// Las insignias: las ganadas se pueden compartir como póster.
class AchievementsGrid extends StatelessWidget {
  const AchievementsGrid({super.key, required this.achievements});
  final List<ListeningAchievement> achievements;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Columnas de unos 100 px que ocupan todo el ancho (antes quedaba un hueco a la derecha).
      const gap = 8.0;
      final columns = max(2, ((box.maxWidth + gap) / (100 + gap)).floor());
      return _wrap(context, (box.maxWidth - gap * (columns - 1)) / columns);
    },
  );

  Widget _wrap(BuildContext context, double width) => Wrap(
    spacing: 8,
    runSpacing: 12,
    children: [
      for (final a in achievements)
        Semantics(
          container: true,
          button: a.earned,
          label: '${a.title}. ${a.earned ? tx.logroGanado : tx.logroAvance(a.value, a.goal)}',
          onTap: a.earned ? () => AchievementShareScreen.open(context, a) : null,
          excludeSemantics: true,
          child: InkWell(
            key: Key('achievement-${a.kind.name}-${a.goal}'),
            borderRadius: BorderRadius.circular(16),
            onTap: a.earned ? () => AchievementShareScreen.open(context, a) : null,
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: a.earned ? KijiColors.accentGradient : null,
                      color: a.earned ? null : KijiColors.surfaceHigh,
                    ),
                    child: Icon(a.icon, color: a.earned ? KijiColors.onAccent : KijiColors.muted),
                  ),
                  const SizedBox(height: 6),
                  Text(a.title, textAlign: TextAlign.center, style: KijiText.title(size: 13)),
                  Text(
                    a.earned ? tx.logroGanado : tx.logroAvance(a.value, a.goal),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: KijiColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

/// Compartir un logro: el póster a la vista y el botón.
class AchievementShareScreen extends StatefulWidget {
  const AchievementShareScreen({super.key, required this.achievement});
  final ListeningAchievement achievement;

  static Future<void> open(BuildContext context, ListeningAchievement a) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AchievementShareScreen(achievement: a)));

  @override
  State<AchievementShareScreen> createState() => _AchievementShareScreenState();
}

class _AchievementShareScreenState extends State<AchievementShareScreen> {
  final _key = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    setState(() => _sharing = true);
    final file = await renderToPng(_key, 'kiji-logro');
    if (!mounted) return;
    setState(() => _sharing = false);
    await KijiShare.shareImage(
      context,
      file,
      name: 'kiji-logro',
      text: tx.logroCompartirTexto(widget.achievement.title),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: BarTitle(tx.compartirPoster)),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: FittedBox(
                  child: RepaintBoundary(
                    key: _key,
                    child: AchievementPoster(achievement: widget.achievement),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('achievement-share'),
                onPressed: _sharing ? null : _share,
                icon: const Icon(Icons.ios_share_rounded),
                label: Text(tx.compartirImagen),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// El póster de un logro (9:16, siempre oscuro, con el logo de Kiji). Sin datos personales.
class AchievementPoster extends StatelessWidget {
  const AchievementPoster({super.key, required this.achievement});
  final ListeningAchievement achievement;

  @override
  Widget build(BuildContext context) {
    final muted = Colors.white.withValues(alpha: 0.72);
    return SizedBox(
      key: const Key('achievement-poster'),
      width: 360,
      height: 640,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A1F5C), Color(0xFF0B0B14), Color(0xFF0E3440)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 48, 28, 20),
          child: Column(
            children: [
              Text(tx.logroNuevo.toUpperCase(), style: KijiText.mono(size: 12, color: muted)),
              const Spacer(),
              ShaderMask(
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0xFF7C5CFF), Color(0xFF22D3EE)],
                ).createShader(rect),
                child: Icon(achievement.icon, size: 120, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text('${achievement.goal}', style: KijiText.display(size: 96).copyWith(color: Colors.white, height: 1)),
              Text(
                switch (achievement.kind) {
                  AchievementKind.hours => tx.logroHorasDeMusica(achievement.goal),
                  AchievementKind.artists => tx.logroArtistasDistintos,
                  AchievementKind.days => tx.logroDiasConMusica,
                },
                textAlign: TextAlign.center,
                style: KijiText.title(size: 22).copyWith(color: Colors.white),
              ),
              const Spacer(),
              Row(
                children: [
                  const KijiLogo(size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(kijiCardUrl, style: KijiText.mono(size: 11, color: muted)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
