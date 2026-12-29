import 'dart:async';

// Biblioteca 0.9 («una sola lista»): playlists a la vista, la música del dispositivo opcional,
// qué se ve lo elige el usuario y «Quitar descarga» en el menú de cada canción. Datos inventados.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/downloads/domain/downloaded_track.dart';
import 'package:kiji_player/features/local_library/presentation/library_home.dart';
import 'package:kiji_player/features/local_library/presentation/local_library_screen.dart';
import 'package:kiji_player/features/queue/presentation/track_actions.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/downloads_provider.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/providers/local_library_provider.dart';
import 'package:kiji_player/features/local_library/domain/local_exclusions.dart';
import 'package:kiji_player/features/local_library/domain/local_library_source.dart';

class _Settings extends SettingsNotifier {
  _Settings(this.initial);
  final AppSettings initial;
  @override
  AppSettings build() => initial;
  @override
  Future<void> update(AppSettings Function(AppSettings) change) async => state = change(state);
}

final _download = DownloadedTrack(
  videoId: 'inventado1',
  title: 'Glass Harbor',
  artist: 'The Velvet Tides',
  coverColor: const Color(0xFF7C5CFF),
  fileName: 'inventado1.m4a',
  sizeBytes: 3000000,
  downloadedAt: DateTime(2026, 11, 26),
);

class _Downloads extends DownloadsNotifier {
  @override
  DownloadsState build() => DownloadsState(completed: {'inventado1': _download}, loaded: true);
}

class _Idle extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState(
    track: null,
    isPlaying: false,
    position: Duration.zero,
    duration: Duration.zero,
    shuffleEnabled: false,
    isInitialized: false,
    queue: [],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );
}

class _Source implements LocalLibrarySource {
  int requests = 0;
  @override
  bool get usesFolders => false;
  @override
  Future<List<String>> folders() async => const [];
  @override
  Future<bool> hasAccess() async => requests > 0;
  @override
  Future<bool> requestAccess() async {
    requests++;
    return true;
  }

  @override
  Future<void> removeFolder(String folder) async {}
  @override
  Future<List<Track>> loadTracks({bool force = false, LocalExclusions exclusions = LocalExclusions.defaults}) async =>
      const [];
}

/// Android con el permiso negado. [canAsk]: si todavía puede mostrar el diálogo.
class _Denied extends _Source {
  bool canAsk = true;
  bool lastTime = false;
  bool granted = false;
  @override
  Future<bool> hasAccess() async => granted;
  @override
  Future<bool> requestAccess() async {
    // Su pantalla se abre un instante siempre, también cuando no muestra nada (así es en Android 10).
    WidgetsBinding.instance
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    if (lastTime) canAsk = false;
    return false;
  }
}

final _source = _Source();

void main() {
  setUp(() => setKijiLocale(const Locale('en')));
  tearDown(() => setKijiLocale(const Locale('es')));

  Future<ProviderContainer> pump(WidgetTester tester, AppSettings settings, {Widget? home}) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final c = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(() => _Settings(settings)),
        downloadsProvider.overrideWith(_Downloads.new),
        playbackProvider.overrideWith(_Idle.new),
        localLibrarySourceProvider.overrideWithValue(_source),
      ],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(home: Scaffold(body: home ?? const LibraryHome())),
      ),
    );
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> openMore(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('library-shortcut-more')));
    await tester.pumpAndSettle();
  }

  testWidgets('Playlists a la vista y, en «Más», el resto sin Artistas ni Álbumes de fábrica', (tester) async {
    await pump(tester, const AppSettings(phoneMusic: 'on'));
    expect(find.byKey(const Key('library-shortcut-artists')), findsOneWidget);
    await openMore(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('library-entry-songs')), findsOneWidget);
    expect(find.byKey(const Key('library-entry-downloads')), findsOneWidget);
    expect(find.byKey(const Key('library-entry-folders')), findsOneWidget);
    expect(find.byKey(const Key('library-entry-artists')), findsNothing);
    expect(find.byKey(const Key('library-entry-albums')), findsNothing);
  });

  testWidgets('La primera vez pregunta por la música del dispositivo; «No» quita Carpetas', (tester) async {
    final c = await pump(tester, const AppSettings());
    expect(find.byKey(const Key('phone-music-question')), findsOneWidget);
    await tester.tap(find.byKey(const Key('phone-music-no')));
    await tester.pumpAndSettle();
    expect(c.read(settingsProvider).phoneMusic, 'off');
    expect(find.byKey(const Key('phone-music-question')), findsNothing);
    expect(find.byKey(const Key('library-shortcut-songs')), findsOneWidget, reason: 'sin artistas: las canciones');
    await openMore(tester);
    expect(find.byKey(const Key('library-entry-folders')), findsNothing, reason: 'sin música del dispositivo');
    expect(find.byKey(const Key('library-entry-downloads')), findsOneWidget, reason: 'lo de Kiji sigue');
  });

  testWidgets('«Qué ver en la Biblioteca»: prender Artistas la agrega', (tester) async {
    final c = await pump(tester, const AppSettings(phoneMusic: 'on'));
    await openMore(tester);
    await tester.tap(find.byKey(const Key('library-choose-entries')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('entries-artists')));
    await tester.pumpAndSettle();
    expect(c.read(settingsProvider).libraryEntries, contains('artists'));
    Navigator.of(tester.element(find.byKey(const Key('entries-artists')))).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('library-entry-artists')), findsOneWidget);
  });

  testWidgets('El buscador de la Biblioteca encuentra lo descargado', (tester) async {
    await pump(tester, const AppSettings(phoneMusic: 'off'));
    await tester.tap(find.byKey(const Key('library-search')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('list-search')), 'glass');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('library-result-yt-inventado1')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('list-search')), 'nada que coincida');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('library-result-yt-inventado1')), findsNothing);
  });

  test('Los ajustes nuevos se guardan y vuelven', () {
    const s = AppSettings(phoneMusic: 'off', libraryEntries: ['songs', 'albums']);
    final back = AppSettings.fromJson(s.toJson());
    expect(back.phoneMusic, 'off');
    expect(back.libraryEntries, ['songs', 'albums']);
    expect(const AppSettings().phoneMusic, 'ask', reason: 'se pregunta la primera vez');
    expect(const AppSettings().libraryEntries, isNot(contains('artists')));
  });

  testWidgets('Menú de una canción descargada: «Remove download»; sin descargar: «Download»', (tester) async {
    late WidgetRef saved;
    await pump(
      tester,
      const AppSettings(),
      home: Consumer(
        builder: (context, ref, _) {
          saved = ref;
          return const SizedBox.expand();
        },
      ),
    );
    final context = tester.element(find.byType(SizedBox).last);
    unawaited(showTrackActions(context, saved, _download.toTrack()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('track-action-remove-download')), findsOneWidget);
    Navigator.of(tester.element(find.byKey(const Key('track-action-remove-download')))).pop();
    await tester.pumpAndSettle();

    const other = Track(
      id: 'yt-otra',
      title: 'Paper Lanterns',
      artist: 'Nadie Inventado',
      coverColor: Color(0xFF3DF5FF),
      audioUrl: '',
      source: TrackSource.youtube,
    );
    unawaited(showTrackActions(context, saved, other));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('track-action-download')), findsOneWidget);
  });

  testWidgets('«Conceder permiso» abre los ajustes si Android ya no pregunta, y no molesta si acaba de preguntar', (tester) async {
    var settings = 0;
    const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
    final source = _Denied();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'shouldShowRequestPermissionRationale') return source.canAsk;
      if (call.method == 'openAppSettings') settings++;
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _Settings(const AppSettings(phoneMusic: 'on'))),
          downloadsProvider.overrideWith(_Downloads.new),
          playbackProvider.overrideWith(_Idle.new),
          localLibrarySourceProvider.overrideWithValue(source),
        ],
        child: const MaterialApp(home: LocalLibraryScreen(section: LibraryTab.songs)),
      ),
    );
    await tester.pumpAndSettle();
    // Muestra el diálogo del sistema y se niega (una vez, y otra con «No volver a preguntar»): no se abre nada más.
    for (final last in [false, true]) {
      source.lastTime = last;
      await tester.tap(find.text('Grant permission'));
      await tester.pumpAndSettle();
      expect(settings, 0);
    }
    // «No volver a preguntar»: Android niega sin mostrar nada. Antes el botón no hacía nada.
    await tester.tap(find.text('Grant permission'));
    await tester.pumpAndSettle();
    expect(settings, 1);
    // Vuelve de los ajustes con el permiso dado: la música aparece sola.
    source.granted = true;
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('Grant permission'), findsNothing);
  });

  testWidgets('«Sí, mostrarla» pide el permiso en ese momento (sin errores aunque la tarjeta se vaya)', (tester) async {
    final before = _source.requests;
    final c = await pump(tester, const AppSettings());
    await tester.tap(find.byKey(const Key('phone-music-yes')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(c.read(settingsProvider).phoneMusic, 'on');
    expect(_source.requests, before + 1, reason: 'se pidió el permiso');
  });
}