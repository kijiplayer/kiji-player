import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Reloj de los adornos que se mueven sin parar (la onda, un disco que gira, la aurora): avisa unas [fps]
/// veces por segundo y, entre una y otra, no pide cuadros.
///
/// Por qué no un Ticker común: pide uno en cada refresco (120 por segundo en muchos teléfonos) y cada cuadro
/// vuelve a dibujar la pantalla entera. Con el reproductor abierto, eso gastaba más que la música misma. Lo que
/// sigue al dedo o cambia de pantalla no pasa por aquí: va a la frecuencia máxima.
///
/// Todos llevan el mismo compás (la hora del cuadro, en pasos de 1/[fps]): si no, cada adorno pedía su propio cuadro y
/// dos juntos dibujaban 60 por segundo (el disco de «Sonando ahora» y la llama de la racha, en Inicio).
///
/// Sigue siendo un Ticker por dentro: se detiene solo cuando su pantalla queda tapada (TickerMode).
class SparseTicker {
  SparseTicker(TickerProvider vsync, this._onTick, {this.fps = 30}) {
    _ticker = vsync.createTicker(_tick);
  }

  final void Function(Duration elapsed) _onTick;

  /// Cuadros por segundo (se puede cambiar en marcha).
  int fps;

  late final Ticker _ticker;
  Timer? _rest;
  Duration? _last;
  Duration _elapsed = Duration.zero;

  bool get isActive => _active;
  bool _active = false;

  void start() {
    if (_active) return;
    _active = true;
    _elapsed = Duration.zero;
    // Como un Ticker: si arranca mientras se arma un cuadro, el tiempo cuenta desde ese cuadro.
    final scheduler = SchedulerBinding.instance;
    final inFrame = scheduler.schedulerPhase.index > SchedulerPhase.idle.index &&
        scheduler.schedulerPhase.index < SchedulerPhase.postFrameCallbacks.index;
    _last = inFrame ? scheduler.currentFrameTimeStamp : null;
    _ticker.start();
  }

  void stop() {
    _active = false;
    _rest?.cancel();
    _ticker.stop();
  }

  void dispose() {
    stop();
    _ticker.dispose();
  }

  void _tick(Duration _) {
    final now = SchedulerBinding.instance.currentFrameTimeStamp;
    _elapsed += now - (_last ?? now);
    _last = now;
    _ticker.stop();
    final beat = 1000000 ~/ fps;
    var rest = beat - now.inMicroseconds % beat;
    if (rest < beat ~/ 4) rest += beat; // el cuadro llegó tarde: se espera al siguiente
    _rest = Timer(Duration(microseconds: rest), () {
      if (_active && !_ticker.isActive) _ticker.start();
    });
    _onTick(_elapsed);
  }
}

/// La fase (0..1) de un adorno que se repite cada [period], con el ritmo de [SparseTicker]. Se usa como un
/// `AnimationController` en `repeat()`.
class OrnamentLoop extends Animation<double>
    with AnimationEagerListenerMixin, AnimationLocalListenersMixin, AnimationLocalStatusListenersMixin {
  OrnamentLoop({required TickerProvider vsync, required this.period, this.reverse = false, int fps = 30}) {
    _ticker = SparseTicker(vsync, _tick, fps: fps);
  }

  final Duration period;

  /// Ida y vuelta (0 → 1 → 0) en vez de volver a empezar.
  final bool reverse;

  late final SparseTicker _ticker;
  double _phase = 0;
  double _from = 0;

  double get _length => reverse ? 2 : 1;

  @override
  double get value => _phase > 1 ? 2 - _phase : _phase;

  @override
  AnimationStatus get status => isAnimating ? AnimationStatus.forward : AnimationStatus.dismissed;

  @override
  bool get isAnimating => _ticker.isActive;

  /// Arranca (o sigue desde donde se detuvo).
  void repeat() {
    if (isAnimating) return;
    _from = _phase;
    _ticker.start();
  }

  void stop() => _ticker.stop();

  /// Se detiene y vuelve al principio.
  void reset() {
    stop();
    _phase = 0;
    notifyListeners();
  }

  void _tick(Duration elapsed) {
    _phase = (_from + elapsed.inMicroseconds / period.inMicroseconds) % _length;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
