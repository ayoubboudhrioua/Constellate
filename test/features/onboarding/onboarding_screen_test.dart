import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

Future<AppSettings> firstLaunch() =>
    AppSettings.load(InMemorySettingsStore({'reduceMotion': 'true'}));

/// The 3 slides, one « Suivant » each, then « Ton premier cours ».
Future<void> goToFirstCourse(WidgetTester tester) async {
  expect(find.bySemanticsLabel(RegExp('Tes cours deviennent')), findsWidgets);
  for (var i = 0; i < 3; i++) {
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
  }
  expect(find.text('Allumer l\'étoile'), findsOneWidget);
}

void main() {
  testWidgets('« Passer » jumps straight to the first course', (tester) async {
    await pumpApp(tester, settings: await firstLaunch());
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(find.text('Allumer l\'étoile'), findsOneWidget);
  });

  testWidgets('light a first course: onboarding done, its star is in the galaxy', (tester) async {
    final settings = await firstLaunch();
    await pumpApp(tester, settings: settings);
    await goToFirstCourse(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Nom du cours'), 'Réseaux IP');
    await tester.tap(find.text('Allumer l\'étoile'));
    await tester.pumpAndSettle();

    expect(settings.onboardingDone, isTrue);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.bySemanticsLabel(RegExp('^Cours Réseaux IP')), findsOneWidget);
  });

  testWidgets('a suggestion fills the course name', (tester) async {
    await pumpApp(tester, settings: await firstLaunch());
    await goToFirstCourse(tester);
    await tester.tap(find.text('Mathématiques'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Mathématiques'), findsOneWidget);
  });

  testWidgets('an empty course name is refused with a message', (tester) async {
    final settings = await firstLaunch();
    await pumpApp(tester, settings: settings);
    await goToFirstCourse(tester);

    await tester.tap(find.text('Allumer l\'étoile'));
    await tester.pumpAndSettle();
    expect(find.text('Donne un nom à ton cours.'), findsOneWidget);
    expect(settings.onboardingDone, isFalse);
  });

  testWidgets('« Explorer un cours démo » loads the demo into the galaxy', (tester) async {
    final settings = await firstLaunch();
    await pumpApp(tester, settings: settings);
    await goToFirstCourse(tester);

    await tester.tap(find.text('Explorer un cours démo'));
    await tester.pumpAndSettle();
    expect(find.text('À revoir en priorité · 7'), findsOneWidget);
  });
}
