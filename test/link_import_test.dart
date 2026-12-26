import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiji_player/features/import/domain/imported.dart';

import 'package:kiji_player/features/import/data/link_import.dart';
import 'package:kiji_player/features/yt_music/data/ytm_client.dart';

// Páginas inventadas con la misma forma que las reales (datos inventados).
String _spotify({int repeat = 1}) {
  final data = {
    'props': {
      'pageProps': {
        'state': {
          'data': {
            'entity': {
              'name': 'Lista Inventada',
              'trackList': [
                for (var i = 0; i < repeat; i++) ...[
                  {'title': 'Glass Harbor', 'subtitle': 'The Velvet Tides', 'duration': 201000},
                  {'title': 'Slow Comet', 'subtitle': 'Aurelio Fen, Mira Solenne', 'duration': 254000},
                ],
              ],
            },
          },
        },
      },
    },
  };
  return '<html><script id="__NEXT_DATA__" type="application/json">${jsonEncode(data)}</script></html>';
}

String _apple({bool withPageData = true}) {
  final page = {
    'data': [
      {
        'sections': [
          {
            'items': [
              {'title': 'Lemon Static', 'artistName': 'June Arbor', 'duration': 213000},
              {'title': 'Orbit of You', 'artistName': 'Lumen Drive', 'duration': 236000},
            ],
          },
        ],
      },
    ],
  };
  final ld = {
    '@type': 'MusicPlaylist',
    'name': 'Lista de Apple Inventada',
    'track': [
      {'@type': 'MusicRecording', 'name': 'Lemon Static', 'duration': 'PT3M33S'},
      {'@type': 'MusicRecording', 'name': 'Orbit of You', 'duration': 'PT3M56S', 'byArtist': {'name': 'Lumen Drive'}},
    ],
  };
  return '<html>'
      '${withPageData ? '<script type="application/json" id="serialized-server-data">${jsonEncode(page)}</script>' : ''}'
      '<script type="application/ld+json">${jsonEncode(ld)}</script></html>';
}

String _soundcloud() {
  final hydration = [
    {'hydratable': 'user', 'data': {'username': 'otro'}},
    {
      'hydratable': 'playlist',
      'data': {
        'title': 'Set Inventado',
        'tracks': [
          {'title': 'Neon Rainfall', 'user': {'username': 'kaiyo_lanterns'}, 'duration': 187000},
          {'id': 12345}, // solo el id: sin claves no se puede leer
        ],
      },
    },
  ];
  return '<html><script>window.__sc_hydration = ${jsonEncode(hydration)};</script></html>';
}

/// Responde con [body] (o falla con [status]) y anota qué dirección se pidió. Sin red.
class _FakePage implements HttpClientAdapter {
  _FakePage(this.body, {this.status = 200});
  final String body;
  final int status;
  final urls = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    urls.add(options.uri.toString());
    return ResponseBody.fromString(body, status, headers: {Headers.contentTypeHeader: ['text/html']});
  }

  @override
  void close({bool force = false}) {}
}

/// Una playlist inventada de 230 canciones en tres páginas, como las manda YouTube Music. La primera trae al pie
/// otra lista (relacionadas) con su propia marca, que no hay que seguir.
class _FakeYouTube implements HttpClientAdapter {
  _FakeYouTube({this.failAt});

  final String? failAt;
  final asked = <String>[];

  Map<String, dynamic> _row(int n) => {
    'musicResponsiveListItemRenderer': {
      'playlistItemData': {'videoId': 'inventado${'$n'.padLeft(2, '0')}'},
      'flexColumns': [
        for (final text in ['Canción $n', 'Grupo Inventado'])
          {
            'musicResponsiveListItemFlexColumnRenderer': {
              'text': {
                'runs': [
                  {'text': text},
                ],
              },
            },
          },
      ],
    },
  };

  Map<String, dynamic> _next(String token) => {
    'continuationItemRenderer': {
      'continuationEndpoint': {
        'continuationCommand': {'token': token},
      },
    },
  };

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final body = options.data as Map;
    final what = '${body['browseId'] ?? body['continuation'] ?? body['playlistId']}';
    asked.add(what);
    if (what == failAt) return ResponseBody.fromString('{}', 404);
    final json = switch (what) {
      'VLPLinventada' => {
        'contents': {
          'tabs': {
            'musicResponsiveHeaderRenderer': {
              'title': {
                'runs': [
                  {'text': 'Mareas Inventadas'},
                ],
              },
            },
          },
          'secondaryContents': {
            'sectionListRenderer': {
              'continuations': [
                {
                  'nextContinuationData': {'continuation': 'relacionadas'},
                },
              ],
              'contents': [
                {
                  'musicPlaylistShelfRenderer': {
                    'contents': [for (var i = 0; i < 100; i++) _row(i), _next('pag-1')],
                  },
                },
              ],
            },
          },
        },
      },
      'pag-1' || 'pag-2' => {
        'onResponseReceivedActions': [
          {
            'appendContinuationItemsAction': {
              'continuationItems': [
                if (what == 'pag-1') ...[for (var i = 100; i < 200; i++) _row(i), _next('pag-2')] else for (var i = 200; i < 230; i++) _row(i),
              ],
            },
          },
        ],
      },
      _ => {
        'contents': {
          'playlistPanelVideoRenderer': {
            'videoId': 'inventadoXX',
            'title': {
              'runs': [
                {'text': 'Canción de la cola'},
              ],
            },
          },
        },
      },
    };
    return ResponseBody.fromString(jsonEncode(json), 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('Enlace de Spotify: pide la página pública del reproductor y arma la playlist', () async {
    final fake = _FakePage(_spotify());
    final link = parsePlaylistLink('https://open.spotify.com/playlist/37i9dQZF1DXinventado?si=x')!;
    final bundle = await fetchLinkBundle(link, dio: Dio()..httpClientAdapter = fake);
    expect(fake.urls.single, 'https://open.spotify.com/embed/playlist/37i9dQZF1DXinventado');
    expect(bundle.playlists.single.name, 'Lista Inventada');
    expect(bundle.playlists.single.songs.map((s) => s.title), ['Glass Harbor', 'Slow Comet']);
  });

  // QA 1.0 en Android: una de 100 se importaba cortada a 50, sin avisar, y con el nombre «YouTube Music».
  test('Enlace de YouTube Music: todas las páginas y el nombre de la playlist', () async {
    final yt = _FakeYouTube();
    final link = parsePlaylistLink('https://music.youtube.com/playlist?list=PLinventada')!;
    final bundle = await fetchLinkBundle(link, youtube: YtMusicClient(adapter: yt));
    expect(bundle.playlists.single.name, 'Mareas Inventadas');
    expect(bundle.playlists.single.songs, hasLength(230));
    expect(yt.asked, ['VLPLinventada', 'pag-1', 'pag-2']);
  });

  test('Enlace de YouTube Music: si una página falla no se da por completa', () async {
    final link = parsePlaylistLink('https://music.youtube.com/playlist?list=PLinventada')!;
    await expectLater(
      fetchLinkBundle(link, youtube: YtMusicClient(adapter: _FakeYouTube(failAt: 'pag-2'))),
      throwsA(isA<ImportFormatException>()),
    );
  });

  test('Enlace de una «mix» (sin página propia): sale de la cola', () async {
    final link = parsePlaylistLink('https://music.youtube.com/playlist?list=RDinventada')!;
    final bundle = await fetchLinkBundle(link, youtube: YtMusicClient(adapter: _FakeYouTube(failAt: 'VLRDinventada')));
    expect(bundle.playlists.single.songs.single.title, 'Canción de la cola');
  });

  test('Si la página pública puede venir cortada, se avisa (Cero Sorpresas)', () async {
    Future<bool> cut(String url, String page) async =>
        (await fetchLinkBundle(parsePlaylistLink(url)!, dio: Dio()..httpClientAdapter = _FakePage(page))).maybeCut;
    const spotify = 'https://open.spotify.com/playlist/37inventada';
    expect(await cut(spotify, _spotify()), isFalse);
    expect(await cut(spotify, _spotify(repeat: 50)), isTrue, reason: '100 justas: puede haber más');
    expect(await cut('https://soundcloud.com/alguien/sets/set-inventado', _soundcloud()), isTrue);
  });

  test('Página caída o sin canciones: un mensaje simple, nunca un error técnico', () async {
    final link = parsePlaylistLink('https://soundcloud.com/alguien/sets/set-inventado')!;
    for (final fake in [_FakePage('caído', status: 503), _FakePage('<html></html>')]) {
      await expectLater(
        fetchLinkBundle(link, dio: Dio()..httpClientAdapter = fake),
        throwsA(isA<ImportFormatException>()),
      );
    }
  });

  test('Reconoce los enlaces públicos de playlist (y nada más)', () {
    expect(parsePlaylistLink('https://music.youtube.com/playlist?list=PLinventada')!.id, 'PLinventada');
    expect(parsePlaylistLink('https://www.youtube.com/watch?v=abc&list=PLotra')!.source, LinkSource.youtube);
    expect(parsePlaylistLink('https://open.spotify.com/playlist/37inventada?si=x')!.id, '37inventada');
    expect(parsePlaylistLink('https://open.spotify.com/intl-es/playlist/abc')!.id, 'abc');
    expect(parsePlaylistLink('https://music.apple.com/ar/playlist/algo/pl.inventada')!.source, LinkSource.appleMusic);
    expect(parsePlaylistLink('https://m.soundcloud.com/alguien/sets/inventado')!.url, startsWith('https://soundcloud.com/'));
    for (final bad in [
      'hola',
      'https://open.spotify.com/track/123',
      'https://www.youtube.com/watch?v=abc',
      'ftp://open.spotify.com/playlist/x',
      'https://soundcloud.com/alguien/una-cancion',
    ]) {
      expect(parsePlaylistLink(bad), isNull, reason: bad);
    }
  });

  test('Spotify: nombre, títulos, artistas y duración de la página pública', () {
    final pl = parseSpotifyEmbed(_spotify());
    expect(pl.name, 'Lista Inventada');
    expect(pl.songs.map((s) => (s.title, s.artist, s.durationMs)), [
      ('Glass Harbor', 'The Velvet Tides', 201000),
      ('Slow Comet', 'Aurelio Fen, Mira Solenne', 254000),
    ]);
    expect(parseSpotifyEmbed('<html>sin datos</html>').songs, isEmpty);
  });

  test('Apple Music: de los datos de la página o, si no, del JSON-LD', () {
    final pl = parseAppleMusicPage(_apple());
    expect(pl.name, 'Lista de Apple Inventada');
    expect(pl.songs.map((s) => (s.title, s.artist, s.durationMs)), [
      ('Lemon Static', 'June Arbor', 213000),
      ('Orbit of You', 'Lumen Drive', 236000),
    ]);
    final ld = parseAppleMusicPage(_apple(withPageData: false));
    expect(ld.songs.map((s) => (s.title, s.durationMs)), [('Lemon Static', 213000), ('Orbit of You', 236000)]);
    expect(ld.songs.last.artist, 'Lumen Drive');
    expect(isoDurationMs('PT1H2M3S'), 3723000);
    expect(isoDurationMs('raro'), isNull);
  });

  test('SoundCloud: las canciones completas de la página (las que solo traen id, no)', () {
    final pl = parseSoundCloudPage(_soundcloud());
    expect(pl.name, 'Set Inventado');
    final readable = pl.songs.where((s) => s.isUsable);
    expect(readable.single.title, 'Neon Rainfall');
    expect(readable.single.artist, 'kaiyo_lanterns');
    expect(pl.songs, hasLength(2), reason: 'la que no se puede leer se cuenta, para avisar que falta');
  });
}
