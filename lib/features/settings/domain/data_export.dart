import 'dart:convert';

/// Sends a JSON export somewhere the student chooses (Android share sheet in the
/// app, a fake in tests).
abstract interface class DataExporter {
  Future<void> shareJson({required String fileName, required String json});
}

/// « constellate-export-2026-12-02.json »
String exportFileName(DateTime now) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'constellate-export-${now.year}-${two(now.month)}-${two(now.day)}.json';
}

/// The export file: a small header (what, when, which version) and every table.
/// Readable JSON (indented), dates as ISO-8601 text.
String buildExportJson(
  Map<String, Object?> tables, {
  required DateTime exportedAt,
  required String appVersion,
  required int schemaVersion,
}) {
  return const JsonEncoder.withIndent('  ').convert({
    'app': 'Constellate',
    'appVersion': appVersion,
    'schemaVersion': schemaVersion,
    'exportedAt': exportedAt.toIso8601String(),
    'data': tables,
  });
}
