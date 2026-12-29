import 'package:flutter/material.dart';

import '../features/customize/presentation/track_text.dart';
import '../models/track.dart';
import '../theme/kiji_tokens.dart';
import '../utils/duration_formatter.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// Listas de canciones en columnas (1.0): solo en ventanas de PC. En el teléfono, la fila de siempre.
bool useTrackColumns(BuildContext context) => MediaQuery.sizeOf(context).width >= KijiSizes.desktopBreakpoint;

/// Lo que ocupa a la izquierda la portada del ListTile (para alinear el encabezado con las filas).
const trackColumnsInset = 16.0 + 40 + 16;
const _durationWidth = 64.0;

/// Encabezado de las columnas: Título, Álbum y Duración.
class TrackColumnsHeader extends StatelessWidget {
  const TrackColumnsHeader({super.key, this.trailingWidth = 96, this.leadingWidth = 0});

  /// Lo que ocupan los botones de la derecha de cada fila.
  final double trailingWidth;

  /// Lo que hay antes de la portada (el número de la canción).
  final double leadingWidth;

  @override
  Widget build(BuildContext context) {
    final style = KijiText.mono(size: 10, color: KijiColors.muted);
    return Padding(
      padding: EdgeInsets.fromLTRB(trackColumnsInset + leadingWidth, 6, 16 + trailingWidth, 6),
      child: Row(
        key: const Key('track-columns-header'),
        children: [
          Expanded(flex: 5, child: Text(tx.titulo.toUpperCase(), style: style)),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: Text(tx.album.toUpperCase(), style: style)),
          SizedBox(
            width: _durationWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(tx.duracion.toUpperCase(), maxLines: 1, style: style),
            ),
          ),
        ],
      ),
    );
  }
}

/// El contenido de una fila en columnas: título y artista, álbum y duración. Va como `title` de un
/// ListTile (sin `subtitle`). [note] reemplaza al artista (por ejemplo, el motivo de un error).
class TrackColumnsRow extends StatelessWidget {
  const TrackColumnsRow({super.key, required this.track, this.note});

  final Track track;
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    final duration = track.durationMs;
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TrackTitleText(track, maxLines: 1, overflow: TextOverflow.ellipsis),
              DefaultTextStyle.merge(
                style: TextStyle(color: KijiColors.muted, fontSize: 13),
                child: note ?? TrackArtistText(track, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 3,
          child: Text(
            track.album?.trim().isNotEmpty == true ? track.album! : '—',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: KijiColors.muted, fontSize: 13),
          ),
        ),
        SizedBox(
          width: _durationWidth,
          child: Text(
            duration <= 0 ? '—' : formatDuration(Duration(milliseconds: duration)),
            textAlign: TextAlign.end,
            style: KijiText.mono(size: 12, color: KijiColors.muted),
          ),
        ),
      ],
    );
  }
}
