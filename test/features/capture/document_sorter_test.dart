import 'package:constellate/features/capture/domain/course_suggestion.dart';
import 'package:constellate/features/capture/domain/document_sorter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ocr_pages.dart';

const courses = [
  CourseVocabulary(id: 'ip', name: 'Réseaux IP', conceptNames: ['OSPF', 'Table de routage']),
  CourseVocabulary(id: 'math', name: 'Mathématiques', conceptNames: ['Intégrale double']),
];

void main() {
  test('course notes about a known course go to that course', () {
    final doc = sortDocument([
      ['OSPF', 'Table de routage', 'Passerelle par défaut'],
    ], courses: courses);
    expect(doc.kind, DocumentKind.course);
    expect(doc.match!.courseId, 'ip');
    expect(doc.likelyConcepts.map((c) => c.name), ['OSPF', 'Table de routage', 'Passerelle par défaut']);
  });

  test('course notes about a new subject are still course material, without a course', () {
    final doc = sortDocument([
      ['Thermodynamique', 'Entropie : mesure du désordre d\'un système', 'Premier principe'],
    ], courses: courses);
    expect(doc.kind, DocumentKind.course);
    expect(doc.match, isNull);
  });

  test('a photo without text is personal', () {
    expect(sortDocument([[]], courses: courses).kind, DocumentKind.personal);
    expect(sortDocument([
      ['IMG'],
    ], courses: courses).kind, DocumentKind.personal);
  });

  test('a chat screenshot is personal', () {
    final doc = sortDocument([
      ['Salut ! on se voit demain ?', 'Ok mdr', 'Tapez un message', 'Vu à 21:04'],
    ], courses: courses);
    expect(doc.kind, DocumentKind.personal);
  });

  test('text read but no concept spotted: still personal, but said so (A1)', () {
    final prose = sortDocument([frenchParagraph]);
    expect(prose.kind, DocumentKind.personal); // the sorting rule does not change
    expect(prose.textWithoutConcepts, isTrue);
    expect(sortDocument([exerciseSheet]).textWithoutConcepts, isTrue);
    expect(sortDocument(const [[]]).textWithoutConcepts, isFalse); // a selfie: no text
    expect(sortDocument([['Coucou']]).textWithoutConcepts, isFalse); // too little text
    expect(sortDocument([boardWithShortTerms]).textWithoutConcepts, isFalse); // concepts found
  });
}
