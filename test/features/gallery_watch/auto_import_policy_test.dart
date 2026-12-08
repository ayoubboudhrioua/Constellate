import 'package:constellate/features/capture/domain/course_suggestion.dart';
import 'package:constellate/features/gallery_watch/domain/auto_import_policy.dart';
import 'package:flutter_test/flutter_test.dart';

/// Step C on realistic OCR lines, with the demo courses as vocabulary.
void main() {
  const courses = [
    CourseVocabulary(id: 'ip', name: 'Réseaux IP', conceptNames: [
      'Routage', 'Table de routage', 'Métrique', 'OSPF', 'Distance administrative', 'RIP',
      'Passerelle par défaut', 'Masque de sous-réseau',
    ]),
    CourseVocabulary(id: 'cell', name: 'Réseaux cellulaires', conceptNames: [
      'Handover', 'Cellule', 'Station de base', 'Réutilisation des fréquences',
    ]),
  ];

  AutoImportVerdict decide(List<String> lines, {bool screenshot = false}) =>
      decideAutoImport(lines, isScreenshot: screenshot, courses: courses);

  test('a board photo with three notions of a known course is added to it', () {
    final verdict = decide([
      'Table de routage : liste des routes connues par le routeur',
      'OSPF : protocole à état de liens',
      'RIP',
    ]);
    expect(verdict.decision, AutoImportDecision.autoAdd);
    expect(verdict.courseId, 'ip');
    expect(verdict.courseIsClear, isTrue);
    expect(verdict.concepts.map((c) => c.name), ['Table de routage', 'OSPF', 'RIP']);
    expect(verdict.concepts.first.definition, 'liste des routes connues par le routeur');
    expect(verdict.reason, '3 notions de Réseaux IP repérées.');
  });

  test('a chat screenshot is ignored', () {
    final verdict = decide(['slt ça va ?', 'tkt on se voit ce soir', 'ok à demain'], screenshot: true);
    expect(verdict.decision, AutoImportDecision.ignore);
    expect(verdict.concepts, isEmpty);
  });

  test('a chat screenshot that names OSPF is still ignored (rule 3)', () {
    final verdict = decide(
      ['slt tu as compris OSPF ?', 'tkt ce soir je t\'explique', 'ok merci'],
      screenshot: true,
    );
    expect(verdict.decision, AutoImportDecision.ignore);
    expect(verdict.reason, 'Capture d\'une conversation.');
  });

  test('a selfie with no text is ignored', () {
    final verdict = decide(const []);
    expect(verdict.decision, AutoImportDecision.ignore);
    expect(verdict.reason, 'Peu de texte : photo personnelle ?');
  });

  test('a meme with two words is ignored', () {
    expect(decide(['Bruh', 'moment'], screenshot: true).decision, AutoImportDecision.ignore);
  });

  test('a slide screenshot with three notions but no matching course goes to « À vérifier », unchecked', () {
    final verdict = decide([
      'AES : algorithme de chiffrement par blocs',
      'RSA : chiffrement à clé publique',
      'Clé de session',
    ], screenshot: true);
    expect(verdict.decision, AutoImportDecision.ask);
    expect(verdict.courseId, isNull);
    expect(verdict.courseIsClear, isFalse);
    expect(verdict.concepts, hasLength(3));
    expect(verdict.reason, '3 notions repérées, cours pas reconnu : choisis-le.');
  });

  group('screenshots get a higher bar', () {
    const twoNotions = ['OSPF : protocole à état de liens', 'Métrique : coût d\'une route vers un réseau'];

    test('a screenshot with exactly two notions and a clear course goes to « À vérifier »', () {
      final verdict = decide(twoNotions, screenshot: true);
      expect(verdict.decision, AutoImportDecision.ask);
      expect(verdict.courseId, 'ip');
      expect(verdict.courseIsClear, isTrue);
      expect(verdict.reason, 'Capture d\'écran avec seulement 2 notions : vérifie.');
    });

    test('the same two notions on a camera photo are added', () {
      expect(decide(twoNotions).decision, AutoImportDecision.autoAdd);
    });
  });

  test('one notion only: « À vérifier »', () {
    final verdict = decide(['Handover : passage d\'une cellule à une autre pendant un appel']);
    expect(verdict.decision, AutoImportDecision.ask);
    expect(verdict.reason, 'Une seule notion repérée : vérifie.');
  });

  test('one known concept is too thin a clue for the course', () {
    final verdict = decide([
      'Handover : passage d\'une station à une autre',
      'Roaming : utilisation d\'un réseau étranger',
    ]);
    // « Handover » is the only clue (score 1): the course is suggested, not sure.
    expect(verdict.decision, AutoImportDecision.ask);
    expect(verdict.courseId, 'cell');
    expect(verdict.courseIsClear, isFalse);
    expect(verdict.reason, 'Un seul indice pour Réseaux cellulaires : vérifie le cours.');
  });

  test('a single chat word stops the automatic add, but not the photo', () {
    final verdict = decide([
      'OSPF : protocole à état de liens',
      'RIP : protocole à vecteur de distance',
      'Merci de votre attention',
    ]);
    expect(verdict.decision, AutoImportDecision.ask);
    expect(verdict.reason, 'Des mots de conversation : vérifie.');
  });

  test('course text without any notion is ignored: nothing to add', () {
    // The course name is the title, not a notion; the other line is the school's.
    final verdict = decide(['Réseaux cellulaires', 'Université de Carthage, année universitaire 2026-2027']);
    expect(verdict.decision, AutoImportDecision.ignore);
    expect(verdict.reason, 'Aucune notion de cours repérée.');
  });
}
