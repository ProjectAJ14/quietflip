import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The Live Activity needs the app, its widget extension and the
// live_activity plugin to agree on a few values kept in project files.
void main() {
  String read(String path) => File(path).readAsStringSync();
  const extension = 'ios/QuietflipActivity';
  const shared =
      'plugins/live_activity/ios/live_activity/Sources/live_activity/'
      'RunningActivityAttributes.swift';

  test('the app allows Live Activities and owns the scheme their buttons '
      'open', () {
    final plist = read('ios/Runner/Info.plist');
    expect(plist, contains('<key>NSSupportsLiveActivities</key>\n\t<true/>'));
    final scheme = RegExp(
      r'static let urlScheme = "([a-z-]+)"',
    ).firstMatch(read('../../$shared'))!.group(1)!;
    expect(plist, contains('<string>$scheme</string>'));
  });

  test('the extension takes its version and build number from the app', () {
    final plist = read('$extension/Info.plist');
    expect(
      plist,
      contains(
        '<key>CFBundleShortVersionString</key>\n'
        '\t<string>\$(FLUTTER_BUILD_NAME)</string>',
      ),
    );
    expect(
      plist,
      contains(
        '<key>CFBundleVersion</key>\n'
        '\t<string>\$(FLUTTER_BUILD_NUMBER)</string>',
      ),
    );
    expect(
      read('$extension/Config.xcconfig'),
      contains('#include "../Flutter/Generated.xcconfig"'),
    );
  });

  test('the extension is in the project: its own id, the plugin\'s data type '
      'by reference, embedded before Thin Binary', () {
    final project = read('ios/Runner.xcodeproj/project.pbxproj');
    expect(
      project,
      contains(
        'PRODUCT_BUNDLE_IDENTIFIER = live.iajaykumar.quietflip.activity;',
      ),
    );
    expect(project, contains('path = ../../../../$shared;'));
    expect(
      Directory(extension).listSync().map((f) => f.uri.pathSegments.last),
      isNot(contains('RunningActivityAttributes.swift')),
    );
    final phases = RegExp(
      r'buildPhases = \(([^)]*Thin Binary[^)]*)\)',
    ).firstMatch(project)!.group(1)!;
    expect(
      phases.indexOf('Embed Foundation Extensions'),
      inInclusiveRange(0, phases.indexOf('Thin Binary')),
    );
  });
}
