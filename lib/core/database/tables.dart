import 'package:drift/drift.dart';

import '../domain/edge_type.dart';
import '../domain/grade.dart';
import '../domain/source.dart';

// The 9 tables of the CLAUDE.md data model, plus `app_settings` and `gallery_items`.
//
// Drift turns each class into a SQLite table (class `CourseConcepts` → table
// `course_concepts`, getter `createdAt` → column `created_at`) and generates a
// row class (named with @DataClassName) used by the repositories.
//
// Foreign keys: only `course_concepts` and `evidence_links` cascade when a
// concept is deleted (CLAUDE.md). Every other reference is a plain foreign key,
// so SQLite refuses to delete a row that is still referenced: the repository must
// remove those rows explicitly, in the same transaction.
//
// Enums are stored as their name (e.g. 'prerequisiteOf'): never rename an enum value
// without a migration.

@DataClassName('CourseRow')
class Courses extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// « Mode examen » (schema 3): the exam's day, at local midnight; null = no exam.
  DateTimeColumn get examDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ConceptRow')
class Concepts extends Table {
  TextColumn get id => text()();

  /// As typed, e.g. « OSPF ».
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// Trimmed + lowercase name. UNIQUE: the database itself refuses a duplicate concept.
  TextColumn get normalizedName => text().unique()();
  TextColumn get definition => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CourseConceptRow')
@TableIndex(name: 'idx_course_concepts_concept', columns: {#conceptId})
class CourseConcepts extends Table {
  TextColumn get courseId =>
      text().references(Courses, #id, onDelete: KeyAction.cascade)();
  TextColumn get conceptId =>
      text().references(Concepts, #id, onDelete: KeyAction.cascade)();

  /// How central the concept is to this course, 0–1 (factor I of the priority).
  // The getter mentions itself inside check(): that is Drift's syntax for a CHECK
  // constraint, read by the code generator, never run as Dart.
  RealColumn get importance => real()
      .withDefault(const Constant(0.5))
      // ignore: recursive_getters
      .check(importance.isBetweenValues(0.0, 1.0))();

  @override
  Set<Column> get primaryKey => {courseId, conceptId};
}

@DataClassName('SourceRow')
class Sources extends Table {
  TextColumn get id => text()();
  TextColumn get type => textEnum<SourceType>()();
  TextColumn get localPath => text().nullable()();
  TextColumn get rawText => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EvidenceLinkRow')
@TableIndex(name: 'idx_evidence_links_concept', columns: {#conceptId})
@TableIndex(name: 'idx_evidence_links_source', columns: {#sourceId})
class EvidenceLinks extends Table {
  TextColumn get id => text()();
  TextColumn get conceptId =>
      text().references(Concepts, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourceId => text().references(Sources, #id)();
  TextColumn get excerpt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ConceptEdgeRow')
@TableIndex(name: 'idx_concept_edges_from', columns: {#fromConceptId})
@TableIndex(name: 'idx_concept_edges_to', columns: {#toConceptId})
class ConceptEdges extends Table {
  TextColumn get id => text()();
  // Two references to the same table: each gets a name for Drift's generated code.
  @ReferenceName('outgoingEdges')
  TextColumn get fromConceptId => text().references(Concepts, #id)();
  @ReferenceName('incomingEdges')
  TextColumn get toConceptId => text().references(Concepts, #id)();
  TextColumn get type => textEnum<EdgeType>()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  // The same relation can't be stored twice.
  @override
  List<Set<Column>> get uniqueKeys => [
        {fromConceptId, toConceptId, type},
      ];

  // A concept can't be related to itself.
  @override
  List<String> get customConstraints =>
      ['CHECK (from_concept_id <> to_concept_id)'];
}

@DataClassName('ReviewItemRow')
class ReviewItems extends Table {
  TextColumn get id => text()();

  /// One review card per concept in the MVP.
  TextColumn get conceptId => text().unique().references(Concepts, #id)();

  /// Front of the card (the concept name).
  TextColumn get prompt => text()();

  /// Back of the card (the definition).
  TextColumn get answer => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Append-only: a trigger (triggers.drift) makes every UPDATE fail.
@DataClassName('ReviewEventRow')
@TableIndex(name: 'idx_review_events_item', columns: {#reviewItemId, #reviewedAt})
class ReviewEvents extends Table {
  TextColumn get id => text()();
  TextColumn get reviewItemId => text().references(ReviewItems, #id)();
  TextColumn get grade => textEnum<Grade>()();
  DateTimeColumn get reviewedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ScheduleStateRow')
@TableIndex(name: 'idx_schedule_state_due', columns: {#dueAt})
class ScheduleStates extends Table {
  @override
  String get tableName => 'schedule_state';

  TextColumn get reviewItemId => text().references(ReviewItems, #id)();
  // ignore: recursive_getters
  IntColumn get box => integer().check(box.isBetweenValues(1, 5))();
  DateTimeColumn get dueAt => dateTime()();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  TextColumn get algoVersion => text()();

  /// « Revoir en priorité » (factor D of the priority). Cleared by the next review.
  BoolColumn get flagged => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {reviewItemId};
}

/// Small key/value store: onboarding done, reduce motion.
@DataClassName('SettingRow')
class AppSettingsEntries extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// « Photos de cours automatiques »: every gallery photo the watcher looked at,
/// so none is read twice. Added in schema version 2.
///
/// For a photo judged personal only the gallery id, the verdict and the reason
/// are kept: never a copy, never its text. `pending_json` (the suggested notions
/// and the text read) exists only while a course-looking photo waits in
/// « À vérifier ». Verdicts are stored by name (`GalleryVerdict` in
/// `features/gallery_watch/domain/gallery_item.dart`).
@DataClassName('GalleryItemRow')
class GalleryItems extends Table {
  /// The gallery's own id (MediaStore id on Android).
  TextColumn get assetId => text()();
  DateTimeColumn get seenAt => dateTime()();
  TextColumn get verdict => text()();
  BoolColumn get isScreenshot => boolean().withDefault(const Constant(false))();
  TextColumn get reason => text().withDefault(const Constant(''))();

  /// The course it was filed in, or suggested for.
  TextColumn get courseId => text().nullable().references(Courses, #id, onDelete: KeyAction.setNull)();

  /// The source the import created (« Retirer » deletes it).
  TextColumn get sourceId => text().nullable().references(Sources, #id, onDelete: KeyAction.setNull)();
  TextColumn get pendingJson => text().nullable()();

  /// JSON lists of concept ids, for « Retirer »: created by the import, and linked by it to the course.
  TextColumn get createdConceptIds => text().nullable()();
  TextColumn get linkedConceptIds => text().nullable()();

  @override
  Set<Column> get primaryKey => {assetId};
}
