import 'dart:async';

import 'package:core/core.dart' as core;
import 'package:core/core.dart' show Logger;
import 'package:device_services/device_services.dart';
import 'package:di/di.dart';
import 'package:flip_clock/data/repositories/settings_repository_imp.dart';
import 'package:flip_clock/flip_clock.dart' as flip_clock;
import 'package:flip_clock/flip_clock.dart' show ClockSettings;
import 'package:flip_clock/state/countdown_controller.dart';
import 'package:flip_clock/state/settings_controller.dart';
import 'package:flip_clock/state/stopwatch_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:timekeeping/timekeeping.dart';

import 'fakes.dart';

const _countdown = CountdownController.activityId;
const _stopwatch = StopwatchController.activityId;

void main() {
  late FakeStore store;
  late FakeRunningActivity activity;
  late FakeClock clock;
  late SettingsRepositoryImp repo;
  var settings = const ClockSettings();
  const five = Duration(minutes: 5);

  setUp(() async {
    await core.init();
    store = FakeStore();
    activity = FakeRunningActivity();
    clock = FakeClock();
    repo = SettingsRepositoryImp(store: store, logger: di.get<Logger>());
    settings = const ClockSettings(systemAlerts: true);
  });
  tearDown(di.reset);

  CountdownController countdown() => CountdownController(
    repository: repo,
    alerts: FakeAlerts(),
    sound: FakeSound(),
    settings: () => settings,
    logger: di.get<Logger>(),
    now: clock.call,
    elapsed: clock.monotonic,
    activity: activity,
  );

  List<(RunningActivityAction, String)> buttons(RunningActivityState state) => [
    for (final a in state.actions) (a.action, a.label),
  ];

  group('countdown', () {
    testWidgets('running counts down with Pause and Reset; paused freezes '
        'with Resume and Reset; reset ends it', (tester) async {
      final c = countdown();
      await c.start(five);
      var shown = activity.showing[_countdown]!;
      expect(shown.title, strings.clock.preset_spoken_minutes(5));
      expect(shown.detail, isNull);
      var time = shown.time as CountingDown;
      expect(time.startedAt, clock.now);
      expect(time.endsAt, clock.now.add(five));
      expect(buttons(shown), [
        (RunningActivityAction.pause, strings.clock.action_pause),
        (RunningActivityAction.reset, strings.clock.action_reset),
      ]);

      clock.pass(const Duration(seconds: 59, milliseconds: 400));
      await c.pause();
      shown = activity.showing[_countdown]!;
      expect(
        (shown.time as Paused).at,
        const Duration(minutes: 4, seconds: 1),
        reason: 'rounded up to the second, like the display',
      );
      expect(buttons(shown), [
        (RunningActivityAction.resume, strings.clock.action_resume),
        (RunningActivityAction.reset, strings.clock.action_reset),
      ]);

      clock.pass(const Duration(minutes: 1));
      await c.resume();
      time = activity.showing[_countdown]!.time as CountingDown;
      expect(time.endsAt.difference(time.startedAt), five);
      expect(
        time.endsAt.difference(clock.now),
        const Duration(minutes: 4, milliseconds: 600),
      );

      await c.reset();
      expect(activity.showing, isEmpty);
      expect(activity.log.last, _countdown);
      await c.close();
    });

    testWidgets('ticks never update it; finishing ends it', (tester) async {
      final c = countdown();
      await c.start(five);
      expect(activity.log, hasLength(1));
      clock.pass(const Duration(minutes: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(activity.log, hasLength(1));
      clock.pass(five);
      await tester.pump(const Duration(seconds: 1));
      expect(c.state.status, CountdownStatus.finished);
      expect(activity.showing, isEmpty);
      await c.close();
    });

    testWidgets('a Pomodoro phase is titled with its phase and round', (
      tester,
    ) async {
      final c = countdown();
      await c.startPomodoro();
      expect(
        activity.showing[_countdown]!.title,
        strings.clock.pomodoro_focus(1),
      );
      clock.pass(const Pomodoro().duration);
      await tester.pump(const Duration(seconds: 1));
      expect(
        activity.showing[_countdown]!.title,
        strings.clock.pomodoro_break(1),
      );
      await c.reset();
      await c.close();
    });

    testWidgets('follows System notifications: off shows nothing, turning it '
        'on shows a running or paused countdown, off ends it', (tester) async {
      settings = const ClockSettings();
      final c = countdown();
      await c.syncAlert();
      expect(activity.log, [_countdown], reason: 'idle: nothing to show');
      await c.start(five);
      expect(activity.showing, isEmpty);

      settings = const ClockSettings(systemAlerts: true);
      await c.syncAlert();
      expect(activity.showing[_countdown]!.time, isA<CountingDown>());
      await c.pause();
      settings = const ClockSettings();
      await c.syncAlert();
      expect(activity.showing, isEmpty);
      settings = const ClockSettings(systemAlerts: true);
      await c.syncAlert();
      expect(activity.showing[_countdown]!.time, isA<Paused>());
      await c.reset();
      await c.close();
    });

    testWidgets('only the newest transition shows: a slow start then reset '
        'never shows it', (tester) async {
      final c = countdown();
      final gate = Completer<void>();
      store.hold = gate;
      final starting = c.start(five);
      final resetting = c.reset();
      store.hold = null;
      gate.complete();
      await starting;
      await resetting;
      expect(activity.log, [_countdown]);
      await c.close();
    });

    testWidgets('load brings it in line with the restored countdown', (
      tester,
    ) async {
      // Nothing saved: an activity a past launch left behind is removed.
      final idle = countdown();
      await idle.load();
      expect(activity.log, [_countdown]);

      await idle.start(five);
      await idle.close();
      activity.log.clear();
      final running = countdown();
      await running.load();
      expect(activity.log.single, isA<RunningActivityState>());
      expect(activity.showing[_countdown]!.time, isA<CountingDown>());

      await running.pause();
      await running.close();
      activity.log.clear();
      final paused = countdown();
      await paused.load();
      expect(activity.log.single, isA<RunningActivityState>());
      expect(activity.showing[_countdown]!.time, isA<Paused>());
      await paused.close();
    });
  });

  group('stopwatch', () {
    late FakeStopwatch watch;
    var on = true;

    setUp(() {
      watch = FakeStopwatch();
      on = true;
    });

    StopwatchController stopwatch() => StopwatchController(
      stopwatch: watch,
      activity: activity,
      showActivity: () => on,
      now: clock.call,
    );

    testWidgets('running counts up from now minus the reading with Lap and '
        'Pause; a lap is the detail; paused freezes; reset ends it', (
      tester,
    ) async {
      final c = stopwatch();
      c.start();
      await tester.pump();
      var shown = activity.showing[_stopwatch]!;
      expect(shown.title, strings.clock.stopwatch);
      expect(shown.detail, isNull);
      expect((shown.time as CountingUp).startedAt, clock.now);
      expect(buttons(shown), [
        (RunningActivityAction.lap, strings.clock.action_lap),
        (RunningActivityAction.pause, strings.clock.action_pause),
      ]);

      watch.reading = const Duration(seconds: 12);
      clock.pass(const Duration(seconds: 12));
      await tester.pump(const Duration(seconds: 1));
      expect(activity.log, hasLength(1), reason: 'ticks never update it');

      c.lap();
      await tester.pump();
      shown = activity.showing[_stopwatch]!;
      expect(
        shown.detail,
        strings.clock.lap_label(
          1,
          formatStopwatch(const Duration(seconds: 12)),
        ),
      );
      expect(
        (shown.time as CountingUp).startedAt,
        clock.now.subtract(const Duration(seconds: 12)),
      );

      c.pause();
      await tester.pump();
      shown = activity.showing[_stopwatch]!;
      expect((shown.time as Paused).at, const Duration(seconds: 12));
      expect(shown.detail, isNotNull);
      expect(buttons(shown), [
        (RunningActivityAction.resume, strings.clock.action_resume),
        (RunningActivityAction.reset, strings.clock.action_reset),
      ]);

      c.reset();
      await tester.pump();
      expect(activity.showing, isEmpty);
      expect(activity.log.last, _stopwatch);
      await c.close();
    });

    testWidgets('a quick start then reset leaves nothing showing', (
      tester,
    ) async {
      final c = stopwatch();
      c
        ..start()
        ..reset();
      await tester.pump();
      expect(activity.showing, isEmpty);
      expect(activity.log.last, _stopwatch);
      await c.close();
    });

    testWidgets('follows System notifications through syncActivity', (
      tester,
    ) async {
      on = false;
      final c = stopwatch();
      c.start();
      await tester.pump();
      expect(activity.showing, isEmpty);
      on = true;
      await c.syncActivity();
      expect(activity.showing[_stopwatch]!.time, isA<CountingUp>());
      on = false;
      await c.syncActivity();
      expect(activity.showing, isEmpty);
      await c.close();
    });

    testWidgets('without an activity, and with the defaults, it still runs', (
      tester,
    ) async {
      final none = StopwatchController(stopwatch: watch);
      await none.syncActivity();
      await none.close();
      final defaults = StopwatchController(
        stopwatch: FakeStopwatch(),
        activity: activity,
      );
      final before = DateTime.now();
      defaults.start();
      await tester.pump();
      final time = activity.showing[_stopwatch]!.time as CountingUp;
      expect(time.startedAt.isBefore(before), isFalse);
      await defaults.close();
    });
  });

  group('init', () {
    setUp(() {
      di
        ..register<KeyValueStore>(store)
        ..register<LocalAlerts>(FakeAlerts())
        ..register<RunningActivity>(activity)
        ..register<SoundPlayer>(FakeSound())
        ..register<OrientationLock>(FakeOrientation())
        ..register<FullScreenController>(FakeFullScreen());
    });

    test('ends what a past launch left behind', () async {
      await flip_clock.init();
      await pumpEventQueue();
      expect(activity.log, unorderedEquals([_countdown, _stopwatch]));
    });

    test('buttons drive the countdown, also on one restored at launch, and '
        'di.reset stops listening', () async {
      store.data[SettingsRepositoryImp.settingsKey] = '{"systemAlerts":true}';
      final earlier = CountdownController(
        repository: repo,
        alerts: FakeAlerts(),
        sound: FakeSound(),
        settings: () => settings,
        logger: di.get<Logger>(),
      );
      await earlier.start(five);
      await earlier.close();

      await flip_clock.init();
      final c = di.get<CountdownController>();
      expect(c.state.status, CountdownStatus.running);
      expect(activity.showing[_countdown]!.time, isA<CountingDown>());

      Future<void> press(RunningActivityAction action) async {
        activity.press(_countdown, action);
        await pumpEventQueue();
      }

      await press(RunningActivityAction.lap);
      expect(c.state.status, CountdownStatus.running, reason: 'no laps');
      await press(RunningActivityAction.pause);
      expect(c.state.status, CountdownStatus.paused);
      expect(activity.showing[_countdown]!.time, isA<Paused>());
      await press(RunningActivityAction.resume);
      expect(c.state.status, CountdownStatus.running);
      await press(RunningActivityAction.reset);
      expect(c.state.status, CountdownStatus.idle);
      expect(activity.showing, isEmpty);

      activity.press('someone-else', RunningActivityAction.pause);
      await pumpEventQueue();
      expect(c.state.status, CountdownStatus.idle);

      expect(activity.hasListener, isTrue);
      await di.reset();
      expect(activity.hasListener, isFalse);
    });

    test('buttons drive the stopwatch', () async {
      store.data[SettingsRepositoryImp.settingsKey] = '{"systemAlerts":true}';
      await flip_clock.init();
      final c = di.get<StopwatchController>();

      Future<void> press(RunningActivityAction action) async {
        activity.press(_stopwatch, action);
        await pumpEventQueue();
      }

      await press(RunningActivityAction.resume);
      expect(c.state.running, isTrue);
      expect(activity.showing[_stopwatch]!.time, isA<CountingUp>());
      await press(RunningActivityAction.lap);
      expect(c.state.laps, hasLength(1));
      await press(RunningActivityAction.pause);
      expect(c.state.running, isFalse);
      await press(RunningActivityAction.reset);
      expect(c.state.laps, isEmpty);
      expect(activity.showing, isEmpty);
    });

    test('switching System notifications shows and ends both', () async {
      await flip_clock.init();
      final settings = di.get<SettingsController>();
      final timer = di.get<CountdownController>();
      di.get<StopwatchController>().start();
      await timer.start(five);
      await pumpEventQueue();
      expect(activity.showing, isEmpty);

      await settings.setSystemAlerts(true);
      await pumpEventQueue();
      expect(activity.showing.keys, unorderedEquals([_countdown, _stopwatch]));

      await settings.setSystemAlerts(false);
      await pumpEventQueue();
      expect(activity.showing, isEmpty);
    });
  });
}
