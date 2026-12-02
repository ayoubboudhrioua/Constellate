import 'package:constellate/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// A fresh, empty SQLite database that lives only in memory, for one test.
AppDatabase newTestDatabase() {
  // Each test opens its own database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // closeStreamsSynchronously: stop a query stream as soon as its last listener
  // leaves, instead of one event-loop later on a Timer (widget tests fail when a
  // timer is still pending at the end).
  return AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
}

/// Deterministic ids for tests: id-0, id-1, ...
String Function() sequentialIds([String prefix = 'id']) {
  var next = 0;
  return () => '$prefix-${next++}';
}
