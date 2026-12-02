import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/concept_detail/presentation/concept_detail_screen.dart';
import 'package:constellate/features/library/domain/concept_repository.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/core/database/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';

/// A repository whose concept stream fails, to show the error state.
class _FailingConcepts extends DriftConceptRepository {
  _FailingConcepts(super.db);

  @override
  Stream<List<Never>> watchAll() => Stream.error(StateError('disk error'));
}

Future<void> openConcepts(WidgetTester tester) async {
  await tester.tap(find.text('Concepts'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty library: both segments explain what to do', (tester) async {
    await pumpApp(tester, location: Routes.library);
    expect(find.textContaining('Aucun cours pour l\'instant'), findsOneWidget);

    await openConcepts(tester);
    expect(find.textContaining('Aucun concept pour l\'instant'), findsOneWidget);
  });

  testWidgets('demo data: courses with counts, concepts with status and course', (tester) async {
    await pumpApp(tester, location: Routes.library, seed: seedDemo);

    expect(find.text('Réseaux IP'), findsOneWidget);
    expect(find.text('8 CONCEPTS'), findsOneWidget);
    expect(find.text('4 CONCEPTS'), findsOneWidget);

    await openConcepts(tester);
    await tester.scrollUntilVisible(find.text('OSPF'), 200, scrollable: listScrollable);
    expect(find.text('OSPF'), findsOneWidget);
    // The tile merges its labels for screen readers: « OSPF … Statut : Nouveau … ».
    expect(find.bySemanticsLabel(RegExp('Statut : Nouveau')), findsWidgets);
    expect(find.text('RÉSEAUX IP'), findsWidgets);
  });

  testWidgets('search filters the current segment', (tester) async {
    await pumpApp(tester, location: Routes.library, seed: seedDemo);
    await openConcepts(tester);

    await tester.enterText(find.byType(TextField), 'rout');
    await tester.pumpAndSettle();
    expect(find.text('Routage'), findsOneWidget);
    expect(find.text('Table de routage'), findsOneWidget);
    expect(find.text('OSPF'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Rien ne correspond à « zzz ».'), findsOneWidget);
  });

  testWidgets('create a course, then a concept in it', (tester) async {
    await pumpApp(tester, location: Routes.library);

    await tester.tap(find.text('Nouveau cours'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Réseaux IP');
    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();
    expect(find.text('Réseaux IP'), findsOneWidget);
    expect(find.text('0 CONCEPTS'), findsOneWidget);

    await openConcepts(tester);
    await tester.tap(find.text('Nouveau concept'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nom'), 'Routage');
    await tester.tap(find.text('Aucun cours'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Réseaux IP').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Routage'), findsOneWidget);
    expect(find.text('RÉSEAUX IP'), findsOneWidget);
  });

  testWidgets('a duplicate name offers to open the existing concept', (tester) async {
    await pumpApp(tester, location: Routes.library, seed: seedDemo);
    await openConcepts(tester);

    await tester.tap(find.text('Nouveau concept'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nom'), '  ospf ');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Ce concept existe déjà'), findsOneWidget);

    await tester.tap(find.text('Ouvrir « OSPF »'));
    await tester.pumpAndSettle();
    expect(find.byType(ConceptDetailScreen), findsOneWidget);
  });

  testWidgets('merge « Métrique » into « OSPF »', (tester) async {
    final db = await pumpApp(tester, location: Routes.library, seed: seedDemo);
    await openConcepts(tester);

    await tester.tap(find.byTooltip('Actions pour « Métrique »'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fusionner dans…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OSPF').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fusionner'));
    await tester.pumpAndSettle();

    expect(find.text('« Métrique » fusionné dans « OSPF »'), findsOneWidget);
    final names = await tester.runAsync(() async =>
        [for (final c in await DriftConceptRepository(db).getAll()) c.name]);
    expect(names, isNot(contains('Métrique')));
    expect(names, hasLength(11));
  });

  testWidgets('delete a course: its concepts stay', (tester) async {
    await pumpApp(tester, location: Routes.library, seed: seedDemo);

    await tester.tap(find.byTooltip('Actions pour « Réseaux cellulaires »'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Ses concepts restent dans ta bibliothèque.'), findsOneWidget);
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    expect(find.text('Réseaux cellulaires'), findsNothing);
    await openConcepts(tester);
    await tester.scrollUntilVisible(find.text('Handover'), 100, scrollable: listScrollable);
    expect(find.text('Handover'), findsOneWidget);
  });

  testWidgets('a loading error is shown with « Réessayer »', (tester) async {
    late AppDatabase database;
    await pumpApp(tester, location: Routes.library, seed: (db) async => database = db, overrides: [
      ProxyProvider0<ConceptRepository>(update: (_, _) => _FailingConcepts(database)),
    ]);
    expect(find.text('Impossible de charger la bibliothèque.'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });
}
