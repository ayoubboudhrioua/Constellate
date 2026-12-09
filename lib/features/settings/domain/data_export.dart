import 'dart:convert';

/// Sends a JSON export somewhere the student chooses (Android share sheet in the
/// app, a fake in tests).
abstract interface class DataExporter {
  Future<void> shareJson({required String fileName, required String json});
}

/// Sends a text export (CSV, Markdown) the same way as the JSON one: a
/// temporary file and the share sheet. A separate interface so the JSON
/// export's fakes stay as they are.
abstract interface class TextFileExporter {
  Future<void> shareText({required String fileName, required String text, required String mimeType});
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
