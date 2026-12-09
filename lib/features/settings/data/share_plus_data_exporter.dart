import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/data_export.dart';

/// Writes the export to the app's temporary folder, then opens the Android
/// share sheet: the student chooses where it goes (Drive, e-mail, Files...).
/// Nothing is sent anywhere without that choice.
///
/// The export holds all the study data, so its copies don't stay around:
/// earlier exports are deleted before a new one is written, and once at app
/// start ([deleteOldExports]). Not right after `share()`: on Android it returns
/// while the chosen app (Gmail, Drive…) may still be reading the file, and
/// deleting it then would break the very share the student asked for.
class SharePlusDataExporter implements DataExporter, TextFileExporter {
  @override
  Future<void> shareJson({required String fileName, required String json}) =>
      shareText(fileName: fileName, text: json, mimeType: 'application/json');

  /// Also the CSV (`text/csv`) and Markdown (`text/markdown`) exports, in UTF-8
  /// (the CSV's byte-order mark is already at the start of [text]).
  @override
  Future<void> shareText({required String fileName, required String text, required String mimeType}) async {
    final folder = await getTemporaryDirectory();
    await deleteOldExports(folder);
    final file = File('${folder.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(text);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: mimeType)],
      subject: 'Mes données Constellate',
    ));
  }

  /// Deletes every export (`constellate-export-*.json`, `constellate-concepts-*.csv`,
  /// `constellate-<date>.md`) in [temporaryFolder], and in its `share_plus`
  /// folder, where share_plus puts the copy it hands to the other app.
  static Future<void> deleteOldExports(Directory temporaryFolder) async {
    final exportName = RegExp(r'^constellate-(export-.*\.json|concepts-.*\.csv|\d{4}-\d{2}-\d{2}\.md)$');
    for (final folder in [
      temporaryFolder,
      Directory('${temporaryFolder.path}${Platform.pathSeparator}share_plus'),
    ]) {
      if (!await folder.exists()) continue;
      await for (final entity in folder.list()) {
        final name = entity.path.split(RegExp(r'[/\\]')).last;
        if (entity is File && exportName.hasMatch(name)) {
          try {
            await entity.delete();
          } on FileSystemException {
            // Already gone: nothing to do.
          }
        }
      }
    }
  }
}
