import 'dart:async';

import 'package:device_services/device_services.dart';
import 'package:device_services/src/running_activity/live_running_activity.dart';
import 'package:device_services/src/running_activity/no_running_activity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_activity/live_activity.dart';

import 'fakes.dart';

class _FakeLive implements LiveActivities {
  bool supported = true;
  Object? failure;
  final shown = <LiveActivityContent>[];
  final ended = <String>[];
  final pressed = StreamController<({String id, String action})>.broadcast();

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<void> show(LiveActivityContent content) async {
    if (failure case final failure?) throw failure;
    shown.add(content);
  }

  @override
  Future<void> end(String id) async {
    if (failure case final failure?) throw failure;
    ended.add(id);
  }

  @override
  Stream<({String id, String action})> get presses => pressed.stream;
}

void main() {
  late FakeLogger logger;
  late _FakeLive live;
  late LiveRunningActivity activity;
  final now = DateTime.utc(2030, 1, 1, 12);

  setUp(() {
    logger = FakeLogger();
    live = _FakeLive();
    activity = LiveRunningActivity(live: live, logger: logger, now: () => now);
  });

  tearDown(() => live.pressed.close());

  const pauseReset = [
    (action: RunningActivityAction.pause, label: 'Pause'),
    (action: RunningActivityAction.reset, label: 'Reset'),
  ];

  group('show', () {
    test('a countdown passes both times, the detail and the buttons with '
        'their labels', () async {
      final startedAt = now.subtract(const Duration(minutes: 5));
      final endsAt = now.add(const Duration(minutes: 20));
      await activity.show(
        RunningActivityState(
          id: 'countdown',
          title: 'Focus',
          detail: 'Round 1',
          time: CountingDown(startedAt: startedAt, endsAt: endsAt),
          actions: pauseReset,
        ),
      );
      final content = live.shown.single;
      expect(content.id, 'countdown');
      expect(content.title, 'Focus');
      expect(content.detail, 'Round 1');
      expect(content.startedAt, startedAt);
      expect(content.endsAt, endsAt);
      expect(content.paused, isNull);
      expect(content.buttons, [
        (id: 'pause', label: 'Pause'),
        (id: 'reset', label: 'Reset'),
      ]);
    });

    test('a stopwatch counts up from its start', () async {
      final startedAt = now.subtract(const Duration(seconds: 42));
      await activity.show(
        RunningActivityState(
          id: 'stopwatch',
          title: 'Stopwatch',
          time: CountingUp(startedAt: startedAt),
        ),
      );
      final content = live.shown.single;
      expect(content.startedAt, startedAt);
      expect(content.endsAt, isNull);
      expect(content.paused, isNull);
      expect(content.detail, isNull);
      expect(content.buttons, isEmpty);
    });

    test('paused passes the frozen time', () async {
      await activity.show(
        const RunningActivityState(
          id: 'countdown',
          title: 'T',
          time: Paused(Duration(minutes: 4, seconds: 5)),
        ),
      );
      final content = live.shown.single;
      expect(content.paused, const Duration(minutes: 4, seconds: 5));
      expect(content.startedAt, isNull);
      expect(content.endsAt, isNull);
    });

    test('a countdown that is already over is removed, not shown', () async {
      await activity.show(
        RunningActivityState(
          id: 'countdown',
          title: 'T',
          time: CountingDown(
            startedAt: now.subtract(const Duration(minutes: 5)),
            endsAt: now,
          ),
        ),
      );
      expect(live.ended, ['countdown']);
      expect(live.shown, isEmpty);
    });

    test('where Live Activities are unavailable or turned off it logs and '
        'shows nothing', () async {
      live.supported = false;
      await activity.show(
        const RunningActivityState(
          id: 'countdown',
          title: 'T',
          time: Paused(Duration.zero),
        ),
      );
      expect(logger.warnings, hasLength(1));
      expect(live.shown, isEmpty);
    });

    test('a failing plugin is logged, not rethrown', () async {
      live.failure = const LiveActivityException('show');
      await activity.show(
        const RunningActivityState(
          id: 'countdown',
          title: 'T',
          time: Paused(Duration.zero),
        ),
      );
      expect(logger.errors, hasLength(1));
    });
  });

  group('end', () {
    test('ends the id', () async {
      await activity.end('stopwatch');
      expect(live.ended, ['stopwatch']);
    });

    test('a failing plugin is logged, not rethrown', () async {
      live.failure = const LiveActivityException('end');
      await activity.end('stopwatch');
      expect(logger.errors, hasLength(1));
    });
  });

  group('actions', () {
    test('a pressed button arrives with its activity id; unknown buttons do '
        'not; a failing plugin is logged and the stream goes on', () async {
      final got = <({String id, RunningActivityAction action})>[];
      final errors = <Object>[];
      final sub = activity.actions.listen(got.add, onError: errors.add);
      live.pressed.add((id: 'countdown', action: 'pause'));
      live.pressed.add((id: 'countdown', action: 'snooze'));
      live.pressed.addError(const LiveActivityException('listen'));
      live.pressed.add((id: 'stopwatch', action: 'lap'));
      await pumpEventQueue();
      expect(got, [
        (id: 'countdown', action: RunningActivityAction.pause),
        (id: 'stopwatch', action: RunningActivityAction.lap),
      ]);
      expect(errors, isEmpty);
      expect(logger.errors, hasLength(1));
      await sub.cancel();
    });

    test('cancelling stops listening to the plugin', () async {
      final sub = activity.actions.listen((_) {});
      expect(live.pressed.hasListener, isTrue);
      await sub.cancel();
      expect(live.pressed.hasListener, isFalse);
    });
  });

  test('NoRunningActivity shows nothing and has no actions', () async {
    const none = NoRunningActivity();
    await none.show(
      const RunningActivityState(
        id: 'countdown',
        title: 'T',
        time: Paused(Duration.zero),
      ),
    );
    await none.end('countdown');
    expect(await none.actions.isEmpty, isTrue);
  });
}
