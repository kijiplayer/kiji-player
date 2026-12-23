// Manifiesto de Android: lo que no se puede perder sin romper algo en algún teléfono.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android 10 puede abrir la música local por su ruta (requestLegacyExternalStorage)', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final application = RegExp(r'<application[^>]*>', dotAll: true).firstMatch(manifest)!.group(0)!;
    expect(application, contains('android:requestLegacyExternalStorage="true"'));
  });

  // QA 1.0 (Android): con HTTP prohibido, un Navidrome o un WebDAV de la casa se agregaba bien y no sonaba nunca.
  test('HTTP: sirve para los servidores propios; YouTube, GitHub e Internet Archive, siempre con HTTPS', () {
    final config = File('android/app/src/main/res/xml/network_security_config.xml').readAsStringSync();
    expect(config, contains('<base-config cleartextTrafficPermitted="true"'));
    final strict = RegExp(r'<domain-config cleartextTrafficPermitted="false">.*?</domain-config>', dotAll: true)
        .firstMatch(config)!
        .group(0)!;
    for (final domain in ['youtube.com', 'googlevideo.com', 'googleapis.com', 'githubusercontent.com', 'archive.org']) {
      expect(strict, contains('<domain includeSubdomains="true">$domain</domain>'));
    }
  });
}
