import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/appearance_provider.dart';
import '../../../providers/playback_provider.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/album_cover.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../recommendations/data/home_feed_provider.dart';
import '../data/wheel_pool.dart';
import '../domain/shuffle_wheel.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// La ruleta «Aleatorio» de Inicio (1.0): un arco de 12 portadas sobre un anillo que asoma por
/// arriba, un punto blanco fijo que marca la ganadora y un solo botón redondo de vidrio. Al
/// tocarlo gira rápido y frena suave (~3 s), deja una canción al azar bajo el punto y la pone a
/// sonar. Con «reducir movimiento», un fundido simple en vez del giro.
class ShuffleWheelCard extends ConsumerStatefulWidget {
  const ShuffleWheelCard({super.key, this.random, this.large = false});

  /// Para las pruebas (giro repetible).
  final Random? random;

  /// En la PC, más grande.
  final bool large;

  static const spinDuration = Duration(milliseconds: 3000);

  @override
  ConsumerState<ShuffleWheelCard> createState() => _ShuffleWheelCardState();
}

class _ShuffleWheelCardState extends ConsumerState<ShuffleWheelCard> with SingleTickerProviderStateMixin {
  late final Random _random = widget.random ?? Random();
  late final AnimationController _spin = AnimationController(vsync: this, duration: ShuffleWheelCard.spinDuration);
  late Animation<double> _turns = const AlwaysStoppedAnimation(0);

  WheelSpin? _ring;
  int? _winner;
  String? _lastWinnerId;
  double _lastTickTurns = 0;
  bool _spinning = false;

  @override
  void initState() {
    super.initState();
    _spin.addListener(_tick);
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  /// Vibración leve cada vez que una portada pasa por el punto.
  void _tick() {
    final count = _ring?.items.length ?? 0;
    if (count == 0) return;
    final now = _turns.value;
    if (ShuffleWheelLogic.ticksBetween(_lastTickTurns, now, count) > 0) {
      _lastTickTurns = now;
      unawaited(HapticFeedback.selectionClick());
    }
  }

  /// Anillo de reposo (antes del primer giro): portadas al azar, sin ganadora.
  WheelSpin? _idleRing(List<WheelItem> pool) {
    final current = _ring;
    if (current != null) return current;
    if (pool.isEmpty) return null;
    return _ring = ShuffleWheelLogic.spin(pool, random: _random);
  }

  Future<void> _go() async {
    if (_spinning) return;
    final online = await ref.read(homeOnlineCheckProvider)();
    if (!mounted) return;
    final pool = ShuffleWheelLogic.pool(
      library: ref.read(wheelLibraryProvider),
      youtube: ref.read(wheelYouTubeProvider),
      online: online,
    );
    final spin = ShuffleWheelLogic.spin(pool, lastWinnerId: _lastWinnerId, random: _random);
    if (spin == null) return;
    final calm = ref.read(reduceMotionSettingProvider) || MediaQuery.disableAnimationsOf(context);
    final from = _turns.value % 1.0;
    final to = ShuffleWheelLogic.targetTurns(from: from, index: spin.winnerIndex, count: spin.items.length);
    setState(() {
      _spinning = true;
      _winner = null;
      _ring = spin;
      _lastTickTurns = from;
      _turns = calm
          ? AlwaysStoppedAnimation(to)
          // Rápido al principio y frena suave hasta quedar quieta.
          : Tween<double>(begin: from, end: to).animate(CurvedAnimation(parent: _spin, curve: Curves.easeOutQuart));
    });
    debugPrint(
      '=== RULETA: gira (${spin.items.length} portadas, ${pool.length} posibles, ${online ? 'con' : 'sin'} red) ===',
    );
    if (!calm) await _spin.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _spinning = false;
      _winner = spin.winnerIndex;
      _lastWinnerId = spin.winner.track.id;
    });
    unawaited(ref.read(playbackProvider.notifier).playTrack(spin.winner.track));
  }

  @override
  Widget build(BuildContext context) {
    final pool = ShuffleWheelLogic.pool(
      library: ref.watch(wheelLibraryProvider),
      youtube: ref.watch(wheelYouTubeProvider),
      online: true,
    );
    final ring = _idleRing(pool);
    final calm = reduceMotion(context, ref);
    final winner = _winner == null ? null : ring?.items[_winner!];
    return Glass(
      key: const Key('shuffle-wheel'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.shuffle_rounded, size: 18, color: KijiColors.cyan),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  KijiText.sectionText(tx.aleatorio),
                  style: KijiText.section(size: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (ring == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                tx.ruletaSinCanciones,
                textAlign: TextAlign.center,
                style: TextStyle(color: KijiColors.muted),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, box) {
                final cover = widget.large ? 76.0 : 58.0;
                final radius = min(box.maxWidth * 0.40, widget.large ? 230.0 : 170.0);
                return Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    AnimatedSwitcher(
                      // Con «reducir movimiento»: el anillo nuevo aparece con un fundido.
                      duration: Duration(milliseconds: calm ? 280 : 0),
                      child: _Ring(
                        key: ValueKey(calm ? ring : 0),
                        ring: ring,
                        turns: _turns,
                        winner: _winner,
                        cover: cover,
                        radius: radius,
                        width: box.maxWidth,
                        calm: calm,
                      ),
                    ),
                    // El único botón, dentro del arco.
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: GlassIconButton(
                        key: const Key('shuffle-wheel-spin'),
                        icon: Icons.shuffle_rounded,
                        tooltip: tx.girarLaRuleta,
                        size: widget.large ? 68 : 60,
                        onPressed: _spinning ? null : _go,
                      ),
                    ),
                  ],
                );
              },
            ),
          const SizedBox(height: 4),
          // «<Canción> · de tu biblioteca» o «· nueva en YouTube».
          AnimatedOpacity(
            opacity: winner == null ? 0 : 1,
            duration: const Duration(milliseconds: 250),
            child: Text(
              winner == null
                  ? ' '
                  : '${winner.track.title} · ${winner.source == WheelSource.library ? tx.deTuBiblioteca : tx.nuevaEnYoutube}',
              key: const Key('shuffle-wheel-result'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KijiText.mono(size: 12, color: KijiColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// El anillo: solo se ve la mitad de arriba, como una rueda que asoma. El punto blanco fijo
/// arriba marca la ganadora.
class _Ring extends StatelessWidget {
  const _Ring({
    super.key,
    required this.ring,
    required this.turns,
    required this.winner,
    required this.cover,
    required this.radius,
    required this.width,
    required this.calm,
  });

  final WheelSpin ring;
  final Animation<double> turns;
  final int? winner;
  final double cover;
  final double radius;
  final double width;
  final bool calm;

  @override
  Widget build(BuildContext context) {
    final count = ring.items.length;
    // El centro del anillo queda abajo: se ve la mitad de arriba (y un poco de los costados).
    final top = cover * 0.75 + 14;
    final height = top + radius * 0.82;
    final center = Offset(width / 2, top + radius);
    return SizedBox(
      height: height,
      width: width,
      // Las portadas de abajo se desvanecen: la rueda «asoma».
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.white, Colors.transparent],
          stops: [0, 0.62, 1],
        ).createShader(rect),
        child: ClipRect(
          child: AnimatedBuilder(
            animation: turns,
            builder: (context, _) => Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < count; i++) _slot(i, count, center),
                // El punto blanco fijo.
                Positioned(
                  top: 2,
                  left: width / 2 - 5,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 4)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _slot(int i, int count, Offset center) {
    // Ángulo en vueltas, en sentido horario desde arriba.
    final angle = (i / count + turns.value) * 2 * pi;
    final x = center.dx + radius * sin(angle);
    final y = center.dy - radius * cos(angle);
    final isWinner = winner == i;
    final dimmed = winner != null && !isWinner;
    final size = cover;
    return Positioned(
      left: x - size / 2,
      top: y - size / 2,
      child: AnimatedScale(
        scale: isWinner ? 1.18 : 1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: dimmed ? 0.35 : 1,
          duration: const Duration(milliseconds: 260),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isWinner ? Colors.white : Colors.transparent, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: TrackArtwork(track: ring.items[i].track, size: size - 4, radius: 10, showDownloadState: false),
            ),
          ),
        ),
      ),
    );
  }
}
