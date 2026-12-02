import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/concept_detail/presentation/concept_detail_screen.dart';
import 'package:constellate/features/review/presentation/review_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('greeting, date, how many are due and the stats strip', (tester) async {
    await pumpApp(tester, seed: seedDemo);

    expect(find.text('Bonjour'), findsOneWidget); // 10:00
    expect(find.text('MERCREDI 2 DÉCEMBRE'), findsOneWidget);
    expect(find.text('7 concepts à revoir'), findsOneWidget);
    expect(find.text('RÉVISÉS 7J · 19'), findsOneWidget);
    expect(find.text('SÉRIE · 7 J'), findsOneWidget);
    expect(find.text('Commencer la révision (≈ 2 min)'), findsOneWidget);
  });

  testWidgets('due concepts in priority order, each with its reason', (tester) async {
    await pumpApp(tester, seed: seedDemo);
    await scrollTo(tester, find.text('PRIORITÉ ESTIMÉE'));

    final table = tester.getTopLeft(find.text('Table de routage'));
    final handover = tester.getTopLeft(find.text('Handover'));
    expect(table.dy, lessThan(handover.dy)); // fragile + prerequisite comes first
    expect(find.text("À revoir aujourd'hui : 3 rappels difficiles récemment"), findsOneWidget);
    await scrollTo(tester, find.text('En retard de 2 jours : boîte 2'));
    expect(find.text('En retard de 2 jours : boîte 2'), findsOneWidget); // RIP
  });

  testWidgets('« Commencer la révision » opens the session', (tester) async {
    await pumpApp(tester, seed: seedDemo);
    await tester.tap(find.text('Commencer la révision (≈ 2 min)'));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewSessionScreen), findsOneWidget);
    expect(find.text('1 / 7'), findsOneWidget);
  });

  testWidgets('tapping a due concept opens its Fiche', (tester) async {
    await pumpApp(tester, seed: seedDemo);
    await scrollTo(tester, find.text('Handover'));
    await tester.tap(find.text('Handover'));
    await tester.pumpAndSettle();
    expect(find.byType(ConceptDetailScreen), findsOneWidget);
  });

  testWidgets('nothing due: a calm empty state with two ways to go on', (tester) async {
    await pumpApp(tester);
    expect(find.text('Rien à revoir. Ajoute un concept ou explore ton ciel.'), findsOneWidget);
    expect(find.text('Ajouter un concept'), findsOneWidget);
    await tester.tap(find.text('Explorer le ciel'));
    await tester.pumpAndSettle();
    expect(find.text('Ton ciel est vide.\nCrée un cours dans la Bibliothèque.'), findsOneWidget);
  });

  testWidgets('after reviewing everything, Today says when the next review is', (tester) async {
    await pumpApp(tester, seed: seedDemo);
    await tester.tap(find.text('Commencer la révision (≈ 2 min)'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.text('Afficher la réponse'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bien'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Retour à Aujourd\'hui'));
    await tester.pumpAndSettle();

    expect(find.text('Rien à revoir. Ajoute un concept ou explore ton ciel.'), findsOneWidget);
    expect(find.textContaining('Prochaine révision : '), findsOneWidget);
    expect(find.text('RÉVISÉS 7J · 26'), findsOneWidget); // 19 + 7
  });
}
