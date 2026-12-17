import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../domain/file_kind.dart';
import '../domain/text_recognition.dart';

/// Keeps photos in the app's private documents folder (`.../photos/`), which is
/// deleted with the app and never shared with the gallery.
class AppPhotoStore implements PhotoStore {
  Future<Directory> _folder() async {
    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory('${documents.path}${Platform.pathSeparator}photos');
    if (!folder.existsSync()) await folder.create(recursive: true);
    return folder;
  }

  @override
  Future<String> keep(String pickedPath) async {
    final folder = await _folder();
    final extension = keptExtension(pickedPath, await _firstBytes(pickedPath));
    final target = '${folder.path}${Platform.pathSeparator}${const Uuid().v4()}$extension';
    await File(pickedPath).copy(target);
    return target;
  }

  /// The first 16 bytes, to tell the type of a file named without extension.
  Future<List<int>> _firstBytes(String path) async {
    final bytes = <int>[];
    await for (final chunk in File(path).openRead(0, 16)) {
      bytes.addAll(chunk);
    }
    return bytes;
  }

  @override
  Future<void> deleteAll() async {
    final folder = await _folder();
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
}
