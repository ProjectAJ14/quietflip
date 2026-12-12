import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The Live Activity needs the app, its widget extension and the
// live_activity plugin to agree on a few values kept in project files.
void main() {
  String read(String path) => File(path).readAsStringSync();
  const extension = 'ios/QuietflipActivity';
  const plugin =
      'plugins/live_activity/ios/live_activity/Sources/live_activity';
  const shared = '$plugin/RunningActivityAttributes.swift';
  // What the views show is decided in this file, which has XCTest cases.
  const layout = '$plugin/RunningActivityLayout.swift';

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
      'and layout by reference, embedded before Thin Binary', () {
    final project = read('ios/Runner.xcodeproj/project.pbxproj');
    expect(
      project,
      contains(
        'PRODUCT_BUNDLE_IDENTIFIER = live.iajaykumar.quietflip.activity;',
      ),
    );
    final copies = Directory(
      extension,
    ).listSync().map((f) => f.uri.pathSegments.last);
    final sources = RegExp(
      r'/\* Sources \*/ = \{[^}]*?files = \(([^)]*QuietflipActivity\.swift[^)]*)\)',
    ).firstMatch(project)!.group(1)!;
    for (final file in [shared, layout]) {
      final name = file.split('/').last;
      expect(project, contains('path = ../../../../$file;'));
      expect(sources, contains('$name in Sources'));
      expect(copies, isNot(contains(name)));
    }
    final phases = RegExp(
      r'buildPhases = \(([^)]*Thin Binary[^)]*)\)',
    ).firstMatch(project)!.group(1)!;
    expect(
      phases.indexOf('Embed Foundation Extensions'),
      inInclusiveRange(0, phases.indexOf('Thin Binary')),
    );
    expect(
      read('ios/add_activity_target.rb'),
      contains(r'#{plugin}/RunningActivityLayout.swift'),
    );
  });

  test('the layout file has nothing the tests cannot run: no UI framework, '
      'no clock', () {
    final source = read('../../$layout');
    final imports = RegExp(
      r'^import (\w+)',
      multiLine: true,
    ).allMatches(source).map((m) => m.group(1));
    expect(imports, unorderedEquals(['CoreGraphics', 'Foundation']));
    expect(source, isNot(contains('Date()')));
    expect(source, isNot(contains('SinceNow')));
    // The views read it instead of deciding again.
    final views = read('$extension/QuietflipActivity.swift');
    expect(views, contains('CardLayout(state: state, now: now'));
    expect(views, isNot(contains('switch action.id')));
  });
}
