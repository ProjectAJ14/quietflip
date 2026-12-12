import 'package:device_services/src/contracts/index.dart';

/// [RunningActivity] where the platform has none: shows nothing.
class NoRunningActivity implements RunningActivity {
  const NoRunningActivity();

  @override
  Future<void> show(RunningActivityState state) async {}

  @override
  Future<void> end(String id) async {}

  @override
  Stream<({String id, RunningActivityAction action})> get actions =>
      const Stream.empty();
}
