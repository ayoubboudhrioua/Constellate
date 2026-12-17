import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The reminder's status-bar icon is named only from Dart, so Android's
/// resource shrinking would drop it from the release APK unless `keep.xml`
/// keeps it. These checks tie the three places together.
void main() {
  const res = 'android/app/src/main/res';
  final notifier = File('lib/features/reminders/data/local_reminder_notifier.dart').readAsStringSync();
  final icon = RegExp(r"AndroidInitializationSettings\('@drawable/(\w+)'\)").firstMatch(notifier)?.group(1);

  test('the reminders use a drawable, not the launcher icon', () {
    expect(icon, 'ic_stat_constellate');
  });

  test('that drawable exists, white on transparent', () {
    final vector = File('$res/drawable/$icon.xml').readAsStringSync();
    expect(vector, contains('android:viewportWidth="1024"'));
    final colors = RegExp(r'Color="(#[0-9A-F]+)"').allMatches(vector).map((m) => m.group(1)).toSet();
    expect(colors, {'#FFFFFFFF', '#00000000'});
  });

  test('release shrinking keeps it', () {
    expect(File('$res/raw/keep.xml').readAsStringSync(), contains('@drawable/$icon'));
  });

  test('the launcher label is « Constellate »', () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('android:label="Constellate"'));
  });
}
