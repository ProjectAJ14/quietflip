import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_activity/live_activity.dart';

typedef _Press = ({String id, String action});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('live.iajaykumar.live_activity');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;
  late ChannelLiveActivities live;

  /// Answers every call from [answers] by method name (null when absent).
  void platform([Map<String, Object? Function()> answers = const {}]) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return answers[call.method]?.call();
    });
  }

  /// What the native side does when a button is pressed while listening.
  Future<void> press(Object? arguments) => messenger.handlePlatformMessage(
    channel.name,
    channel.codec.encodeMethodCall(MethodCall('press', arguments)),
    (_) {},
  );

  setUp(() {
    calls = [];
    live = ChannelLiveActivities();
    platform();
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  final startedAt = DateTime.utc(2030, 1, 1, 12);
  final endsAt = startedAt.add(const Duration(minutes: 25));

  group('show', () {
    test('a countdown sends both times and its buttons', () async {
      await live.show(
        LiveActivityContent.countingDown(
          id: 'countdown',
          title: 'Focus',
          detail: 'Round 1',
          startedAt: startedAt,
          endsAt: endsAt,
          buttons: const [
            (id: 'pause', label: 'Pause'),
            (id: 'reset', label: 'Reset'),
          ],
        ),
      );
      expect(calls.single.method, 'show');
      expect(calls.single.arguments, {
        'id': 'countdown',
        'title': 'Focus',
        'detail': 'Round 1',
        'mode': 'countdown',
        'startedAt': startedAt.millisecondsSinceEpoch,
        'endsAt': endsAt.millisecondsSinceEpoch,
        'pausedSeconds': null,
        'actions': [
          {'id': 'pause', 'label': 'Pause'},
          {'id': 'reset', 'label': 'Reset'},
        ],
        'channelId': 'activity',
        'channelName': 'Activity',
      });
    });

    test('a count up sends its start only, on the given Android '
        'notification channel', () async {
      live = ChannelLiveActivities(channelId: 'timers', channelName: 'Timers');
      await live.show(
        LiveActivityContent.countingUp(
          id: 'stopwatch',
          title: 'Stopwatch',
          startedAt: startedAt,
        ),
      );
      expect(calls.single.arguments, {
        'id': 'stopwatch',
        'title': 'Stopwatch',
        'detail': null,
        'mode': 'countUp',
        'startedAt': startedAt.millisecondsSinceEpoch,
        'endsAt': null,
        'pausedSeconds': null,
        'actions': <Object?>[],
        'channelId': 'timers',
        'channelName': 'Timers',
      });
    });

    test('paused sends whole seconds and no times', () async {
      await live.show(
        const LiveActivityContent.paused(
          id: 'countdown',
          title: 'Focus',
          paused: Duration(minutes: 4, seconds: 5, milliseconds: 900),
        ),
      );
      final arguments = calls.single.arguments as Map;
      expect(arguments['mode'], 'paused');
      expect(arguments['pausedSeconds'], 245);
      expect(arguments['startedAt'], isNull);
      expect(arguments['endsAt'], isNull);
    });

    test('a platform failure (rejected input, the system refusing) is a '
        'typed exception', () async {
      platform({'show': () => throw PlatformException(code: 'bad_args')});
      await expectLater(
        live.show(
          const LiveActivityContent.paused(
            id: '',
            title: 'T',
            paused: Duration.zero,
          ),
        ),
        throwsA(
          isA<LiveActivityException>()
              .having((e) => e.operation, 'operation', 'show')
              .having((e) => e.cause, 'cause', isA<PlatformException>())
              .having((e) => '$e', 'text', contains('show')),
        ),
      );
    });
  });

  test('end sends the id', () async {
    await live.end('stopwatch');
    expect(calls.single.method, 'end');
    expect(calls.single.arguments, 'stopwatch');
  });

  test('isSupported is the platform answer, false when it has none', () async {
    platform({'isSupported': () => true});
    expect(await live.isSupported(), isTrue);
    platform();
    expect(await live.isSupported(), isFalse);
  });

  test('a platform without the plugin is a typed exception', () async {
    messenger.setMockMethodCallHandler(channel, null);
    for (final call in [live.isSupported, () => live.end('x')]) {
      await expectLater(
        call(),
        throwsA(
          isA<LiveActivityException>().having(
            (e) => e.cause,
            'cause',
            isA<MissingPluginException>(),
          ),
        ),
      );
    }
  });

  group('presses', () {
    test('the press that opened the app arrives first, then later ones; '
        'malformed ones are dropped', () async {
      platform({
        'listen': () => {'id': 'countdown', 'action': 'resume'},
      });
      final got = <_Press>[];
      final sub = live.presses.listen(got.add);
      await pumpEventQueue();
      expect(calls.single.method, 'listen');
      await press({'id': 'stopwatch', 'action': 'lap'});
      await press({'id': 'stopwatch'});
      await press({'id': '', 'action': 'lap'});
      await press({'id': 'stopwatch', 'action': ''});
      await press({'id': 1, 'action': 'lap'});
      await press('stopwatch/lap');
      await press(null);
      expect(got, [
        (id: 'countdown', action: 'resume'),
        (id: 'stopwatch', action: 'lap'),
      ]);
      await sub.cancel();
    });

    test('nothing arrives when no button opened the app', () async {
      final got = <_Press>[];
      final sub = live.presses.listen(got.add);
      await pumpEventQueue();
      expect(got, isEmpty);
      await sub.cancel();
    });

    test('cancelling stops taking presses; listening again asks the '
        'platform again', () async {
      final got = <_Press>[];
      await live.presses.listen(got.add).cancel();
      await press({'id': 'stopwatch', 'action': 'lap'});
      expect(got, isEmpty);
      final sub = live.presses.listen(got.add);
      await pumpEventQueue();
      expect(calls.map((c) => c.method), ['listen', 'listen']);
      await press({'id': 'stopwatch', 'action': 'lap'});
      expect(got, [(id: 'stopwatch', action: 'lap')]);
      await sub.cancel();
    });

    test('a failing platform is a typed error on the stream', () async {
      platform({'listen': () => throw PlatformException(code: 'no')});
      final errors = <Object>[];
      final sub = live.presses.listen((_) {}, onError: errors.add);
      await pumpEventQueue();
      expect(errors.single, isA<LiveActivityException>());
      await sub.cancel();
    });
  });
}
