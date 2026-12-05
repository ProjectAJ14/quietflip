import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Google Play accepts USE_EXACT_ALARM only from alarm clock and calendar
// apps; QuietFlip's timer alerts use SCHEDULE_EXACT_ALARM, on every Android
// version, and fall back to inexact alarms when it is not granted.
void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');

  test('Android does not request USE_EXACT_ALARM', () {
    expect(manifest, isNot(contains('android.permission.USE_EXACT_ALARM')));
  });

  test('Android requests SCHEDULE_EXACT_ALARM on every version', () {
    expect(
      manifest,
      contains(
        '<uses-permission '
        'android:name="android.permission.SCHEDULE_EXACT_ALARM"/>',
      ),
    );
  });
}
