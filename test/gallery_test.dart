import 'package:constellate/main.dart';
import 'package:constellate/snippets/scheduler/presentation/scheduler_demo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// A plain dark theme: buildConstellateTheme() would try to download Google Fonts,
// which is not possible inside `flutter test`.
Widget buildTestApp() => ConstellateApp(theme: ThemeData.dark());

void main() {
  testWidgets('gallery lists all five snippets', (tester) async {
    await tester.pumpWidget(buildTestApp());

    expect(snippets, hasLength(5));
    for (final snippet in snippets) {
      expect(find.text(snippet.title), findsOneWidget);
    }
  });

  testWidgets('tapping a snippet opens its demo screen', (tester) async {
    await tester.pumpWidget(buildTestApp());

    await tester.tap(find.text('Planificateur'));
    await tester.pumpAndSettle();

    expect(find.byType(SchedulerDemoScreen), findsOneWidget);
  });
}
