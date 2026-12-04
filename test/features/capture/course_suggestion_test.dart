import 'package:constellate/features/capture/domain/course_suggestion.dart';
import 'package:flutter_test/flutter_test.dart';

const courses = [
  CourseVocabulary(id: 'ip', name: 'Réseaux IP', conceptNames: ['OSPF', 'Table de routage', 'Métrique']),
  CourseVocabulary(id: 'cell', name: 'Réseaux cellulaires', conceptNames: ['Handover', 'Station de base']),
  CourseVocabulary(id: 'math', name: 'Mathématiques', conceptNames: ['Intégrale double']),
];

void main() {
  test('the course whose concepts the document names wins, with the reason', () {
    final match = suggestCourse('Le protocole OSPF met à jour la table de routage selon la métrique.', courses)!;
    expect(match.courseId, 'ip');
    expect(match.knownConcepts, ['OSPF', 'Table de routage', 'Métrique']);
  });

  test('accents and case do not matter', () {
    expect(suggestCourse('HANDOVER entre deux stations de base', courses)!.courseId, 'cell');
    expect(suggestCourse('Feuille de MATHEMATIQUES', courses)!.courseId, 'math');
  });

  test('a word shared by two course names alone is a tie: no guess', () {
    expect(suggestCourse('Réseaux', courses), isNull);
  });

  test('nothing in common: no suggestion', () {
    expect(suggestCourse('Liste de courses : lait, pain', courses), isNull);
    expect(suggestCourse('', courses), isNull);
  });

  test('a concept is found as a whole word only', () {
    // « métriques » is not « Métrique », « OSPFv3 » is not « OSPF ».
    expect(suggestCourse('OSPFv3 et les métriques', courses), isNull);
  });

  test('foldForMatching', () {
    expect(foldForMatching('Réseaux IP — Métrique'), 'reseaux ip metrique');
    expect(foldForMatching("  Classe d'adresses "), 'classe d adresses');
  });
}
