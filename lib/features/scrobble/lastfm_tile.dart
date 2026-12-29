import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/kiji_tokens.dart';
import 'scrobble_provider.dart';

import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/widgets/nocturne/kiji_sheet.dart';

/// Configuración → Cuenta → «Scrobbling a Last.fm»: apagado de fábrica, con aviso de qué se manda.
class LastFmTile extends ConsumerWidget {
  const LastFmTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(lastFmProvider).user;
    return ListTile(
      key: const Key('settings-lastfm'),
      leading: const Icon(Icons.radio_rounded),
      title: Text(tx.scrobblingLastFm),
      subtitle: Text(user == null ? tx.scrobblingLastFmNota : tx.conectadoComo(user)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => showKijiSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => const _LastFmSheet(),
      ),
    );
  }
}

class _LastFmSheet extends ConsumerStatefulWidget {
  const _LastFmSheet();

  @override
  ConsumerState<_LastFmSheet> createState() => _LastFmSheetState();
}

class _LastFmSheetState extends ConsumerState<_LastFmSheet> {
  final _key = TextEditingController();
  final _secret = TextEditingController();
  String? _token;
  bool _busy = false;
  String? _error;
  bool _showOwnKeys = false;

  @override
  void dispose() {
    _key.dispose();
    _secret.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = await ref.read(lastFmProvider.notifier).startAuth();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _token = auth?.token;
      _error = auth == null ? tx.lastFmNoRespondio : null;
    });
    if (auth != null) await launchUrl(auth.url, mode: LaunchMode.externalApplication);
  }

  Future<void> _finish() async {
    final token = _token;
    if (token == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final ok = await ref.read(lastFmProvider.notifier).finishAuth(token);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = ok ? null : tx.lastFmAunSinAutorizar;
      if (ok) _token = null;
    });
  }

  Future<void> _saveOwnKeys() async {
    await ref.read(lastFmProvider.notifier).setOwnKeys(_key.text, _secret.text);
    if (!mounted) return;
    _key.clear();
    _secret.clear();
    setState(() {
      _token = null;
      _showOwnKeys = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(lastFmProvider);
    const spinner = SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2));
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tx.scrobblingLastFm, style: KijiText.title(size: 20)),
              const SizedBox(height: 6),
              Text(
                tx.lastFmExplicacion,
                key: const Key('lastfm-notice'),
                style: TextStyle(color: KijiColors.muted),
              ),
              const SizedBox(height: 14),
              if (state.user != null) ...[
                Text(tx.conectadoComo(state.user!), style: KijiText.title(size: 15)),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const Key('lastfm-disconnect'),
                  icon: const Icon(Icons.link_off_rounded),
                  label: Text(tx.desconectar),
                  onPressed: () => ref.read(lastFmProvider.notifier).disconnect(),
                ),
              ] else if (!state.canConnect) ...[
                Text(tx.lastFmSinClave, key: const Key('lastfm-own-key-steps')),
              ] else if (_token == null) ...[
                FilledButton.icon(
                  key: const Key('lastfm-connect'),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: _busy ? spinner : Text(tx.autorizarEnLastFm),
                  onPressed: _busy ? null : _start,
                ),
              ] else ...[
                Text(tx.lastFmVuelveCuandoAutorices, style: TextStyle(color: KijiColors.muted)),
                const SizedBox(height: 8),
                FilledButton(
                  key: const Key('lastfm-finish'),
                  onPressed: _busy ? null : _finish,
                  child: _busy ? spinner : Text(tx.yaAutoriceEnLastFm),
                ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!, style: TextStyle(color: KijiColors.like)),
                ),
              if (state.user == null) ...[
                const SizedBox(height: 10),
                if (state.canConnect)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      key: const Key('lastfm-own-keys'),
                      onPressed: () => setState(() => _showOwnKeys = !_showOwnKeys),
                      child: Text(state.ownKeys == null ? tx.usarMiPropiaClaveDeApi : tx.cambiarMiClaveDeApi),
                    ),
                  ),
                if (_showOwnKeys || !state.canConnect) ...[
                  Text(tx.lastFmClavePropiaNota, style: TextStyle(color: KijiColors.muted, fontSize: 12)),
                  TextField(
                    controller: _key,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(labelText: tx.claveDeApi),
                  ),
                  TextField(
                    controller: _secret,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(labelText: tx.secretoCompartido),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Hacen falta las dos (vacías, solo para quitar las que ya estaban).
                      ListenableBuilder(
                        listenable: Listenable.merge([_key, _secret]),
                        builder: (context, _) {
                          final empty = _key.text.trim().isEmpty && _secret.text.trim().isEmpty;
                          final full = _key.text.trim().isNotEmpty && _secret.text.trim().isNotEmpty;
                          return FilledButton.tonal(
                            key: const Key('lastfm-save-keys'),
                            onPressed: full || (empty && state.ownKeys != null) ? _saveOwnKeys : null,
                            child: Text(tx.guardar),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: Text(tx.crearUnaClave),
                        onPressed: () => launchUrl(
                          Uri.parse('https://www.last.fm/api/account/create'), // l10n-ignore
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
