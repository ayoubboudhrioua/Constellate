import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/onboarding/presentation/onboarding_screen.dart';
import 'package:constellate/features/review/presentation/review_session_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

/// The bottom bar is found through its centre « + » button.
final Finder bottomBar = find.bySemanticsLabel('Capturer un concept');

void main() {
  testWidgets('first launch shows the onboarding, finishing it opens the galaxy', (tester) async {
    // Reduced motion: the onboarding planet orbits forever otherwise.
    await pumpApp(tester, onboarded: false, reduceMotion: true);
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explorer un cours démo'));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(bottomBar, findsOneWidget);
    expect(find.bySemanticsLabel('Rechercher un concept'), findsOneWidget); // the galaxy
  });

  testWidgets('the bottom bar switches between the 4 tabs', (tester) async {
    await pumpApp(tester, reduceMotion: true);

    // Galaxie · Liste · [+] · Bibliothèque · Réglages; each screen shows its big title.
    for (final (tab, title) in [
      ('Liste', "Aujourd'hui"),
      ('Bibliothèque', 'Bibliothèque'),
    ]) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(title), findsWidgets, reason: tab);
    }
    await tester.tap(find.text('Galaxie'));
    await tester.pumpAndSettle();
    expect(find.text('Ta galaxie est vide.'), findsOneWidget);
    // Last: Réglages also shows the word « Galaxie » (its theme card).
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('Ton espace, ton rythme'), findsOneWidget);
  });

  testWidgets('the yellow + opens « Nouvelle planète »', (tester) async {
    await pumpApp(tester, reduceMotion: true);

    await tester.tap(find.bySemanticsLabel('Capturer un concept'));
    await tester.pumpAndSettle();

    expect(find.text('Photographier'), findsOneWidget);
    expect(find.text('Importer'), findsOneWidget);
    expect(find.text('Écrire'), findsOneWidget);
    expect(find.text('Lecture 100 % hors ligne, sur ton téléphone'), findsOneWidget);
  });

  testWidgets('/review is full screen: no bottom bar', (tester) async {
    await pumpApp(tester, location: Routes.reviewConcept('abc'));

    final screen = tester.widget<ReviewSessionScreen>(find.byType(ReviewSessionScreen));
    expect(screen.conceptId, 'abc');
    expect(bottomBar, findsNothing);
  });

  testWidgets('a deep link is redirected to the onboarding until it is done', (tester) async {
    await pumpApp(tester, onboarded: false, reduceMotion: true, location: Routes.concept('abc'));
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('a tapped reminder opens the review (routeRequests)', (tester) async {
    final requests = ValueNotifier<String?>(null);
    await pumpApp(tester, seed: seedDemo, reduceMotion: true, routeRequests: requests);
    requests.value = Routes.review;
    await tester.pumpAndSettle();
    expect(find.byType(ReviewSessionScreen), findsOneWidget);
    expect(requests.value, isNull); // consumed: the same request is not opened twice
  });
}
