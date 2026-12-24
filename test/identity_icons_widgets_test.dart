import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/app_icon/domain/app_icon.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/streaks/streaks.dart';
import 'package:kiji_player/features/system_media/data/home_widgets.dart';
import 'package:kiji_player/theme/kiji_tokens.dart';

/// Etapa 6 (Identidad): paquetes de íconos y los widgets Portada, Controles y Racha.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
  final kotlinIcons = File('android/app/src/main/kotlin/io/github/kijiplayer/kiji/AppIcon.kt').readAsStringSync();
  final kotlinWidgets = File('android/app/src/main/kotlin/io/github/kijiplayer/kiji/KijiWidgets.kt').readAsStringSync();
  final generator = File('tool/make_style_icons.py').readAsStringSync();

  String aliasOf(String variant) => 'Icon${variant.split('_').map((w) => w[0].toUpperCase() + w.substring(1)).join()}';
  String hex(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  group('Paquetes de íconos', () {
    test('Cada variante está en un paquete, una sola vez', () {
      final inPacks = [for (final v in appIconPacks.values) ...v];
      expect(inPacks.toSet().length, inPacks.length);
      expect(inPacks.toSet(), appIconVariants.toSet());
      expect(appIconColors.keys.toSet(), appIconVariants.toSet());
    });

    for (final variant in appIconVariants) {
      test('$variant: mismos colores que el generador, alias en el manifiesto y en AppIcon.kt, .ico y recursos', () {
        final (bg, first, last) = appIconColors[variant]!;
        expect(generator, contains("'$variant': ('${hex(bg)}', '${hex(first)}', '${hex(last)}')"));
        expect(manifest, contains('android:name=".${aliasOf(variant)}"'));
        expect(manifest, contains('@mipmap/ic_launcher_$variant"'));
        expect(kotlinIcons, contains('"$variant" to "${aliasOf(variant)}"'));
        expect(File('assets/icons/windows/kiji_$variant.ico').existsSync(), isTrue);
        expect(File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher_$variant.xml').existsSync(), isTrue);
        expect(File('android/app/src/main/res/drawable/ic_kiji_fg_$variant.xml').existsSync(), isTrue);
        // Windows solo acepta letras y "_" (nada de rutas).
        expect(RegExp(r'^[a-z_]+$').hasMatch(variant), isTrue);
      });
    }

    test('Elegido a mano manda; si no, a juego con el estilo; si no, el de siempre', () {
      String pick(String chosen, bool match, [KijiStyle style = KijiStyle.nocturne]) =>
          desiredAppIcon(chosen: chosen, matchStyle: match, style: style, accent: 'nocturne');
      expect(pick('', false), defaultAppIcon);
      expect(pick('', true, KijiStyle.consola), 'consola');
      expect(pick('neon', true, KijiStyle.consola), 'neon');
      expect(pick('default', true), defaultAppIcon);
      expect(pick('no-existe', false), defaultAppIcon, reason: 'un valor raro no rompe nada');
      for (final style in KijiStyle.values) {
        expect(appIconVariants, contains(appIconFor(style: style, accent: 'nocturne')), reason: style.name);
      }
    });

    test('El ícono elegido se guarda y uno raro se limpia', () {
      expect(const AppSettings().appIcon, '');
      expect(AppSettings.fromJson(const AppSettings().copyWith(appIcon: 'pastel_lila').toJson()).appIcon, 'pastel_lila');
      expect(AppSettings.fromJson({'appIcon': r'..\..\x'}).appIcon, 'x');
    });
  });

  group('Widgets de Android', () {
    test('Portada, Controles y Racha: proveedor, receptor, layout e info', () {
      for (final (cls, kind, res) in [
        ('KijiWidgetCover', 'COVER', 'cover'),
        ('KijiWidgetControls', 'CONTROLS', 'controls'),
        ('KijiWidgetStreak', 'STREAK', 'streak'),
      ]) {
        expect(kotlinWidgets, contains('class $cls : KijiWidgetBase(KijiWidgets.Kind.$kind)'));
        expect(kotlinWidgets, contains('$kind($cls::class.java, "$res")'));
        expect(manifest, contains('<receiver android:name=".$cls"'));
        expect(manifest, contains('@xml/kiji_widget_${res}_info'));
        expect(File('android/app/src/main/res/layout/kiji_widget_$res.xml').existsSync(), isTrue);
        expect(File('android/app/src/main/res/xml/kiji_widget_${res}_info.xml').existsSync(), isTrue);
      }
      for (final lang in ['values', 'values-en']) {
        final strings = File('android/app/src/main/res/$lang/strings.xml').readAsStringSync();
        for (final key in ['kiji_widget_cover_name', 'kiji_widget_controls', 'kiji_widget_streak', 'kiji_widget_streak_days', 'kiji_widget_streak_none']) {
          expect(strings, contains('name="$key"'), reason: '$lang: $key');
        }
      }
    });

    test('Al poner un widget se pide el estado de ahora (antes mostraba una canción vieja hasta el próximo cambio)', () {
      final kt = File('android/app/src/main/kotlin/io/github/kijiplayer/kiji/KijiWidgets.kt').readAsStringSync();
      final onUpdate = RegExp(r'override fun onUpdate\(.*?\n    }', dotAll: true).firstMatch(kt)![0]!;
      expect(onUpdate, contains('KijiWidgets.askRefresh()'));
      // Al cerrarse Kiji se sueltan: si no, ❤️ y 🍅 le hablaban a un motor que ya no estaba.
      final channels = File('android/app/src/main/kotlin/io/github/kijiplayer/kiji/KijiChannels.kt').readAsStringSync();
      expect(channels, contains('KijiWidgets.unregister()'));
      expect(RegExp(r'fun unregister\(\) \{\s+channel = null').hasMatch(kt), isTrue);
    });

    test('Los diseños solo usan lo que admiten los widgets (también en Android 10) y la portada no se deforma', () {
      // Con otra cosa (un <View>, por ejemplo), Android muestra «No se pudo cargar el widget».
      const allowed = {'FrameLayout', 'LinearLayout', 'RelativeLayout', 'GridLayout', 'TextView', 'ImageView', 'ImageButton', 'Button', 'ProgressBar'};
      final layouts = Directory('android/app/src/main/res/layout')
          .listSync()
          .whereType<File>()
          .where((f) => f.uri.pathSegments.last.startsWith('kiji_widget_'));
      expect(layouts, isNotEmpty);
      for (final f in layouts) {
        final xml = f.readAsStringSync().replaceAll(RegExp('<!--.*?-->', dotAll: true), '');
        final used = {for (final m in RegExp(r'<([A-Za-z][\w.]*)').allMatches(xml)) m[1]};
        expect(used.difference(allowed), isEmpty, reason: f.path);
        for (final m in RegExp('<ImageView.*?/>', dotAll: true).allMatches(xml)) {
          if (m[0]!.contains('@+id/widget_cover')) expect(m[0], isNot(contains('fitXY')), reason: f.path);
        }
      }
    });

    test('Los textos de Android no tienen apóstrofos sin escapar (rompen la compilación)', () {
      for (final lang in ['values', 'values-en']) {
        final strings = File('android/app/src/main/res/$lang/strings.xml').readAsStringSync();
        for (final m in RegExp(r'<string name="([^"]+)">(.*?)</string>').allMatches(strings)) {
          expect(RegExp(r"(?<!\\)'").hasMatch(m.group(2)!), isFalse, reason: '$lang: ${m.group(1)}');
        }
      }
    });

    test('La racha va al widget: días seguidos, la mejor y la semana (el último es hoy)', () {
      final now = DateTime(2026, 12, 17, 20);
      final days = {for (final back in [0, 1, 2, 5]) dayKey(DateTime(2026, 12, 17 - back))};
      expect(lastWeek(days, now), [false, true, false, false, true, true, true]);
      final p = widgetPayload(
        track: null,
        playing: false,
        position: Duration.zero,
        duration: Duration.zero,
        cover: null,
        liked: false,
        theater: true,
        lyric: null,
        streak: currentStreak(days, now),
        streakBest: 9,
        week: lastWeek(days, now),
      );
      expect((p['streak'], p['streakBest']), (3, 9));
      expect(p['week'], hasLength(7));
    });
  });
}
