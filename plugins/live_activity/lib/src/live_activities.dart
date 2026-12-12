/// What one activity shows: a title, an optional second line, a time
/// that counts down, counts up or stands still, and up to two buttons.
class LiveActivityContent {
  /// Counting down to [endsAt]; the bar fills from [startedAt].
  const LiveActivityContent.countingDown({
    required this.id,
    required this.title,
    required DateTime this.startedAt,
    required DateTime this.endsAt,
    this.detail,
    this.buttons = const [],
  }) : paused = null;

  /// Counting up from [startedAt].
  const LiveActivityContent.countingUp({
    required this.id,
    required this.title,
    required DateTime this.startedAt,
    this.detail,
    this.buttons = const [],
  }) : endsAt = null,
       paused = null;

  /// Standing still at [paused] (time left, or time elapsed).
  const LiveActivityContent.paused({
    required this.id,
    required this.title,
    required Duration this.paused,
    this.detail,
    this.buttons = const [],
  }) : startedAt = null,
       endsAt = null;

  /// Which activity this is; showing the same id again updates it.
  final String id;
  final String title;

  /// A second line, drawn beside the title.
  final String? detail;
  final DateTime? startedAt;
  final DateTime? endsAt;
  final Duration? paused;

  /// The buttons, in order: the first is drawn wide, the second small.
  /// `id` comes back on [LiveActivities.presses] and picks the icon
  /// (`pause`, `resume`, `reset`, `lap`; a button with another id is not
  /// drawn on Android); `label` is read by the screen reader.
  final List<({String id, String label})> buttons;
}

/// A call to the platform failed, or the platform has no native side
/// (anything but iOS and Android).
class LiveActivityException implements Exception {
  const LiveActivityException(this.operation, [this.cause]);

  /// What was being done: `isSupported`, `show`, `end` or `listen`.
  final String operation;
  final Object? cause;

  @override
  String toString() => 'LiveActivityException($operation, $cause)';
}

/// Activities the system shows outside the app, one per id: a Live
/// Activity on iOS, an ongoing notification on Android. Calls throw
/// [LiveActivityException] when the platform fails.
abstract interface class LiveActivities {
  /// Whether an activity can be shown now. iOS: 16.2 or newer, and the user
  /// has not turned Live Activities off for the app. Android: notifications
  /// are allowed for the app.
  Future<bool> isSupported();

  /// Starts the activity `content.id`, or updates it when it is already
  /// showing (also one left over from an earlier launch).
  Future<void> show(LiveActivityContent content);

  /// Removes the activity [id]; no-op when it is not showing.
  Future<void> end(String id);

  /// Buttons the user pressed. Each press opens the app; the one that
  /// started it is delivered once, to the first listener. A failure to
  /// reach the platform arrives as a [LiveActivityException] error.
  Stream<({String id, String action})> get presses;
}
