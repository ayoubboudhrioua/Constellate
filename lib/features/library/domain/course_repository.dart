import '../../../core/domain/course.dart';

/// Courses and the links between courses and concepts (`courses` + `course_concepts`).
abstract interface class CourseRepository {
  /// Courses sorted by creation date; archived ones only if [includeArchived].
  Stream<List<Course>> watchCourses({bool includeArchived = true});

  Future<List<Course>> getCourses({bool includeArchived = true});

  Future<Course?> getById(String id);

  /// Creates a course with the next clay color. The name is trimmed and must not be empty.
  Future<Course> create(String name);

  Future<void> rename(String id, String name);

  /// Archived courses disappear from the Sky and the course pickers, but keep their links.
  Future<void> setArchived(String id, bool archived);

  /// « Préparer un examen »: saves the exam's day (the time is dropped), or
  /// removes it with null.
  Future<void> setExamDate(String id, DateTime? day);

  /// Deletes the course and its links. The concepts stay in the library.
  Future<void> delete(String id);

  /// Every course ↔ concept link, re-emitted after every change.
  Stream<List<CourseLink>> watchLinks();

  Future<List<CourseLink>> getLinks();

  /// Links a concept to a course (or updates the importance if already linked).
  Future<void> link({
    required String courseId,
    required String conceptId,
    double importance = CourseLink.defaultImportance,
  });

  Future<void> unlink({required String courseId, required String conceptId});
}
