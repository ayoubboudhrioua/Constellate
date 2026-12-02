import '../../../core/domain/concept.dart';
import '../../../core/domain/source.dart';
import '../../capture/domain/source_repository.dart';
import '../../concept_detail/domain/relation_repository.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../../review/domain/review_repository.dart';
import 'demo_data.dart';

/// Inserts the demo courses (« Réseaux IP », « Réseaux cellulaires ») through the
/// same repositories the app uses, so the demo follows every rule (no duplicate
/// concept, review cards, one-transaction grades).
///
/// Past reviews are replayed at their past dates with the real scheduler, so
/// boxes and due dates are exactly what a real student would have.
class DemoSeeder {
  DemoSeeder({
    required this.concepts,
    required this.courses,
    required this.relations,
    required this.reviews,
    required this.sources,
    required this.now,
  });

  final ConceptRepository concepts;
  final CourseRepository courses;
  final RelationRepository relations;
  final ReviewRepository reviews;
  final SourceRepository sources;
  final DateTime Function() now;

  /// Returns the id of the first demo course (to open its sky).
  Future<String> seed([List<DemoCourse> data = demoCourses]) async {
    final start = now();
    String? firstCourseId;

    for (final demo in data) {
      final course = await courses.create(demo.name);
      firstCourseId ??= course.id;
      final source = await sources.create(type: SourceType.manual, rawText: demo.sourceText);
      final idsByName = <String, String>{};

      for (final c in demo.concepts) {
        // If the student already has a concept with this name, link it instead
        // of creating a duplicate (one idea = one concept).
        final existing = await concepts.findByName(c.name);
        final id = existing?.id ?? c.id;
        if (existing == null) {
          await concepts.add(Concept(
            id: c.id,
            name: c.name,
            definition: c.definition,
            createdAt: start.subtract(c.createdAgo),
          ));
          await _replayHistory(c, start);
        }
        idsByName[c.name] = id;
        await courses.link(courseId: course.id, conceptId: id, importance: c.importance);
        await sources.addEvidence(conceptId: id, sourceId: source.id, excerpt: c.definition);
      }

      for (final (from, type, to) in demo.relations) {
        await relations.add(
          fromConceptId: idsByName[from]!,
          toConceptId: idsByName[to]!,
          type: type,
        );
      }
    }
    return firstCourseId!;
  }

  Future<void> _replayHistory(DemoConcept c, DateTime start) async {
    if (c.history.isEmpty) return;
    final info = (await reviews.getReviewInfos()).firstWhere((i) => i.concept.id == c.id);
    for (final (ago, grade) in c.history) {
      await reviews.recordGrade(
        reviewItemId: info.reviewItemId,
        grade: grade,
        at: start.subtract(ago),
      );
    }
  }
}
