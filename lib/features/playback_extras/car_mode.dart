import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../providers/playback_provider.dart';
import '../../widgets/nocturne/loading_ring.dart';
import '../customize/presentation/track_text.dart';
import '../../widgets/global_mini_player.dart' show KijiRoutes;
import '../favorites/favorites.dart';

/// Modo auto (1.0): pantalla negra con botones gigantes (anterior, reproducir y siguiente, me gusta)
/// y el título grande, para usar de un vistazo. Siempre con colores de alto contraste, en los tres
/// estilos. Sin animaciones. Se sale con «Salir» o con el botón de volver.
class CarModeScreen extends ConsumerStatefulWidget {
  const CarModeScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      // Nombre de pantalla propio: el mini-reproductor y la isla no se muestran encima.
      settings: const RouteSettings(name: KijiRoutes.car),
      builder: (_) => const CarModeScreen(),
    ),
  );

  @override
  ConsumerState<CarModeScreen> createState() => _CarModeScreenState();
}

class _CarModeScreenState extends ConsumerState<CarModeScreen> {
  @override
  void initState() {
    super.initState();
    // Pantalla completa: sin barras del sistema que distraigan.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final track = ref.watch(playbackProvider.select((p) => p.track));
    final playing = ref.watch(playbackProvider.select((p) => p.isPlaying));
    final notifier = ref.read(playbackProvider.notifier);
    final liked = track != null && ref.watch(favoritesProvider.select((f) => f.containsKey(track.id)));
    const ink = Colors.white;
    const accent = Color(0xFF22D3EE);
    final wide = MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;

    Widget big(String key, IconData icon, String label, VoidCallback? onTap, {bool main = false}) => Expanded(
      flex: main ? 3 : 2,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Semantics(
          container: true,
          button: true,
          label: label,
          onTap: onTap,
          excludeSemantics: true,
          child: Material(
            key: Key('car-$key'),
            color: main ? accent : const Color(0xFF1C1C22),
            borderRadius: BorderRadius.circular(32),
            child: InkWell(
              borderRadius: BorderRadius.circular(32),
              onTap: onTap == null
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      onTap();
                    },
              child: Center(
                // El ícono, proporcional al botón (más de la mitad del lado corto).
                child: LayoutBuilder(
                  builder: (context, box) {
                    final size = (box.biggest.shortestSide * (main ? 0.62 : 0.55)).clamp(48.0, 220.0);
                    final glyph = Icon(icon, size: size, color: main ? Colors.black : ink);
                    return main ? LoadingRing(size: size, width: 6, color: Colors.black, child: glyph) : glyph;
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final controls = [
      big('previous', Icons.skip_previous_rounded, tx.anterior, track == null ? null : notifier.previousTrack),
      big(
        'play',
        playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
        playing ? tx.pausar : tx.reproducir,
        track == null ? null : notifier.togglePlayPause,
        main: true,
      ),
      big('next', Icons.skip_next_rounded, tx.siguiente, track == null ? null : notifier.nextTrack),
    ];

    return Scaffold(
      key: const Key('car-mode'),
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  TextButton.icon(
                    key: const Key('car-exit'),
                    style: TextButton.styleFrom(foregroundColor: ink, textStyle: const TextStyle(fontSize: 20)),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 32),
                    label: Text(tx.salir),
                  ),
                  const Spacer(),
                  if (track != null)
                    IconButton(
                      key: const Key('car-like'),
                      iconSize: 48,
                      tooltip: liked ? tx.quitarDeMeGusta : tx.meGusta2,
                      onPressed: () => ref.read(favoritesProvider.notifier).toggle(track),
                      icon: Icon(
                        liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: liked ? accent : ink,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              // El título grande, en dos líneas como mucho.
              if (track != null) ...[
                TrackTitleText(
                  track,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: ink, fontSize: 40, fontWeight: FontWeight.w800, height: 1.1),
                ),
                const SizedBox(height: 6),
                TrackArtistText(
                  track,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFFBDBDC7), fontSize: 26),
                ),
              ] else
                Text(tx.nadaSonando, style: const TextStyle(color: ink, fontSize: 32)),
              const SizedBox(height: 12),
              Expanded(
                child: wide ? Row(children: controls) : Column(children: controls),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
