import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/domain/source.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/capture/domain/capture_importer.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/library/domain/concept_editor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

final DateTime now = DateTime(2026, 12, 2, 10);

void main() {
  group('cleanLines', () {
    test('trims, collapses spaces, drops noise and duplicates', () {
      expect(
        cleanLines([
          '  Routage   statique ',
          '',
          '—',
          '12/11',
          'a',
          'OSPF',
          'ospf',
          'Masque de sous-réseau',
        ]),
        ['Routage statique', 'OSPF', 'Masque de sous-réseau'],
      );
    });
  });

  group('CaptureImporter', () {
    late AppDatabase db;
    late DriftConceptRepository concepts;
    late DriftCourseRepository courses;
    late DriftSourceRepository sources;
    late CaptureImporter importer;

    setUp(() {
      db = newTestDatabase();
      concepts = DriftConceptRepository(db);
      courses = DriftCourseRepository(db, now: () => now);
      sources = DriftSourceRepository(db, now: () => now);
      importer = CaptureImporter(
        editor: ConceptEditor(concepts, courses, now: () => now),
        courses: courses,
        sources: sources,
      );
    });
    tearDown(() => db.close());

    test('new lines become concepts of the course, with the photo as their source', () async {
      final course = await courses.create('Réseaux IP');
      final report = await importer.importLines(
        lines: ['OSPF', 'RIP'],
        sourcePath: '/app/photos/board.jpg',
        rawText: 'OSPF\nRIP\n12/11',
        courseId: course.id,
      );

      expect(report.created, 2);
      expect(report.alreadyThere, 0);
      expect(await courses.getLinks(), hasLength(2));
      final ospf = await concepts.findByName('OSPF');
      final evidence = await sources.getEvidence(ospf!.id);
      expect(evidence.single.excerpt, 'OSPF');
      expect(evidence.single.source.type, SourceType.photo);
      expect(evidence.single.source.localPath, '/app/photos/board.jpg');
      expect(evidence.single.source.rawText, 'OSPF\nRIP\n12/11');
    });

    test('a line matching an existing concept links it instead of duplicating', () async {
      final course = await courses.create('Réseaux IP');
      await concepts.add(Concept(id: 'mine', name: 'ospf', definition: 'Ma déf', createdAt: now));

      final report = await importer.importLines(
        lines: ['OSPF'],
        sourcePath: '/p.jpg',
        rawText: 'OSPF',
        courseId: course.id,
      );

      expect(report.created, 0);
      expect(report.alreadyThere, 1);
      expect(await concepts.getAll(), hasLength(1));
      expect((await courses.getLinks()).single.conceptId, 'mine');
      expect(await sources.getEvidence('mine'), hasLength(1));
    });

    test('without a course, concepts are created in no course', () async {
      final report = await importer.importLines(lines: ['Handover'], sourcePath: '/p.jpg', rawText: 'x');
      expect(report.created, 1);
      expect(await courses.getLinks(), isEmpty);
    });
  });
}
