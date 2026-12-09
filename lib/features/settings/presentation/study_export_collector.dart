import '../../../core/ui/concept_status_style.dart';
import '../../../core/ui/edge_type_style.dart';
import '../../capture/domain/source_repository.dart';
import '../../concept_detail/domain/relation_repository.dart';
import '../../library/domain/course_repository.dart';
import '../../review/domain/review_repository.dart';
import '../domain/study_export.dart';

/// What the CSV and Markdown exports show.
typedef StudyExport = ({List<ExportCourse> courses, List<ExportConcept> concepts});

/// Gathers every concept in words, as the app shows it: the status label of
/// the Liste (« Fragile »…), the relation phrases of the Fiche (« Nécessite
/// Table de routage »), and one entry per source (kind and date, never a path).
Future<StudyExport> collectStudyExport({
  required ReviewRepository reviews,
  required CourseRepository courses,
  required RelationRepository relations,
  required SourceRepository sources,
  required DateTime now,
}) async {
  final infos = await reviews.getReviewInfos();
  final allCourses = await courses.getCourses(includeArchived: true);
  final allRelations = await relations.getAll();
  final courseNames = {for (final c in allCourses) c.id: c.name};
  final conceptNames = {for (final i in infos) i.concept.id: i.concept.name};

  final concepts = <ExportConcept>[];
  for (final info in infos) {
    final id = info.concept.id;
    final words = <String>[
      for (final r in allRelations)
        if (r.fromConceptId == id && conceptNames.containsKey(r.toConceptId))
          '${RelationDirection(r.type, outgoing: true).phrase} ${conceptNames[r.toConceptId]}'
        else if (r.toConceptId == id && conceptNames.containsKey(r.fromConceptId))
          '${RelationDirection(r.type, outgoing: false).phrase} ${conceptNames[r.fromConceptId]}',
    ]..sort();
    // One source can back several excerpts: count it once.
    final seen = <String>{};
    final exportSources = [
      for (final e in await sources.getEvidence(id))
        if (seen.add(e.source.id)) ExportSource(e.source.type, e.source.createdAt),
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final inCourses = [for (final c in info.courseIds) if (courseNames.containsKey(c)) c];
    concepts.add(ExportConcept(
      name: info.concept.name,
      definition: info.concept.definition,
      courseIds: inCourses,
      courseNames: [for (final c in inCourses) courseNames[c]!],
      status: info.statusAt(now).label,
      box: info.schedule.box,
      nextReview: info.schedule.dueAt,
      relations: words,
      sources: exportSources,
    ));
  }
  concepts.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return (
    courses: [for (final c in allCourses) ExportCourse(c.id, c.name, archived: c.archived)],
    concepts: concepts,
  );
}
