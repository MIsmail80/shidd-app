import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import '../figure/pose.dart';
import 'exercise.dart';
import 'workout_settings.dart';

enum RunState { ready, countdown, running, paused, done }

/// Counts one exercise from zero to its target, in time with the figure.
class ExerciseRun extends ChangeNotifier {
  ExerciseRun({
    required TickerProvider vsync,
    required this.step,
    required WorkoutSettings settings,
  }) : _progress = AnimationController(
         vsync: vsync,
         duration: _length(step, settings.pace),
         // Reduced motion must not make the count itself faster.
         animationBehavior: AnimationBehavior.preserve,
       ),
       _countdown = AnimationController(
         vsync: vsync,
         duration: Duration(seconds: settings.countdown),
         animationBehavior: AnimationBehavior.preserve,
       ) {
    _countdown.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      _progress.forward();
      _change(RunState.running);
    });
    _progress.addStatusListener((status) {
      if (status == AnimationStatus.completed) _change(RunState.done);
    });
  }

  final WorkoutStep step;
  final AnimationController _progress;

  /// Time to get into position before counting begins.
  final AnimationController _countdown;

  /// Changes whenever the number on the screen may change.
  late final Listenable ticks = Listenable.merge([_progress, _countdown]);

  /// From 0 to 1 over the whole exercise.
  Animation<double> get progress => _progress;

  /// Where the figure is inside the current rep, from 0 to 1. Holding still is
  /// counted in seconds, so there the figure keeps its own rhythm.
  late final Animation<double> phase = _progress.drive(
    Animatable.fromCallback((value) => value * _cycles % 1),
  );

  double get _cycles => switch (step.target) {
    RepsTarget(:final count) => count.toDouble(),
    TimeTarget(:final duration) =>
      duration.inMilliseconds / movementOf(step.kind).period.inMilliseconds,
  };

  RunState _state = RunState.ready;
  RunState get state => _state;

  /// Reps or seconds finished so far. The small addition is for rounding.
  int get count => (_progress.value * step.target.amount + 1e-6).floor();

  int get secondsLeft =>
      max(1, (_countdown.duration!.inSeconds * (1 - _countdown.value)).ceil());

  /// Whether it is counting, or about to.
  bool get active => _state == RunState.running || _state == RunState.countdown;

  static Duration _length(WorkoutStep step, Pace pace) => switch (step.target) {
    RepsTarget(:final count) =>
      movementOf(step.kind).period * (count / pace.speed),
    TimeTarget(:final duration) => duration,
  };

  /// Counts down, then starts from zero or carries on after a pause.
  void start() {
    if (active) return;
    if (_state == RunState.done) _progress.value = 0;
    _change(RunState.countdown);
    _countdown.forward(from: 0);
  }

  void pause() {
    if (!active) return;
    _countdown.stop();
    _progress.stop();
    _change(_progress.value == 0 ? RunState.ready : RunState.paused);
  }

  void reset() {
    _countdown.stop();
    _progress.value = 0;
    _change(RunState.ready);
  }

  void apply(WorkoutSettings settings) {
    _countdown.duration = Duration(seconds: settings.countdown);
    if (_state == RunState.countdown) _countdown.forward();
    _progress.duration = _length(step, settings.pace);
    if (_state == RunState.running) _progress.forward();
  }

  void _change(RunState value) {
    _state = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _progress.dispose();
    _countdown.dispose();
    super.dispose();
  }
}
