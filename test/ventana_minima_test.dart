// Tamaños de ventana: en la mínima (y en un celular chico con letra grande) los textos de Kiji se ven enteros; a pantalla
// completa nada se estira de más.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiji_player/features/remote/presentation/servers_screen.dart';
import 'package:kiji_player/features/settings/presentation/settings_screen.dart';
import 'package:kiji_player/features/streaks/streak_widgets.dart';
import 'package:kiji_player/features/streaks/streaks.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/playback_provider.dart';
import 'package:kiji_player/screens/player/player_screen.dart';
import 'package:kiji_player/widgets/bar_title.dart';

void main() {
  tearDown(() => setKijiLocale(const Locale('es')));

  for (final language in ['es', 'en']) {
    testWidgets('«Servidores y carpetas en red» y su diálogo entran en 380 px con letra al 130 % ($language)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(380, 620);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      setKijiLocale(Locale(language));
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const ServersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final title = find.descendant(of: find.byType(BarTitle), matching: find.byType(RichText));
      expect(tester.renderObject(title), isNot(predicate((r) => (r as dynamic).didExceedMaxLines as bool)));
      expect(tester.getRect(title).right, lessThanOrEqualTo(380));

      await tester.tap(find.text(tx.agregarServidor));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('server-kind')), findsOneWidget);
      expect(tester.takeException(), isNull); // el desplegable se salía 73 px
    });
  }

  for (final platform in [TargetPlatform.windows, TargetPlatform.android]) {
    testWidgets('Configuración → Reproductor en ${platform.name}: lo del teléfono, solo en el teléfono', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [playbackProvider.overrideWith(_Playing.new)],
          child: const MaterialApp(home: SettingsScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(tx.reproductorYAudio).first);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final phone = platform == TargetPlatform.android ? findsOneWidget : findsNothing;
      final found = [
        tx.vibracionDelTeatro,
        tx.pausarAlSilenciar,
        tx.retomarAlConectarElBluetooth,
      ].map(find.text).toList();
      debugDefaultTargetPlatformOverride = null;
      expect(find.text(tx.recordarLaColaAlCerrar), findsOneWidget);
      for (final f in found) {
        expect(f, phone);
      }
    });
  }

  testWidgets('Tu racha en 1920×1080: el mes entero a la vista', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [streakClockProvider.overrideWithValue(() => DateTime(2026, 12, 22))],
        child: const MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: StreakScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getRect(find.text('31')).bottom, lessThan(1080));
  });

  for (final (size, scale) in [
    (const Size(1280, 720), 1.0),
    (const Size(1280, 720), 1.3),
    (const Size(1000, 690), 1.0),
  ]) {
    testWidgets(
      'Reproductor en ${size.width.round()}×${size.height.round()} con letra x$scale: los botones de abajo a la '
      'vista',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [playbackProvider.overrideWith(_Playing.new)],
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: const PlayerScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.getRect(find.text(tx.momento).last).bottom, lessThanOrEqualTo(size.height));
      },
    );
  }
}

class _Playing extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState(
    track: Track(
      id: 'local-inventada',
      title: 'Glass Harbor',
      artist: 'The Velvet Tides',
      coverColor: Color(0xFF7C5CFF),
      audioUrl: '',
      source: TrackSource.local,
    ),
    isPlaying: false,
    position: Duration(seconds: 3),
    duration: Duration(minutes: 3),
    shuffleEnabled: false,
    isInitialized: true,
    queue: [],
    currentIndex: 0,
    repeatMode: PlaybackRepeatMode.off,
  );
}
