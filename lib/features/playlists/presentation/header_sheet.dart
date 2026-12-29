import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/kiji_tokens.dart';
import '../../../widgets/nocturne/kiji_sheet.dart';
import '../../customize/presentation/pick_and_crop.dart';
import '../data/playlist_looks.dart';

import 'package:kiji_player/l10n/l10n.dart';

/// «Personalizar cabecera»: imagen, tamaño y difuminado de la playlist [id]. Cada cambio se ve al instante detrás de la
/// hoja y se guarda solo en este dispositivo.
Future<void> showHeaderSheet(BuildContext context, String id) => showKijiSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  // Sin oscurecer lo de atrás: la cabecera es la vista previa.
  barrierColor: Colors.transparent,
  builder: (_) => _HeaderSheet(id: id),
);

class _HeaderSheet extends ConsumerWidget {
  const _HeaderSheet({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = ref.watch(playlistLooksProvider.select((l) => l[id])) ?? const PlaylistLook();
    final notifier = ref.read(playlistLooksProvider.notifier);
    void change(PlaylistLook Function(PlaylistLook) change) => notifier.update(id, change);

    Future<void> pickPhoto() async {
      final messenger = ScaffoldMessenger.of(context);
      final bytes = await pickAndCropImage(context, aspectRatio: 4 / 3);
      if (bytes == null) return;
      try {
        await notifier.setPhoto(id, bytes);
      } catch (error) {
        debugPrint('=== CABECERAS: no se pudo usar la foto: ${error.runtimeType} ===');
        messenger.showSnackBar(SnackBar(content: Text(tx.noSePudoUsarEsaImagen)));
      }
    }

    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
      child: Text(text, style: KijiText.title(size: 15)),
    );
    Widget chip(String key, String text, IconData icon, bool selected, VoidCallback onTap) => ChoiceChip(
      key: Key('header-$key'),
      avatar: Icon(icon, size: 18),
      label: Text(text),
      selected: selected,
      showCheckmark: false,
      shape: const StadiumBorder(),
      onSelected: (_) => onTap(),
    );
    final hasImage = look.image != HeaderImage.none;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tx.personalizarCabecera, style: KijiText.title(size: 20)),
            const SizedBox(height: 4),
            Text(tx.personalizarCabeceraNota, style: TextStyle(color: KijiColors.muted)),
            label(tx.cabeceraImagen),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                chip(
                  'cover',
                  tx.cabeceraPortada,
                  Icons.album_outlined,
                  look.image == HeaderImage.cover,
                  () => change((l) => l.copyWith(image: HeaderImage.cover)),
                ),
                chip(
                  'photo',
                  tx.cabeceraFoto,
                  Icons.photo_outlined,
                  look.image == HeaderImage.photo,
                  // La que ya se eligió vuelve sin preguntar; para otra, el botón de abajo.
                  () => look.photo == null ? pickPhoto() : change((l) => l.copyWith(image: HeaderImage.photo)),
                ),
                chip(
                  'none',
                  tx.cabeceraNinguna,
                  Icons.hide_image_outlined,
                  !hasImage,
                  () => change((l) => l.copyWith(image: HeaderImage.none)),
                ),
              ],
            ),
            if (look.image == HeaderImage.photo)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('header-other-photo'),
                  onPressed: pickPhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(tx.elegirOtraFoto),
                ),
              ),
            if (hasImage) ...[
              label(tx.cabeceraTamano),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  chip(
                    'large',
                    tx.cabeceraGrande,
                    Icons.crop_landscape_rounded,
                    look.large,
                    () => change((l) => l.copyWith(large: true)),
                  ),
                  chip(
                    'compact',
                    tx.cabeceraCompacta,
                    Icons.crop_7_5_rounded,
                    !look.large,
                    () => change((l) => l.copyWith(large: false)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                key: const Key('header-blur'),
                contentPadding: EdgeInsets.zero,
                title: Text(tx.cabeceraDifuminar),
                value: look.blur,
                onChanged: (on) => change((l) => l.copyWith(blur: on)),
              ),
              if (look.blur)
                Row(
                  children: [
                    Text(tx.cabeceraIntensidad, style: TextStyle(color: KijiColors.muted)),
                    Expanded(
                      child: Slider(
                        key: const Key('header-blur-amount'),
                        value: look.blurAmount,
                        divisions: 10,
                        semanticFormatterCallback: (v) => tx.porCiento((v * 100).round()),
                        onChanged: (v) => change((l) => l.copyWith(blurAmount: v)),
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
