// Carpeta compartida por SMB contra un servidor DE VERDAD: navegar, sonar, saltar y pasar de canción, con la app real.
//   QA_SMB=smb://servidor/Musica QA_SMB_USER=... QA_SMB_PASS=... QA_SMB_SHA=<sha256 de «Marea/Faro de vidrio/01 - Marea baja.flac»>
// En la nube (.github/workflows/qa-android.yml): Samba en Linux desde un emulador de Android, y una carpeta compartida de
// Windows desde la app de Windows. Música inventada (tonos). Sin QA_SMB no corre.
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:kiji_player/features/remote/data/remote_browser.dart';
import 'package:kiji_player/features/remote/data/server_store.dart';
import 'package:kiji_player/features/remote/data/smb_client.dart';
import 'package:kiji_player/features/remote/domain/media_server.dart';
import 'package:kiji_player/features/remote/presentation/servers_screen.dart';
import 'package:kiji_player/providers/playback_provider.dart';

import 'support/demo_app.dart';
import 'support/qa_app.dart';
import 'support/qa_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.prefetchPlaylist = true;
  JustAudioMediaKit.ensureInitialized(windows: true, linux: true);
  demoRoot = Directory('${Directory.systemTemp.path}/kiji_smb');
  final url = qaEnv['QA_SMB'] ?? '';
  final server = MediaServer(
    id: 'smbprueba1',
    kind: ServerKind.smb,
    name: 'Carpeta de prueba',
    url: url,
    username: qaEnv['QA_SMB_USER'] ?? '',
  );
  final password = qaEnv['QA_SMB_PASS'] ?? '';

  testWidgets('SMB: navegar y leer por partes', (tester) async {
    if (url.isEmpty) return markTestSkipped('Sin servidor de prueba (QA_SMB)');
    await tester.runAsync(() async {
      // Una contraseña mala no entra.
      await expectLater(SmbClient(server, 'mala').ping().timeout(const Duration(seconds: 20)), throwsA(anything));

      final client = SmbClient(server, password);
      await client.ping();
      final top = await client.list(client.rootPath);
      expect(top.where((e) => e.isFolder).map((e) => e.name), ['Corazón & Compañía', 'Marea']);
      final album = await client.list('${client.rootPath}/Marea/Faro de vidrio');
      expect(album.map((e) => e.track!.title), ['Marea baja', 'Linternas', 'Terciopelo', 'Orilla']);
      expect(album.first.track!.artist, 'Marea');
      expect(album.first.track!.album, 'Faro de vidrio');
      // Tildes, eñes y símbolos en las carpetas y los archivos.
      final accents = await client.list('${client.rootPath}/Corazón & Compañía/Año #1');
      expect(accents.single.track!.title, 'Canción ñandú (50%)');

      Future<Uint8List> read(String path, [int? start, int? end]) async {
        final response = await (await client.source(path)).request(start, end);
        final out = BytesBuilder(copy: false);
        await response.stream.forEach(out.add);
        return out.takeBytes();
      }

      final path = album.first.track!.audioUrl;
      final watch = Stopwatch()..start();
      final all = await read(path);
      debugPrint('=== SMB: ${all.length} bytes en ${watch.elapsedMilliseconds} ms ===');
      expect(all.length, album.first.track!.sizeBytes);
      expect('${sha256.convert(all)}', qaEnv['QA_SMB_SHA'], reason: 'el archivo llega entero y sin cambios');
      for (final (from, to) in [(0, 10), (65535, 65600), (all.length ~/ 2, all.length ~/ 2 + 300000), (all.length - 7, all.length)]) {
        expect(await read(path, from, to), all.sublist(from, to), reason: 'de $from a $to');
      }
      // Varias lecturas a la vez, como cuando se salta mientras se baja la siguiente.
      final many = await Future.wait([for (var i = 0; i < 6; i++) read(path, i * 100000, i * 100000 + 70000)]);
      for (final (i, bytes) in many.indexed) {
        expect(bytes, all.sublist(i * 100000, i * 100000 + 70000), reason: 'lectura a la vez $i');
      }
      expect(await read(accents.single.track!.audioUrl), hasLength(accents.single.track!.sizeBytes!));
      await client.close();
    });
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('SMB: suena, salta y pasa a la siguiente', (tester) async {
    if (url.isEmpty) return markTestSkipped('Sin servidor de prueba (QA_SMB)');
    final app = await QaApp.start(tester, 'smb', size: const Size(412, 915), seed: false, online: true);
    Future<void> until(bool Function() done, String what, {int seconds = 25}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (!done()) {
        if (DateTime.now().isAfter(end)) {
          final p = app.container.read(playbackProvider);
          fail('no pasó: $what (${p.track?.title}, ${p.position}, sonando ${p.isPlaying})');
        }
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
      }
    }

    PlaybackState now() => app.container.read(playbackProvider);
    expect(await tester.runAsync(() => app.container.read(serversProvider.notifier).save(server, password: password)), isTrue,
        reason: 'la contraseña se guarda cifrada');

    // En la app: Servidores → la carpeta → Marea → Faro de vidrio.
    ServersScreen.open(qaContext).ignore();
    await until(() => find.text('Carpeta de prueba').evaluate().isNotEmpty, 'el servidor en la lista');
    for (final step in ['Carpeta de prueba', 'Marea', 'Faro de vidrio']) {
      await app.settle(10);
      await tester.tap(find.text(step).last);
      final next = {'Carpeta de prueba': 'Marea', 'Marea': 'Faro de vidrio', 'Faro de vidrio': 'Marea baja'}[step]!;
      await until(() => find.text(next).evaluate().isNotEmpty, 'abrir $step');
    }
    await app.settle(10);
    await tester.tap(find.text('Marea baja').last);
    await until(() => now().isPlaying && now().position > const Duration(seconds: 1), 'suena la primera (FLAC)');
    expect(now().track!.title, 'Marea baja');
    expect(now().duration.inSeconds, inInclusiveRange(89, 91));

    for (final target in [60, 15, 80]) {
      await tester.runAsync(() => app.player.seekTo(Duration(seconds: target)));
      await until(() => now().position.inSeconds >= target && now().position.inSeconds < target + 6, 'salta a $target s');
      final from = now().position;
      await until(() => now().position > from + const Duration(seconds: 1), 'sigue sonando desde $target s');
    }
    // El final de una y el principio de la otra (otro formato).
    await until(() => now().track!.title == 'Linternas' && now().position > const Duration(milliseconds: 700),
        'pasa sola a la siguiente (MP3)', seconds: 40);
    await tester.runAsync(app.player.nextTrack);
    await until(() => now().track!.title == 'Terciopelo' && now().position > const Duration(seconds: 1), 'la tercera (OGG)');
    await tester.runAsync(app.player.nextTrack);
    await until(() => now().track!.title == 'Orilla' && now().position > const Duration(seconds: 1), 'la cuarta (M4A)');
    await tester.runAsync(() => app.player.seekTo(const Duration(seconds: 50)));
    await until(() => now().position.inSeconds >= 51, 'salta en un M4A');
    // En pausa y otra vez: la conexión sigue viva.
    await tester.runAsync(app.player.pause);
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 5)));
    final at = now().position;
    await tester.runAsync(app.player.play);
    await until(() => now().position > at + const Duration(seconds: 1), 'sigue después de la pausa');

    final errors = await app.close();
    expect(errors, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('SMB: el servidor entero (sin carpeta en la dirección) muestra lo compartido', (tester) async {
    if (url.isEmpty) return markTestSkipped('Sin servidor de prueba (QA_SMB)');
    await tester.runAsync(() async {
      final root = Uri.parse(url);
      final browser = await RemoteBrowser.of(server.copyWith(url: 'smb://${root.host}'), password);
      final shares = await browser.list(browser.root);
      expect(shares.map((e) => e.name), contains(root.pathSegments.first));
      await browser.close();
    });
  }, timeout: const Timeout(Duration(minutes: 1)));
}
