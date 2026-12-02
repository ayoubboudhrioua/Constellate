import '../settings/app_settings.dart';
import 'app_database.dart';

/// Saves the app settings in the `app_settings` key/value table.
class DriftSettingsStore implements SettingsStore {
  DriftSettingsStore(this._db);

  final AppDatabase _db;

  @override
  Future<Map<String, String>> readAll() async {
    final rows = await _db.select(_db.appSettingsEntries).get();
    return {for (final row in rows) row.key: row.value};
  }

  @override
  Future<void> write(String key, String value) => _db
      .into(_db.appSettingsEntries)
      .insertOnConflictUpdate(AppSettingsEntriesCompanion.insert(key: key, value: value));
}
