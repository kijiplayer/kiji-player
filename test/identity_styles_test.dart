import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/app_icon/domain/app_icon.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/style/presentation/music_pulse.dart';
import 'package:kiji_player/features/style/presentation/vinyl_cover.dart';
import 'package:kiji_player/theme/kiji_tokens.dart';
import 'package:kiji_player/widgets/nocturne/aurora_background.dart';

/// Etapa 6 (Identidad): Marea, Recorte, Consola y Tocadiscos, y el tema en vivo.
void main() {
  const nuevos = [KijiStyle.marea, KijiStyle.recorte, KijiStyle.consola, KijiStyle.tocadiscos];

  test('Los estilos nuevos se guardan por nombre y salen de una familia', () {
    for (final style in nuevos) {
      expect(KijiStyle.parse(style.name), style);
    }
    expect(KijiStyle.parse('no-existe'), KijiStyle.nocturne);
    expect(KijiStyle.marea.base, KijiStyle.nocturne);
    expect(KijiStyle.tocadiscos.base, KijiStyle.nocturne);
    expect(KijiStyle.consola.base, KijiStyle.graphite);
    expect(KijiStyle.recorte.base, KijiStyle.paper);
    for (final style in [KijiStyle.nocturne, KijiStyle.graphite, KijiStyle.paper]) {
      expect(style.base, style, reason: 'los de siempre no cambian');
    }
  });

  test('Cada estilo nuevo tiene su paleta, con texto y gris secundario a 4,5:1', () {
    for (final style in nuevos) {
      final p = KijiPalette.forStyle(style);
      expect(p, isNot(KijiPalette.nocturne), reason: style.name);
      for (final behind in [p.background, p.surface, p.surfaceHigh]) {
        expect(KijiPalette.contrastOf(p.text, behind), greaterThanOrEqualTo(4.5), reason: '${style.name}: texto');
        expect(KijiPalette.contrastOf(p.muted, behind), greaterThanOrEqualTo(4.5), reason: '${style.name}: gris');
        expect(KijiPalette.contrastOf(p.violet, behind), greaterThanOrEqualTo(4.5), reason: '${style.name}: acento');
      }
      expect(KijiPalette.contrastOf(p.onAccent, p.violet), greaterThanOrEqualTo(4.5), reason: '${style.name}: sobre el acento');
      expect(KijiPalette.contrastOf(p.like ?? p.violet, p.background), greaterThanOrEqualTo(3), reason: '${style.name}: me gusta');
    }
  });

  test('Un acento propio también se ajusta en los estilos nuevos', () {
    for (final style in nuevos) {
      final p = KijiPalette.forStyle(style, custom: const Color(0xFF808080));
      expect(KijiPalette.contrastOf(p.violet, p.background), greaterThanOrEqualTo(4.5), reason: style.name);
    }
  });

  test('Letra, esquinas e ícono de cada estilo nuevo', () {
    final before = KijiLook.style;
    addTearDown(() => KijiLook.style = before);
    KijiLook.style = KijiStyle.consola;
    expect(KijiLook.museum, isTrue);
    expect(KijiLook.cover(28), 0);
    expect(KijiText.bodyFamily, 'JetBrainsMono');
    expect(KijiText.monoFamily, 'JetBrainsMono');
    KijiLook.style = KijiStyle.recorte;
    expect(KijiLook.paperLike, isTrue);
    expect(KijiLook.flat, isTrue);
    expect(KijiLook.cover(28), 2);
    KijiLook.style = KijiStyle.tocadiscos;
    expect(KijiLook.vinyl, isTrue);
    expect(KijiLook.nocturne, isTrue);
    expect(KijiText.titleFamilyOf(KijiStyle.tocadiscos), 'Newsreader');
    KijiLook.style = KijiStyle.marea;
    expect(KijiLook.nocturne, isTrue);
    expect(KijiLook.vinyl, isFalse);
    expect(appIconFor(style: KijiStyle.marea, accent: 'nocturne'), 'marea');
    expect(appIconFor(style: KijiStyle.consola, accent: 'nocturne'), 'consola');
    expect(appIconFor(style: KijiStyle.recorte, accent: 'nocturne'), 'recorte');
    expect(appIconFor(style: KijiStyle.tocadiscos, accent: 'nocturne'), 'tocadiscos');
  });

  test('Tema en vivo: apagado de fábrica y se guarda', () {
    expect(const AppSettings().liveTheme, isFalse);
    final on = const AppSettings().copyWith(liveTheme: true);
    expect(AppSettings.fromJson(on.toJson()).liveTheme, isTrue);
  });

  test('El latido sin envolvente: entre 0 y 1, sube rápido y baja despacio', () {
    final values = [for (var i = 0; i < 200; i++) breathAt(i / 100)];
    expect(values.every((v) => v >= 0 && v <= 1), isTrue);
    expect(values.reduce((a, b) => a > b ? a : b), greaterThan(0.95));
    // Sube en un golpe (0,15 s) y tarda más en bajar.
    expect(followLevel(0, 1), closeTo(0.45, 1e-9));
    expect(followLevel(1, 0), closeTo(0.93, 1e-9));
  });

  testWidgets('La aurora con latido se dibuja y no se rompe al cambiar el nivel', (tester) async {
    final pulse = ValueNotifier<double>(0);
    addTearDown(pulse.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 300,
          height: 400,
          child: AuroraBackground(colors: const [Color(0xFF2EE6D0), Color(0xFF3D8BFF)], moving: false, pulse: pulse),
        ),
      ),
    );
    pulse.value = 1;
    await tester.pump(const Duration(milliseconds: 50));
    pulse.value = 0;
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('El vinilo gira mientras suena y se detiene en pausa o con reducir animaciones', (tester) async {
    Widget disc({required bool playing, bool still = false}) => MaterialApp(
      home: Center(
        child: VinylCover(size: 200, playing: playing, still: still, child: const ColoredBox(color: Color(0xFF3D8BFF))),
      ),
    );
    double turns() => tester.widget<RotationTransition>(find.byType(RotationTransition)).turns.value;

    await tester.pumpWidget(disc(playing: true));
    await tester.pump(const Duration(seconds: 1));
    final moving = turns();
    expect(moving, greaterThan(0));
    await tester.pumpWidget(disc(playing: false));
    final stopped = turns();
    await tester.pump(const Duration(seconds: 1));
    expect(turns(), stopped);
    await tester.pumpWidget(disc(playing: true, still: true));
    await tester.pump(const Duration(seconds: 1));
    expect(turns(), stopped);
  });
}
