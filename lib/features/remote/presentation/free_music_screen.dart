// «Música libre en FLAC»: discos del Internet Archive con licencia Creative Commons o de dominio
// público. Solo se consulta el Internet Archive cuando la persona abre esta sección o busca.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/track.dart';
import '../../../providers/playback_provider.dart';
import '../../../theme/kiji_tokens.dart';
import '../../../utils/byte_formatter.dart';
import '../../../widgets/nocturne/glass.dart';
import '../data/archive_downloads.dart';
import '../data/internet_archive.dart';

import 'package:kiji_player/l10n/l10n.dart';
import '../../../widgets/bar_title.dart';

final internetArchiveProvider = Provider<InternetArchiveClient>((ref) => InternetArchiveClient());

final freeMusicSearchProvider = FutureProvider.autoDispose.family<List<ArchiveAlbum>, String>(
  (ref, text) => ref.watch(internetArchiveProvider).search(text),
);

final freeMusicAlbumProvider = FutureProvider.autoDispose.family<ArchiveAlbumDetail?, String>(
  (ref, identifier) => ref.watch(internetArchiveProvider).album(identifier),
);

/// La licencia en pocas letras («CC BY 4.0», «Dominio público»).
String licenseLabel(ArchiveLicense license) => license.publicDomain ? tx.dominioPublico : license.code;

Future<void> _openLink(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (error) {
    debugPrint('=== MUSICA LIBRE: no se pudo abrir el enlace (${error.runtimeType}) ===');
  }
}

class FreeMusicScreen extends ConsumerStatefulWidget {
  const FreeMusicScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FreeMusicScreen()));

  @override
  ConsumerState<FreeMusicScreen> createState() => _FreeMusicScreenState();
}

class _FreeMusicScreenState extends ConsumerState<FreeMusicScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(freeMusicSearchProvider(_query));
    return Scaffold(
      appBar: AppBar(title: BarTitle(tx.musicaLibreFlac)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          Text(tx.musicaLibreNota, style: TextStyle(color: KijiColors.muted)),
          const SizedBox(height: 12),
          TextField(
            key: const Key('free-music-search'),
            controller: _controller,
            textInputAction: TextInputAction.search,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: tx.buscarDiscosLibres,
            ),
            onSubmitted: (value) => setState(() => _query = value.trim()),
          ),
          const SizedBox(height: 16),
          Text(_query.isEmpty ? tx.losMasEscuchados : tx.resultados, style: KijiText.mono(size: 11)),
          const SizedBox(height: 8),
          results.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => _Message(
              text: tx.noSePudoConsultarElArchivo,
              onRetry: () => ref.invalidate(freeMusicSearchProvider(_query)),
            ),
            data: (albums) => albums.isEmpty
                ? _Message(text: tx.sinDiscosLibres)
                : Column(children: [for (final album in albums) _AlbumTile(album: album)]),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        Text(text, textAlign: TextAlign.center, style: TextStyle(color: KijiColors.muted)),
        if (onRetry != null) TextButton(onPressed: onRetry, child: Text(tx.reintentar)),
      ],
    ),
  );
}

class _AlbumTile extends StatelessWidget {
  const _AlbumTile({required this.album});
  final ArchiveAlbum album;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('free-album-${album.identifier}'),
    contentPadding: EdgeInsets.zero,
    leading: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        album.coverUrl,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(width: 52, height: 52, color: KijiColors.surface),
      ),
    ),
    title: Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      [if (album.creator.isNotEmpty) album.creator, licenseLabel(album.license)].join(' · '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: KijiColors.muted),
    ),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => FreeAlbumScreen(identifier: album.identifier, title: album.title)),
    ),
  );
}

/// Un disco: licencia, enlace, descargar y sus canciones.
class FreeAlbumScreen extends ConsumerWidget {
  const FreeAlbumScreen({super.key, required this.identifier, required this.title});

  final String identifier;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(freeMusicAlbumProvider(identifier));
    return Scaffold(
      appBar: AppBar(title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _Message(
          text: tx.noSePudoConsultarElArchivo,
          onRetry: () => ref.invalidate(freeMusicAlbumProvider(identifier)),
        ),
        data: (album) => album == null || album.tracks.isEmpty
            ? _Message(text: tx.discoSinFlacLibre)
            : _AlbumBody(detail: album),
      ),
    );
  }
}

class _AlbumBody extends ConsumerWidget {
  const _AlbumBody({required this.detail});
  final ArchiveAlbumDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = detail.album;
    final downloads = ref.watch(archiveDownloadsProvider);
    final progress = downloads.progress[album.identifier];
    final saved = detail.tracks.where((t) => downloads.saved.containsKey(t.id)).length;
    final all = saved == detail.tracks.length;
    final size = detail.tracks.fold<int>(0, (sum, t) => sum + (t.sizeBytes ?? 0));
    List<Track> playable() => [for (final t in detail.tracks) downloads.saved[t.id]?.track ?? t];

    Future<void> download() async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        final count = await ref.read(archiveDownloadsProvider.notifier).downloadAlbum(detail);
        if (count > 0) messenger.showSnackBar(SnackBar(content: Text(tx.discoDescargado(count))));
      } catch (error) {
        debugPrint('=== MUSICA LIBRE: la descarga se cortó: $error ===');
        messenger.showSnackBar(SnackBar(content: Text(tx.laDescargaSeCorto)));
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                album.coverUrl,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(width: 120, height: 120, color: KijiColors.surface),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(album.title, style: KijiText.title(size: 20)),
                  if (album.creator.isNotEmpty) Text(album.creator, style: TextStyle(color: KijiColors.muted)),
                  const SizedBox(height: 6),
                  Text(
                    [
                      'FLAC${detail.bitDepth24 ? ' · 24-bit' : ''}', // l10n-ignore
                      tx.nCanciones(detail.tracks.length),
                      if (size > 0) formatBytes(size),
                      if (album.year != null) album.year!,
                    ].join(' · '),
                    style: KijiText.mono(size: 11, color: KijiColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Glass(
          blur: false,
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            children: [
              Icon(Icons.copyright_outlined, color: KijiColors.cyan),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tx.licenciaDelDisco(licenseLabel(album.license)),
                  key: const Key('free-album-license'),
                ),
              ),
              TextButton(onPressed: () => _openLink(album.license.link), child: Text(tx.verLicencia)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: const Key('free-album-play'),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(tx.reproducir),
              onPressed: () => ref.read(playbackProvider.notifier).playQueue(playable(), from: album.title),
            ),
            if (progress != null)
              OutlinedButton.icon(
                key: const Key('free-album-cancel'),
                icon: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(value: progress, strokeWidth: 2),
                ),
                label: Text('${(progress * 100).round()} % · ${tx.cancelar}'),
                onPressed: () => ref.read(archiveDownloadsProvider.notifier).cancel(album.identifier),
              )
            else if (all)
              OutlinedButton.icon(
                key: const Key('free-album-remove'),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(tx.borrarDescarga),
                onPressed: () => ref.read(archiveDownloadsProvider.notifier).removeAlbum(album.identifier),
              )
            else
              OutlinedButton.icon(
                key: const Key('free-album-download'),
                icon: const Icon(Icons.download_rounded),
                label: Text(saved > 0 ? tx.descargarLasQueFaltan : tx.descargarFlac),
                onPressed: download,
              ),
            TextButton.icon(
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(tx.verEnInternetArchive),
              onPressed: () => _openLink(album.pageUrl),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final (index, track) in detail.tracks.indexed)
          ListTile(
            key: Key('free-track-$index'),
            contentPadding: EdgeInsets.zero,
            leading: SizedBox(
              width: 32,
              child: Center(
                child: downloads.saved.containsKey(track.id)
                    ? Icon(Icons.download_done_rounded, size: 18, color: KijiColors.cyan)
                    : Text('${track.trackNumber ?? index + 1}', style: KijiText.mono(size: 12, color: KijiColors.muted)),
              ),
            ),
            title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(track.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: KijiColors.muted)),
            trailing: track.durationMs > 0 ? Text(_duration(track.durationMs), style: KijiText.mono(size: 11)) : null,
            onTap: () => ref.read(playbackProvider.notifier).playQueue(playable(), startIndex: index, from: album.title),
          ),
      ],
    );
  }
}

String _duration(int ms) {
  final seconds = ms ~/ 1000;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

