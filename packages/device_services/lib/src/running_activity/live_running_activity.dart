import 'package:core/core.dart';
import 'package:device_services/src/contracts/index.dart';
import 'package:device_services/src/guarded.dart';
import 'package:live_activity/live_activity.dart';

/// [RunningActivity] over the `live_activity` plugin: an iOS Live Activity
/// per id (lock screen and Dynamic Island), an Android ongoing notification
/// drawn as flip cards. The system draws the moving time itself, so the app
/// only updates it when something changes.
///
/// Buttons open the app and arrive on [actions].
class LiveRunningActivity implements RunningActivity {
  LiveRunningActivity({
    required LiveActivities live,
    required Logger logger,
    DateTime Function() now = DateTime.now,
  }) : _live = live,
       _logger = logger,
       _now = now;

  final LiveActivities _live;
  final Logger _logger;
  final DateTime Function() _now;

  @override
  late final Stream<({String id, RunningActivityAction action})> actions = _live
      .presses
      .handleError(
        (Object error, StackTrace stackTrace) => _logger.e(
          'device_services: activity buttons failed',
          error,
          stackTrace,
        ),
      )
      .expand((press) {
        final action = RunningActivityAction.values.asNameMap()[press.action];
        return [if (action != null) (id: press.id, action: action)];
      });

  @override
  Future<void> show(RunningActivityState state) =>
      guarded(_logger, 'show activity ${state.id}', () async {
        final time = state.time;
        // Already over: nothing to count down to.
        if (time is CountingDown && !time.endsAt.isAfter(_now())) {
          return _live.end(state.id);
        }
        // Older iOS, or the user turned Live Activities (iOS) or
        // notifications (Android) off for the app.
        if (!await _live.isSupported()) {
          _logger.w('device_services: activity ${state.id} not supported');
          return;
        }
        final id = state.id;
        final title = state.title;
        final detail = state.detail;
        final buttons = [
          for (final a in state.actions) (id: a.action.name, label: a.label),
        ];
        await _live.show(switch (time) {
          CountingDown(:final startedAt, :final endsAt) =>
            LiveActivityContent.countingDown(
              id: id,
              title: title,
              detail: detail,
              startedAt: startedAt,
              endsAt: endsAt,
              buttons: buttons,
            ),
          CountingUp(:final startedAt) => LiveActivityContent.countingUp(
            id: id,
            title: title,
            detail: detail,
            startedAt: startedAt,
            buttons: buttons,
          ),
          Paused(:final at) => LiveActivityContent.paused(
            id: id,
            title: title,
            detail: detail,
            paused: at,
            buttons: buttons,
          ),
        });
      }, null);

  @override
  Future<void> end(String id) =>
      guarded(_logger, 'end activity $id', () => _live.end(id), null);
}
