import 'package:constellate/snippets/mini_sky/presentation/mini_sky_demo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tapping a planet opens a sheet with its name and status', (tester) async {
    tester.view.physicalSize = const Size(412, 840);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: ThemeData.dark(), home: const MiniSkyDemoScreen()),
    );

    // Every planet has a screen-reader label.
    final ospf = find.bySemanticsLabel(RegExp(r'^OSPF, Nouveau$'));
    expect(ospf, findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Routage, ')), findsOneWidget);

    // Tap at the planet's position: goes through the sky's own hit test.
    await tester.tapAt(tester.getCenter(ospf));
    await tester.pumpAndSettle();

    expect(find.text('OSPF'), findsOneWidget); // in the bottom sheet
    expect(find.text('Nouveau'), findsOneWidget);
    expect(find.textContaining('BOX 1 · 3 RELATIONS'), findsOneWidget);
  });

  testWidgets('tapping empty sky opens nothing', (tester) async {
    tester.view.physicalSize = const Size(412, 840);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: ThemeData.dark(), home: const MiniSkyDemoScreen()),
    );
    await tester.tapAt(const Offset(10, 120)); // top-left corner, far from any orbit
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
  });
}
