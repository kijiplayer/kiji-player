// La portada llena el cuadro sin verse borrosa, sea cual sea la forma de la foto. Imágenes inventadas.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kiji_player/utils/cover_image.dart';

void main() {
  test('El lado corto queda al tamaño del cuadro; una chica no se agranda', () {
    (int?, int?) target(int w, int h) {
      final t = CoverImage.targetFor(w, h, 300);
      return (t.width, t.height);
    }

    expect(target(1200, 1200), (null, 300));
    expect(target(1280, 720), (null, 300), reason: 'apaisada: manda el alto');
    expect(target(600, 1500), (300, null), reason: 'vertical: manda el ancho');
    expect(target(120, 90), (120, 90));
  });

  testWidgets('Una foto vertical se decodifica al ancho del cuadro', (tester) async {
    final dir = Directory.systemTemp.createTempSync('kiji_vertical_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/alta.png')..writeAsBytesSync(img.encodePng(img.Image(width: 200, height: 500)));
    final provider = CoverImage(FileImage(file), side: 100);
    ui.Image? image;
    await tester.runAsync(() async {
      final stream = provider.resolve(ImageConfiguration.empty);
      stream.addListener(ImageStreamListener((info, _) => image = info.image));
      for (var i = 0; i < 50 && image == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect((image?.width, image?.height), (100, 250));
    // La misma foto al mismo tamaño comparte lugar en la memoria.
    expect(
      await provider.obtainKey(ImageConfiguration.empty),
      await CoverImage(FileImage(file), side: 100).obtainKey(ImageConfiguration.empty),
    );
  });
}
