import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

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
    final extension = pickedPath.contains('.') ? pickedPath.substring(pickedPath.lastIndexOf('.')) : '.jpg';
    final target = '${folder.path}${Platform.pathSeparator}${const Uuid().v4()}$extension';
    await File(pickedPath).copy(target);
    return target;
  }

  @override
  Future<void> deleteAll() async {
    final folder = await _folder();
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
}
