import '../../capture/domain/course_suggestion.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';

/// What the app knows of each active course (its name and its concepts'
/// names), for `suggestCourse`. The same vocabulary « Import intelligent » builds.
Future<List<CourseVocabulary>> loadCourseVocabulary(CourseRepository courses, ConceptRepository concepts) async {
  final active = await courses.getCourses(includeArchived: false);
  final names = {for (final c in await concepts.getAll()) c.id: c.name};
  final links = await courses.getLinks();
  return [
    for (final course in active)
      CourseVocabulary(
        id: course.id,
        name: course.name,
        conceptNames: [
          for (final link in links)
            if (link.courseId == course.id && names[link.conceptId] != null) names[link.conceptId]!,
        ],
      ),
  ];
}
