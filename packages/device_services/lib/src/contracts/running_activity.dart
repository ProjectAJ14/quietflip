/// A button on a running activity.
enum RunningActivityAction { pause, resume, reset, lap }

/// How a running activity's time moves.
sealed class RunningActivityTime {
  const RunningActivityTime();
}

/// Counting down to [endsAt]; [startedAt] is where its progress began.
final class CountingDown extends RunningActivityTime {
  const CountingDown({required this.startedAt, required this.endsAt});

  final DateTime startedAt;
  final DateTime endsAt;
}

/// Counting up from [startedAt].
final class CountingUp extends RunningActivityTime {
  const CountingUp({required this.startedAt});

  final DateTime startedAt;
}

/// Paused, showing [at] (time left, or time elapsed) until it changes.
final class Paused extends RunningActivityTime {
  const Paused(this.at);

  final Duration at;
}

/// What one running activity shows. The package holds no product copy:
/// the caller passes the title, the detail and each button's label.
class RunningActivityState {
  const RunningActivityState({
    required this.id,
    required this.title,
    required this.time,
    this.detail,
    this.actions = const [],
  });

  /// Which activity this is; showing the same id again replaces it.
  final String id;
  final String title;

  /// A second line, such as the latest lap.
  final String? detail;
  final RunningActivityTime time;

  /// The buttons to offer, in order.
  final List<({RunningActivityAction action, String label})> actions;
}

/// Something running that the system keeps showing outside the app (an
/// ongoing notification on Android, a Live Activity on iOS), with buttons.
///
/// Implementations log and return gracefully (never throw) when the
/// platform is unsupported or notifications are not permitted, and never
/// ask for permission themselves.
abstract interface class RunningActivity {
  /// Shows [state], replacing what the activity with its id showed before.
  Future<void> show(RunningActivityState state);

  /// Removes the activity [id]; no-op when it is not showing.
  Future<void> end(String id);

  /// Buttons the user pressed, including the one that opened the app (once,
  /// to the first listener).
  Stream<({String id, RunningActivityAction action})> get actions;
}
