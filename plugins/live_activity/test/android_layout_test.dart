import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The Android notification is drawn by XML that no Dart test can render.
/// These tests read the files and pin what a wrong edit would break without
/// any compiler noticing: the numbers that put each pair of digits in its
/// window, the views a notification may contain, and the names the Kotlin
/// side looks up.
void main() {
  const main = 'android/src/main';
  final values = File('$main/res/values/live_activity.xml').readAsStringSync();
  // Every Kotlin file: ids and drawables are named in more than one.
  final kotlin = Directory('$main/kotlin')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.kt'))
      .map((file) => file.readAsStringSync())
      .join('\n');
  final layouts = {
    for (final name in ['collapsed', 'expanded'])
      name: File('$main/res/layout/live_activity_$name.xml').readAsStringSync(),
  };

  double dimen(String name) => double.parse(
    RegExp(
      '<dimen name="live_activity_$name">(-?[0-9.]+)dp</dimen>',
    ).firstMatch(values)!.group(1)!,
  );

  /// One `<item>` of the digits' style for [size] (`Large` / `Small`).
  String item(String size, String name) {
    final style = RegExp(
      '<style name="LiveActivityDigits.$size">(.*?)</style>',
      dotAll: true,
    ).firstMatch(values)!.group(1)!;
    return RegExp(
      '<item name="android:$name">([^<]+)</item>',
    ).firstMatch(style)!.group(1)!;
  }

  // The system's bold condensed digits and colon, in em (see the values
  // file, which states the same numbers and the formula).
  const digit = 0.513;
  const colon = 0.245;

  for (final (style, size, layout) in [
    ('Large', 'large', 'expanded'),
    ('Small', 'small', 'collapsed'),
  ]) {
    group('$layout digits', () {
      final text = item(style, 'textSize');
      final em = double.parse(text.replaceAll('dp', ''));
      final spacing = double.parse(item(style, 'letterSpacing')) * em;
      final slack = dimen('shift0_$size');
      final pair = 2 * digit * em + spacing;
      final step = colon * em + 2 * digit * em + 3 * spacing;

      test('are sized in dp, so the system font size cannot move them', () {
        expect(text, endsWith('dp'));
        expect(text, isNot(endsWith('sp')));
      });

      test('have a window one pair wide, with the slack on both sides', () {
        expect(dimen('window_$size'), closeTo(pair + 2 * slack, 0.15));
        expect(slack, inInclusiveRange(0.25, 1.5));
      });

      test('are moved one group per card from the right end', () {
        expect(dimen('shift1_$size'), closeTo(slack - step, 0.15));
        expect(dimen('shift2_$size'), closeTo(slack - 2 * step, 0.15));
      });

      test('are lifted onto the fold', () {
        final lift = item(style, 'paddingBottom').replaceAll('dp', '');
        expect(double.parse(lift), closeTo(0.1 * em, 0.05));
      });

      test('fit their card, and the colon stays out of the window', () {
        final xml = layouts[layout]!;
        final card = double.parse(
          RegExp(
            r'live_activity_card_seconds"\s+android:layout_width="([0-9.]+)dp"',
          ).firstMatch(xml)!.group(1)!,
        );
        expect(dimen('window_$size'), lessThan(card));
        // The colon starts one spacing after the pair; the slack must not
        // reach it.
        expect(slack, lessThan(spacing + 0.06 * em));
      });

      test('use the $style style on every time view', () {
        final xml = layouts[layout]!;
        final styles = RegExp(
          r'style="@style/LiveActivityDigits\.(\w+)"',
        ).allMatches(xml).map((m) => m.group(1)).toSet();
        expect(styles, {style});
      });
    });
  }

  for (final MapEntry(key: name, value: xml) in layouts.entries) {
    group('$name layout', () {
      test('only has views a notification may inflate', () {
        final tags = RegExp(
          r'<([A-Za-z.]+)[\s>]',
        ).allMatches(xml).map((m) => m.group(1)).toSet();
        expect(
          tags.difference({
            'FrameLayout',
            'LinearLayout',
            'TextView',
            'ImageView',
            'ImageButton',
            'Chronometer',
          }),
          isEmpty,
        );
      });

      test('has the hours, minutes and seconds cards, left to right', () {
        final cards = RegExp(
          r'@\+id/live_activity_card_(\w+)',
        ).allMatches(xml).map((m) => m.group(1)).toList();
        expect(cards, ['hours', 'minutes', 'seconds']);
        expect(xml, contains('android:layoutDirection="ltr"'));
      });

      test('has every view the plugin fills in', () {
        final ids = RegExp(
          r'R\.id\.(live_activity_\w+)',
        ).allMatches(kotlin).map((m) => m.group(1)!).toSet();
        // The second line only exists expanded; the plugin sets it there
        // alone.
        if (name == 'collapsed') ids.remove('live_activity_detail');
        expect(ids, isNotEmpty);
        for (final id in ids) {
          expect(xml, contains('@+id/$id"'), reason: id);
        }
      });

      test('names its resources live_activity_, as the app merges them', () {
        final names = RegExp(
          r'@\+?(?:id|drawable|dimen|color)/(\w+)',
        ).allMatches(xml).map((m) => m.group(1)!);
        expect(names.where((n) => !n.startsWith('live_activity_')), isEmpty);
      });

      test('draws with drawables that exist', () {
        final used = RegExp(
          r'@drawable/(\w+)',
        ).allMatches(xml).map((m) => m.group(1)!).toSet();
        for (final drawable in used) {
          expect(
            File('$main/res/drawable/$drawable.xml').existsSync(),
            isTrue,
            reason: drawable,
          );
        }
      });

      test('lets a screen reader hear the time once', () {
        // Every card holds the whole time: only the seconds Chronometer
        // may speak. Paused, the plugin describes the row of cards.
        for (final id in [
          'zero',
          'time_hours',
          'time_minutes',
          'paused_hours',
          'paused_minutes',
          'paused_seconds',
        ]) {
          expect(
            xml,
            matches(
              RegExp(
                '<(TextView|Chronometer)\\s+android:id="@\\+id/live_activity_$id"'
                '[^>]*android:importantForAccessibility="no"',
              ),
            ),
            reason: id,
          );
        }
        expect(
          xml,
          isNot(
            matches(
              RegExp(
                'android:id="@\\+id/live_activity_time_seconds"'
                '[^>]*importantForAccessibility',
              ),
            ),
          ),
        );
        expect(
          xml,
          matches(
            RegExp(r'<LinearLayout\s+android:id="@\+id/live_activity_cards"'),
          ),
        );
        expect(kotlin, contains('R.id.live_activity_cards'));
      });

      test('takes no font from the app (a notification cannot load one)', () {
        expect(xml, isNot(contains('@font/')));
        expect(values, isNot(contains('@font/')));
      });
    });
  }

  test('the redraw receiver is declared, and closed to other apps', () {
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    final receiver = RegExp(r'<receiver\b[^>]*>').firstMatch(manifest)![0]!;
    expect(receiver, contains('android:name=".RedrawReceiver"'));
    expect(receiver, contains('android:exported="false"'));
    expect(kotlin, contains('class RedrawReceiver : BroadcastReceiver()'));
  });

  test('every button id of the contract has an icon on both platforms', () {
    final contract = File('lib/src/live_activities.dart').readAsStringSync();
    final icons = RegExp(
      r'val icons = mapOf\((.*?)\n    \)',
      dotAll: true,
    ).firstMatch(kotlin)![1]!;
    // Read only: the widget extension belongs to the app.
    final swift = File(
      '../../apps/quietflip/ios/QuietflipActivity/QuietflipActivity.swift',
    ).readAsStringSync();
    final symbol = RegExp(
      r'var symbol: String \{(.*?)\n  \}',
      dotAll: true,
    ).firstMatch(swift)![1]!;
    for (final id in ['pause', 'resume', 'reset', 'lap']) {
      expect(contract, contains('`$id`'), reason: id);
      expect(icons, contains('"$id" to R.drawable.'), reason: id);
      expect(symbol, contains('case "$id":'), reason: id);
    }
  });

  test('every button icon the plugin names exists', () {
    final icons = RegExp(
      r'R\.drawable\.(live_activity_\w+)',
    ).allMatches(kotlin).map((m) => m.group(1)!).toSet();
    expect(icons.length, greaterThanOrEqualTo(5));
    for (final icon in icons) {
      expect(
        File('$main/res/drawable/$icon.xml').existsSync(),
        isTrue,
        reason: icon,
      );
    }
  });
}
