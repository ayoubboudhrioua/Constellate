import 'package:constellate/features/capture/domain/concept_spotter.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> names(List<SpottedConcept> found) => [for (final c in found) c.name];
List<String> strong(List<SpottedConcept> found) =>
    [for (final c in found) if (c.confidence == Confidence.strong) c.name];

void main() {
  group('a real handout', () {
    // Two pages of a printed course, as ML Kit returns them (line by line).
    const page1 = [
      "Sup'COM — Département Réseaux",
      'Année universitaire 2026-2027',
      'Réseaux IP',
      'Chapitre 2 : Le routage dynamique',
      'Enseignant : M. Ben Salah',
      'Lundi 2 décembre 2026',
      '1. Introduction',
      'Le routage dynamique permet aux routeurs de',
      "s'échanger leurs tables automatiquement.",
      'OSPF : protocole de routage à état de liens,',
      'utilisé dans un seul système autonome.',
      '• RIP',
      '• Métrique',
      'Quel est le rôle de la métrique ?',
      'contact: prof@supcom.tn',
      'Page 1/2',
    ];
    const page2 = [
      "Sup'COM — Département Réseaux",
      'Table de routage',
      'Ce protocole est très utilisé en entreprise.',
      'Distance administrative = confiance accordée à une source de routes',
      'Exemple : EIGRP',
      'Le routeur choisit toujours le chemin avec la plus petite métrique.',
      'Page 2/2',
    ];

    final found = spotConcepts([page1, page2], courseNames: ['Réseaux IP']);

    test('keeps the notions, strong first', () {
      expect(strong(found), [
        'Routage dynamique',
        'OSPF',
        'RIP',
        'Métrique',
        'Table de routage',
        'Distance administrative',
        'EIGRP',
      ]);
    });

    test('a chapter title alone is only a weak candidate (not pre-selected)', () {
      final title = spotConcepts([
        ['Chapitre 3 : Les adresses privées'],
      ]).single;
      expect(title.name, 'Adresses privées');
      expect(title.confidence, Confidence.weak);
    });

    test('leaves out the school, the teacher, the dates, the pages, questions and sentences', () {
      final all = names(found).join(' | ');
      for (final noise in [
        "Sup'COM",
        'Année universitaire',
        'Réseaux IP', // the course name is the title
        'Enseignant',
        'Lundi',
        'Introduction',
        'Quel est',
        'prof@',
        'Page',
        'Ce protocole',
        'Le routeur choisit',
      ]) {
        expect(all, isNot(contains(noise)), reason: noise);
      }
    });

    test('a definition written in the document comes with its concept, even on two lines', () {
      expect(found.firstWhere((c) => c.name == 'OSPF').definition,
          'protocole de routage à état de liens, utilisé dans un seul système autonome.');
      expect(found.firstWhere((c) => c.name == 'Distance administrative').definition,
          'confiance accordée à une source de routes');
      expect(found.firstWhere((c) => c.name == 'Routage dynamique').definition,
          "Le routage dynamique permet aux routeurs de s'échanger leurs tables automatiquement.");
    });
  });

  group('isNoise', () {
    test('dates, times, pages, links and admin lines are noise', () {
      for (final line in [
        '12/11/2026',
        '2 décembre',
        'décembre 2026',
        'Mardi',
        '10:15',
        'Séance de 8h30',
        'Page 3',
        '3 / 12',
        'www.supcom.tn',
        'Nom : ______',
        '© 2026 Tous droits réservés',
        'Combien de couches ?',
        '192.168.1.0',
        'Sommaire',
      ]) {
        expect(isNoise(line), isTrue, reason: line);
      }
    });

    test('real concepts are not noise, even with digits or admin-looking words', () {
      for (final line in ['IPv4', 'Nom de domaine', "Classe d'adresses", 'Modèle OSI', '64 hôtes', 'TCP vs UDP']) {
        expect(isNoise(line), isFalse, reason: line);
      }
    });
  });

  group('spotLine', () {
    test('« Tableau 3 » is a caption, « Tableau de routage » a concept', () {
      expect(spotLine('Tableau 3 : comparaison'), isNotNull); // weak « comparaison »
      expect(spotLine('Tableau 3 : comparaison')!.confidence, Confidence.weak);
      expect(spotLine('Tableau de routage')!.confidence, Confidence.strong);
    });

    test('a line in lowercase is a weak candidate, a long sentence is none', () {
      expect(spotLine('adressage privé')!.confidence, Confidence.weak);
      expect(spotLine('Les paquets traversent plusieurs routeurs avant leur destination'), isNull);
    });

    test('pronouns are not concepts', () {
      expect(spotLine('Il est important de bien choisir la métrique'), isNull);
    });
  });

  test('the same concept on two pages is kept once; a header on every page is dropped', () {
    final found = spotConcepts([
      ['Cours Réseaux — S1', 'OSPF', 'Masque'],
      ['Cours Réseaux — S1', 'OSPF', 'Passerelle'],
    ]);
    expect(names(found), ['OSPF', 'Masque', 'Passerelle']);
  });

  test('a photo of a board: short lines become strong candidates', () {
    expect(strong(spotConcepts([
      ['Routage', 'Table de routage', 'Passerelle'],
    ])), ['Routage', 'Table de routage', 'Passerelle']);
  });
}
