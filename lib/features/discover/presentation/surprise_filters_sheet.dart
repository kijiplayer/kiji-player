import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiji_player/l10n/l10n.dart';

import '../../../theme/kiji_tokens.dart';
import '../../../widgets/nocturne/kiji_sheet.dart';
import '../../recommendations/data/home_feed_provider.dart';
import '../../settings/data/settings_store.dart';
import '../../yt_music/data/ytm_browse_parser.dart';
import '../data/surprise.dart';
import '../domain/discover.dart';
import '../domain/surprise_filters.dart';

/// El botón «Filtros» de «Sorpréndeme» (1.0), con un punto si hay alguno puesto.
class SurpriseFiltersButton extends ConsumerWidget {
  const SurpriseFiltersButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(surpriseFiltersProvider.select((f) => f.count));
    return Semantics(
      container: true,
      button: true,
      label: count == 0 ? tx.filtros : tx.filtrosActivos(count),
      excludeSemantics: true,
      onTap: () => unawaited(showSurpriseFilters(context)),
      child: OutlinedButton.icon(
        key: const Key('surprise-filters'),
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          foregroundColor: KijiColors.text,
          side: BorderSide(color: count == 0 ? KijiColors.waveRest : KijiColors.cyan),
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        onPressed: () => unawaited(showSurpriseFilters(context)),
        icon: Badge(
          key: const Key('surprise-filters-dot'),
          isLabelVisible: count > 0,
          backgroundColor: KijiColors.cyan,
          smallSize: 8,
          child: const Icon(Icons.filter_alt_rounded, size: 18),
        ),
        label: Text(tx.filtros),
      ),
    );
  }
}

Future<void> showSurpriseFilters(BuildContext context) => showKijiSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => const _FiltersSheet(),
);

/// Cada cambio se guarda en el momento: no hay nada que confirmar.
class _FiltersSheet extends ConsumerWidget {
  const _FiltersSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(surpriseFiltersProvider);
    final moods = ref.watch(moodsProvider).valueOrNull ?? const <YtMood>[];
    void save(SurpriseFilters next) => unawaited(
      ref.read(settingsProvider.notifier).update((s) => s.copyWith(surpriseFilters: next.toJson())),
    );
    // Sin conexión no llega la lista: se ve al menos lo que está elegido.
    List<YtMood> with_(Iterable<YtMood> list, YtMood? chosen) => [
      if (chosen != null && !list.any((m) => m.params == chosen.params)) chosen,
      ...list,
    ];
    final genres = with_(featuredFirst(moods.where((m) => m.isGenre).toList()), filters.genre);
    final feelings = with_(moods.where((m) => !m.isGenre), filters.mood);
    final known = !filters.downloaded;
    final muted = TextStyle(color: KijiColors.muted, fontSize: 13, height: 1.4);

    return ListView(
      key: const Key('surprise-filters-sheet'),
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Semantics(header: true, child: Text(tx.filtrosDeSorprendeme, style: KijiText.title())),
        const SizedBox(height: 4),
        Text(tx.filtrosNota, style: muted),
        const SizedBox(height: 8),
        SwitchListTile(
          key: const Key('filter-unheard'),
          contentPadding: EdgeInsets.zero,
          title: Text(tx.filtroNunca),
          value: filters.unheard,
          onChanged: (on) => save(filters.copyWith(unheard: on)),
        ),
        SwitchListTile(
          key: const Key('filter-downloaded'),
          contentPadding: EdgeInsets.zero,
          title: Text(tx.filtroDescargadas),
          subtitle: Text(tx.filtroDescargadasNota),
          value: filters.downloaded,
          onChanged: (on) => save(filters.copyWith(downloaded: on)),
        ),
        if (genres.isNotEmpty)
          _Choices<YtMood>(
            name: 'genre',
            title: tx.sorprendemeGenero,
            options: [for (final g in genres) (g.params, g.title, g)],
            chosen: filters.genre?.params,
            onChosen: (g) => save(filters.copyWith(genre: () => g)),
          ),
        _Choices<String>(
          name: 'decade',
          title: tx.sorprendemeDecada,
          options: [for (final d in decades) (d, tx.anosDecada(d), d)],
          chosen: filters.decade,
          onChosen: (d) => save(filters.copyWith(decade: () => d)),
        ),
        if (feelings.isNotEmpty)
          _Choices<YtMood>(
            name: 'mood',
            title: tx.sorprendemeAnimo,
            options: [for (final m in feelings) (m.params, m.title, m)],
            chosen: filters.mood?.params,
            onChosen: known ? (m) => save(filters.copyWith(mood: () => m)) : null,
          ),
        _Choices<String>(
          name: 'place',
          title: tx.sorprendemePais,
          options: [for (final p in musicPlaceCodes) (p, musicPlaceLabel(p), p)],
          chosen: filters.place,
          onChosen: known ? (p) => save(filters.copyWith(place: () => p)) : null,
        ),
        if (moods.isEmpty)
          Padding(padding: const EdgeInsets.only(top: 14), child: Text(tx.filtroSinGeneros, style: muted)),
        const SizedBox(height: 18),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            key: const Key('filters-clear'),
            onPressed: filters.isEmpty ? null : () => save(const SurpriseFilters()),
            icon: const Icon(Icons.filter_alt_off_rounded),
            label: Text(tx.quitarFiltros),
          ),
        ),
      ],
    );
  }
}

/// Las opciones de un filtro: una a la vez, o «Cualquiera».
class _Choices<T extends Object> extends StatelessWidget {
  const _Choices({
    required this.name,
    required this.title,
    required this.options,
    required this.chosen,
    required this.onChosen,
  });

  final String name;
  final String title;

  /// Su clave, su nombre y su valor.
  final List<(String, String, T)> options;
  final String? chosen;

  /// null: no se puede elegir ahora.
  final ValueChanged<T?>? onChosen;

  @override
  Widget build(BuildContext context) {
    final onChosen = this.onChosen;
    Widget chip(String key, String label, bool selected, T? value) => ChoiceChip(
      key: Key('filter-$name-$key'),
      label: Text(label),
      selected: selected,
      // Tocar la elegida la quita.
      onSelected: onChosen == null ? null : (on) => onChosen(on ? value : null),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Semantics(header: true, child: Text(title, style: KijiText.title(size: 16))),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip('any', tx.filtroCualquiera, chosen == null, null),
            for (final (key, label, value) in options) chip(key, label, chosen == key, value),
          ],
        ),
      ],
    );
  }
}
