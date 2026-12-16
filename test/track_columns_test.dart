// Listas en columnas (1.0): en una ventana de PC, título y artista, álbum y duración; en el teléfono,
// la fila de siempre. Canciones inventadas.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/widgets/track_columns.dart';

const _track = Track(
  id: 'a',
  title: 'Glass Harbor',
  artist: 'The Velvet Tides',
  album: 'Low Tide Lights',
  coverColor: Color(0xFF7C5CFF),
  audioUrl: '',
  durationMs: 214000,
  source: TrackSource.local,
);

Widget _app(double width, Widget child) => ProviderScope(
  child: MediaQuery(
    data: MediaQueryData(size: Size(width, 800)),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('es'),
      home: Scaffold(
        body: Builder(
          builder: (context) => Column(children: [Text(useTrackColumns(context) ? 'columnas' : 'fila'), child]),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('en la PC: encabezado y fila con álbum y duración', (tester) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        1400,
        const Column(
          children: [
            TrackColumnsHeader(),
            ListTile(title: TrackColumnsRow(track: _track)),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('columnas'), findsOneWidget);
    expect(find.byKey(const Key('track-columns-header')), findsOneWidget);
    expect(find.text('ÁLBUM'), findsOneWidget);
    expect(find.text('Glass Harbor'), findsOneWidget);
    expect(find.text('The Velvet Tides'), findsOneWidget);
    expect(find.text('Low Tide Lights'), findsOneWidget);
    expect(find.text('3:34'), findsOneWidget);
  });

  testWidgets('en el teléfono no hay columnas', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(400, const SizedBox()));
    expect(find.text('fila'), findsOneWidget);
  });

  testWidgets('sin álbum ni duración muestra una raya', (tester) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const bare = Track(
      id: 'b',
      title: 'Paper Moons',
      artist: 'Nadia Lune',
      coverColor: Color(0xFF00C2D1),
      audioUrl: '',
      source: TrackSource.local,
    );
    await tester.pumpWidget(_app(1400, const ListTile(title: TrackColumnsRow(track: bare))));
    expect(find.text('—'), findsNWidgets(2));
  });
}
