// Sin internet la carátula no llega; al volver, aparece sola (sin cambiar de pantalla). Una que no
// existe (404) no se vuelve a pedir. Canción inventada, sin red de verdad.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/customize/data/artwork_cache.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/widgets/album_cover.dart';
import 'package:kiji_player/widgets/kiji_logo.dart';

class _Net extends HttpOverrides {
  int asked = 0;
  bool online = false;
  bool missing = false;

  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(this);
}

class _Client implements HttpClient {
  _Client(this.net);
  final _Net net;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    net.asked++;
    if (!net.online && !net.missing) throw const SocketException('sin internet');
    return _Request(net.missing ? 404 : 200);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Request implements HttpClientRequest {
  _Request(this.code);
  final int code;
  @override
  final HttpHeaders headers = _Headers();
  @override
  Future<HttpClientResponse> close() async => _Response(code);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Headers implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(this.statusCode);
  @override
  final int statusCode;
  @override
  int get contentLength => _png.length;
  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(_png).listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<void> _show(WidgetTester tester) => tester.pumpWidget(
  ProviderScope(
    overrides: [artworkFolderProvider.overrideWith((ref) => throw const FileSystemException('sin disco'))],
    child: const MaterialApp(
      home: TrackArtwork(
        track: Track(
          id: 'inventada',
          title: 'Glass Harbor',
          artist: 'The Velvet Tides',
          coverColor: Color(0xFF7C5CFF),
          audioUrl: '',
          source: TrackSource.remote,
          thumbnailUrl: 'https://example.com/portada.png',
        ),
        size: 200,
      ),
    ),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump();
  }
}

void main() {
  // Uno solo: `NetworkImage` se queda con el primer cliente HTTP que crea.
  final net = _Net();
  setUp(() {
    imageCache
      ..clear()
      ..clearLiveImages();
    net
      ..asked = 0
      ..online = false
      ..missing = false;
    HttpOverrides.global = net;
  });
  tearDown(() => HttpOverrides.global = null);

  testWidgets('Al volver internet, la portada aparece sola', (tester) async {
    await _show(tester);
    await _settle(tester);
    expect(find.byType(KijiLogo), findsOneWidget);
    expect(net.asked, 1);
    net.online = true;
    await tester.pump(const Duration(seconds: 11));
    await _settle(tester);
    expect(net.asked, 2);
    expect(find.byType(KijiLogo), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Una portada que no existe no se pide una y otra vez', (tester) async {
    net.missing = true;
    await _show(tester);
    await _settle(tester);
    await tester.pump(const Duration(minutes: 10));
    await _settle(tester);
    expect(net.asked, 1);
    expect(find.byType(KijiLogo), findsOneWidget);
  });
}
