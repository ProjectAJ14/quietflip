# live_activity

Something that counts down or up, shown outside the app with buttons,
behind one small Dart contract. iOS: a Live Activity (lock screen and
Dynamic Island) whose views are in the app's widget extension
(`apps/quietflip/ios/QuietflipActivity`). Android: an ongoing, silent
notification drawn as flip cards, whose layouts are in `android/`.

```dart
// The Android notification channel; its name shows in system settings.
final LiveActivities live = ChannelLiveActivities(
  channelId: 'activity',
  channelName: 'Timers',
);
if (await live.isSupported()) {
  await live.show(
    LiveActivityContent.countingDown(
      id: 'countdown',
      title: 'Focus',
      startedAt: DateTime.now(),
      endsAt: DateTime.now().add(const Duration(minutes: 25)),
      buttons: const [(id: 'pause', label: 'Pause'), (id: 'reset', label: 'Reset')],
    ),
  );
}
live.presses.listen((press) => print('${press.id}: ${press.action}'));
await live.end('countdown');
```

Calls throw `LiveActivityException`. See `CLAUDE.md` for how buttons reach
the app, what the app must declare on iOS and how the Android notification
is drawn. The Android digits use the system's bold condensed
face, because a notification cannot load a font from the app.
