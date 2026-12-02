import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/review/presentation/review_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

const ospf = 'b360b75a-f803-46ee-9d60-b7762f123ceb';
const rip = 'f9de728a-b412-4af5-9341-cb8c5bae94b5';

void main() {
  testWidgets('OSPF: definition, course, source, relations by type, review info', (tester) async {
    await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo);

    expect(find.text('OSPF'), findsOneWidget);
    // Neighbouring texts merge into one screen-reader node: match a part of it.
    expect(find.bySemanticsLabel(RegExp('Statut : Nouveau')), findsOneWidget);
    expect(find.textContaining('état de liens'), findsWidgets); // definition + excerpt
    await scrollTo(tester, find.text('Réseaux IP'));
    expect(find.text('Réseaux IP'), findsOneWidget);

    await scrollTo(tester, find.text('Nécessite → Table de routage'));
    expect(find.text('PRÉREQUIS'), findsOneWidget);
    expect(find.text('Contient → Métrique'), findsOneWidget);
    expect(find.text('S\'oppose à → RIP'), findsOneWidget);

    await scrollTo(tester, find.text('Jamais révisé.'));
    expect(find.text('À revoir maintenant'), findsOneWidget);
    expect(find.text("À revoir aujourd'hui : nouveau concept, première révision"), findsOneWidget);
  });

  testWidgets('history dots show each past grade', (tester) async {
    await pumpApp(tester, location: Routes.concept(rip), seed: seedDemo);
    await scrollTo(tester, find.text('BOX 2 · LAPSES 0'));
    expect(find.bySemanticsLabel(RegExp('Bien, le ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Difficile, le ')), findsOneWidget);
    expect(find.text('En retard de 2 jours : boîte 2'), findsOneWidget);
  });

  testWidgets('add a relation with the typed picker', (tester) async {
    await pumpApp(tester, location: Routes.concept(rip), seed: seedDemo);
    await scrollTo(tester, find.text('Ajouter une relation'));
    await tester.tap(find.text('Ajouter une relation'));
    await tester.pumpAndSettle();

    // Each choice explains itself; similarTo is never a prerequisite.
    expect(find.text('Proches, mais aucun n\'est nécessaire pour comprendre l\'autre.'), findsOneWidget);
    await tester.ensureVisible(find.text('Ressemble à…'));
    await tester.tap(find.text('Ressemble à…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'distance');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Distance administrative'));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Ressemble à → Distance administrative'));
    expect(find.text('RESSEMBLANCES'), findsOneWidget);
  });

  testWidgets('« Revoir en priorité » raises the priority reason', (tester) async {
    await pumpApp(tester, location: Routes.concept(rip), seed: seedDemo);
    await scrollTo(tester, find.text('Revoir en priorité'));
    await tester.tap(find.text('Revoir en priorité'));
    await tester.pumpAndSettle();
    expect(find.text('En retard de 2 jours : tu as demandé à le revoir'), findsOneWidget);
  });

  testWidgets('« Réviser ce concept » opens a session for this concept', (tester) async {
    await pumpApp(tester, location: Routes.concept(rip), seed: seedDemo);
    await scrollTo(tester, find.text('Réviser ce concept'));
    await tester.tap(find.text('Réviser ce concept'));
    await tester.pumpAndSettle();
    final screen = tester.widget<ReviewSessionScreen>(find.byType(ReviewSessionScreen));
    expect(screen.conceptId, rip);
  });

  testWidgets('a deleted or unknown concept says so', (tester) async {
    await pumpApp(tester, location: Routes.concept('unknown'));
    expect(find.text('Ce concept n\'existe plus.'), findsOneWidget);
  });
}
