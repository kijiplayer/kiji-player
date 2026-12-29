import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../store_flavor.dart';

import '../../models/track.dart';
import '../../providers/downloads_provider.dart';
import '../../providers/playback_provider.dart';
import '../../theme/kiji_tokens.dart';
import '../../widgets/nocturne/glass.dart';
import '../downloads/data/auto_downloads.dart';
import '../playlists/presentation/playlist_screens.dart';
import '../queue/presentation/track_actions.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Canciones elegidas en una lista (selección múltiple). Cada lista decide la clave de cada
/// fila: el id de la canción o, en una playlist, su lugar.
class TrackSelection extends ChangeNotifier {
  final _tracks = <String, Track>{};

  bool get active => _tracks.isNotEmpty;
  int get length => _tracks.length;
  Set<String> get keys => _tracks.keys.toSet();

  /// En el orden en que se eligieron.
  List<Track> get tracks => _tracks.values.toList();

  bool contains(String key) => _tracks.containsKey(key);

  /// La última que se tocó: Shift+clic elige desde ahí.
  String? _anchor;

  void toggle(String key, Track track) {
    if (_tracks.remove(key) == null) _tracks[key] = track;
    _anchor = key;
    notifyListeners();
  }

  /// Shift+clic: elige todas las de [ordered] entre la última que se tocó y [key] (las dos
  /// incluidas). Sin una anterior en la lista, elige solo [key].
  void selectRange(String key, List<MapEntry<String, Track>> ordered) {
    final to = ordered.indexWhere((e) => e.key == key);
    if (to < 0) return;
    final from = _anchor == null ? -1 : ordered.indexWhere((e) => e.key == _anchor);
    if (from < 0) {
      _tracks[key] = ordered[to].value;
    } else {
      for (var i = min(from, to); i <= max(from, to); i++) {
        _tracks[ordered[i].key] = ordered[i].value;
      }
    }
    _anchor = key;
    notifyListeners();
  }

  /// Clic con teclas en la PC (o con teclado): **Ctrl** (⌘ en Mac) + clic marca o desmarca y
  /// **Shift** + clic elige el tramo. Devuelve true si el toque fue para la selección (la fila
  /// no tiene que hacer lo suyo, como reproducir).
  bool tapWithKeys(String key, Track track, List<MapEntry<String, Track>> ordered) {
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed) {
      selectRange(key, ordered);
      return true;
    }
    if (keyboard.isControlPressed || keyboard.isMetaPressed) {
      toggle(key, track);
      return true;
    }
    return false;
  }

  /// "Seleccionar todas" (y, si ya estaban todas, ninguna).
  void toggleAll(Map<String, Track> all) {
    if (all.keys.every(_tracks.containsKey)) {
      _tracks.clear();
    } else {
      _tracks.addAll(all);
    }
    notifyListeners();
  }

  void clear() {
    _anchor = null;
    if (_tracks.isEmpty) return;
    _tracks.clear();
    notifyListeners();
  }
}

/// "Quitar" de cada lista: de la playlist, borrar descargas…
class SelectionRemoveAction {
  const SelectionRemoveAction({required this.label, required this.icon, required this.onRemove});

  final String label;
  final IconData icon;

  /// Recibe las claves elegidas y las canciones; la lista hace lo suyo (con deshacer o con
  /// confirmación).
  final Future<void> Function(Set<String> keys, List<Track> tracks) onRemove;
}

/// Casilla al principio de cada fila mientras se elige.
class SelectionCheck extends StatelessWidget {
  const SelectionCheck({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: KijiMotion.fast,
    width: 26,
    height: 26,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: selected ? KijiColors.accentGradientDiagonal : null,
      border: selected ? null : Border.all(color: KijiColors.muted, width: 1.5),
    ),
    child: selected ? Icon(Icons.check_rounded, size: 18, color: KijiColors.onAccent) : null,
  );
}

/// Barra de la selección múltiple: cuántas, todas, y las acciones (playlist, descargar, cola,
/// quitar). Se muestra arriba de la lista mientras haya alguna elegida.
class SelectionBar extends ConsumerWidget {
  const SelectionBar({super.key, required this.selection, required this.all, this.remove});

  final TrackSelection selection;

  /// Todas las filas visibles, para "Seleccionar todas".
  final Map<String, Track> all;
  final SelectionRemoveAction? remove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SelectionKeys(
      selection: selection,
      all: all,
      child: ListenableBuilder(
        listenable: selection,
        // «Atrás» quita la selección antes de salir de la pantalla.
        builder: (context, bar) => PopScope(
          canPop: !selection.active,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) selection.clear();
          },
          child: bar!,
        ),
        child: ListenableBuilder(
          listenable: selection,
          builder: (context, _) {
            if (!selection.active) return const SizedBox.shrink();
            final tracks = selection.tracks;
            void say(String message) => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));

            Future<void> done(Future<void> Function() action) async {
              await action();
              selection.clear();
            }

            final actions = <_BarAction>[
              _BarAction(Icons.library_add_rounded, tx.seleccionAPlaylist, () async {
                await showAddToPlaylistSheet(context, ref, tracks);
                selection.clear();
              }),
              // Google Play: sin descargas de YouTube.
              if (!isPlayStore)
                _BarAction(Icons.download_rounded, tx.seleccionDescargar, () => downloadSelection(context, ref, selection)),
              _BarAction(
                Icons.playlist_play_rounded,
                tx.seleccionAContinuacion,
                () => done(() async {
                  // Si no sonaba nada, empiezan a sonar ya (igual que con una sola): se avisa eso.
                  final idle = ref.read(playbackProvider).track == null;
                  await ref.read(playbackProvider.notifier).playNextAll(tracks);
                  say(idle ? tx.nEmpiezanASonar(tracks.length) : tx.nSuenanDespues(tracks.length));
                }),
              ),
              _BarAction(
                Icons.playlist_add_rounded,
                tx.seleccionAlFinal,
                () => done(() async {
                  final idle = ref.read(playbackProvider).track == null;
                  await ref.read(playbackProvider.notifier).addAllToQueue(tracks);
                  say(idle ? tx.nEmpiezanASonar(tracks.length) : tx.nAlFinalDeLaCola(tracks.length));
                }),
              ),
              if (remove case final remove?)
                _BarAction(remove.icon, remove.label, () async {
                  await remove.onRemove(selection.keys, tracks);
                  selection.clear();
                }),
              // Con una sola, el resto del menú de siempre (personalizar, compartir…).
              if (tracks.length == 1)
                _BarAction(Icons.more_horiz_rounded, tx.seleccionMas, () async {
                  final track = tracks.single;
                  selection.clear();
                  await showTrackActions(context, ref, track);
                }),
            ];

            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Glass(
                radius: KijiRadii.tile,
                floating: true,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: tx.quitarSeleccion,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: selection.clear,
                          ),
                          Expanded(
                            child: Text(
                              tx.nSeleccionadas(selection.length),
                              style: KijiText.title(size: 17),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            tooltip: tx.seleccionarTodas,
                            icon: Icon(
                              all.keys.every(selection.contains) ? Icons.deselect_rounded : Icons.select_all_rounded,
                            ),
                            onPressed: () => selection.toggleAll(all),
                          ),
                        ],
                      ),
                      // Los botones se reparten el ancho; si no entran ni a 64 px, se desplazan.
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = (constraints.maxWidth / actions.length).clamp(64.0, 96.0);
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [for (final a in actions) _BarButton(action: a, width: width)],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Atajos de la selección en la PC (o con teclado): **Esc** la quita y **Ctrl+A** (⌘A en Mac)
/// elige todas. Solo con la selección activa, en la pantalla de adelante (no en una que quedó
/// debajo de otra o de un diálogo) y sin estar escribiendo en un campo de texto.
class SelectionKeys extends StatefulWidget {
  const SelectionKeys({super.key, required this.selection, required this.all, required this.child});

  final TrackSelection selection;
  final Map<String, Track> all;
  final Widget child;

  @override
  State<SelectionKeys> createState() => _SelectionKeysState();
}

class _SelectionKeysState extends State<SelectionKeys> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted || !widget.selection.active) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true) || _typing()) return false;
    final keyboard = HardwareKeyboard.instance;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.selection.clear();
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyA && (keyboard.isControlPressed || keyboard.isMetaPressed)) {
      // Elige todas (si ya estaban todas, se quedan elegidas: no es un interruptor).
      if (!widget.all.keys.every(widget.selection.contains)) widget.selection.toggleAll(widget.all);
      return true;
    }
    return false;
  }

  static bool _typing() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;
    return focused.widget is EditableText || focused.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Descargar las elegidas: se confirma (cuántas, y cuántas se saltean) y van a la cola de
/// descargas automáticas, que respeta "solo con WiFi" y el espacio.
Future<void> downloadSelection(BuildContext context, WidgetRef ref, TrackSelection selection) async {
  final downloads = ref.read(downloadsProvider);
  final tracks = selection.tracks;
  final toDownload = [
    for (final track in tracks)
      if (track.youtubeVideoId case final id?)
        if (!downloads.completed.containsKey(id)) track,
  ];
  final messenger = ScaffoldMessenger.of(context);
  if (toDownload.isEmpty) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(tx.nadaParaDescargar)));
    selection.clear();
    return;
  }
  final skipped = tracks.length - toDownload.length;
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(tx.descargarNCanciones(toDownload.length)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tx.descargarNCancionesTexto),
          if (skipped > 0) ...[
            const SizedBox(height: 10),
            Text(tx.nSeSaltean(skipped), style: TextStyle(color: KijiColors.muted)),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tx.cancelar)),
        FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(tx.descargar)),
      ],
    ),
  );
  if (ok != true) return;
  ref.read(autoDownloadsProvider.notifier).enqueue(toDownload);
  selection.clear();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tx.nPorBajarse(toDownload.length))));
}

/// Borrar las descargas elegidas (solo el audio guardado en Kiji), con confirmación.
Future<void> deleteSelectedDownloads(BuildContext context, WidgetRef ref, List<Track> tracks) async {
  final completed = ref.read(downloadsProvider).completed;
  final ids = [
    for (final t in tracks)
      if (t.youtubeVideoId case final id? when completed.containsKey(id)) id,
  ];
  if (ids.isEmpty) return;
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(tx.borrarNDescargas(ids.length)),
      content: Text(tx.borrarNDescargasTexto),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tx.cancelar)),
        FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(tx.borrar)),
      ],
    ),
  );
  if (ok != true) return;
  final notifier = ref.read(downloadsProvider.notifier);
  for (final id in ids) {
    await notifier.delete(id);
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tx.nDescargasBorradas(ids.length))));
}

class _BarAction {
  const _BarAction(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final Future<void> Function() onTap;
}

class _BarButton extends StatelessWidget {
  const _BarButton({required this.action, required this.width});

  final _BarAction action;
  final double width;

  /// Tamaño de letra para que la palabra más larga ("continuación") entre entera en [width]:
  /// 12 px si entra; si no, lo justo, y nunca menos de 9.
  double _fontSize(BuildContext context) {
    const base = 12.0;
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final word in action.label.split(' ')) {
      final painter = TextPainter(
        text: TextSpan(
          text: word,
          style: DefaultTextStyle.of(context).style.copyWith(fontSize: base),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    final room = width - 12;
    return widest <= room ? base : (base * room / widest).clamp(9.0, base);
  }

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: action.onTap,
    child: SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          children: [
            Icon(action.icon, size: 26, color: KijiColors.cyan),
            const SizedBox(height: 4),
            Text(
              action.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: _fontSize(context), height: 1.15),
            ),
          ],
        ),
      ),
    ),
  );
}
