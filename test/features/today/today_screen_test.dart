import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/concept_detail/presentation/concept_detail_screen.dart';
import 'package:constellate/features/review/presentation/review_session_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('the date, how many are due, and the most urgent one', (tester) async {
    await pumpApp(tester, location: Routes.today, seed: seedDemo);

    expect(find.text('Mercredi 2 décembre'), findsOneWidget);
    expect(find.text('7 planètes à revoir'), findsOneWidget);
    expect(find.textContaining('la plus prioritaire : '), findsOneWidget);
    expect(find.text('Commencer · 2 min'), findsOneWidget);
    expect(find.text('Toutes  12'), findsOneWidget);
  });

  testWidgets('due concepts in priority order, each with its reason', (tester) async {
    await pumpApp(tester, location: Routes.today, seed: seedDemo);

    final table = tester.getTopLeft(find.text('Table de routage'));
    final handover = tester.getTopLeft(find.text('Handover'));
    expect(table.dy, lessThan(handover.dy)); // fragile + prerequisite comes first
    expect(find.text("À revoir aujourd'hui : 3 rappels difficiles récemment"), findsOneWidget);
    expect(find.text('En retard de 2 jours : boîte 2'), findsOneWidget); // RIP
  });

  testWidgets('a filter chip keeps only that status', (tester) async {
    await pumpApp(tester, location: Routes.today, seed: seedDemo);
    await tester.tap(find.text('Nouveaux  2'));
    await tester.pumpAndSettle();
    expect(find.text('Table de routage'), findsNothing); // fragile, filtered out
    expect(find.text('OSPF'), findsOneWidget);
    expect(find.text('Station de base'), findsOneWidget);
  });

  testWidgets('« Commencer » opens the session', (tester) async {
    await pumpApp(tester, location: Routes.today, seed: seedDemo);
    await tester.tap(find.text('Commencer · 2 min'));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewSessionScreen), findsOneWidget);
    expect(find.textContaining('carte 1 sur 7'), findsOneWidget);
  });

  testWidgets('tapping a concept opens its Planète page', (tester) async {
    await pumpApp(tester, location: Routes.today, seed: seedDemo);
    await tester.tap(find.text('Handover'));
    await tester.pumpAndSettle();
    expect(find.byType(ConceptDetailScreen), findsOneWidget);
  });

  testWidgets('no concept yet: a calm message that offers to add one', (tester) async {
    await pumpApp(tester, location: Routes.today);
    expect(find.text('Rien à revoir. Ajoute un concept ou explore ta galaxie.'), findsOneWidget);
    await tester.tap(find.text('Ajouter un concept'));
    await tester.pumpAndSettle();
    expect(find.text('Nouveau concept'), findsOneWidget);
  });

  testWidgets('after reviewing everything, Liste says when the next review is', (tester) async {
    await pumpApp(tester, location: Routes.today, seed: seedDemo, reduceMotion: true);
    await tester.tap(find.text('Commencer · 2 min'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.text('Voir la réponse'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bien'));
      await tester.pumpAndSettle();
      if (i < 6) {
        await tester.tap(find.textContaining('Suivante :'));
        await tester.pumpAndSettle();
      }
    }
    await tester.tap(find.text('Retour à la galaxie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();

    expect(find.text('Rien à revoir'), findsOneWidget);
    expect(find.textContaining('Prochaine révision : '), findsOneWidget);
    expect(find.text('Commencer · 2 min'), findsNothing);
  });
}
