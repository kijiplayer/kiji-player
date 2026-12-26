// Cliente SMB2 propio (lib/features/remote/data/smb2/). Los cálculos se comparan con los ejemplos publicados (RFC 1320 y
// [MS-NLMP] 4.2.4); la conexión, contra un servidor real si hay QA_SMB (en la nube: .github/workflows/qa-pc.yml):
//   QA_SMB=smb://servidor/Musica QA_SMB_USER=... QA_SMB_PASS=... QA_SMB_SHA=<sha256 de «Marea/Faro de vidrio/01 - Marea baja.flac»>
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/remote/data/smb2/ntlm.dart';
import 'package:kiji_player/features/remote/data/smb2/smb2.dart';
import 'package:kiji_player/features/remote/data/smb_client.dart';
import 'package:kiji_player/features/remote/domain/media_server.dart';
import 'package:kiji_player/features/remote/presentation/servers_screen.dart' show connectionProblem;
import 'package:kiji_player/l10n/l10n.dart';

String _hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
Uint8List _bytes(String hex) =>
    Uint8List.fromList([for (var i = 0; i < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)]);

void main() {
  test('MD4 (RFC 1320)', () {
    expect(_hex(md4([])), '31d6cfe0d16ae931b73c59d7e0c089c0');
    expect(_hex(md4(ascii.encode('abc'))), 'a448017aaf21d8525fc10ae87aa6729d');
    expect(
      _hex(md4(ascii.encode('12345678901234567890123456789012345678901234567890123456789012345678901234567890'))),
      'e33b4ddc9c38f2199c3e7b164fcc0536',
    );
  });

  test('NTLMv2 ([MS-NLMP] 4.2.4)', () {
    expect(_hex(ntlmV2Key('User', 'Domain', 'Password')), '0c868a403bfd7a93a3001ef22ef02e3f');
    // Desafío del ejemplo: 0123456789abcdef, con «Domain» y «Server» como datos del destino.
    final info = _bytes('02000c0044006f006d00610069006e0001000c005300650072007600650072000000' '0000');
    final challenge = Uint8List(48 + info.length)
      ..setAll(0, [...ascii.encode('NTLMSSP'), 0, 2])
      ..setAll(20, _bytes('33828ae2'))
      ..setAll(24, _bytes('0123456789abcdef'))
      ..setAll(48, info);
    ByteData.sublistView(challenge)
      ..setUint16(40, info.length, Endian.little)
      ..setUint32(44, 48, Endian.little);
    final answer = ntlmAuthenticate(
      challenge,
      user: 'User',
      domain: 'Domain',
      password: 'Password',
      clientChallenge: _bytes('aaaaaaaaaaaaaaaa'),
      fileTime: 0,
    );
    expect(_hex(answer.sessionKey), '8de40ccadbc14a82f15cb0ad0de95ca3');
    final data = ByteData.sublistView(answer.message);
    final nt = data.getUint32(24, Endian.little);
    expect(_hex(answer.message.sublist(nt, nt + 16)), '68cd0ab851e51c96aabc927bebef6a1c');
    final lm = data.getUint32(16, Endian.little);
    expect(_hex(answer.message.sublist(lm, lm + 24)), '86c35097ac9cec102554764a57cccc19aaaaaaaaaaaaaaaa');
    expect(findNtlm(spnegoResponse(answer.message)), answer.message);
  });

  test('Los errores del servidor, en palabras simples', () {
    expect(connectionProblem(const Smb2Exception(0xC000006D, 'x')), tx.usuarioOContrasenaIncorrectos);
    expect(connectionProblem(const Smb2Exception(0xC00000CC, 'x')), tx.carpetaNoEncontrada);
    expect(connectionProblem(const Smb2Closed('x')), tx.noSePudoConectarAlServidor);
  });

  group('servidor real', () {
    final env = Platform.environment;
    final server = MediaServer(
      id: 'smb',
      kind: ServerKind.smb,
      name: 'Prueba',
      url: env['QA_SMB'] ?? '',
      username: env['QA_SMB_USER'] ?? '',
    );
    final password = env['QA_SMB_PASS'] ?? '';
    final skip = server.url.isEmpty ? 'Sin servidor de prueba (QA_SMB)' : false;

    Future<Uint8List> read(SmbClient client, String path, [int? start, int? end]) async {
      final response = await (await client.source(path)).request(start, end);
      final out = BytesBuilder(copy: false);
      await response.stream.forEach((part) => out.add(part is Uint8List ? part : Uint8List.fromList(part)));
      return out.takeBytes();
    }

    test('entrar, listar y leer', () async {
      await expectLater(
        SmbClient(server, 'mala').ping(),
        throwsA(isA<Smb2Exception>().having((e) => e.badCredentials, 'usuario o contraseña', isTrue)),
      );
      final client = SmbClient(server, password);
      expect((await client.list('/')).map((e) => e.name), contains('Musica'));
      expect((await client.list(client.rootPath)).where((e) => e.isFolder).map((e) => e.name), ['Corazón & Compañía', 'Marea']);
      final album = await client.list('${client.rootPath}/Marea/Faro de vidrio');
      expect(album.map((e) => e.track!.title), ['Marea baja', 'Linternas', 'Terciopelo', 'Orilla']);
      await expectLater(
        client.list('${client.rootPath}/No existe'),
        throwsA(isA<Smb2Exception>().having((e) => e.notFound, 'no existe', isTrue)),
      );
      final path = album.first.track!.audioUrl;
      final watch = Stopwatch()..start();
      final all = await read(client, path);
      debugPrint('=== SMB: ${all.length} bytes en ${watch.elapsedMilliseconds} ms ===');
      expect('${sha256.convert(all)}', env['QA_SMB_SHA'], reason: 'el archivo llega entero y sin cambios');
      for (final (from, to) in [(0, 10), (65535, 65600), (all.length ~/ 2, all.length ~/ 2 + 300000), (all.length - 7, all.length)]) {
        expect(await read(client, path, from, to), all.sublist(from, to), reason: 'de $from a $to');
      }
      final many = await Future.wait([for (var i = 0; i < 12; i++) read(client, path, i * 100000, i * 100000 + 400000)]);
      for (final (i, bytes) in many.indexed) {
        expect(bytes, all.sublist(i * 100000, i * 100000 + 400000), reason: 'lectura a la vez $i');
      }
      // Dejar de leer a mitad (cambiar de canción) muchas veces no agota nada.
      for (var i = 0; i < 60; i++) {
        await (await (await client.source(path)).request(i * 1000)).stream.first;
      }
      expect(await read(client, path, 5, 25), all.sublist(5, 25));
      await client.close();
      // Cerrado y vuelto a usar: entra otra vez solo.
      expect(await read(client, path, 0, 4), all.sublist(0, 4));
      await client.close();
    }, skip: skip);

    test('una carpeta con miles de archivos', () async {
      final client = SmbClient(server, password);
      final many = await client.list('${client.rootPath}/Marea/.muchos');
      expect(many.length, 3000);
      expect(many.map((e) => e.track!.title).toSet().length, 3000);
      await client.close();
    }, skip: skip == false && env['QA_SMB_MUCHOS'] == null ? 'Sin la carpeta grande' : skip);

    test('si el servidor se reinicia a mitad de la canción, sigue sin perder nada', () async {
      final client = SmbClient(server, password);
      final album = await client.list('${client.rootPath}/Marea/Faro de vidrio');
      final path = album.first.track!.audioUrl;
      final out = BytesBuilder();
      var cut = false;
      await for (final part in (await (await client.source(path)).request()).stream) {
        out.add(part);
        if (!cut && out.length > 500000) {
          cut = true;
          final result = await Process.run('sudo', ['sh', '-c', env['QA_SMB_CORTAR']!]);
          expect(result.exitCode, 0, reason: '${result.stderr}');
        }
      }
      expect('${sha256.convert(out.takeBytes())}', env['QA_SMB_SHA']);
      await client.close();
    }, skip: skip == false && env['QA_SMB_CORTAR'] == null ? 'Sin cómo cortar' : skip);
  });
}
