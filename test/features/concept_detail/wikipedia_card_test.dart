import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/wikipedia/domain/encyclopedia.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';

const ospf = 'b360b75a-f803-46ee-9d60-b7762f123ceb';

/// A tiny encyclopedia: two articles and OSPF's neighbours.
class FakeEncyclopedia implements Encyclopedia {
  final asked = <String>[];

  @override
  Future<WikiSummary?> summary(String term) async {
    asked.add(term);
    return switch (term) {
      'OSPF' => const WikiSummary(
          title: 'Open Shortest Path First',
          description: 'protocole réseau',
          extract: 'OSPF est un protocole de routage interne à état de liens. Il calcule les plus courts chemins.',
          language: 'fr',
        ),
      'IS-IS' => const WikiSummary(title: 'IS-IS', extract: 'IS-IS est un protocole de routage interne.', language: 'fr'),
      _ => null,
    };
  }

  @override
  Future<List<String>> related(String term, {int limit = 8}) async =>
      ['IS-IS', 'Métrique', 'Protocole à état de liens'];
}

Future<void> openWikipedia(WidgetTester tester) async {
  await scrollTo(tester, find.text('Chercher sur Wikipédia'));
  await tester.tap(find.text('Chercher sur Wikipédia'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('nothing is sent before the student asks; the card says what will be sent', (tester) async {
    final encyclopedia = FakeEncyclopedia();
    await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo, overrides: [
      Provider<Encyclopedia>.value(value: encyclopedia),
    ]);
    await scrollTo(tester, find.text('Chercher sur Wikipédia'));
    expect(find.text("Le nom du concept est envoyé à Wikipédia ; rien d'autre."), findsOneWidget);
    expect(encyclopedia.asked, isEmpty);
  });

  testWidgets('the summary, with its credit, can become the definition', (tester) async {
    final db = await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo, overrides: [
      Provider<Encyclopedia>.value(value: FakeEncyclopedia()),
    ]);
    await openWikipedia(tester);

    expect(find.text('Open Shortest Path First'), findsOneWidget);
    expect(find.text('Source : Wikipédia, CC BY-SA'), findsOneWidget);
    // OSPF already has a definition: replacing it asks first.
    await scrollTo(tester, find.text('Remplacer ma définition'));
    await tester.tap(find.text('Remplacer ma définition'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remplacer'));
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      final concept = await DriftConceptRepository(db).getById(ospf);
      expect(concept!.definition, startsWith('OSPF est un protocole de routage interne'));
    });
    await scrollTo(tester, find.text("C'est ta définition."));
  });

  testWidgets('« Notions voisines »: new ones only; + adds one to the course, with its summary',
      (tester) async {
    final db = await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo, overrides: [
      Provider<Encyclopedia>.value(value: FakeEncyclopedia()),
    ]);
    await openWikipedia(tester);
    await scrollTo(tester, find.text('Notions voisines'));

    expect(find.widgetWithText(InputChip, 'IS-IS'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Métrique'), findsNothing); // already a concept
    // × hides one.
    await tester.tap(find.byTooltip('Pas pour moi : « Protocole à état de liens »'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Protocole à état de liens'), findsNothing);

    await tester.tap(find.widgetWithText(InputChip, 'IS-IS'));
    await tester.pumpAndSettle();
    expect(find.text('« IS-IS » ajouté à « Réseaux IP ».'), findsOneWidget);
    await tester.runAsync(() async {
      final isis = await DriftConceptRepository(db).findByName('IS-IS');
      expect(isis!.definition, 'IS-IS est un protocole de routage interne.');
      final links = await DriftCourseRepository(db).getLinks();
      expect(links.where((l) => l.conceptId == isis.id), hasLength(1));
    });
  });

  testWidgets('offline: an honest message and « Réessayer »', (tester) async {
    await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo); // OfflineEncyclopedia
    await openWikipedia(tester);
    await scrollTo(tester, find.text('Réessayer'));
    expect(
      find.text("Wikipédia n'est pas joignable : vérifie ta connexion. Le reste de l'app marche hors ligne."),
      findsOneWidget,
    );
  });

  testWidgets('Wikipédia busy (too many requests): it says so, not « check your connection »', (tester) async {
    await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo, overrides: [
      Provider<Encyclopedia>.value(value: BusyEncyclopedia()),
    ]);
    await openWikipedia(tester);
    await scrollTo(tester, find.text('Réessayer'));
    expect(find.text('Wikipédia est très sollicité en ce moment : réessaie dans une minute.'), findsOneWidget);
  });
}

class BusyEncyclopedia implements Encyclopedia {
  @override
  Future<WikiSummary?> summary(String term) async => throw const EncyclopediaUnavailable.busy();

  @override
  Future<List<String>> related(String term, {int limit = 8}) async => throw const EncyclopediaUnavailable.busy();
}
