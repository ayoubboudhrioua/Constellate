import 'package:constellate/core/database/app_database.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

// Migration tests. drift_schemas/constellate/ holds the schema of every released
// version (only v1 so far). `dart run drift_dev make-migrations` refreshes it and,
// from version 2 on, generates one upgrade test per version step.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('a fresh install creates exactly the saved v1 schema', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    // Opens the database (runs onCreate) and compares every table, index and
    // trigger with drift_schemas/constellate/drift_schema_v1.json.
    await verifier.migrateAndValidate(db, 1);
    await db.close();
  });
}
