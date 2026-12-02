import 'package:constellate/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// A fresh, empty SQLite database that lives only in memory, for one test.
AppDatabase newTestDatabase() {
  // Each test opens its own database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Deterministic ids for tests: id-0, id-1, ...
String Function() sequentialIds([String prefix = 'id']) {
  var next = 0;
  return () => '$prefix-${next++}';
}
