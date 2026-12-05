import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/review/presentation/review_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

const ospf = 'b360b75a-f803-46ee-9d60-b7762f123ceb';
const rip = 'f9de728a-b412-4af5-9341-cb8c5bae94b5';

void main() {
  testWidgets('OSPF: definition, course, source, relations, review info', (tester) async {
    await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo);

    expect(find.text('OSPF'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Statut : Nouveau')), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Réseaux IP'), findsOneWidget); // its course, up top
    expect(find.textContaining('Jamais révisé'), findsOneWidget);

    await scrollTo(tester, find.text('Historique'));
    expect(find.text('À revoir maintenant'), findsOneWidget);
    expect(find.text("À revoir aujourd'hui : nouveau concept, première révision"), findsOneWidget);
    expect(find.text('Boîte 1 sur 5 · 0 oubli'), findsOneWidget);

    // Relations, typed, as chips.
    await scrollTo(tester, find.text('Liée à'));
    expect(find.text('nécessite Table de routage'), findsOneWidget);
    expect(find.text('contient Métrique'), findsOneWidget);
    expect(find.text("s'oppose à RIP"), findsOneWidget);

    await scrollTo(tester, find.text("D'où vient ce concept ?"));
    expect(find.textContaining('état de liens'), findsWidgets); // definition + excerpt
  });

  testWidgets('the history says each past answer, letter and words', (tester) async {
    await pumpApp(tester, location: Routes.concept(rip), seed: seedDemo);
    await scrollTo(tester, find.text('Boîte 2 sur 5 · 0 oubli'));
    expect(find.bySemanticsLabel(RegExp('Hésitant, le ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Bien, le ')), findsOneWidget);
    expect(find.text('En retard de 2 jours : boîte 2'), findsOneWidget);
  });

  testWidgets('add a relation with the typed picker', (tester) async {
    await pumpApp(tester, location: Routes.concept(rip), seed: seedDemo);
    await scrollTo(tester, find.text('Relier'));
    await tester.tap(find.text('Relier'));
    await tester.pumpAndSettle();

    // Each choice explains itself; similarTo is never a prerequisite.
    expect(find.text("Proches, mais aucun n'est nécessaire pour comprendre l'autre."), findsOneWidget);
    await tester.ensureVisible(find.text('Ressemble à…'));
    await tester.tap(find.text('Ressemble à…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'distance');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Distance administrative'));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('ressemble à Distance administrative'));
    expect(find.text('ressemble à Distance administrative'), findsOneWidget);
  });

  testWidgets('« Revoir en priorité » raises the priority reason', (tester) async {
    await pumpApp(tester, location: Routes.concept(rip), seed: seedDemo);
    await scrollTo(tester, find.text('Revoir en priorité'));
    await tester.tap(find.text('Revoir en priorité'));
    await tester.pumpAndSettle();
    // The reason is in « Historique », at the top: scroll back up to it.
    final reason = find.text('En retard de 2 jours : tu as demandé à le revoir');
    await tester.scrollUntilVisible(reason, -200, scrollable: listScrollable);
    expect(reason, findsOneWidget);
  });

  testWidgets('« Réviser · 2 min » opens a session for this concept', (tester) async {
    await pumpApp(tester, location: Routes.concept(rip), seed: seedDemo);
    await tester.tap(find.text('Réviser · 2 min'));
    await tester.pumpAndSettle();
    final screen = tester.widget<ReviewSessionScreen>(find.byType(ReviewSessionScreen));
    expect(screen.conceptId, rip);
  });

  testWidgets('a deleted or unknown concept says so', (tester) async {
    await pumpApp(tester, location: Routes.concept('unknown'));
    expect(find.text('Ce concept n\'existe plus.'), findsOneWidget);
  });
}
