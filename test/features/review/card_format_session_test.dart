import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/grade.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

/// OSPF in the demo: a long definition, RIP contrasts with it, Table de routage
/// is its prerequisite. So all four formats apply, and its past answers pick one:
/// 0 → Définition, 1 → Texte à trous, 2 → Comparaison, 3 → Relation.
const ospf = 'b360b75a-f803-46ee-9d60-b7762f123ceb';

/// The demo, plus [answers] past answers for OSPF (a day apart, before the test's now).
Future<void> Function(AppDatabase) demoWithOspfAnswers(int answers) => (db) async {
      await seedDemo(db);
      final reviews = DriftReviewRepository(db);
      final item = (await reviews.getReviewInfos()).firstWhere((i) => i.concept.id == ospf).reviewItemId;
      for (var i = answers; i > 0; i--) {
        await reviews.recordGrade(reviewItemId: item, grade: Grade.good, at: testNow.subtract(Duration(days: i)));
      }
    };

/// The card is one tapable node: the screen reader hears its texts merged
/// (Decision 21), so match a part of the label.
Finder spoken(String part) => find.bySemanticsLabel(RegExp(RegExp.escape(part)));

Finder richText(String plain) => find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText() == plain);

Future<void> reveal(WidgetTester tester) async {
  await tester.tap(find.text('Voir la réponse'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new concept starts with « Définition »', (tester) async {
    await pumpApp(tester, location: Routes.reviewConcept(ospf), seed: seedDemo);

    expect(spoken('Format : Définition'), findsOneWidget);
    expect(richText('Que sais-tu de OSPF ?'), findsOneWidget);
  });

  testWidgets('« Texte à trous »: the telling words are hidden, then shown', (tester) async {
    await pumpApp(tester, location: Routes.reviewConcept(ospf), seed: demoWithOspfAnswers(1));

    expect(spoken('Format : Texte à trous'), findsOneWidget);
    expect(richText('Complète la définition d\'OSPF :'), findsOneWidget);
    // The screen reader says « blanc » for each hole.
    expect(
      spoken('blanc de routage à état de liens : chaque routeur connaît la blanc et calcule '
          'le plus court chemin.'),
      findsOneWidget,
    );
    expect(find.textContaining('topologie'), findsNothing);

    await reveal(tester);
    expect(
      richText('Protocole de routage à état de liens : chaque routeur connaît la topologie et calcule le plus '
          'court chemin.'),
      findsOneWidget,
    );
  });

  testWidgets('« Comparaison »: tell OSPF from RIP, both definitions on the back', (tester) async {
    await pumpApp(tester, location: Routes.reviewConcept(ospf), seed: demoWithOspfAnswers(2));

    expect(spoken('Format : Comparaison'), findsOneWidget);
    expect(richText('Qu\'est-ce qui distingue OSPF de RIP ?'), findsOneWidget);

    await reveal(tester);
    expect(find.textContaining('Protocole de routage à état de liens'), findsOneWidget);
    expect(find.text('Contraste avec'), findsOneWidget);
    expect(find.text('RIP'), findsOneWidget);
    expect(find.textContaining('vecteur de distance'), findsOneWidget);
  });

  testWidgets('« Relation »: what OSPF needs first', (tester) async {
    await pumpApp(tester, location: Routes.reviewConcept(ospf), seed: demoWithOspfAnswers(3));

    expect(spoken('Format : Relation'), findsOneWidget);
    expect(richText('De quoi OSPF a-t-il besoin ?'), findsOneWidget);

    await reveal(tester);
    expect(find.text('Il faut d\'abord connaître :'), findsOneWidget);
    expect(find.text('Table de routage'), findsOneWidget);
    expect(find.textContaining('Liste des réseaux connus'), findsOneWidget);
  });

  testWidgets('whatever the format, the grade goes to the concept\'s one review item', (tester) async {
    final db = await pumpApp(tester, location: Routes.reviewConcept(ospf), seed: demoWithOspfAnswers(1));
    expect(spoken('Format : Texte à trous'), findsOneWidget);

    await reveal(tester);
    await tester.tap(find.text('Bien'));
    await tester.pumpAndSettle();

    final reviews = DriftReviewRepository(db);
    final count = await tester.runAsync(() => reviews.countAnswers(ospf));
    expect(count, 2);
    final info = await tester.runAsync(
        () async => (await reviews.getReviewInfos()).firstWhere((i) => i.concept.id == ospf));
    expect(info!.schedule.box, 3); // two « Bien »: box 1 → 2 → 3, as for any card
  });

  testWidgets('countAnswers: 0 for a new concept, every answer counts', (tester) async {
    final db = await pumpApp(tester, location: Routes.library, seed: demoWithOspfAnswers(3));
    final reviews = DriftReviewRepository(db);
    expect(await tester.runAsync(() => reviews.countAnswers(ospf)), 3);
    // Table de routage has 4 past answers in the demo.
    expect(await tester.runAsync(() => reviews.countAnswers('a1242609-528e-4b31-b926-0aae621207ee')), 4);
    expect(await tester.runAsync(() => reviews.countAnswers('6d7a3ba6-b073-45ae-be0b-b92935d52461')), 0);
  });
}
