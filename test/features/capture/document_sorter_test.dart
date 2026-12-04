import 'package:constellate/features/capture/domain/course_suggestion.dart';
import 'package:constellate/features/capture/domain/document_sorter.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
