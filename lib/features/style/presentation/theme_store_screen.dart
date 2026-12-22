import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/top_notice.dart';
import '../../settings/data/settings_store.dart';
import '../data/kiji_theme.dart';
import '../data/theme_catalog.dart';
import 'style_parts.dart';
import 'theme_files.dart';
import '../../../widgets/bar_title.dart';

final themeCatalogProvider = Provider<ThemeCatalog>((ref) => ThemeCatalog());

/// El catálogo, pedido al abrir la tienda (y al tocar "Reintentar"). null = no se pudo bajar.
final themeStoreProvider = FutureProvider.autoDispose<List<CatalogTheme>?>(
  (ref) => ref.read(themeCatalogProvider).load(),
);

/// Tienda de estilos (1.0): temas de la comunidad, gratis. Solo datos (colores, una de las fuentes
/// incluidas y un fondo); nunca código. Se instalan desde el catálogo del repo oficial o desde un
/// archivo `.kijitheme`, y Kiji revisa cada uno antes de aplicarlo. Al aplicarlo se puede
/// deshacer.
class ThemeStoreScreen extends ConsumerWidget {
  const ThemeStoreScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ThemeStoreScreen()));

  Future<void> _install(BuildContext context, WidgetRef ref, CatalogTheme entry) async {
    final theme = await ref.read(themeCatalogProvider).fetch(entry);
    if (!context.mounted) return;
    if (theme == null) {
      showTopNotice(context, message: tx.tiendaNoSePudoInstalar);
      return;
    }
    await applyWithUndo(context, ref, theme);
  }

  Future<void> _fromFile(BuildContext context, WidgetRef ref) async {
    try {
      final picked = await FilePicker.pickFiles(dialogTitle: tx.tiendaDesdeArchivo, type: FileType.any);
      if (picked.isEmpty || !context.mounted) return;
      final result = KijiTheme.inspect(await picked.first.readAsBytes());
      if (!context.mounted) return;
      final theme = result.theme;
      if (theme == null) {
        showTopNotice(
          context,
          message: result.problem == ThemeProblem.unreadable ? tx.temaNoSeLee : tx.esoNoEsUnTemaDeKiji,
        );
        return;
      }
      await applyWithUndo(context, ref, theme);
    } catch (error) {
      debugPrint('=== TIENDA: no se pudo abrir el archivo: $error ===');
      if (context.mounted) showTopNotice(context, message: tx.esoNoEsUnTemaDeKiji);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(themeStoreProvider);
    final active = ref.watch(settingsProvider.select((s) => s.themeColors));
    return Scaffold(
      appBar: AppBar(title: BarTitle(tx.tiendaDeEstilos)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(tx.tiendaNota, style: TextStyle(color: KijiColors.muted)),
          const SizedBox(height: 12),
          if (active != null)
            Card(
              child: ListTile(
                key: const Key('store-active'),
                leading: const Icon(Icons.palette_outlined),
                title: Text(tx.tiendaTemaActivo(active.name)),
                trailing: TextButton(
                  key: const Key('store-remove'),
                  onPressed: () => ref.read(settingsProvider.notifier).update((s) => s.copyWith(clearThemeColors: true)),
                  child: Text(tx.quitar),
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const Key('store-from-file'),
              icon: const Icon(Icons.file_open_outlined),
              label: Text(tx.tiendaDesdeArchivo),
              onPressed: () => _fromFile(context, ref),
            ),
          ),
          const SizedBox(height: 20),
          Text(tx.tiendaCatalogo, style: KijiText.section()),
          const SizedBox(height: 10),
          ...catalog.when(
            loading: () => [const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))],
            error: (_, _) => [_Unavailable(onRetry: () => ref.invalidate(themeStoreProvider))],
            data: (list) => list == null
                ? [_Unavailable(onRetry: () => ref.invalidate(themeStoreProvider))]
                : list.isEmpty
                ? [Text(tx.tiendaVacia, style: TextStyle(color: KijiColors.muted))]
                : [
                    LayoutBuilder(
                      builder: (context, box) {
                        final columns = (box.maxWidth / 220).floor().clamp(2, 5);
                        return GridView.count(
                          crossAxisCount: columns,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.58,
                          children: [
                            for (final entry in list)
                              _ThemeCard(
                                entry: entry,
                                active: active != null && active.name == entry.theme?.name,
                                onInstall: () => _install(context, ref, entry),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
          ),
          const SizedBox(height: 20),
          Text(tx.tiendaCompartir, style: TextStyle(color: KijiColors.muted, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Aplica [theme] y ofrece deshacerlo (vuelven los ajustes de antes).
Future<void> applyWithUndo(BuildContext context, WidgetRef ref, KijiTheme theme) async {
  final before = ref.read(settingsProvider);
  await applyKijiTheme(ref, theme);
  if (!context.mounted) return;
  showTopNotice(
    context,
    message: tx.temaAplicado,
    actionLabel: tx.deshacer,
    onAction: (_) => ref.read(settingsProvider.notifier).update((_) => before),
  );
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(tx.tiendaNoDisponible, style: TextStyle(color: KijiColors.muted)),
      TextButton(key: const Key('store-retry'), onPressed: onRetry, child: Text(tx.reintentar)),
    ],
  );
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({required this.entry, required this.active, required this.onInstall});

  final CatalogTheme entry;
  final bool active;
  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    final theme = entry.theme;
    final style = KijiStyle.parse(theme?.style);
    return Column(
      key: Key('store-theme-${entry.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: theme == null
              // Con imagen: se baja recién al instalarlo; mientras, solo el nombre.
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: KijiColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KijiColors.glassBorder),
                  ),
                  child: Center(child: Icon(Icons.image_outlined, color: KijiColors.muted)),
                )
              : StylePreview(
                  style: style,
                  palette: theme.palette,
                  titleFont: KijiText.familyFor(theme.font) ?? KijiText.titleFamilyOf(style),
                  title: theme.name,
                  artist: theme.author == null ? styleName(style) : tx.tiendaPor(theme.author!),
                ),
        ),
        const SizedBox(height: 8),
        Text(theme?.name ?? entry.id, maxLines: 1, overflow: TextOverflow.ellipsis, style: KijiText.title(size: 15)),
        Text(
          theme == null ? tx.tiendaConFondo : styleName(style),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: KijiColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 6),
        active
            ? OutlinedButton.icon(onPressed: null, icon: const Icon(Icons.check_rounded), label: Text(tx.tiendaEnUso))
            : FilledButton(key: Key('store-install-${entry.id}'), onPressed: onInstall, child: Text(tx.aplicar)),
      ],
    );
  }
}
