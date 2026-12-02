import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/library/domain/concept_editor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

final DateTime day = DateTime(2026, 12, 1);

void main() {
  late AppDatabase db;
  late DriftConceptRepository concepts;
  late DriftCourseRepository courses;
  late ConceptEditor editor;

  setUp(() async {
    db = newTestDatabase();
    concepts = DriftConceptRepository(db);
    courses = DriftCourseRepository(db, now: () => day);
    editor = ConceptEditor(concepts, courses, newId: sequentialIds('new'), now: () => day);
    for (final (id, name) in [('ospf', 'OSPF'), ('rip', 'RIP')]) {
      await concepts.add(Concept(id: id, name: name, definition: '', createdAt: day));
    }
  });
  tearDown(() => db.close());

  Future<List<String>> names() async => [for (final c in await concepts.getAll()) c.name];

  group('add', () {
    test('a new name is saved, trimmed', () async {
      final result = await editor.add(name: '  Métrique ', definition: ' Coût ');
      expect(result, isA<Saved>());
      final saved = (result as Saved).concept;
      expect(saved.id, 'new-0');
      expect(saved.definition, 'Coût');
      expect(saved.createdAt, day);
      expect(await names(), ['Métrique', 'OSPF', 'RIP']);
    });

    test('same name with other case and spaces is a duplicate', () async {
      final result = await editor.add(name: '  ospf ');
      expect(result, isA<DuplicateName>());
      expect((result as DuplicateName).existing.id, 'ospf');
      expect(await names(), hasLength(2)); // nothing added
    });

    test('an empty name is refused', () async {
      expect(await editor.add(name: '   '), isA<InvalidName>());
    });

    test('with a course, the new concept is linked to it', () async {
      final course = await courses.create('Réseaux IP');
      final result = await editor.add(name: 'Routage', courseId: course.id) as Saved;
      expect((await courses.getLinks()).single.conceptId, result.concept.id);
    });

    test('a duplicate can be linked to the course instead', () async {
      final course = await courses.create('Réseaux IP');
      await editor.linkToCourse(conceptId: 'ospf', courseId: course.id);
      expect((await courses.getLinks()).single.conceptId, 'ospf');
    });
  });

  group('edit', () {
    test('changes name and definition', () async {
      final result = await editor.edit('rip', name: 'RIPv2', definition: 'Vecteur de distance');
      expect(result, isA<Saved>());
      expect((await concepts.getById('rip'))!.definition, 'Vecteur de distance');
    });

    test('a concept may keep its own name, even with another case', () async {
      expect(await editor.edit('ospf', name: 'Ospf', definition: ''), isA<Saved>());
    });

    test('renaming to another concept\'s name is a duplicate', () async {
      final result = await editor.edit('rip', name: 'OSPF', definition: '');
      expect(result, isA<DuplicateName>());
      expect(await names(), ['OSPF', 'RIP']); // unchanged
    });
  });
}
