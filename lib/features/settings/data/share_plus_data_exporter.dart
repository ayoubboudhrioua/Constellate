import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/data_export.dart';

/// Writes the export to the app's temporary folder, then opens the Android
/// share sheet: the student chooses where it goes (Drive, e-mail, Files...).
/// Nothing is sent anywhere without that choice.
class SharePlusDataExporter implements DataExporter {
  @override
  Future<void> shareJson({required String fileName, required String json}) async {
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(json);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'application/json')],
      subject: 'Mes données Constellate',
    ));
  }
}
