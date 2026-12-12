# Quietflip: `plugins/live_activity`

Something that counts down or up, shown by the system outside the app,
with buttons that open the app. On iOS it is a Live Activity (lock screen
and Dynamic Island); on Android an ongoing notification drawn as flip
cards. The plugin starts, updates and ends it and reports button presses,
through one Dart contract. The iOS views live in the app's widget extension
(`apps/quietflip/ios/QuietflipActivity`), because WidgetKit views must be
compiled into an extension; the Android layouts live here, because a
notification can only use the resources of the app and its plugins.

Read the root `CLAUDE.md` and `plugins/CLAUDE.md` first. Update this file in
the same change as the code it describes.

## Public API (`package:live_activity/live_activity.dart`)

| Symbol | Kind | Use |
|---|---|---|
| `LiveActivities` | contract | `isSupported()` (iOS: 16.2+ and Live Activities allowed for the app; Android: notifications allowed for the app), `show(LiveActivityContent)` (start, or update the one with that id, also one left by an earlier launch), `end(String id)` (no-op when not showing), `presses` (`Stream<({String id, String action})>`: each button press; the one that started the app once, to the first listener) |
| `LiveActivityContent` | model | `.countingDown(id, title, startedAt, endsAt)`, `.countingUp(id, title, startedAt)`, `.paused(id, title, paused)`; each with optional `detail` and `buttons` (`({id, label})`, at most two are drawn: first wide, second small; `id` picks the icon: `pause`, `resume`, `reset`, `lap`; Android leaves out a button with any other id) |
| `LiveActivityException(operation, [cause])` | exception | Every failed call: a `PlatformException` from the platform, or no native side at all (`MissingPluginException`, any platform but iOS and Android). On `presses` it arrives as a stream error |
| `ChannelLiveActivities({channelId, channelName})` | implementation | The contract over the method channel. The two arguments are the Android notification channel (defaults `activity` / `Activity`; the name shows in system settings, so the caller passes it localized); they travel with every `show` and iOS ignores them |

## Layout

| Path | Responsibility |
|---|---|
| `lib/src/live_activities.dart` | Contract, content, exception |
| `lib/src/channel_live_activities.dart` | The channel: name, argument map and error conversion, all private |
| `ios/live_activity/Sources/live_activity/LiveActivityPlugin.swift` | ActivityKit calls, reading a `show` call's arguments (`state(_:)`) and the button URLs (`press(from:)`) |
| `ios/live_activity/Sources/live_activity/RunningActivityAttributes.swift` | The activity's data (`ActivityAttributes`) and the button URL format; **also compiled into the app's widget extension**, which references this file by path |
| `ios/live_activity/Sources/live_activity/RunningActivityLayout.swift` | Everything the Live Activity decides, as plain values: the hours shown, whether a countdown is over, the buttons drawn and their symbols, the stale date, the timer text's interval, and `CardLayout` (cards, sizes, letter spacing, mask, the drawn `0`). Foundation and CoreGraphics only, and every function takes `now`, so XCTest runs it; **also compiled into the app's widget extension**, whose views only read it |
| `ios/live_activity/Package.swift`, `ios/live_activity.podspec` | Swift Package Manager (what the app uses) and the CocoaPods fallback |
| `android/src/main/kotlin/.../ActivityPlan.kt` | `plan(args, nowMs, buttonIds)`: everything one `show` decides (end instead, cards, zero, paused text, spoken time, buttons, timeout, notification id, Chronometer offset, delay to the next redraw). No Android import, so JUnit runs it |
| `android/src/main/kotlin/.../ActivityNotification.kt` | `ActivityNotification` (an `object` that needs only a `Context`): posts the plan (channel, `RemoteViews`, button intents), keeps each id's arguments, schedules the redraw. `RedrawReceiver`: the alarm's target |
| `android/src/main/kotlin/.../LiveActivityPlugin.kt` | The method channel and the presses (`onNewIntent`, the press that started the app) |
| `android/src/main/AndroidManifest.xml` | Declares `RedrawReceiver` (`exported="false"`); it merges into the app's manifest |
| `android/src/test/kotlin/.../ActivityPlanTest.kt` | JUnit 4 tests of `plan` |
| `android/src/main/res/layout/live_activity_collapsed.xml`, `live_activity_expanded.xml` | The two custom notification views: one 48 dp row, and title + cards + buttons |
| `android/src/main/res/values/live_activity.xml` | Colours, the digits' style and the numbers that put them on their cards (formula in the file) |
| `android/src/main/res/drawable/` | Card ground and fold (vectors that stretch to the card), panel, button grounds, button icons, status-bar icon |
| `test/` | Channel tests with `TestDefaultBinaryMessengerBinding`; `android_layout_test.dart` reads the Android XML, manifest and Kotlin files and pins what no compiler checks |

## How it works

- One method channel, both ways. Dart calls `isSupported`, `show`, `end`
  and `listen`; the platform calls `press` on Dart. Times cross as milliseconds since
  the epoch, a paused time as whole seconds.
- iOS: the system's list (`Activity<RunningActivityAttributes>.activities`) is the
  only record of what is showing, so an activity started by an earlier
  launch is updated or ended by id like any other. No push tokens, no App
  Group.
- iOS: a countdown's `staleDate` is its end (the widget then draws zeros
  and no buttons); a count up under an hour goes stale at the hour, so the
  widget adds its hours card. The stale redraw is the system's to make: on
  the simulator's lock screen it was not seen to happen, so the widget
  does not depend on it where it can avoid it (see the app's
  `CLAUDE.md`, `QuietflipActivity.swift`).
- iOS: a button is a link `quietflip-activity://<activity id>/<button id>`
  (`RunningActivityAttributes.urlScheme`; the app declares the scheme in its
  `Info.plist`). The plugin registers as a scene delegate
  (`registrar.addSceneDelegate`) and gets the URL in
  `scene(_:openURLContexts:)`, or in `scene(_:willConnectTo:options:)` when
  it starts the app. It returns `true` for its own scheme only, which stops
  Flutter from handing the URL to the router as a deep link; every other
  URL is left to Flutter and the other plugins. Until Dart calls `listen`
  the latest press is kept and returned by that call.

### Android

Every resource is prefixed `live_activity_`, because a plugin's resources
are merged into the app's.

The app targets Android 12 or newer, where a notification cannot be fully
custom: the system always draws its own header (icon, app name, expander)
and gives a custom view 48 dp collapsed and about 252 dp expanded, on a
background the app does not choose. So the plugin sets a collapsed and an
expanded custom view (`setCustomContentView`, `setCustomBigContentView`),
each on its own black rounded panel inside that frame. On Android 8 to 11
the same views fill the whole notification.

The time is a `Chronometer`, which the system ticks by itself and which
prints `09:03` under an hour and `1:09:03` from one. It cannot print a
part of the time, so every card holds its own `Chronometer` with the whole
time, behind a window one pair of digits wide: the text is right-aligned
and moved right by one group (colon, two digits, their spacing) per card
from the end, so the seconds card's window shows the seconds, the minutes
card's the minutes, and the colons are cut off. The digits are the
system's bold condensed face (`sans-serif-condensed`, Roboto Condensed
Bold on stock Android). Each card's fold and hinge pins lie above its
window. Sizes are dp, never sp. A paused time is three plain grey
`TextView`s, one per card: a stopped `Chronometer` prints a new time
whenever the system rebuilds the views.

The app shows a countdown rounded up to the second (`00:01` until the
end), but a `Chronometer` rounds it down. So a countdown's `Chronometer`
gets its end plus 998 ms, and the hours card is chosen from the same
rounded-up time (`left + 999` ms). A count up is rounded down on both
sides and needs neither. `setTimeoutAfter` keeps the true end.

The hours card and the `0` before a one-digit hour are chosen when the
notification is posted, but the text changes shape by itself at one hour and
at ten. So each `show` stores its arguments (JSON in the `live_activity`
shared preferences, one key per id, removed by `end`) and, when an edge lies
ahead, schedules the same redraw twice: a handler on the main thread, which
is on time while the process is alive and the device awake, and an inexact
alarm (`setAndAllowWhileIdle`, no permission) to `RedrawReceiver`, which the
system delivers also when the app is cached or dead, starting a process
without Flutter if it has to. Either one reads the stored arguments and
shows them again, which plans from the current time, cancels the other and
schedules the next edge; a stored countdown that is already over is ended
instead. A new `show` and `end` cancel both.

A screen reader hears the time once. Every card holds the whole time, so
the hours and minutes `Chronometer`s, the three paused texts and the drawn
`0` are hidden from accessibility (`importantForAccessibility="no"`).
Running, the seconds `Chronometer` speaks; paused, the row of cards
(`live_activity_cards`) is described as `1:29:47` or `29:47`, digits only,
because the Kotlin side has no localized strings.

With an hours card the collapsed row has no room for both buttons and a
title on a narrow phone, so there the second button is hidden; the expanded
view keeps both.

A running countdown carries `setTimeoutAfter`, so the system removes it at
its end, also when the app is dead, and the `Chronometer` never shows a time
below zero; a `show` for a countdown already over ends it instead. Before
Android 15 the system does not drop that timeout when the notification is
replaced, so a running countdown is posted as (tag id, 1) and everything
else as (tag id, 0), each `show` cancelling the other one.

A button is an activity `PendingIntent` to the app's launcher activity with
the action `live.iajaykumar.live_activity.PRESS` and the two ids as extras.
The own action makes Android deliver it to a running activity through
`onNewIntent` (an intent equal to the launcher's only brings the task
forward), and there is no data URI, which Flutter would pass to the router
as a deep link. The plugin reads it in `onNewIntent` for a running activity.
A press that starts the app stays the task's launch intent for as long as
the task lives, so it is read on a fresh create only: the plugin registers
`addOnSaveStateListener`, and `FlutterActivity.onCreate` calls its
`onRestoreInstanceState` after `onAttachedToActivity`, with null when the
activity has no saved state. A rotation, and a task the system rebuilds
after killing the process (the user returns by the launcher icon), arrive
with saved state and are skipped; a finished task reopened from the recent
apps has no state but carries `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY` and is
skipped too. A tap elsewhere is the plain launcher intent. Nothing is
declared in the app's manifest: the receiver is in the plugin's, and there
is no service and no permission (`POST_NOTIFICATIONS` is the app's, asked
by the feature).

## Rules

- Android views may only use classes `RemoteViews` can inflate
  (`FrameLayout`, `LinearLayout`, `TextView`, `ImageView`, `ImageButton`,
  `Chronometer`): no `View`, no `Space`, no custom views.
- Change a text size or letter spacing only together with the window and
  shift sizes in `values/live_activity.xml`; the formula is there. Card
  sizes and gaps are free: nothing else depends on them.

- Keep `RunningActivityAttributes.swift` free of Flutter and UIKit: the
  extension compiles it too. Changing a field changes what both sides
  encode; change the plugin's decoding and the widget's views in the same
  change.
- `RunningActivityLayout.swift` is compiled into the extension the same
  way, and is what the XCTest suite tests. Keep it to Foundation and
  CoreGraphics (no SwiftUI, UIKit or Flutter) and never read the clock in
  it (`Date()`, `timeIntervalSinceNow`): take `now`. A new condition or
  piece of arithmetic for the views goes there with a test, not into
  `QuietflipActivity.swift`. The app's `live_activity_target_test.dart`
  checks its imports and that it has no `Date()`.
- Never duplicate either file into the app. One file, two targets.
- The app must use the UIScene lifecycle (it does): URL opens are not read
  from the application delegate.

## Common changes

- **Show something new on the activity:** a field on `ContentState`, its key
  in `ChannelLiveActivities.show` and `LiveActivityPlugin.state`, a
  parameter on `LiveActivityContent`, the view in the app's
  `QuietflipActivity.swift`; assert the key in
  `test/channel_live_activities_test.dart` and the decoding in the app's
  `ios/RunnerTests/RunnerTests.swift`.
- **Change what the iOS activity decides** (cards, padding, digit
  positions, buttons, stale date): `RunningActivityLayout.swift` and its
  cases in the app's `ios/RunnerTests/RunnerTests.swift`.
- **Add a button:** pass another `buttons` id and give it an icon in
  `Action.symbol` in `RunningActivityLayout.swift` (iOS) and in `icons` in
  `ActivityNotification.kt` with a vector drawable (Android); add the id to
  the list in `test/android_layout_test.dart`, which checks both.
- **Change what a `show` decides on Android** (cards, rounding, buttons,
  redraw time): `ActivityPlan.kt` and its JUnit test, not the posting code.
- **Change the Android look:** the layouts and `values/live_activity.xml`;
  check on an emulator (start a timer with Settings > Sound & alerts >
  System notifications on, pull the shade down, expand the notification,
  also with a timer over an hour). `flutter test` cannot render it.

## Tests

`dart run melos exec --scope=live_activity -- flutter test`: every call's
arguments per mode, a platform failure and a missing native side as typed
exceptions, presses (the launch press first, malformed ones dropped,
cancel and listen again, a failing platform as a stream error), and
`android_layout_test.dart`: the digit windows' arithmetic, the views a
notification may hold, every id and drawable any Kotlin file names, the
accessibility attributes, the receiver declared and not exported, and an
icon for each button id (`pause`, `resume`, `reset`, `lap`) in the Kotlin
`icons` map and in the iOS `Action.symbol` switch.
`dart run melos run coverage` must stay 100%.

`cd apps/quietflip/android && ./gradlew :live_activity:testDebugUnitTest`:
the JUnit tests of `ActivityPlan.kt` (every mode, each missing or invalid
field, a countdown already over, the rounding, both directions around
1:00:00 and 10:00:00, paused in each range, the buttons). `gradlew` is not
in git: `flutter build apk --config-only` (or any Android build) in
`apps/quietflip` creates it. CI runs them in the `Android unit tests` job
of `quality.yml`. They are not part of the coverage gate; keep every line
of `ActivityPlan.kt` tested by hand.

`cd apps/quietflip/ios && xcodebuild test -workspace Runner.xcworkspace -scheme Runner -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:RunnerTests -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO`
(any installed iPhone simulator; `flutter build ios --config-only --simulator --debug`
in `apps/quietflip` first on a fresh checkout): the XCTest cases of the
Swift side, 28 of them in the app's `ios/RunnerTests/RunnerTests.swift`.
They live in the app's test target because the plugin's own
`Package.swift` cannot be built alone (its `../FlutterFramework`
dependency exists only in the package Flutter generates inside the app),
while the app's build already compiles the plugin's module for the
simulator; the tests reach it with `@testable import live_activity` and
the project file needed no change. Covered: every line of
`RunningActivityLayout.swift` (hours and card count on both sides of
1:00:00 and 10:00:00 in each mode, a countdown over at its end and up to
5 s early when stale, a stale count up showing an hour, the text's padding
and fixed text, the dimmed lock screen's missing seconds, the drawn `0`,
the buttons, the clock text, the symbols, the stale date, and the
geometry: each pair of digits centred on its card and clear of the mask's
trim, each colon centred on the strip the mask hides, the drawn `0` where
a first digit would be, the mask's cut between the hours card's digits),
`LiveActivityPlugin.state(_:)` per mode with each field missing, and the
button URL there and back with other URLs refused. CI runs them in the
`iOS unit tests` job of `quality.yml`. They are not part of the coverage
gate; keep every line of `RunningActivityLayout.swift` tested by hand
(add `-enableCodeCoverage YES -resultBundlePath <dir>.xcresult` and read
`xcrun xccov view --report <dir>.xcresult`).

Still without unit tests: on iOS the rendered views (what
`QuietflipActivity.swift` draws from those values, the font's real glyph
widths, the system's own timer text) and the ActivityKit and scene calls
in `LiveActivityPlugin.swift` (`handle`, `show`, `consume`); on Android
posting the notification, the alarm, the receiver and the presses. They
are checked by building the app (`flutter build ios`, `flutter build apk`)
and on a device.

## Gotchas

- An Android notification cannot use the app's fonts: a `@font` resource
  on a `RemoteViews` text is ignored and the system's default face is drawn
  (seen on Android 16). So the Android digits are the system's condensed
  bold, not Barlow Condensed, and their widths in `values/live_activity.xml`
  were measured on a Pixel emulator; a phone whose maker replaces that face
  may show the digits slightly off their cards.
- `Activity.request` only works while the app is in the foreground; a
  `show` for a new id from the background fails with a typed exception.
  Updates and `end` work in the background.
- An activity outlives the app. If the app is killed, a countdown's
  activity stays (showing `0:00` after its end) until the next launch ends
  it or the system removes it (8 hours active, 4 more on the lock screen).
- iOS 16.1 has Live Activities but not the `ActivityContent` API used here:
  it is reported as unsupported.
- After `presses` loses its last listener, a press made before the next
  listener is dropped (the platform keeps only a press made before the
  first `listen`).
- Android: while the app is cached or dead, the redraw at one hour and at
  ten comes from an inexact alarm, which the system may deliver minutes
  late, mostly in Doze. Until then a stopwatch that passed an hour shows
  only its minutes and seconds on two cards, and a countdown that dropped
  under an hour keeps an hours card showing only its drawn `0`. A reboot,
  an app update or a force stop drops the alarm (and the notification).
- Android prints the `Chronometer` in the device's digits. A language whose
  default digits are not 0-9 (Arabic in some regions, Persian) gets digits
  from a system font, which do not sit on the cards.
- Android 14 and newer let the user swipe an ongoing notification away
  (not from the lock screen); the next `show` brings it back.
- The Android card is always black; in the light theme it sits as a black
  panel inside the system's light notification.
