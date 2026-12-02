import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/theme/tokens.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

const ospf = 'b360b75a-f803-46ee-9d60-b7762f123ceb';

Future<void> answer(WidgetTester tester, String grade) async {
  await tester.tap(find.text('Voir la réponse'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(grade));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the session starts with the highest-priority due concept', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo);

    // 7 concepts are due in the demo; Table de routage is fragile and a prerequisite.
    expect(find.text('Table de routage · carte 1 sur 7'), findsOneWidget);
    expect(find.text('Touche pour retourner'), findsOneWidget);
    expect(find.text('Voir la réponse'), findsOneWidget);
    expect(find.text('Bien'), findsNothing); // grades only after the answer
  });

  testWidgets('the concept name in the question is dark on the white card', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo);
    final question = tester.widget<RichText>(find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText() == 'Que sais-tu de Table de routage ?'));
    TextSpan? name;
    question.text.visitChildren((span) {
      if (span is TextSpan && span.text == 'Table de routage') name = span;
      return name == null;
    });
    expect(name?.style?.color, Brand.navy); // it was white on white
  });

  testWidgets('tapping the card also shows the answer', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo);
    await tester.tap(find.text('Touche pour retourner'));
    await tester.pumpAndSettle();
    expect(find.text('Réponse'), findsOneWidget);
  });

  testWidgets('the answer, then 4 pills with when the concept comes back', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo);
    await tester.tap(find.text('Voir la réponse'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Liste des réseaux connus'), findsOneWidget);
    expect(find.text('Tu t\'en souvenais ?'), findsOneWidget);
    for (final label in ['Oublié', 'Hésitant', 'Bien', 'Facile']) {
      expect(find.text(label), findsOneWidget);
    }
    // Table de routage is in box 1: today, tomorrow, tomorrow, in 3 days.
    expect(find.text('Aujourd\'hui'), findsOneWidget);
    expect(find.text('Demain'), findsNWidgets(2));
    expect(find.text('Dans 3 j'), findsOneWidget);
  });

  testWidgets('a grade is saved at once, then « Retour en orbite »', (tester) async {
    final db = await pumpApp(tester, location: Routes.review, seed: seedDemo);
    await answer(tester, 'Bien');

    expect(find.text('« Table de routage » a retrouvé son relief.'), findsOneWidget);
    expect(find.bySemanticsLabel('1 vers 2'), findsOneWidget); // Boîte 1 → 2
    expect(find.text('Demain'), findsOneWidget); // prochaine visite
    final table = await tester.runAsync(() async => (await DriftReviewRepository(db).getReviewInfos())
        .firstWhere((i) => i.concept.name == 'Table de routage'));
    expect(table!.schedule.box, 2);

    await tester.tap(find.text('Suivante : Handover'));
    await tester.pumpAndSettle();
    expect(find.text('Handover · carte 2 sur 7'), findsOneWidget);
  });

  testWidgets('« Oublié » sends the concept back to box 1', (tester) async {
    await pumpApp(tester, location: Routes.reviewConcept(ospf), seed: seedDemo);
    expect(find.text('OSPF · carte 1 sur 1'), findsOneWidget);
    await answer(tester, 'Oublié');
    expect(find.text('« OSPF » repasse en boîte 1 : on le revoit bientôt.'), findsOneWidget);
    expect(find.bySemanticsLabel('1 vers 1'), findsOneWidget);
    expect(find.text('Session terminée · 1 concept révisé'), findsOneWidget);
  });

  testWidgets('the whole session, then back to the galaxy', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo, reduceMotion: true);
    for (var i = 0; i < 7; i++) {
      await answer(tester, 'Bien');
      if (i < 6) {
        await tester.tap(find.textContaining('Suivante :'));
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('Session terminée · 7 concepts révisés'), findsOneWidget);
    await tester.tap(find.text('Retour à la galaxie'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Rechercher un concept'), findsOneWidget);
  });

  testWidgets('nothing due: a calm message', (tester) async {
    await pumpApp(tester, location: Routes.review);
    expect(find.text('Rien à revoir pour l\'instant.'), findsOneWidget);
  });

  testWidgets('with reduced motion the card cross-fades instead of flipping', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo, reduceMotion: true);
    await tester.tap(find.text('Voir la réponse'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(FadeTransition), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.text('Bien'), findsOneWidget);
  });

  testWidgets('closing the session goes back to the galaxy', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo, reduceMotion: true);
    await tester.tap(find.byTooltip('Fermer la session'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Rechercher un concept'), findsOneWidget);
  });
}
