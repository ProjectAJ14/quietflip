import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:core/core.dart';
import 'package:device_services/device_services.dart';
import 'package:flip_clock/analytics/clock_analytics.dart';
import 'package:flip_clock/data/models/clock_settings.dart';
import 'package:flip_clock/data/repositories/settings_repository.dart';
import 'package:flip_clock/ui/components/display_value.dart' show presetSpoken;
import 'package:flutter/foundation.dart';
import 'package:localization/localization.dart';
import 'package:timekeeping/timekeeping.dart';

/// What the timer shows.
class CountdownState {
  const CountdownState({
    this.status = CountdownStatus.idle,
    this.duration = Duration.zero,
    this.remaining = Duration.zero,
    this.pomodoro,
  });

  final CountdownStatus status;
  final Duration duration;

  /// Time left, already rounded up to a whole second for display.
  final Duration remaining;

  /// The focus/break phase while a pomodoro cycle runs; null for a plain
  /// timer.
  final Pomodoro? pomodoro;

  @override
  bool operator ==(Object other) =>
      other is CountdownState &&
      other.status == status &&
      other.duration == duration &&
      other.remaining == remaining &&
      other.pomodoro == pomodoro;

  @override
  int get hashCode => Object.hash(status, duration, remaining, pomodoro);
}

/// Runs the single countdown: persists every transition, schedules the
/// system notification, plays the completion chime and recomputes the
/// remaining time from the clocks (see [Countdown]) on every tick and app
/// resume.
///
/// Every transition changes the state at once and queues its side effects
/// (save, system alert, sound) behind those of earlier transitions. A queued
/// save reads the countdown when it runs, not when it was queued, and leaves
/// the system alert to a newer transition queued behind it, so the stored
/// snapshot and the scheduled alert always end at the latest transition,
/// however long a write takes. The running activity (the ongoing system
/// notification with Pause / Resume / Reset) follows the system alert in
/// the same queue, so it too ends at the latest transition.
///
/// A pomodoro cycle is the same countdown run once per phase: while the app
/// is open, a phase that ends chimes for [chimeFor] and the next phase starts
/// at once.
class CountdownController extends Cubit<CountdownState> {
  CountdownController({
    required SettingsRepository repository,
    required LocalAlerts alerts,
    required SoundPlayer sound,
    required ClockSettings Function() settings,
    required Logger logger,
    DateTime Function()? now,
    Duration Function()? elapsed,
    bool notifyOnFinish = kIsWeb,
    Duration tick = const Duration(milliseconds: 250),
    Duration chimeFor = const Duration(seconds: 5),
    ClockAnalytics? analytics,
    RunningActivity? activity,
  }) : _repository = repository,
       _alerts = alerts,
       _sound = sound,
       _settings = settings,
       _logger = logger,
       _now = now ?? DateTime.now,
       _elapsed = elapsed,
       _notifyOnFinish = notifyOnFinish,
       _tickEvery = tick,
       _chimeFor = chimeFor,
       _analytics = analytics,
       _activity = activity,
       super(const CountdownState()) {
    _countdown = Countdown(now: _now, elapsed: _elapsed);
    _publish();
  }

  /// Notification id of the timer alert.
  static const int alertId = 1;

  /// The countdown's [RunningActivity] id.
  static const String activityId = 'countdown';

  final SettingsRepository _repository;
  final LocalAlerts _alerts;
  final SoundPlayer _sound;
  final ClockSettings Function() _settings;
  final Logger _logger;
  final DateTime Function() _now;

  /// Monotonic reading for the [Countdown]; null uses its own stopwatch.
  final Duration Function()? _elapsed;

  /// Web cannot schedule notifications, so it shows one at completion
  /// while the tab is open.
  final bool _notifyOnFinish;
  final Duration _tickEvery;
  final Duration _chimeFor;
  final ClockAnalytics? _analytics;

  /// Null shows no running activity.
  final RunningActivity? _activity;

  /// True while [load] restores the saved countdown: restoring is not a
  /// user action, so analytics does not see it.
  bool _restoring = false;
  late Countdown _countdown;
  Timer? _ticker;
  Timer? _end;
  Timer? _chime;

  /// The side effects queued so far, run one after another.
  Future<void> _effects = Future.value();

  /// Transitions queued so far; only the newest one sets the system alert.
  int _transitions = 0;

  /// The running cycle's phase; null for a plain timer.
  Pomodoro? _pomodoro;

  /// The timer's own duration, restored when a pomodoro cycle ends.
  Duration _timerDuration = Countdown.defaultDuration;

  /// Restores the saved countdown. A timer that ended while the app was
  /// closed shows as finished (silently: the system alert already fired);
  /// a pomodoro phase too, waiting for [startNextPhase].
  Future<void> load() async {
    _restoring = true;
    try {
      await _restore();
    } finally {
      _restoring = false;
    }
  }

  Future<void> _restore() async {
    final snapshot = await _repository.loadCountdown();
    if (snapshot != null) {
      _countdown = Countdown.fromJson(snapshot, now: _now, elapsed: _elapsed);
      // An idle countdown has no phase to resume.
      if (_countdown.status != CountdownStatus.idle) {
        _pomodoro = Pomodoro.fromJson(snapshot['pomodoro']);
      }
      final timerMs = snapshot['timerMs'];
      if (_pomodoro != null && timerMs is int) {
        final d = Duration(milliseconds: timerMs);
        if (Countdown.isValid(d)) _timerDuration = d;
      }
    }
    if (_countdown.checkFinished()) {
      _logger.i('Countdown finished while the app was away');
      await _save();
    } else if (_countdown.status == CountdownStatus.running) {
      // Restoring may have rebased the end (clock set back while closed):
      // re-save it and move the system alert with it.
      await _running();
    } else {
      // Paused: show it again; idle: remove one a past launch left behind.
      await _queue(_showActivity);
    }
    _publish();
  }

  /// Starts a new countdown of [duration]. Ignored when invalid or when a
  /// countdown is already running or paused.
  Future<void> start(Duration duration) async {
    final idle =
        _countdown.status == CountdownStatus.idle ||
        _countdown.status == CountdownStatus.finished;
    if (!idle || !_countdown.setDuration(duration)) return;
    _pomodoro = null;
    _countdown.start();
    await _running();
  }

  /// Runs a finished plain timer again for the same duration, silencing
  /// its alarm. Ignored otherwise (a finished phase has [startNextPhase]).
  Future<void> restart() async {
    if (_countdown.status != CountdownStatus.finished || _pomodoro != null) {
      return;
    }
    await Future.wait([_queue(_sound.stopAlarm), start(_countdown.duration)]);
  }

  /// Starts [preset]: the pomodoro cycle or a plain countdown.
  Future<void> startPreset(TimerPreset preset) => switch (preset) {
    PomodoroCycle() => startPomodoro(),
    Minutes(:final duration) => start(duration),
  };

  /// Starts a pomodoro cycle at focus, round 1. Ignored unless idle; the
  /// idle duration comes back when the cycle is [reset].
  Future<void> startPomodoro() async {
    if (_countdown.status != CountdownStatus.idle) return;
    _timerDuration = _countdown.duration;
    await _startPhase(const Pomodoro());
  }

  /// Starts the phase after a finished one (a phase that ended while the
  /// app was closed waits for this). Ignored otherwise.
  Future<void> startNextPhase() async {
    final done = _pomodoro;
    if (done == null || _countdown.status != CountdownStatus.finished) return;
    await Future.wait([_queue(_sound.stopAlarm), _startPhase(done.next())]);
  }

  Future<void> _startPhase(Pomodoro phase) async {
    _pomodoro = phase;
    _countdown
      ..setDuration(phase.duration)
      ..start();
    await _running();
  }

  Future<void> pause() async {
    if (_countdown.status != CountdownStatus.running) return;
    _countdown.pause();
    // Pausing at (or past) the end is ignored: it has finished instead.
    if (_countdown.status != CountdownStatus.paused) return check();
    _stopTicker();
    _publish();
    await _save();
  }

  Future<void> resume() async {
    if (_countdown.status != CountdownStatus.paused) return;
    _countdown.resume();
    await _running();
  }

  /// Back to idle with the same duration; also dismisses a finished alert
  /// and ends a pomodoro cycle, restoring the timer's own duration.
  Future<void> reset() async {
    _countdown.reset();
    if (_pomodoro != null) {
      _pomodoro = null;
      _countdown.setDuration(_timerDuration);
    }
    _chime?.cancel();
    _stopTicker();
    _publish();
    await _save(then: _sound.stopAlarm);
  }

  /// Space bar: pause a running timer, resume a paused one, dismiss a
  /// finished one (or start the next pomodoro phase). An idle one starts
  /// the default timer.
  Future<void> toggle() => switch (_countdown.status) {
    CountdownStatus.running => pause(),
    CountdownStatus.paused => resume(),
    CountdownStatus.finished => _pomodoro == null ? reset() : startNextPhase(),
    CountdownStatus.idle => startPreset(_settings().defaultTimer),
  };

  /// Recomputes from the wall clock (tick and app resume).
  Future<void> check() async {
    final endsAt = _countdown.endsAt;
    final finished = _countdown.checkFinished();
    _publish();
    if (!finished) {
      // The wall clock went back: the countdown rebased its end to now plus
      // the time it really has left, so the end timer, snapshot and system
      // alert (still at the old instant) follow it.
      if (_countdown.endsAt != endsAt) await _running();
      return;
    }
    _stopTicker();
    final done = _pomodoro;
    // The next phase starts at once; it saves itself.
    final saved = done != null ? _startPhase(done.next()) : _save();
    final settings = _settings();
    final playing = settings.alertSound;
    if (playing && done != null) {
      // A short chime, not the 60 s alarm, while the next phase runs.
      _chime?.cancel();
      _chime = Timer(_chimeFor, () => unawaited(_queue(_sound.stopAlarm)));
    }
    final notify = _notifyOnFinish && settings.systemAlerts;
    final (title, body) = _alertText(done);
    final alarmed = _queue(() async {
      if (playing) await _sound.playAlarm(settings.alarmSound);
      if (notify) await _alerts.showNow(title: title, body: body);
    });
    await Future.wait([saved, alarmed]);
  }

  /// Title and body for the alert at the end of [phase] (null: the timer).
  (String, String) _alertText(Pomodoro? phase) => switch (phase?.phase) {
    null => (
      strings.clock.timer_finished_title,
      strings.clock.timer_finished_body,
    ),
    PomodoroPhase.focus => (
      strings.clock.pomodoro,
      strings.clock.pomodoro_focus_done,
    ),
    PomodoroPhase.rest => (
      strings.clock.pomodoro,
      strings.clock.pomodoro_break_done,
    ),
  };

  /// Re-saves a running countdown as the app goes into the background, so a
  /// relaunch after the clock is set back while away resumes from the time
  /// left now rather than from the last transition.
  Future<void> saveProgress() async {
    if (_countdown.status != CountdownStatus.running) return;
    await check();
    if (_countdown.status == CountdownStatus.running) {
      // Behind any queued save, so an older snapshot cannot land after it.
      await _queue(_persist);
    }
  }

  /// Brings the system alert and the running activity in line with the
  /// System notifications setting after it changes: for a running countdown
  /// the alert is scheduled when on and cancelled when off; the activity
  /// shows for a running or paused one when on and ends when off.
  Future<void> syncAlert() async {
    final latest = _transitions;
    await _queue(() async {
      // A newer transition queued meanwhile sets both itself.
      if (latest != _transitions) return;
      await _showActivity();
      if (_countdown.status != CountdownStatus.running) return;
      if (_settings().systemAlerts) return _alert();
      await _alerts.cancel(alertId);
    });
  }

  Future<void> _running() async {
    _startTicker();
    _publish();
    await _save();
  }

  /// Runs [effect] once every effect queued before it has finished; its
  /// error reaches the caller and does not stop the effects after it.
  Future<void> _queue(Future<void> Function() effect) {
    final run = _effects.then((_) => effect());
    _effects = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  /// Queues this transition's effects: save the countdown as it is when the
  /// save runs, bring the system alert and the running activity in line with
  /// it unless a newer transition queued meanwhile will, then [then].
  Future<void> _save({Future<void> Function()? then}) {
    final transition = ++_transitions;
    return _queue(() async {
      await _persist();
      if (transition == _transitions) {
        await _alert();
        await _showActivity();
      }
      await then?.call();
    });
  }

  /// The system alert for the countdown as it is now: scheduled at the end
  /// of a running one when System notifications is on ([syncAlert] cancels
  /// it when turned off), cancelled for a paused or idle one; a finished one
  /// keeps the alert it has just shown.
  Future<void> _alert() async {
    switch (_countdown.status) {
      case CountdownStatus.running:
        if (!_settings().systemAlerts) return;
        final (title, body) = _alertText(_pomodoro);
        await _alerts.schedule(
          id: alertId,
          at: _countdown.endsAt!,
          title: title,
          body: body,
        );
      case CountdownStatus.finished:
        return;
      case CountdownStatus.idle || CountdownStatus.paused:
        await _alerts.cancel(alertId);
    }
  }

  /// The running activity for the countdown as it is now: counting down
  /// with Pause and Reset while running, frozen with Resume and Reset while
  /// paused, gone when idle, finished or System notifications is off.
  Future<void> _showActivity() async {
    final activity = _activity;
    if (activity == null) return;
    final c = strings.clock;
    final reset = (action: RunningActivityAction.reset, label: c.action_reset);
    final endsAt = _countdown.endsAt;
    final (time, action) = switch (_countdown.status) {
      _ when !_settings().systemAlerts => (null, null),
      CountdownStatus.running when endsAt != null => (
        CountingDown(
          startedAt: endsAt.subtract(_countdown.duration),
          endsAt: endsAt,
        ),
        (action: RunningActivityAction.pause, label: c.action_pause),
      ),
      CountdownStatus.paused => (
        Paused(ceilToSecond(_countdown.remaining())),
        (action: RunningActivityAction.resume, label: c.action_resume),
      ),
      _ => (null, null),
    };
    if (time == null || action == null) return activity.end(activityId);
    await activity.show(
      RunningActivityState(
        id: activityId,
        title: switch (_pomodoro) {
          null => presetSpoken(_countdown.duration),
          Pomodoro(phase: PomodoroPhase.focus, :final round) =>
            c.pomodoro_focus(round),
          Pomodoro(phase: PomodoroPhase.rest, :final round) => c.pomodoro_break(
            round,
          ),
        },
        time: time,
        actions: [action, reset],
      ),
    );
  }

  void _startTicker() {
    _stopTicker();
    _ticker = Timer.periodic(_tickEvery, (_) => check());
    // Also one timer at the end itself: browsers throttle repeating timers
    // in hidden tabs to about once a minute, a single timeout only to ~1 s.
    _end = Timer(_countdown.endsAt!.difference(_now()), () => check());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _end?.cancel();
    _end = null;
  }

  Future<void> _persist() => _repository.saveCountdown({
    ..._countdown.toJson(),
    if (_pomodoro case final p?) ...{
      'pomodoro': p.toJson(),
      'timerMs': _timerDuration.inMilliseconds,
    },
  });

  void _publish() {
    if (isClosed) return;
    emit(
      CountdownState(
        status: _countdown.status,
        duration: _countdown.duration,
        remaining: ceilToSecond(_countdown.remaining()),
        pomodoro: _pomodoro,
      ),
    );
  }

  @override
  void onChange(Change<CountdownState> change) {
    super.onChange(change);
    if (_restoring) return;
    _analytics?.countdownChanged(change.currentState, change.nextState);
  }

  @override
  Future<void> close() {
    _stopTicker();
    _chime?.cancel();
    return super.close();
  }
}
