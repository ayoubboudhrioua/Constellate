import 'package:constellate/snippets/design_kit/domain/review_status.dart';
import 'package:constellate/snippets/design_kit/presentation/clay_button.dart';
import 'package:constellate/snippets/design_kit/presentation/design_kit_demo_screen.dart';
import 'package:constellate/snippets/design_kit/presentation/status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Wraps [child] in a plain app; [reduceMotion] simulates the OS "reduce motion" setting.
Widget host(Widget child, {bool reduceMotion = false}) => MaterialApp(
      theme: ThemeData.dark(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );

/// Top padding of the button face: 0 at rest, 3 when sunk.
double faceTop(WidgetTester tester) =>
    (tester.widget<AnimatedPadding>(find.byType(AnimatedPadding)).padding as EdgeInsets).top;

void main() {
  group('ClayButton', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(ClayButton(label: 'Go', onPressed: () => taps++)));
      await tester.tap(find.text('Go'));
      expect(taps, 1);
    });

    testWidgets('disabled button ignores taps', (tester) async {
      await tester.pumpWidget(host(const ClayButton(label: 'Go', onPressed: null)));
      await tester.tap(find.text('Go'), warnIfMissed: false);
      expect(tester.takeException(), isNull);
      expect(find.byType(Opacity), findsOneWidget);
    });

    testWidgets('sinks 3 dp while pressed, comes back up on release', (tester) async {
      await tester.pumpWidget(host(ClayButton(label: 'Go', onPressed: () {})));
      expect(faceTop(tester), 0);

      final gesture = await tester.startGesture(tester.getCenter(find.text('Go')));
      await tester.pump();
      expect(faceTop(tester), 3);

      await gesture.up();
      await tester.pump();
      expect(faceTop(tester), 0);
    });

    testWidgets('does not move when animations are reduced', (tester) async {
      await tester.pumpWidget(
        host(ClayButton(label: 'Go', onPressed: () {}), reduceMotion: true),
      );
      final gesture = await tester.startGesture(tester.getCenter(find.text('Go')));
      await tester.pump();
      expect(faceTop(tester), 0);
      await gesture.up();
    });

    testWidgets('is at least 48 dp tall (tap target)', (tester) async {
      await tester.pumpWidget(host(ClayButton(label: 'Go', onPressed: () {})));
      expect(tester.getSize(find.byType(ClayButton)).height, greaterThanOrEqualTo(48));
    });
  });

  testWidgets('StatusChip shows icon + French label for every status', (tester) async {
    for (final status in ReviewStatus.values) {
      await tester.pumpWidget(host(StatusChip(status: status)));
      expect(find.text(status.label), findsOneWidget);
      expect(find.byIcon(status.icon), findsOneWidget);
    }
  });

  testWidgets('demo screen builds and counts presses', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData.dark(), home: const DesignKitDemoScreen()),
    );
    await tester.tap(find.text('Commencer la révision'));
    await tester.pump();
    expect(find.textContaining('PRESSIONS · 1'), findsOneWidget);
  });
}
