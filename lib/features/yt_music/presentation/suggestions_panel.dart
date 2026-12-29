import 'package:flutter/material.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../../theme/kiji_tokens.dart';
import '../../../utils/image_decode.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../desktop/desktop_window.dart';
import '../data/ytm_browse_parser.dart';
import '../domain/search_suggestions.dart';

/// «Sugerencias mientras escribes» (1.0): qué es cada una, si es tendencia y una flecha para completar el texto.
class SuggestionsPanel extends StatelessWidget {
  const SuggestionsPanel({super.key, required this.suggestions, required this.onOpen, required this.onComplete});

  final List<SearchSuggestion> suggestions;
  final ValueChanged<SearchSuggestion> onOpen;
  final ValueChanged<SearchSuggestion> onComplete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 15, color: KijiColors.cyan),
              const SizedBox(width: 8),
              Expanded(child: Text(tx.sugerenciasMientrasEscribes.toUpperCase(), style: KijiText.mono(size: 11))),
            ],
          ),
        ),
        Glass(
          key: const Key('suggestions'),
          radius: 18,
          blur: false,
          child: Column(
            children: [
              for (final (i, s) in suggestions.indexed) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: KijiColors.glassBorder),
                _row(context, i, s),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  Widget _row(BuildContext context, int i, SearchSuggestion s) => ListTile(
    key: Key('suggestion-$i'),
    minTileHeight: 58,
    contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 4),
    leading: _Leading(s),
    title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      s.detail(desktop: DesktopWindow.isDesktop),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: KijiColors.muted, fontSize: 13),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Con letra grande no entra la palabra: queda la flecha que sube.
        if (s.trending && MediaQuery.textScalerOf(context).scale(1) > 1.3)
          Icon(Icons.trending_up_rounded, color: KijiColors.cyan, semanticLabel: tx.tendencia)
        else if (s.trending)
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(KijiLook.cover(7)),
              border: Border.all(color: KijiColors.cyan.withValues(alpha: 0.5)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              child: Text(tx.tendencia, style: TextStyle(color: KijiColors.cyan, fontSize: 11.5)),
            ),
          ),
        IconButton(
          key: Key('suggestion-fill-$i'),
          tooltip: tx.completarCon(s.title),
          onPressed: () => onComplete(s),
          icon: Icon(Icons.north_west_rounded, size: 20, color: KijiColors.muted),
        ),
      ],
    ),
    onTap: () => onOpen(s),
  );
}

/// El círculo de la izquierda: la portada si la hay; si no, una lupa (o el ícono de su tipo).
class _Leading extends StatelessWidget {
  const _Leading(this.suggestion);

  final SearchSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final s = suggestion;
    final url = s.remote?.song?.thumbnailUrl ?? s.remote?.collection?.thumbnailUrl;
    final icon = Icon(
      s.track != null
          ? Icons.music_note_rounded
          : s.playlist != null
          ? Icons.queue_music_rounded
          : switch (s.remote!.collection?.kind) {
              YtCollectionKind.artist => Icons.person_rounded,
              YtCollectionKind.album => Icons.album_rounded,
              YtCollectionKind.playlist => Icons.queue_music_rounded,
              null => s.remote!.song != null ? Icons.music_note_rounded : Icons.search_rounded,
            },
      size: 20,
      color: KijiColors.cyan,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: KijiColors.surfaceHigh,
        border: Border.all(color: KijiColors.glassBorder),
      ),
      child: SizedBox.square(
        dimension: 40,
        child: url == null
            ? icon
            : ClipOval(
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  cacheHeight: decodeSize(context, 40),
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => icon,
                ),
              ),
      ),
    );
  }
}
