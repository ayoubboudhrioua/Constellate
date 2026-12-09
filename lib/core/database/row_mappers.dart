import '../domain/concept.dart';
import '../domain/concept_relation.dart';
import '../domain/course.dart';
import '../domain/source.dart';
import 'app_database.dart';

// Drift gives us row classes (ConceptRow, CourseRow...). The rest of the app
// only knows the domain classes (Concept, Course...), so repositories convert
// rows with these small extensions.

extension ConceptRowMapping on ConceptRow {
  Concept toDomain() =>
      Concept(id: id, name: name, definition: definition, createdAt: createdAt);
}

extension CourseRowMapping on CourseRow {
  Course toDomain() => Course(
        id: id,
        name: name,
        colorIndex: colorIndex,
        createdAt: createdAt,
        archived: archived,
        examDate: examDate,
      );
}

extension CourseConceptRowMapping on CourseConceptRow {
  CourseLink toDomain() =>
      CourseLink(courseId: courseId, conceptId: conceptId, importance: importance);
}

extension ConceptEdgeRowMapping on ConceptEdgeRow {
  ConceptRelation toDomain() => ConceptRelation(
        id: id,
        fromConceptId: fromConceptId,
        toConceptId: toConceptId,
        type: type,
        createdAt: createdAt,
      );
}

extension SourceRowMapping on SourceRow {
  Source toDomain() => Source(
        id: id,
        type: type,
        createdAt: createdAt,
        localPath: localPath,
        rawText: rawText,
      );
}
