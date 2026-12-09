import 'package:constellate/core/domain/concept_relation.dart';
import 'package:constellate/core/domain/edge_type.dart';
import 'package:constellate/features/onboarding/domain/demo_data.dart';
import 'package:constellate/features/review/domain/card_format.dart';
import 'package:flutter_test/flutter_test.dart';

ConceptRelation edge(String from, EdgeType type, String to) =>
    ConceptRelation(id: '$from-$to', fromConceptId: from, toConceptId: to, type: type, createdAt: DateTime(2026));

const long = CardConcept(
  id: 'ospf',
  name: 'OSPF',
  definition: 'Protocole de routage à état de liens : chaque routeur connaît la topologie et calcule le plus court chemin.',
);
const short = CardConcept(id: 'rip', name: 'RIP', definition: 'Routage par vecteur de distance.');
const table = CardConcept(id: 'table', name: 'Table de routage', definition: 'Liste des routes.');
const bgp = CardConcept(id: 'bgp', name: 'BGP', definition: 'Routage entre systèmes autonomes.');

final concepts = {for (final c in [long, short, table, bgp]) c.id: c};

String holes(List<ClozePart> parts) => parts.where((p) => p.hidden).map((p) => p.text).join(', ');

void main() {
  group('which formats apply', () {
    final cases = <(String, CardConcept, List<ConceptRelation>, List<CardFormat>)>[
      ('short definition, no relation: only « Définition »', short, [], [CardFormat.definition]),
      ('long definition: + « Texte à trous »', long, [], [CardFormat.definition, CardFormat.cloze]),
      ('a contrast, either direction: + « Comparaison »', short, [edge('rip', EdgeType.contrastsWith, 'ospf')],
          [CardFormat.definition, CardFormat.comparison]),
      ('similarTo also compares', short, [edge('ospf', EdgeType.similarTo, 'rip')],
          [CardFormat.definition, CardFormat.comparison]),
      ('a prerequisite of this one: + « Relation »', long, [edge('table', EdgeType.prerequisiteOf, 'ospf')],
          [CardFormat.definition, CardFormat.cloze, CardFormat.relation]),
      ('being a prerequisite of another: no « Relation »', short, [edge('rip', EdgeType.prerequisiteOf, 'ospf')],
          [CardFormat.definition]),
      ('similarTo is never a prerequisite', short, [edge('table', EdgeType.similarTo, 'rip')],
          [CardFormat.definition, CardFormat.comparison]),
      ('partOf alone adds nothing', short, [edge('table', EdgeType.partOf, 'rip')], [CardFormat.definition]),
    ];
    for (final (title, concept, relations, expected) in cases) {
      test(title, () {
        expect(applicableFormats(concept: concept, relations: relations, concepts: concepts), expected);
      });
    }
  });

  group('the format rotates with the past answers', () {
    final relations = [
      edge('table', EdgeType.prerequisiteOf, 'ospf'),
      edge('rip', EdgeType.contrastsWith, 'ospf'),
    ];
    CardFormat at(int answers) =>
        questionFor(concept: long, pastAnswers: answers, relations: relations, concepts: concepts).format;

    test('new concept → « Définition », then each answer moves to the next format', () {
      expect([for (var i = 0; i < 5; i++) at(i)], [
        CardFormat.definition,
        CardFormat.cloze,
        CardFormat.comparison,
        CardFormat.relation,
        CardFormat.definition,
      ]);
    });

    test('the question carries what the screen needs', () {
      expect(holes(questionFor(concept: long, pastAnswers: 1, relations: relations, concepts: concepts).cloze),
          isNotEmpty);
      final comparison = questionFor(concept: long, pastAnswers: 2, relations: relations, concepts: concepts);
      expect(comparison.partner!.concept.name, 'RIP');
      expect(comparison.partner!.type, EdgeType.contrastsWith);
      final relation = questionFor(concept: long, pastAnswers: 3, relations: relations, concepts: concepts);
      expect(relation.prerequisites.map((c) => c.name), ['Table de routage']);
    });
  });

  group('comparison partners', () {
    test('« contraste avec » first, then « proche de », each by name', () {
      final partners = comparisonPartners('ospf', [
        edge('ospf', EdgeType.similarTo, 'bgp'),
        edge('table', EdgeType.similarTo, 'ospf'),
        edge('rip', EdgeType.contrastsWith, 'ospf'),
      ], concepts);
      expect(partners.map((p) => p.concept.name), ['RIP', 'BGP', 'Table de routage']);
    });
  });

  group('« Texte à trous »', () {
    test('fewer than 6 words: nothing to hide', () {
      expect(clozeWords('Routage par vecteur de distance.'), isEmpty);
    });

    test('the longest word that is not a stop word; ties go to the first', () {
      expect(clozeWords('Le paquet suit ce chemin très court.'), ['paquet']);
    });

    test('never a word of 3 letters or less, never a stop word', () {
      expect(clozeWords('Une IP pour un PC sur le LAN.'), isEmpty);
      expect(clozeWords('Indique quelle partie désigne le réseau ici.'), ['partie']);
    });

    test('never a word of the concept\'s own name (the question shows it)', () {
      expect(clozeWords('Choix du chemin suivi par un paquet de routage.', conceptName: 'Routage'),
          isNot(contains('routage')));
    });

    test('two holes from 12 words, every occurrence hidden', () {
      final words = clozeWords(
          'Indique quelle partie d\'une adresse IP désigne le réseau et quelle partie désigne l\'hôte.',
          conceptName: 'Masque de sous-réseau');
      expect(words, ['adresse', 'partie']);
      final parts = clozeParts(
          'Indique quelle partie d\'une adresse IP désigne le réseau et quelle partie désigne l\'hôte.', words);
      expect(parts.where((p) => p.hidden).map((p) => p.text), ['partie', 'adresse', 'partie']);
      expect(parts.map((p) => p.text).join(),
          'Indique quelle partie d\'une adresse IP désigne le réseau et quelle partie désigne l\'hôte.');
    });

    test('on every demo definition: holes are telling words, the text is kept whole', () {
      for (final course in demoCourses) {
        for (final c in course.concepts) {
          final words = clozeWords(c.definition, conceptName: c.name);
          expect(words, isNotEmpty, reason: c.name); // every demo definition has ≥ 6 words
          for (final w in words) {
            expect(w.length, greaterThanOrEqualTo(minHiddenWordLength), reason: c.name);
            expect(clozeStopWords, isNot(contains(w)), reason: c.name);
            expect(c.name.toLowerCase(), isNot(contains(w)), reason: c.name);
          }
          expect(clozeParts(c.definition, words).map((p) => p.text).join(), c.definition);
        }
      }
    });

    test('demo examples, as the student sees them', () {
      final table = demoCourses.first.concepts.firstWhere((c) => c.name == 'Table de routage');
      expect(clozeWords(table.definition, conceptName: table.name), ['interface', 'prochain']);
      final rip = demoCourses.first.concepts.firstWhere((c) => c.name == 'RIP');
      expect(clozeWords(rip.definition, conceptName: rip.name), ['protocole', 'distance']);
    });
  });

  test('« de » or « d\' » before a name', () {
    expect(deBefore('OSPF'), 'd\'');
    expect(deBefore('Élément'), 'd\'');
    expect(deBefore('RIP'), 'de ');
  });
}
