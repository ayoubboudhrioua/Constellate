import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_database.dart';

final DateTime t0 = DateTime(2026, 12, 1, 9);

void main() {
  late AppDatabase db;
  late DriftCourseRepository courses;
  late DriftConceptRepository concepts;

  setUp(() {
    db = newTestDatabase();
    courses = DriftCourseRepository(db, now: () => t0, newId: sequentialIds('course'));
    concepts = DriftConceptRepository(db, newId: sequentialIds('item'));
  });
  tearDown(() => db.close());

  Future<void> addConcept(String id) =>
      concepts.add(Concept(id: id, name: id, definition: '', createdAt: t0));

  test('create trims the name and gives each course the next clay color', () async {
    final names = ['  Réseaux IP ', 'Réseaux cellulaires', 'Maths', 'Physique', 'Anglais', 'Droit', 'Éco'];
    final created = [for (final n in names) await courses.create(n)];
    expect(created.first.name, 'Réseaux IP');
    expect(created.map((c) => c.colorIndex), [0, 1, 2, 3, 4, 5, 0]);
  });

  test('an empty name is refused', () {
    expect(() => courses.create('   '), throwsArgumentError);
  });

  test('rename and archive', () async {
    final c = await courses.create('Réseaux');
    await courses.rename(c.id, 'Réseaux IP');
    await courses.setArchived(c.id, true);

    expect((await courses.getById(c.id))!.name, 'Réseaux IP');
    expect(await courses.getCourses(includeArchived: false), isEmpty);
    expect(await courses.getCourses(), hasLength(1));
  });

  test('an exam day is saved without its time, kept by a rename, and removed with null', () async {
    final c = await courses.create('Réseaux IP');
    expect(c.examDate, isNull);

    await courses.setExamDate(c.id, DateTime(2026, 12, 14, 17, 30));
    expect((await courses.getById(c.id))!.examDate, DateTime(2026, 12, 14));

    await courses.rename(c.id, 'Réseaux');
    expect((await courses.getById(c.id))!.examDate, DateTime(2026, 12, 14));

    await courses.setExamDate(c.id, null);
    expect((await courses.getById(c.id))!.examDate, isNull);
  });

  test('one concept can belong to several courses; linking twice updates the importance',
      () async {
    final ip = await courses.create('Réseaux IP');
    final archi = await courses.create('Architecture');
    await addConcept('routage');
    await courses.link(courseId: ip.id, conceptId: 'routage');
    await courses.link(courseId: archi.id, conceptId: 'routage');
    await courses.link(courseId: ip.id, conceptId: 'routage', importance: 0.9);

    final links = await courses.getLinks();
    expect(links, hasLength(2));
    expect(links.firstWhere((l) => l.courseId == ip.id).importance, 0.9);

    await courses.unlink(courseId: archi.id, conceptId: 'routage');
    expect(await courses.getLinks(), hasLength(1));
  });

  test('deleting a course removes its links but keeps the concepts', () async {
    final ip = await courses.create('Réseaux IP');
    await addConcept('ospf');
    await courses.link(courseId: ip.id, conceptId: 'ospf');

    await courses.delete(ip.id);

    expect(await courses.getLinks(), isEmpty);
    expect(await concepts.getById('ospf'), isNotNull);
  });
}
