import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../l10n/l10n.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/nocturne/glass.dart';
import '../../../widgets/top_notice.dart';
import '../../updates/updates_screen.dart' show agoText;
import '../data/phone_sync.dart';
import '../domain/sync_protocol.dart';
import '../../../widgets/bar_title.dart';

/// Configuración → Sincronizar teléfono y PC (1.0). En la PC: prenderlo muestra el QR; en el
/// teléfono: leer el QR (con la cámara, que abre Kiji) o escribir el código.
class PhoneSyncScreen extends ConsumerStatefulWidget {
  const PhoneSyncScreen({super.key, this.pairing});

  /// Llegó un enlace `kiji://sync` (QR leído con la cámara): se ofrece emparejar con esa PC.
  final SyncPairing? pairing;

  static Future<void> open(BuildContext context, {SyncPairing? pairing}) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PhoneSyncScreen(pairing: pairing)),
  );

  @override
  ConsumerState<PhoneSyncScreen> createState() => _PhoneSyncScreenState();
}

class _PhoneSyncScreenState extends ConsumerState<PhoneSyncScreen> {
  final _code = TextEditingController();
  bool _pairing = false;
  bool _showAgain = false;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(phoneSyncProvider.notifier).refreshOffer());
    final pairing = widget.pairing;
    if (pairing != null) WidgetsBinding.instance.addPostFrameCallback((_) => _confirmLink(pairing));
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _confirmLink(SyncPairing pairing) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(tx.sincEmparejarTitulo),
        content: Text(tx.sincEmparejarCon(pairing.name ?? 'Kiji')), // l10n-ignore
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tx.cancelar)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(tx.sincEmparejar)),
        ],
      ),
    );
    if (ok == true) await _pair(pairing);
  }

  Future<void> _pair(SyncPairing pairing) async {
    setState(() => _pairing = true);
    final ok = await ref.read(phoneSyncProvider.notifier).pairWith(pairing);
    if (!mounted) return;
    setState(() => _pairing = false);
    showTopNotice(context, message: ok ? tx.sincEmparejado : tx.sincNoSePudoEmparejar);
  }

  Future<void> _pairWithCode() async {
    final text = _code.text.trim();
    final pairing = SyncPairing.fromUri(text) ?? SyncPairing.fromCode(text);
    if (pairing == null) {
      showTopNotice(context, message: tx.sincCodeInvalido);
      return;
    }
    await _pair(pairing);
  }

  Future<void> _syncNow() async {
    final changes = await ref.read(phoneSyncProvider.notifier).syncNow(search: true);
    if (!mounted) return;
    showTopNotice(context, message: changes == null ? tx.sincNoSePudo : tx.sincListo(changes));
  }

  Future<void> _unpair() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(tx.sincDesemparejar),
        content: Text(tx.sincDesemparejarNota),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tx.cancelar)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(tx.sincDesemparejar)),
        ],
      ),
    );
    if (ok == true) await ref.read(phoneSyncProvider.notifier).unpair();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(phoneSyncProvider);
    final host = ref.watch(phoneSyncConfigProvider).role == SyncRole.host;
    final notifier = ref.read(phoneSyncProvider.notifier);
    final muted = TextStyle(color: KijiColors.muted);
    return Scaffold(
      appBar: AppBar(title: BarTitle(host ? tx.sincTituloPc : tx.sincTituloTelefono)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(tx.sincNota, style: muted),
          const SizedBox(height: 12),
          if (host || s.paired)
            SwitchListTile(
              key: const Key('sync-enabled'),
              contentPadding: EdgeInsets.zero,
              title: Text(host ? tx.sincPrenderPc : tx.sincAutomatica),
              subtitle: Text(host ? tx.sincPrenderPcNota : tx.sincAutomaticaNota),
              value: s.enabled,
              onChanged: s.loaded ? notifier.setEnabled : null,
            ),
          if (s.paired) ...[
            const SizedBox(height: 8),
            Glass(
              blur: false,
              radius: KijiRadii.card,
              child: ListTile(
                key: const Key('sync-peer'),
                leading: Icon(host ? Icons.smartphone_rounded : Icons.computer_rounded, color: KijiColors.violet),
                title: Text(tx.sincEmparejadoCon(s.peer!.name)),
                subtitle: Text(
                  s.lastSync == null
                      ? tx.sincTodaviaNo
                      : tx.sincUltima(agoText(s.lastSync!, DateTime.now()), s.lastChanges),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!host)
                  FilledButton.icon(
                    key: const Key('sync-now'),
                    onPressed: s.status == SyncStatus.working ? null : _syncNow,
                    icon: const Icon(Icons.sync_rounded),
                    label: Text(tx.sincAhora),
                  ),
                // La PC cambió de dirección en la red: el teléfono lee el código de nuevo (misma clave).
                if (host && s.enabled)
                  OutlinedButton.icon(
                    key: const Key('sync-show-again'),
                    onPressed: () => setState(() => _showAgain = !_showAgain),
                    icon: const Icon(Icons.qr_code_2_rounded),
                    label: Text(_showAgain ? tx.sincOcultarCodigo : tx.sincVerCodigo),
                  ),
                OutlinedButton.icon(
                  key: const Key('sync-unpair'),
                  onPressed: _unpair,
                  icon: const Icon(Icons.link_off_rounded),
                  label: Text(tx.sincDesemparejar),
                ),
              ],
            ),
          ],
          if (host && s.enabled && (!s.paired || _showAgain)) ...[
            const SizedBox(height: 8),
            if (s.noNetwork)
              Text(tx.sincSinRed, style: muted)
            else if (s.offer != null)
              _Offer(pairing: s.offer!)
            else
              const Center(child: CircularProgressIndicator()),
          ] else if (!host && !s.paired) ...[
            const SizedBox(height: 4),
            Text(tx.sincComoEmparejarTelefono, style: muted),
            const SizedBox(height: 12),
            TextField(
              key: const Key('sync-code'),
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: tx.sincCodigo, border: const OutlineInputBorder()),
              onSubmitted: (_) => _pairWithCode(),
            ),
            const SizedBox(height: 10),
            FilledButton(
              key: const Key('sync-pair'),
              onPressed: _pairing ? null : _pairWithCode,
              child: Text(tx.sincEmparejar),
            ),
          ],
          const SizedBox(height: 24),
          Text(KijiText.sectionText(tx.sincQueSeSincroniza), style: KijiText.section(size: 15)),
          const SizedBox(height: 6),
          Text(tx.sincSiempre, style: muted),
          SwitchListTile(
            key: const Key('sync-group-appearance'),
            contentPadding: EdgeInsets.zero,
            title: Text(tx.sincGrupoApariencia),
            subtitle: Text(tx.sincGrupoAparienciaNota),
            value: s.groups.contains('appearance'),
            onChanged: (on) => notifier.setGroup('appearance', on),
          ),
          SwitchListTile(
            key: const Key('sync-group-playback'),
            contentPadding: EdgeInsets.zero,
            title: Text(tx.sincGrupoReproduccion),
            subtitle: Text(tx.sincGrupoReproduccionNota),
            value: s.groups.contains('playback'),
            onChanged: (on) => notifier.setGroup('playback', on),
          ),
          const SizedBox(height: 8),
          Text(tx.sincNuncaBorra, style: muted.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}

/// El QR y el código de la PC.
class _Offer extends StatelessWidget {
  const _Offer({required this.pairing});

  final SyncPairing pairing;

  @override
  Widget build(BuildContext context) {
    final code = pairing.toCode();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tx.sincComoEmparejarPc, style: TextStyle(color: KijiColors.muted)),
        const SizedBox(height: 14),
        Center(
          child: Container(
            key: const Key('sync-qr'),
            padding: const EdgeInsets.all(14),
            // El QR va siempre negro sobre blanco (como en papel): así lo lee cualquier cámara.
            decoration: BoxDecoration(color: KijiColors.qrPaper, borderRadius: BorderRadius.circular(16)),
            child: QrImageView(
              data: pairing.toUri(),
              size: 220,
              backgroundColor: KijiColors.qrPaper,
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: KijiColors.qrInk),
              dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: KijiColors.qrInk),
            ),
          ),
        ),
        if (code != null) ...[
          const SizedBox(height: 14),
          Text(tx.sincOCodigo, style: TextStyle(color: KijiColors.muted)),
          const SizedBox(height: 4),
          SelectableText(code, key: const Key('sync-code-text'), style: KijiText.mono(size: 15, color: KijiColors.text)),
        ],
      ],
    );
  }
}

/// PC: "Teléfono sincronizado" al pie de la barra lateral, si hay un teléfono emparejado.
class PhoneSyncIndicator extends ConsumerWidget {
  const PhoneSyncIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(phoneSyncProvider);
    if (!s.paired) return const SizedBox.shrink();
    final recent = s.lastSync != null && DateTime.now().difference(s.lastSync!) < const Duration(hours: 24);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Glass(
        blur: false,
        radius: KijiRadii.tile,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const Key('phone-sync-indicator'),
            onTap: () => PhoneSyncScreen.open(context),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.smartphone_rounded, size: 16, color: recent ? KijiColors.violet : KijiColors.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(KijiText.sectionText(tx.telefonoSincronizado), style: KijiText.mono(size: 9)),
                        const SizedBox(height: 2),
                        Text(
                          s.lastSync == null ? s.peer!.name : '${s.peer!.name} · ${agoText(s.lastSync!, DateTime.now())}', // l10n-ignore
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
