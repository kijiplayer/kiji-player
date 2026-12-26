// «Servidores y carpetas en red»: Subsonic/Navidrome, WebDAV y SMB (experimental) del propio usuario.
// Kiji solo habla con los servidores que agregó la persona; la contraseña se guarda cifrada.
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/track.dart';
import '../../../providers/playback_provider.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../widgets/album_cover.dart';
import '../../../widgets/nocturne/glass.dart';
import '../data/remote_audio.dart';
import '../data/remote_browser.dart';
import '../data/server_store.dart';
import '../data/smb2/smb2.dart';
import '../data/subsonic_client.dart';
import '../domain/media_server.dart';

import 'package:kiji_player/l10n/l10n.dart';
import '../../../widgets/bar_title.dart';

String serverKindLabel(ServerKind kind) => switch (kind) {
  ServerKind.subsonic => tx.servidorSubsonic,
  ServerKind.webdav => 'WebDAV', // l10n-ignore
  ServerKind.smb => tx.carpetaSmbExperimental,
};

IconData serverKindIcon(ServerKind kind) => switch (kind) {
  ServerKind.subsonic => Icons.dns_outlined,
  ServerKind.webdav => Icons.cloud_outlined,
  ServerKind.smb => Icons.lan_outlined,
};

/// Un error de conexión en palabras simples (nunca la dirección ni la contraseña).
String connectionProblem(Object error) {
  if (error is SubsonicError && error.badCredentials) return tx.usuarioOContrasenaIncorrectos;
  if (error is SubsonicError) return tx.noEsUnServidorSubsonic;
  if (error is DioException) {
    final status = error.response?.statusCode;
    if (status == 401 || status == 403) return tx.usuarioOContrasenaIncorrectos;
    if (status == 404) return tx.carpetaNoEncontrada;
    return tx.noSePudoConectarAlServidor;
  }
  if (error is Smb2Exception && error.badCredentials) return tx.usuarioOContrasenaIncorrectos;
  if (error is Smb2Exception && error.notFound) return tx.carpetaNoEncontrada;
  if (error is FormatException) return tx.direccionNoValida;
  if (error is SocketException || error is TimeoutException) return tx.noSePudoConectarAlServidor;
  return tx.noSePudoConectarAlServidor;
}

class ServersScreen extends ConsumerWidget {
  const ServersScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ServersScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servers = ref.watch(serversProvider);
    return Scaffold(
      appBar: AppBar(title: BarTitle(tx.servidoresYCarpetasEnRed)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('servers-add'),
        icon: const Icon(Icons.add_rounded),
        label: Text(tx.agregarServidor),
        onPressed: () => showServerDialog(context, ref),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          Text(tx.servidoresNota, style: TextStyle(color: KijiColors.muted)),
          const SizedBox(height: 16),
          if (servers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(tx.sinServidores, textAlign: TextAlign.center, style: TextStyle(color: KijiColors.muted)),
            )
          else
            Glass(
              blur: false,
              radius: KijiRadii.tile,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    for (final server in servers)
                      ListTile(
                        key: Key('server-${server.id}'),
                        leading: Icon(serverKindIcon(server.kind), color: KijiColors.cyan),
                        title: Text(server.name),
                        subtitle: Text(
                          serverKindLabel(server.kind),
                          style: TextStyle(color: KijiColors.muted),
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (action) async {
                            if (action == 'edit') {
                              await showServerDialog(context, ref, existing: server);
                            } else {
                              await ref.read(remoteAudioProvider).forget(server.id);
                              await ref.read(serversProvider.notifier).remove(server.id);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'edit', child: Text(tx.editar)), // l10n-ignore
                            PopupMenuItem(value: 'remove', child: Text(tx.quitar)), // l10n-ignore
                          ],
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => ServerBrowseScreen(server: server)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Agregar o editar un servidor: prueba la conexión antes de guardar.
Future<void> showServerDialog(BuildContext context, WidgetRef ref, {MediaServer? existing}) =>
    showDialog<void>(context: context, builder: (_) => _ServerDialog(existing: existing));

class _ServerDialog extends ConsumerStatefulWidget {
  const _ServerDialog({this.existing});
  final MediaServer? existing;

  @override
  ConsumerState<_ServerDialog> createState() => _ServerDialogState();
}

class _ServerDialogState extends ConsumerState<_ServerDialog> {
  late ServerKind _kind = widget.existing?.kind ?? ServerKind.subsonic;
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _url = TextEditingController(text: widget.existing?.url ?? '');
  late final _user = TextEditingController(text: widget.existing?.username ?? '');
  final _password = TextEditingController();
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    for (final c in [_name, _url, _user, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _hint => switch (_kind) {
    ServerKind.subsonic => 'https://music.example.com', // l10n-ignore
    ServerKind.webdav => 'https://nube.example.com/remote.php/dav/files/ana/Musica', // l10n-ignore
    ServerKind.smb => r'smb://192.168.1.20/Musica', // l10n-ignore
  };

  Future<void> _save() async {
    final url = _url.text.trim();
    if (url.isEmpty || (_kind == ServerKind.smb && parseSmbUrl(url) == null)) {
      setState(() => _problem = tx.direccionNoValida);
      return;
    }
    final notifier = ref.read(serversProvider.notifier);
    final base = widget.existing;
    final server = MediaServer(
      id: base?.id ?? newServerId(),
      kind: _kind,
      name: _name.text.trim().isEmpty ? (Uri.tryParse(url)?.host ?? url) : _name.text.trim(),
      url: _kind == ServerKind.smb ? url : normalizeHttpUrl(url),
      username: _user.text.trim(),
    );
    // Al editar, la contraseña vacía deja la guardada.
    final typed = _password.text;
    final password = typed.isEmpty && base != null ? await notifier.password(base) : typed;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final browser = await RemoteBrowser.of(server, password);
    try {
      await browser.ping().timeout(const Duration(seconds: 20));
    } catch (error) {
      debugPrint('=== SERVIDORES: la prueba de conexión falló (${error.runtimeType}) ===');
      if (mounted) {
        setState(() {
          _busy = false;
          _problem = connectionProblem(error);
        });
      }
      return;
    } finally {
      await browser.close();
    }
    await ref.read(remoteAudioProvider).forget(server.id);
    final saved = await notifier.save(server, password: typed.isEmpty && base != null ? null : password);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text(saved ? tx.servidorGuardado : tx.contrasenaSinCifrar)));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.existing == null ? tx.agregarServidor : tx.editarServidor),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<ServerKind>(
            key: const Key('server-kind'),
            isExpanded: true,
            initialValue: _kind,
            decoration: InputDecoration(labelText: tx.tipo),
            items: [
              for (final kind in ServerKind.values)
                DropdownMenuItem(value: kind, child: FittedBox(fit: BoxFit.scaleDown, child: Text(serverKindLabel(kind), maxLines: 1))),
            ],
            onChanged: _busy ? null : (kind) => setState(() => _kind = kind ?? _kind),
          ),
          if (_kind == ServerKind.smb)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(tx.smbExperimentalNota, style: TextStyle(color: KijiColors.muted, fontSize: 12)),
            ),
          TextField(
            key: const Key('server-name'),
            controller: _name,
            decoration: InputDecoration(labelText: tx.nombreOpcional),
          ),
          TextField(
            key: const Key('server-url'),
            controller: _url,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(labelText: tx.direccion, hintText: _hint),
          ),
          TextField(
            key: const Key('server-user'),
            controller: _user,
            autocorrect: false,
            decoration: InputDecoration(labelText: tx.usuario),
          ),
          TextField(
            key: const Key('server-password'),
            controller: _password,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: tx.contrasena,
              helperText: widget.existing == null ? tx.contrasenaCifradaNota : tx.contrasenaVaciaSeConserva,
              helperMaxLines: 3,
            ),
          ),
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_problem!, key: const Key('server-problem'), style: TextStyle(color: KijiColors.like)),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text(tx.cancelar)),
      FilledButton(
        key: const Key('server-save'),
        onPressed: _busy ? null : _save,
        child: _busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(tx.probarYGuardar),
      ),
    ],
  );
}

/// Recorrer un servidor: carpetas (o artistas y álbumes) y canciones.
class ServerBrowseScreen extends ConsumerStatefulWidget {
  const ServerBrowseScreen({super.key, required this.server, this.path, this.title});

  final MediaServer server;
  final String? path;
  final String? title;

  @override
  ConsumerState<ServerBrowseScreen> createState() => _ServerBrowseScreenState();
}

class _ServerBrowseScreenState extends ConsumerState<ServerBrowseScreen> {
  RemoteBrowser? _browser;
  Future<List<RemoteEntry>>? _entries;
  String? _search;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    // SMB abre su propia conexión para recorrer; la del audio queda en RemoteAudio.
    unawaited(_browser?.close());
    super.dispose();
  }

  void _load() {
    setState(() {
      _entries = () async {
        final password = await ref.read(serversProvider.notifier).password(widget.server);
        final browser = _browser ??= await RemoteBrowser.of(
          widget.server,
          password,
          recentLabel: tx.agregadosHacePoco,
          artistsLabel: tx.artistas,
        );
        final search = _search;
        if (search != null && search.isNotEmpty) return await browser.search(search) ?? const <RemoteEntry>[];
        return browser.list(widget.path ?? browser.root);
      }();
    });
  }

  @override
  Widget build(BuildContext context) {
    final canSearch = widget.server.kind == ServerKind.subsonic && widget.path == null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? widget.server.name)),
      body: FutureBuilder<List<RemoteEntry>>(
        future: _entries,
        builder: (context, snapshot) {
          final header = <Widget>[
            if (canSearch)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  key: const Key('server-search'),
                  textInputAction: TextInputAction.search,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: tx.buscarEnElServidor),
                  onSubmitted: (value) {
                    _search = value.trim();
                    _load();
                  },
                ),
              ),
          ];
          if (snapshot.connectionState != ConnectionState.done) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [...header, const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))],
            );
          }
          if (snapshot.hasError) {
            debugPrint('=== SERVIDORES: no se pudo listar (${snapshot.error.runtimeType}) ===');
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                ...header,
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(connectionProblem(snapshot.error!), textAlign: TextAlign.center),
                      TextButton(onPressed: _load, child: Text(tx.reintentar)),
                    ],
                  ),
                ),
              ],
            );
          }
          final entries = snapshot.data ?? const [];
          final songs = [for (final e in entries) ?e.track];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            children: [
              ...header,
              if (entries.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(tx.carpetaSinMusica, textAlign: TextAlign.center, style: TextStyle(color: KijiColors.muted)),
                ),
              if (songs.length > 1)
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    key: const Key('server-play-all'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(tx.reproducir),
                    onPressed: () => _play(songs, 0),
                  ),
                ),
              for (final entry in entries)
                if (entry.track case final track?)
                  ListTile(
                    key: Key('server-song-${track.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: TrackArtwork(track: track, size: 44, radius: 8),
                    title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      [track.artist, ?track.album].where((s) => s.isNotEmpty).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: KijiColors.muted),
                    ),
                    onTap: () => _play(songs, songs.indexOf(track)),
                  )
                else
                  ListTile(
                    key: Key('server-folder-${entry.path}'),
                    contentPadding: EdgeInsets.zero,
                    leading: entry.coverUrl == null
                        ? Icon(Icons.folder_outlined, color: KijiColors.cyan)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              entry.coverUrl!,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(Icons.album_outlined, color: KijiColors.cyan),
                            ),
                          ),
                    title: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: entry.subtitle == null || entry.subtitle!.isEmpty
                        ? null
                        : Text(entry.subtitle!, style: TextStyle(color: KijiColors.muted)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ServerBrowseScreen(server: widget.server, path: entry.path, title: entry.name),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  void _play(List<Track> songs, int index) =>
      ref.read(playbackProvider.notifier).playQueue(songs, startIndex: index, from: widget.title ?? widget.server.name);
}
