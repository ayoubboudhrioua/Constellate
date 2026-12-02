import 'package:constellate/app.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/features/onboarding/presentation/onboarding_screen.dart';
import 'package:constellate/features/review/presentation/review_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppSettings> settings({required bool onboarded}) =>
    AppSettings.load(InMemorySettingsStore({'onboardingDone': '$onboarded'}));

Future<void> pumpApp(
  WidgetTester tester, {
  bool onboarded = true,
  String location = Routes.today,
}) async {
  await tester.pumpWidget(ConstellateApp(
    theme: ThemeData.dark(),
    settings: await settings(onboarded: onboarded),
    initialLocation: location,
  ));
  await tester.pumpAndSettle();
}

/// The bottom bar is found through its centre « + » button.
final Finder bottomBar = find.bySemanticsLabel('Capturer un concept');

void main() {
  testWidgets('first launch shows the onboarding, finishing it opens Today', (tester) async {
    await pumpApp(tester, onboarded: false);
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(bottomBar, findsOneWidget);
  });

  testWidgets('the bottom bar switches between the 4 tabs', (tester) async {
    await pumpApp(tester);

    for (final (tab, title) in [
      ('CIEL', 'Ciel'),
      ('BIBLIOTHÈQUE', 'Bibliothèque'),
      ('RÉGLAGES', 'Réglages'),
      ("AUJOURD'HUI", "Aujourd'hui"),
    ]) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, title), findsOneWidget, reason: tab);
    }
  });

  testWidgets('the centre + opens the Capture sheet', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.bySemanticsLabel('Capturer un concept'));
    await tester.pumpAndSettle();

    expect(find.text('Écrire un concept'), findsOneWidget);
    expect(find.text('Photo du tableau'), findsOneWidget);
    expect(find.text('Depuis la galerie'), findsOneWidget);
  });

  testWidgets('/review is full screen: no bottom bar', (tester) async {
    await pumpApp(tester, location: Routes.reviewConcept('abc'));

    final screen = tester.widget<ReviewSessionScreen>(find.byType(ReviewSessionScreen));
    expect(screen.conceptId, 'abc');
    expect(bottomBar, findsNothing);
  });

  testWidgets('a deep link is redirected to the onboarding until it is done', (tester) async {
    await pumpApp(tester, onboarded: false, location: Routes.concept('abc'));
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
