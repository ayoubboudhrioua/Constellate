import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/edge_type.dart';
import '../domain/grade.dart';
import '../domain/source.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The app's SQLite database (via Drift). One file on the phone: `constellate.sqlite`.
///
/// `app_database.g.dart` is generated: after changing a table, run
/// `dart run build_runner build`.
@DriftDatabase(
  tables: [
    Courses,
    Concepts,
    CourseConcepts,
    Sources,
    EvidenceLinks,
    ConceptEdges,
    ReviewItems,
    ReviewEvents,
    ScheduleStates,
    AppSettingsEntries,
  ],
  include: {'triggers.drift'},
)
class AppDatabase extends _$AppDatabase {
  /// [executor] lets tests use an in-memory database: `AppDatabase(NativeDatabase.memory())`.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openOnDevice());

  static QueryExecutor _openOnDevice() => driftDatabase(name: 'constellate');

  /// Migration policy: every change to a table bumps this number and adds a step
  /// to `onUpgrade`; `drift_dev make-migrations` saves each version's schema in
  /// `drift_schemas/` and the migration tests check every upgrade path.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(), // tables, indexes and the trigger
        onUpgrade: (m, from, to) async {
          // No upgrade yet: version 1 is the first MVP build.
        },
        beforeOpen: (details) async {
          // SQLite ignores foreign keys unless asked, on every connection.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
