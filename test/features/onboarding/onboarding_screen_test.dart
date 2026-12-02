import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

Future<AppSettings> firstLaunch() =>
    AppSettings.load(InMemorySettingsStore({'reduceMotion': 'true'}));

Future<void> goToSecondPage(WidgetTester tester) async {
  expect(find.text('Tes cours deviennent un ciel.'), findsOneWidget);
  await tester.tap(find.text('Suivant'));
  await tester.pumpAndSettle();
  expect(find.text('Crée ton premier cours'), findsOneWidget);
}

void main() {
  testWidgets('create a first course: onboarding done, its (empty) sky opens', (tester) async {
    final settings = await firstLaunch();
    await pumpApp(tester, settings: settings);
    await goToSecondPage(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Nom du cours'), 'Réseaux IP');
    await tester.tap(find.text('Créer mon cours'));
    await tester.pumpAndSettle();

    expect(settings.onboardingDone, isTrue);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text('Réseaux IP'), findsOneWidget); // its chip
    expect(find.textContaining('Ce cours n\'a pas encore de concept'), findsOneWidget);
  });

  testWidgets('an empty course name is refused with a message', (tester) async {
    final settings = await firstLaunch();
    await pumpApp(tester, settings: settings);
    await goToSecondPage(tester);

    await tester.tap(find.text('Créer mon cours'));
    await tester.pumpAndSettle();
    expect(find.text('Donne un nom à ton cours.'), findsOneWidget);
    expect(settings.onboardingDone, isFalse);
  });

  testWidgets('« Explorer un cours démo » loads the demo and opens Today', (tester) async {
    final settings = await firstLaunch();
    await pumpApp(tester, settings: settings);
    await goToSecondPage(tester);

    await tester.tap(find.text('Explorer un cours démo'));
    await tester.pumpAndSettle();
    expect(find.text('7 concepts à revoir'), findsOneWidget);
  });
}
