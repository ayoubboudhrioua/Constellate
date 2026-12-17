import 'package:constellate/features/onboarding/domain/demo_data.dart';
import 'package:constellate/features/wikipedia/domain/article_ranking.dart';
import 'package:constellate/features/wikipedia/domain/encyclopedia.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/recorded_wikipedia.dart';

/// The context the Planète page builds for a demo concept: its course, its
/// definition, the other concepts of the course.
ConceptContext demoContext(String name) {
  for (final course in demoCourses) {
    for (final concept in course.concepts) {
      if (concept.name == name) {
        return ConceptContext(
          name: name,
          courseName: course.name,
          definition: concept.definition,
          otherConcepts: [for (final c in course.concepts) if (c.name != name) c.name],
        );
      }
    }
  }
  throw ArgumentError(name);
}

/// What the card would show, from the recorded answers: French, then English if needed.
Future<ArticleDecision> decideFromRecording(RecordedWikipedia wiki, ConceptContext concept) async {
  final client = wiki.client();
  final candidates = [...await client.candidates(concept.name, courseName: concept.courseName)];
  if (needsEnglish(concept, candidates)) {
    candidates.addAll(await client.candidates(concept.name, courseName: concept.courseName, language: 'en'));
  }
  return decideArticle(concept, candidates);
}

List<String> titlesOf(List<RankedArticle> ranked) => [for (final r in ranked) r.article.title];

WikiCandidate article(
  String title, {
  String language = 'fr',
  String description = '',
  String extract = '',
  String? matchedTitle,
  bool disambiguation = false,
}) =>
    WikiCandidate(
      title: title,
      language: language,
      description: description,
      extract: extract,
      matchedTitle: matchedTitle,
      disambiguation: disambiguation,
    );

void main() {
  group('the 12 demo concepts, on real recorded answers', () {
    late RecordedWikipedia wiki;
    setUp(() => wiki = RecordedWikipedia.load());

    // Before this fix, Métrique, RIP and Cellule got an unrelated English article (« International System
    // of Units », « Rest in peace », a French village);
    // Distance administrative, Passerelle par défaut and Réutilisation des fréquences got nothing.
    // The other 6 were right and must stay right.
    const sure = {
      'Routage': 'Routage',
      'Table de routage': 'Table de routage',
      'Métrique': 'Métrique (routage)',
      'OSPF': 'Open Shortest Path First',
      'RIP': 'Routing Information Protocol',
      'Masque de sous-réseau': 'Sous-réseau',
      'Handover': 'Handover',
      'Station de base': 'Station de base',
    };
    for (final MapEntry(key: name, value: title) in sure.entries) {
      test('$name → « $title », shown at once', () async {
        final decision = await decideFromRecording(wiki, demoContext(name));
        expect(decision, isA<SureArticle>());
        final best = (decision as SureArticle).best;
        expect(best.article.title, title);
        expect(best.article.language, 'fr');
      });
    }

    const suggestions = {
      'Distance administrative': 'Table de routage',
      'Passerelle par défaut': 'Passerelle (informatique)',
      'Réutilisation des fréquences': 'Réseau de téléphonie mobile',
    };
    for (final MapEntry(key: name, value: title) in suggestions.entries) {
      test('$name has no article of its own: « Lequel correspond ? » offers « $title »', () async {
        final decision = await decideFromRecording(wiki, demoContext(name));
        expect(decision, isA<AskWhich>());
        final choices = (decision as AskWhich).choices;
        expect(titlesOf(choices), contains(title));
        expect(choices.length, lessThanOrEqualTo(maxChoices));
      });
    }

    test('« Passerelle par défaut »: the broader notion comes first', () async {
      final decision = await decideFromRecording(wiki, demoContext('Passerelle par défaut')) as AskWhich;
      expect(decision.choices.first.article.title, 'Passerelle (informatique)');
    });

    test('Cellule: asks, and never offers the commune or the biology cell', () async {
      final decision = await decideFromRecording(wiki, demoContext('Cellule'));
      expect(decision, isA<AskWhich>());
      final titles = titlesOf((decision as AskWhich).choices);
      expect(titles, contains('Réseau de téléphonie mobile'));
      expect(titles.where((t) => t.startsWith('Cellule')), isEmpty);
      expect(titles, isNot(contains('Neurone')));
    });

    test('English is asked only when French has nothing named like the concept, and is never sure', () async {
      for (final name in sure.keys) {
        wiki.requests.clear();
        await decideFromRecording(wiki, demoContext(name));
        expect(wiki.requests.where((r) => r.startsWith('en ')), isEmpty, reason: name);
      }
      final decision = await decideFromRecording(wiki, demoContext('Distance administrative')) as AskWhich;
      expect(wiki.requests.where((r) => r.startsWith('en ')), isNotEmpty);
      final english = decision.choices.where((c) => c.english);
      expect(english.every((c) => c.article.language == 'en'), isTrue);
    });

    test('only the concept and course names are sent', () async {
      wiki.requests.clear();
      await decideFromRecording(wiki, demoContext('Métrique'));
      final sent = wiki.requests.join('\n');
      expect(sent, contains('Métrique Réseaux IP'));
      expect(sent, isNot(contains('coût'))); // a word of the definition
      expect(sent, isNot(contains('OSPF'))); // another concept of the course
    });
  });

  group('the course changes the answer', () {
    final metric = [
      article('Métrique (mathématiques)', description: 'fonction qui définit une distance', extract: 'En mathématiques, une métrique ou distance est une fonction qui définit la distance entre les éléments d\'un ensemble.'),
      article('Métrique (routage)', description: 'valeur utilisée par les protocoles de routage', extract: 'En réseau informatique, la métrique est une valeur utilisée par les protocoles de routage pour choisir une route.'),
    ];

    test('in « Réseaux IP », the routing metric', () {
      final decision = decideArticle(
        const ConceptContext(name: 'Métrique', courseName: 'Réseaux IP', definition: 'Le coût d\'une route.', otherConcepts: ['Routage', 'OSPF']),
        metric,
      );
      expect((decision as SureArticle).best.article.title, 'Métrique (routage)');
    });

    test('in « Analyse », the mathematical one', () {
      final decision = decideArticle(
        const ConceptContext(name: 'Métrique', courseName: 'Analyse', definition: 'Une fonction de distance entre les éléments d\'un ensemble.', otherConcepts: ['Espace métrique']),
        metric,
      );
      expect((decision as SureArticle).best.article.title, 'Métrique (mathématiques)');
    });
  });

  group('the scores', () {
    test('name match: 3 for the title, its bare form or the matched title; 2 in the first sentence; 1 a broader title', () {
      expect(nameMatch(article('OSPF'), 'ospf'), 3);
      expect(nameMatch(article('Métrique (routage)'), 'Métrique'), 3);
      expect(nameMatch(article('Sous-réseau', matchedTitle: 'Masque de sous-réseau'), 'Masque de sous-réseau'), 3);
      expect(nameMatch(article('Routing Information Protocol', extract: 'Routing Information Protocol (RIP) est un protocole. RIP v2 aussi.'), 'RIP'), 2);
      // Only the first sentence counts.
      expect(nameMatch(article('Routage', extract: 'Le routage choisit un chemin. Voir aussi RIP.'), 'RIP'), 0);
      expect(nameMatch(article('Passerelle (informatique)'), 'Passerelle par défaut'), 1);
      expect(nameMatch(article('Passe'), 'Passerelle par défaut'), 0); // a whole word, not a prefix
    });

    test('shared words: course, definition, other concepts; capped at 5; words like the name left out', () {
      const context = ConceptContext(
        name: 'Cellule',
        courseName: 'Réseaux cellulaires',
        definition: 'Zone géographique couverte par une station de base dans un réseau mobile.',
      );
      expect(context.words, isNot(contains('cellulaire')));
      expect(context.words, containsAll(['reseau', 'zone', 'station', 'mobile']));
      // « réseaux » and « réseau » are the same word.
      expect(sharedWords(article('Réseau de téléphonie mobile', extract: 'Un réseau mobile est découpé en zones, chacune servie par une station.'), context.words), 4);
      expect(sharedWords(article('Cellule (biologie)', extract: 'La cellule est l\'unité de base du vivant, organisée en cellules.'), context.words), 1);
      expect(sharedWords(article('X', extract: 'deux quatre cinq sept huit neuf'), {'deux', 'quatre', 'cinq', 'sept', 'huit', 'neuf'}), 5);
    });

    test('meaningful words: folded, no small words, simple plurals made singular', () {
      expect(meaningfulWords('Les réseaux et des Stations de base'), {'reseau', 'station', 'base'});
    });
  });

  group('without a course or a definition', () {
    test('an exact title with no disambiguation page is sure', () {
      final decision = decideArticle(const ConceptContext(name: 'OSPF'), [
        article('Open Shortest Path First', extract: 'Open Shortest Path First (OSPF) est un protocole.'),
        article('OSPF'),
      ]);
      expect((decision as SureArticle).best.article.title, 'OSPF');
    });

    test('with a disambiguation page for the name, the student is asked', () {
      final decision = decideArticle(const ConceptContext(name: 'Métrique'), [
        article('Métrique', disambiguation: true),
        article('Métrique (routage)'),
        article('Métrique (mathématiques)'),
      ]);
      expect(titlesOf((decision as AskWhich).choices), ['Métrique (routage)', 'Métrique (mathématiques)']);
    });

    test('nothing named like it: nothing', () {
      expect(decideArticle(const ConceptContext(name: 'Zorglub'), [article('Bande dessinée')]), isA<NoArticle>());
    });
  });

  test('an English article is never sure, even when it is the only one', () {
    final decision = decideArticle(
      const ConceptContext(name: 'Handover', courseName: 'Réseaux cellulaires', definition: 'Transfert d\'un appel d\'une cellule à une autre.'),
      [article('Handover', language: 'en', extract: 'In cellular telecommunications, handover is the transfer of a call from one cell to another (transfert d\'appel).')],
    );
    expect(decision, isA<AskWhich>());
    expect((decision as AskWhich).choices.single.english, isTrue);
  });

  test('lists and disambiguation pages are never offered', () {
    final decision = decideArticle(
      const ConceptContext(name: 'RIP', courseName: 'Réseaux IP', definition: 'Protocole de routage.'),
      [
        article('RIP', disambiguation: true),
        article('Liste des protocoles de routage', extract: 'RIP, OSPF : protocoles de routage IP en réseau.'),
      ],
    );
    expect(decision, isA<NoArticle>());
  });
}
