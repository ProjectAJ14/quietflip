import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:device_services/device_services.dart';
import 'package:flip_clock/analytics/clock_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:localization/localization.dart';
import 'package:timekeeping/timekeeping.dart';

/// What the stopwatch shows.
class StopwatchState {
  const StopwatchState({
    this.elapsed = Duration.zero,
    this.running = false,
    this.laps = const [],
  });

  final Duration elapsed;
  final bool running;

  /// Split times, newest first: each lap's own length.
  final List<Duration> laps;

  /// Never started, or reset.
  bool get isIdle => !running && elapsed == Duration.zero;

  @override
  bool operator ==(Object other) =>
      other is StopwatchState &&
      other.elapsed == elapsed &&
      other.running == running &&
      listEquals(other.laps, laps);

  @override
  int get hashCode => Object.hash(elapsed, running, Object.hashAll(laps));
}

/// Start/pause/resume/lap/reset over an injected monotonic [Stopwatch], so
/// a system clock change never moves the reading. Ticks only while
/// running. Laps live in memory only, like the reading.
///
/// With an [RunningActivity] it also shows as an ongoing system
/// notification (Lap / Pause while running, Resume / Reset while paused),
/// updated on each start, pause, lap and reset, never per tick.
class StopwatchController extends Cubit<StopwatchState> {
  StopwatchController({
    required Stopwatch stopwatch,
    Duration tick = const Duration(milliseconds: 100),
    ClockAnalytics? analytics,
    RunningActivity? activity,
    bool Function() showActivity = _always,
    DateTime Function() now = DateTime.now,
  }) : _stopwatch = stopwatch,
       _tickEvery = tick,
       _analytics = analytics,
       _activity = activity,
       _showActivity = showActivity,
       _now = now,
       super(const StopwatchState());

  /// The stopwatch's [RunningActivity] id.
  static const String activityId = 'stopwatch';

  static bool _always() => true;

  final Stopwatch _stopwatch;
  final ClockAnalytics? _analytics;
  final Duration _tickEvery;

  /// Null shows no running activity.
  final RunningActivity? _activity;

  /// Whether the user wants the activity (System notifications).
  final bool Function() _showActivity;
  final DateTime Function() _now;
  Future<void> _activityShown = Future.value();
  Timer? _timer;
  List<Duration> _laps = const [];

  /// Starts or resumes.
  void start() {
    if (_stopwatch.isRunning) return;
    _stopwatch.start();
    _timer = Timer.periodic(_tickEvery, (_) => _emit());
    _changed();
  }

  /// Pauses, keeping the elapsed time.
  void pause() {
    _stopwatch.stop();
    _stopTimer();
    _changed();
  }

  /// While running, records the time since the previous lap (or the
  /// start); ignored otherwise.
  void lap() {
    if (!_stopwatch.isRunning) return;
    final before = _laps.fold(Duration.zero, (sum, lap) => sum + lap);
    _laps = List.unmodifiable([_stopwatch.elapsed - before, ..._laps]);
    _changed();
  }

  /// Start when stopped, pause when running.
  void toggle() => _stopwatch.isRunning ? pause() : start();

  /// Stops and clears to zero, laps too.
  void reset() {
    _stopwatch
      ..stop()
      ..reset();
    _laps = const [];
    _stopTimer();
    _changed();
  }

  /// Brings the running activity in line with the stopwatch as it is once
  /// the earlier updates have landed (so a quick start then reset cannot
  /// leave it showing): now minus the reading as the start while running,
  /// the frozen reading while paused, gone when idle or when the user turned
  /// System notifications off. Also called when that setting changes, and
  /// at launch to remove one a past launch left behind.
  Future<void> syncActivity() => _activityShown = _activityShown.then((
    _,
  ) async {
    final activity = _activity;
    if (activity == null) return;
    final elapsed = _stopwatch.elapsed;
    final running = _stopwatch.isRunning;
    if (!_showActivity() || (!running && elapsed == Duration.zero)) {
      return activity.end(activityId);
    }
    final c = strings.clock;
    await activity.show(
      RunningActivityState(
        id: activityId,
        title: c.stopwatch,
        detail: _laps.isEmpty
            ? null
            : c.lap_label(_laps.length, formatStopwatch(_laps.first)),
        time: running
            ? CountingUp(startedAt: _now().subtract(elapsed))
            : Paused(elapsed),
        actions: running
            ? [
                (action: RunningActivityAction.lap, label: c.action_lap),
                (action: RunningActivityAction.pause, label: c.action_pause),
              ]
            : [
                (action: RunningActivityAction.resume, label: c.action_resume),
                (action: RunningActivityAction.reset, label: c.action_reset),
              ],
      ),
    );
  });

  /// A transition: the new state, then the activity (never on a tick).
  void _changed() {
    _emit();
    unawaited(syncActivity());
  }

  void _emit() => emit(
    StopwatchState(
      elapsed: _stopwatch.elapsed,
      running: _stopwatch.isRunning,
      laps: _laps,
    ),
  );

  @override
  void onChange(Change<StopwatchState> change) {
    super.onChange(change);
    _analytics?.stopwatchChanged(change.currentState, change.nextState);
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}
