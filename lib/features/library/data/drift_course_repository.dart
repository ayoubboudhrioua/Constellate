import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/row_mappers.dart';
import '../../../core/domain/course.dart';
import '../../../core/domain/planet_params.dart';
import '../domain/course_repository.dart';

class DriftCourseRepository implements CourseRepository {
  DriftCourseRepository(this._db, {DateTime Function()? now, String Function()? newId})
      : _now = now ?? DateTime.now,
        _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final DateTime Function() _now;
  final String Function() _newId;

  SimpleSelectStatement<$CoursesTable, CourseRow> _courses(bool includeArchived) {
    final query = _db.select(_db.courses)..orderBy([(c) => OrderingTerm.asc(c.createdAt), (c) => OrderingTerm.asc(c.name)]);
    if (!includeArchived) query.where((c) => c.archived.equals(false));
    return query;
  }

  @override
  Stream<List<Course>> watchCourses({bool includeArchived = true}) => _courses(includeArchived)
      .watch()
      .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<List<Course>> getCourses({bool includeArchived = true}) async =>
      [for (final row in await _courses(includeArchived).get()) row.toDomain()];

  @override
  Future<Course?> getById(String id) async =>
      (await (_db.select(_db.courses)..where((c) => c.id.equals(id))).getSingleOrNull())
          ?.toDomain();

  @override
  Future<Course> create(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name', 'must not be empty');
    final count = (await _db.select(_db.courses).get()).length;
    final course = Course(
      id: _newId(),
      name: trimmed,
      // Each new course takes the next clay color, in turn.
      colorIndex: count % PlanetParams.colorCount,
      createdAt: _now(),
    );
    await _db.into(_db.courses).insert(CoursesCompanion.insert(
          id: course.id,
          name: course.name,
          colorIndex: Value(course.colorIndex),
          createdAt: course.createdAt,
        ));
    return course;
  }

  @override
  Future<void> rename(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name', 'must not be empty');
    await (_db.update(_db.courses)..where((c) => c.id.equals(id)))
        .write(CoursesCompanion(name: Value(trimmed)));
  }

  @override
  Future<void> setArchived(String id, bool archived) =>
      (_db.update(_db.courses)..where((c) => c.id.equals(id)))
          .write(CoursesCompanion(archived: Value(archived)));

  @override
  Future<void> setExamDate(String id, DateTime? day) =>
      (_db.update(_db.courses)..where((c) => c.id.equals(id))).write(CoursesCompanion(
        examDate: Value(day == null ? null : DateTime(day.year, day.month, day.day)),
      ));

  /// course_concepts rows go with it (ON DELETE CASCADE); concepts stay.
  @override
  Future<void> delete(String id) => (_db.delete(_db.courses)..where((c) => c.id.equals(id))).go();

  @override
  Stream<List<CourseLink>> watchLinks() => _db
      .select(_db.courseConcepts)
      .watch()
      .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<List<CourseLink>> getLinks() async =>
      [for (final row in await _db.select(_db.courseConcepts).get()) row.toDomain()];

  @override
  Future<void> link({
    required String courseId,
    required String conceptId,
    double importance = CourseLink.defaultImportance,
  }) =>
      _db.into(_db.courseConcepts).insertOnConflictUpdate(CourseConceptsCompanion.insert(
            courseId: courseId,
            conceptId: conceptId,
            importance: Value(importance),
          ));

  @override
  Future<void> unlink({required String courseId, required String conceptId}) =>
      (_db.delete(_db.courseConcepts)
            ..where((l) => l.courseId.equals(courseId) & l.conceptId.equals(conceptId)))
          .go();
}
