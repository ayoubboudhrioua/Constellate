import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:constellate/features/today/presentation/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

const ospf = 'b360b75a-f803-46ee-9d60-b7762f123ceb';

Future<void> revealAndGrade(WidgetTester tester, String grade) async {
  await tester.tap(find.text('Afficher la réponse'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(grade));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the session starts with the highest-priority due concept', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo);

    // 7 concepts are due in the demo; Table de routage is fragile and a prerequisite.
    expect(find.text('1 / 7'), findsOneWidget);
    expect(find.text('Table de routage'), findsOneWidget);
    expect(find.text('Afficher la réponse'), findsOneWidget);
    expect(find.text('Bien'), findsNothing); // grades only after the answer
  });

  testWidgets('show the answer, then 4 grades with their next interval', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo);
    await tester.tap(find.text('Afficher la réponse'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Liste des réseaux connus'), findsOneWidget);
    for (final label in ['À revoir', 'Difficile', 'Bien', 'Facile']) {
      expect(find.text(label), findsOneWidget);
    }
    // Table de routage is in box 1: <1 J, 1 J, 1 J, 3 J.
    expect(find.text('<1 J'), findsOneWidget);
    expect(find.text('1 J'), findsNWidgets(2));
    expect(find.text('3 J'), findsOneWidget);
  });

  testWidgets('a grade is saved at once and the next card comes', (tester) async {
    final db = await pumpApp(tester, location: Routes.review, seed: seedDemo);
    await revealAndGrade(tester, 'Bien');

    expect(find.text('2 / 7'), findsOneWidget);
    expect(find.text('Handover'), findsOneWidget);
    final table = await tester.runAsync(() async => (await DriftReviewRepository(db).getReviewInfos())
        .firstWhere((i) => i.concept.name == 'Table de routage'));
    expect(table!.schedule.box, 2);
    expect(table.recentGrades.last.name, 'good');
  });

  testWidgets('the whole session ends with a summary of what moved', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo);
    for (var i = 0; i < 7; i++) {
      await revealAndGrade(tester, 'Bien');
    }
    expect(find.text('Session terminée'), findsOneWidget);
    expect(find.text('7 concepts révisés · 7 montent · 0 redescend'), findsOneWidget);
    expect(find.text('BOX 1 → 2'), findsWidgets);

    await tester.tap(find.text('Retour à Aujourd\'hui'));
    await tester.pumpAndSettle();
    expect(find.byType(TodayScreen), findsOneWidget);
  });

  testWidgets('« À revoir » sends the concept back to box 1', (tester) async {
    await pumpApp(tester, location: Routes.reviewConcept(ospf), seed: seedDemo);
    expect(find.text('1 / 1'), findsOneWidget);
    expect(find.text('OSPF'), findsOneWidget);
    await revealAndGrade(tester, 'À revoir');
    expect(find.text('1 concept révisé · 0 monte · 0 redescend'), findsOneWidget);
    expect(find.text('BOX 1 → 1'), findsOneWidget);
  });

  testWidgets('nothing due: a calm message', (tester) async {
    await pumpApp(tester, location: Routes.review);
    expect(find.text('Rien à revoir pour l\'instant.'), findsOneWidget);
  });

  testWidgets('with reduced motion the card cross-fades instead of flipping', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo, reduceMotion: true);
    await tester.tap(find.text('Afficher la réponse'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(FadeTransition), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.text('Bien'), findsOneWidget);
  });

  testWidgets('closing the session goes back to Today', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo);
    await tester.tap(find.byTooltip('Fermer la session'));
    await tester.pumpAndSettle();
    expect(find.byType(TodayScreen), findsOneWidget);
  });
}
