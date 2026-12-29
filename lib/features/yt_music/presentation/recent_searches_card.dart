import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/appearance_provider.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../recommendations/data/search_history.dart';
import '../../settings/data/settings_store.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// «Recientes» de Buscar (1.0): una tarjeta que se pliega. El botón está siempre en el mismo lugar: «Ocultar» solo la
/// pliega (no borra nada) y «Mostrar» la vuelve a abrir. Con el historial apagado en Privacidad, ahí mismo se vuelve a
/// prender: antes el botón desaparecía y no había forma de volver.
class RecentSearchesCard extends ConsumerWidget {
  const RecentSearchesCard({super.key, required this.onSearch});

  final ValueChanged<String> onSearch;

  static const shown = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (saving, open) = ref.watch(settingsProvider.select((s) => (s.searchHistoryOn, s.recentSearchesOpen)));
    final all = saving ? ref.watch(searchHistoryProvider) : const <String>[];
    // Nada que mostrar ni que ocultar todavía.
    if (saving && all.isEmpty) return const SizedBox.shrink();
    final recent = all.take(shown).toList();
    final expanded = saving && open;
    void setOpen(bool value) =>
        ref.read(settingsProvider.notifier).update((s) => s.copyWith(recentSearchesOpen: value));

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Glass(
        key: const Key('recent-searches'),
        blur: false,
        padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.history_rounded, size: 22, color: KijiColors.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tx.recientesTitulo, style: KijiText.title(size: 16)),
                      Text(
                        saving ? tx.nBusquedas(recent.length) : tx.busquedasSinGuardar,
                        style: TextStyle(color: KijiColors.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  key: const Key('recent-searches-toggle'),
                  onPressed: () {
                    if (!saving) setSearchHistoryOn(ref, true);
                    setOpen(!expanded);
                  },
                  iconAlignment: IconAlignment.end,
                  icon: Icon(
                    !saving
                        ? Icons.history_toggle_off_rounded
                        : expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                  label: Text(
                    !saving
                        ? tx.volverAGuardarlas
                        : expanded
                        ? tx.ocultar
                        : tx.mostrar,
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: reduceMotion(context, ref) ? Duration.zero : KijiMotion.normal,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: !expanded
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(0, 6, 8, 8),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final query in recent)
                            InputChip(
                              key: Key('recent-$query'),
                              label: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 220),
                                child: Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                              onPressed: () => onSearch(query),
                              deleteIcon: const Icon(Icons.close_rounded, size: 18),
                              deleteButtonTooltipMessage: tx.quitarBusqueda(query),
                              onDeleted: () => ref.read(searchHistoryProvider.notifier).remove(query),
                            ),
                          TextButton(
                            key: const Key('recent-searches-clear'),
                            onPressed: () => ref.read(searchHistoryProvider.notifier).clear(),
                            child: Text(tx.borrar),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
