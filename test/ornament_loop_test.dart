import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiji_player/widgets/nocturne/ornament_loop.dart';

class _Probe extends StatefulWidget {
  const _Probe({super.key, this.fps = 30, this.reverse = false});
  final int fps;
  final bool reverse;
  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> with SingleTickerProviderStateMixin {
  late final loop = OrnamentLoop(vsync: this, period: const Duration(seconds: 1), fps: widget.fps, reverse: widget.reverse);
  int ticks = 0;

  @override
  void initState() {
    super.initState();
    loop.addListener(() => ticks++);
    loop.repeat();
  }

  @override
  void dispose() {
    loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// Un segundo en una pantalla de 120 Hz: cuántos cuadros se dibujaron.
Future<int> _oneSecondAt120(WidgetTester tester) async {
  var frames = 0;
  for (var i = 0; i < 120; i++) {
    await tester.binding.delayed(const Duration(microseconds: 8333));
    if (!tester.binding.hasScheduledFrame) continue;
    frames++;
    await tester.pump();
  }
  return frames;
}

void main() {
  testWidgets('un adorno pide unos 30 cuadros por segundo, no 120', (tester) async {
    await tester.pumpWidget(const _Probe());
    final state = tester.state<_ProbeState>(find.byType(_Probe));
    expect(await _oneSecondAt120(tester), inInclusiveRange(26, 32));
    expect(state.ticks, inInclusiveRange(26, 33));
    expect(state.loop.value, anyOf(greaterThan(0.93), lessThan(0.07)), reason: 'una vuelta por segundo, al mismo ritmo');
  });

  testWidgets('varios adornos a la vez llevan el mismo compás: siguen siendo unos 30 cuadros, no la suma', (tester) async {
    Widget row(int n) => Directionality(
      textDirection: TextDirection.ltr,
      child: Column(children: [for (var i = 0; i < n; i++) _Probe(key: ValueKey(i), fps: i == 3 ? 15 : 30)]),
    );
    // Arrancan en momentos distintos, como en la app.
    for (var n = 1; n <= 4; n++) {
      await tester.pumpWidget(row(n));
      await tester.binding.delayed(const Duration(milliseconds: 11));
      await tester.pump();
    }
    await _oneSecondAt120(tester);
    expect(await _oneSecondAt120(tester), inInclusiveRange(26, 33));
  });

  testWidgets('a 60 por segundo, el doble; ida y vuelta queda entre 0 y 1', (tester) async {
    await tester.pumpWidget(const _Probe(fps: 60, reverse: true));
    final state = tester.state<_ProbeState>(find.byType(_Probe));
    expect(await _oneSecondAt120(tester), inInclusiveRange(52, 62));
    expect(state.loop.value, greaterThan(0.93), reason: 'recién llegó al otro extremo');
    await tester.binding.delayed(const Duration(milliseconds: 500));
    await tester.pump();
    expect(state.loop.value, inInclusiveRange(0.4, 0.6), reason: 'volviendo');
  });

  testWidgets('tapado por otra pantalla o detenido no pide nada', (tester) async {
    await tester.pumpWidget(const TickerMode(enabled: true, child: _Probe()));
    await tester.pumpWidget(const TickerMode(enabled: false, child: _Probe()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(await _oneSecondAt120(tester), lessThanOrEqualTo(1));
    await tester.pumpWidget(const TickerMode(enabled: true, child: _Probe()));
    expect(await _oneSecondAt120(tester), greaterThan(20), reason: 'a la vista otra vez, sigue');

    final state = tester.state<_ProbeState>(find.byType(_Probe));
    state.loop.stop();
    await tester.pump();
    final ticks = state.ticks;
    expect(await _oneSecondAt120(tester), 0);
    expect(state.ticks, ticks);
    expect(state.loop.isAnimating, isFalse);
  });
}
