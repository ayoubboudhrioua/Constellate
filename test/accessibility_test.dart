import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/capture/presentation/ocr_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'helpers/pump_app.dart';

/// Every main screen is checked with Flutter's accessibility guidelines (the
/// same rules as Android's Accessibility Scanner):
/// - every tap target is at least 48 × 48 dp,
/// - every tap target has a label a screen reader can say.
///
/// Text contrast is checked exactly in test/core/theme/contrast_test.dart, from
/// the design tokens: Flutter's pixel-sampling contrast guideline mistakes the
/// blueprint grid lines behind small text for the text colour (it reports 1.4:1,
/// which is the grid line against the paper, for text that is really 14:1).
Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}

class _Lines implements TextRecognitionService {
  @override
  Future<List<String>> recognizeLines(String imagePath) async => ['OSPF', 'Routage dynamique'];
}

void main() {
  const ospf = 'b360b75a-f803-46ee-9d60-b7762f123ceb';

  for (final (name, location) in [
    ('Galaxie', Routes.galaxy),
    ('Liste', Routes.today),
    ('Bibliothèque', Routes.library),
    ('Réglages', Routes.settings),
    ('Fiche concept', Routes.concept(ospf)),
    ('Révision', Routes.review),
    ('Mode Ciel', Routes.skyMode),
  ]) {
    testWidgets('$name meets the accessibility guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, location: location, seed: seedDemo, reduceMotion: true);
      await expectAccessible(tester);
      semantics.dispose();
    });
  }

  testWidgets('Bibliothèque, Concepts segment', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.library, seed: seedDemo, reduceMotion: true);
    await tester.tap(find.text('Concepts'));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('Révision, answer shown with the 4 grades', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.review, seed: seedDemo, reduceMotion: true);
    await tester.tap(find.text('Voir la réponse'));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('Onboarding, the slides and the first course', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, onboarded: false, reduceMotion: true);
    await expectAccessible(tester);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
    }
    expect(find.text("Allumer l'étoile"), findsOneWidget);
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('Photo du tableau (OCR)', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, seed: seedDemo, reduceMotion: true, overrides: [
      Provider<TextRecognitionService>.value(value: _Lines()),
    ]);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.captureOcr, extra: CaptureInput.photo('/p.jpg'));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });
}
