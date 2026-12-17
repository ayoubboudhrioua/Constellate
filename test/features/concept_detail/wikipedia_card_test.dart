import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/wikipedia/domain/encyclopedia.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';

const ospf = 'b360b75a-f803-46ee-9d60-b7762f123ceb';

const cellule = '5c7e0893-9c8e-43c2-9b33-41d5ee0035c4';

WikiCandidate fr(String title, {String description = '', String extract = ''}) =>
    WikiCandidate(title: title, language: 'fr', description: description, extract: extract);

/// A tiny encyclopedia: OSPF has one clear article; Cellule has several meanings.
class FakeEncyclopedia implements Encyclopedia {
  final searched = <String>[];
  final fetched = <WikiArticleRef>[];
  final relatedOf = <WikiArticleRef>[];

  @override
  Future<List<WikiCandidate>> candidates(String name, {String? courseName, String language = 'fr'}) async {
    searched.add('$language|$name|$courseName');
    if (language != 'fr') return const [];
    return switch (name) {
      'OSPF' => [
          fr('Open Shortest Path First',
              description: 'protocole réseau',
              extract: 'OSPF est un protocole de routage interne à état de liens. Il calcule les plus courts chemins.'),
          fr('Ospf (village)', extract: 'Ospf est un village.'),
        ],
      'Cellule' => [
          fr('Cellule (biologie)', extract: 'La cellule est l\'unité de base du vivant.'),
          fr('Réseau de téléphonie mobile',
              description: 'réseau radio',
              extract: 'Un réseau de téléphonie mobile est découpé en zones, chacune servie par une station de base.'),
          fr('Motif hexagonal',
              extract: 'Un motif hexagonal découpe une zone géographique en hexagones, comme les réseaux mobiles.'),
        ],
      _ => const [],
    };
  }

  @override
  Future<WikiSummary?> summary(WikiArticleRef article) async {
    fetched.add(article);
    return switch (article.title) {
      'IS-IS' => const WikiSummary(title: 'IS-IS', extract: 'IS-IS est un protocole de routage interne.', language: 'fr'),
      _ => null,
    };
  }

  @override
  Future<List<WikiArticleRef>> related(WikiArticleRef article, {int limit = 8}) async {
    relatedOf.add(article);
    return [
      for (final title in ['IS-IS', 'Métrique', 'Protocole à état de liens']) WikiArticleRef(title, article.language),
    ];
  }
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
    expect(
      find.text("Le nom du concept et celui de son cours sont envoyés à Wikipédia ; rien d'autre."),
      findsOneWidget,
    );
    expect(encyclopedia.searched, isEmpty);
    await openWikipedia(tester);
    // The name and the course, never the definition or the other concepts.
    expect(encyclopedia.searched, ['fr|OSPF|Réseaux IP']);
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
    final encyclopedia = FakeEncyclopedia();
    final db = await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo, overrides: [
      Provider<Encyclopedia>.value(value: encyclopedia),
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
    // Fetched by its exact title, in the language of the article it came from.
    expect(encyclopedia.fetched, [const WikiArticleRef('IS-IS', 'fr')]);
    expect(encyclopedia.relatedOf, [const WikiArticleRef('Open Shortest Path First', 'fr')]);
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
      Provider<Encyclopedia>.value(value: const FailingEncyclopedia(EncyclopediaUnavailable.busy())),
    ]);
    await openWikipedia(tester);
    await scrollTo(tester, find.text('Réessayer'));
    expect(find.text('Wikipédia est très sollicité en ce moment : réessaie dans une minute.'), findsOneWidget);
  });

  testWidgets('Wikipédia refuses or fails (403, 5xx): it is not the connection, and it says so', (tester) async {
    await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo, overrides: [
      Provider<Encyclopedia>.value(value: const FailingEncyclopedia(EncyclopediaUnavailable.server('HTTP 403'))),
    ]);
    await openWikipedia(tester);
    await scrollTo(tester, find.text('Réessayer'));
    expect(
      find.text("Wikipédia n'a pas pu répondre (erreur de son côté). Ta connexion n'y est pour rien : réessaie plus tard."),
      findsOneWidget,
    );
    expect(find.textContaining('vérifie ta connexion'), findsNothing);
  });

  testWidgets('one clear article: shown at once, the others behind « Ce n\'est pas le bon article ? »', (tester) async {
    await pumpApp(tester, location: Routes.concept(ospf), seed: seedDemo, overrides: [
      Provider<Encyclopedia>.value(value: FakeEncyclopedia()),
    ]);
    await openWikipedia(tester);
    expect(find.text('Open Shortest Path First'), findsOneWidget);
    expect(find.text('Lequel correspond ?'), findsNothing);
    // The village shares no word with the course: it is not offered.
    expect(find.text("Ce n'est pas le bon article ?"), findsNothing);
  });

  testWidgets('several meanings: « Lequel correspond ? », pick one, change your mind, or « Aucun »', (tester) async {
    final encyclopedia = FakeEncyclopedia();
    await pumpApp(tester, location: Routes.concept(cellule), seed: seedDemo, overrides: [
      Provider<Encyclopedia>.value(value: encyclopedia),
    ]);
    await openWikipedia(tester);
    await scrollTo(tester, find.text('Lequel correspond ?'));
    expect(find.text('Réseau de téléphonie mobile'), findsOneWidget);
    expect(find.text('Motif hexagonal'), findsOneWidget);
    expect(find.text('Cellule (biologie)'), findsNothing); // nothing to do with « Réseaux cellulaires »
    expect(encyclopedia.relatedOf, isEmpty); // nothing more is asked before the student picks

    await tester.tap(find.text('Réseau de téléphonie mobile'));
    await tester.pumpAndSettle();
    expect(find.text('Lequel correspond ?'), findsNothing);
    expect(find.text('Source : Wikipédia, CC BY-SA'), findsOneWidget);
    expect(encyclopedia.relatedOf, [const WikiArticleRef('Réseau de téléphonie mobile', 'fr')]);

    await scrollTo(tester, find.text("Ce n'est pas le bon article ?"));
    await tester.tap(find.text("Ce n'est pas le bon article ?"));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Aucun'));
    await tester.tap(find.text('Aucun'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Aucun article retenu pour « Cellule ».'));
    expect(find.text('Revoir les choix'), findsOneWidget);
  });
}

/// Always answers with the same [error].
class FailingEncyclopedia implements Encyclopedia {
  const FailingEncyclopedia(this.error);

  final EncyclopediaUnavailable error;

  @override
  Future<List<WikiCandidate>> candidates(String name, {String? courseName, String language = 'fr'}) async => throw error;

  @override
  Future<WikiSummary?> summary(WikiArticleRef article) async => throw error;

  @override
  Future<List<WikiArticleRef>> related(WikiArticleRef article, {int limit = 8}) async => throw error;
}
