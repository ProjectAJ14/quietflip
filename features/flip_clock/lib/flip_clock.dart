/// Flip clock, countdown timer and stopwatch.
library;

import 'dart:async';

import 'package:analytics/analytics.dart';
import 'package:bloc/bloc.dart';
import 'package:cloud_sync/cloud_sync.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:device_services/device_services.dart';
import 'package:di/di.dart';
import 'package:flip_clock/analytics/clock_analytics.dart';
import 'package:flip_clock/data/models/clock_settings.dart';
import 'package:flip_clock/data/repositories/settings_repository.dart';
import 'package:flip_clock/data/repositories/settings_repository_imp.dart';
import 'package:flip_clock/state/clock_controller.dart';
import 'package:flip_clock/state/countdown_controller.dart';
import 'package:flip_clock/state/settings_controller.dart';
import 'package:flip_clock/state/settings_sync.dart';
import 'package:flip_clock/state/stopwatch_controller.dart';
import 'package:flutter/foundation.dart';

export 'data/models/clock_settings.dart';
export 'router/flip_clock_router.dart';
export 'ui/components/account_page.dart' show AccountDeletion;

/// Registers the settings repository and controllers with `di`, restoring
/// saved settings and any saved countdown. With [sync] (null when Firebase
/// is off) the settings also follow the signed-in account. With an
/// `AnalyticsClient` registered (Firebase on) the clock reports what users
/// do and use through [ClockAnalytics].
///
/// Call after `core.init()`, `device_services.init()` and, when Firebase is
/// on, `analytics.init()`.
Future<void> init({CloudSync? sync}) async {
  final logger = di.get<Logger>();
  final alerts = di.get<LocalAlerts>();
  final activity = di.get<RunningActivity>();
  final analytics = ClockAnalytics(
    client: di.has<AnalyticsClient>() ? di.get<AnalyticsClient>() : null,
  );
  final repository = SettingsRepositoryImp(
    store: di.get<KeyValueStore>(),
    logger: logger,
  );
  final settings = SettingsController(
    repository: repository,
    alerts: alerts,
    analytics: analytics,
  );
  await settings.load();
  final sound = di.get<SoundPlayer>();
  final countdown = CountdownController(
    repository: repository,
    alerts: alerts,
    sound: sound,
    settings: () => settings.state,
    logger: logger,
    analytics: analytics,
    activity: activity,
  );
  await countdown.load();
  final stopwatch = StopwatchController(
    stopwatch: Stopwatch(),
    analytics: analytics,
    activity: activity,
    showActivity: () => settings.state.systemAlerts,
  );
  // A stopwatch reading does not survive a restart: remove the activity a
  // past launch left behind.
  unawaited(stopwatch.syncActivity());
  // Buttons on the running activities. Listened to only now, so the button
  // that opened the app acts on the restored countdown.
  final actions = activity.actions.listen((pressed) {
    switch (pressed) {
      case (id: CountdownController.activityId, :final action):
        unawaited(switch (action) {
          RunningActivityAction.pause => countdown.pause(),
          RunningActivityAction.resume => countdown.resume(),
          RunningActivityAction.reset => countdown.reset(),
          RunningActivityAction.lap => null,
        });
      case (id: StopwatchController.activityId, :final action):
        switch (action) {
          case RunningActivityAction.pause:
            stopwatch.pause();
          case RunningActivityAction.resume:
            stopwatch.start();
          case RunningActivityAction.reset:
            stopwatch.reset();
          case RunningActivityAction.lap:
            stopwatch.lap();
        }
    }
  });
  analytics.followFullScreen(di.get<FullScreenController>().active);
  if (sync != null) analytics.followSync(sync);
  // Switching System notifications mid-countdown schedules or cancels its
  // alert, and shows or ends both running activities. Ends when the
  // settings controller closes.
  settings.stream.map((s) => s.systemAlerts).distinct().listen((_) {
    unawaited(countdown.syncAlert());
    unawaited(stopwatch.syncActivity());
  });
  // Apply the saved orientation now and on every change. Not awaited: launch
  // never waits on the platform. The lock logs and no-ops where unsupported
  // (web, desktop, iPad).
  final lock = di.get<OrientationLock>();
  Future<void> orient(ClockOrientation o) => lock.set(switch (o) {
    ClockOrientation.auto => ScreenOrientation.auto,
    ClockOrientation.landscape => ScreenOrientation.landscape,
    ClockOrientation.portrait => ScreenOrientation.portrait,
  });
  unawaited(orient(settings.state.orientation));
  settings.stream
      .map((s) => s.orientation)
      .distinct()
      .listen((o) => unawaited(orient(o)));
  // Load the selected tick ahead while the tick sound is on, so its first
  // tick has no load delay: now, and when the sound changes or turns on.
  void warm((bool, TickSound) tick) {
    if (tick.$1) unawaited(sound.warmTick(tick.$2));
  }

  warm((settings.state.flipSound, settings.state.tickSound));
  settings.stream
      .map((s) => (s.flipSound, s.tickSound))
      .distinct()
      .listen(warm);

  if (sync != null) {
    final settingsSync = SettingsSync(
      settings: settings,
      sync: sync,
      store: di.get<KeyValueStore>(),
    );
    await settingsSync.start();
    di.register<SettingsSync>(
      settingsSync,
      dispose: (_) => settingsSync.close(),
    );
  }

  di.register<ClockAnalytics>(analytics, dispose: (a) => a.close());
  di.register<SettingsRepository>(repository);
  di.register<SettingsController>(settings, dispose: _close);
  di.register<CountdownController>(countdown, dispose: _close);
  di.register<StopwatchController>(
    stopwatch,
    dispose: (s) {
      unawaited(actions.cancel());
      return s.close();
    },
  );
  di.register<ClockController>(ClockController(), dispose: _close);
  logger.i('Flip clock module initialized');
}

Future<void> _close(Object? cubit) async => (cubit! as Closable).close();

/// The theme the user chose (Black by default) for the app to pass to
/// `DesignSystemWrapper(mode:)`. Valid after [init].
ValueListenable<AppearanceMode> appearance() =>
    di.get<SettingsController>().appearance;

/// The face the whole app is set in, following the selected skin (null keeps
/// Geist), for `DesignSystemWrapper(face:)`. Valid after [init].
ValueListenable<DisplayFace?> appFace() => di.get<SettingsController>().face;

/// The corner radius every shape in the app follows, for
/// `DesignSystemWrapper(corner:)`. Valid after [init].
ValueListenable<double> appCorner() => di.get<SettingsController>().corner;
