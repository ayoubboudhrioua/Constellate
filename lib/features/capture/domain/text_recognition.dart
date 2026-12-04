/// Reads the text of a photo, line by line. The app uses ML Kit (on the phone,
/// offline, Latin script); tests use a fake.
abstract interface class TextRecognitionService {
  Future<List<String>> recognizeLines(String imagePath);
}

/// Keeps the original photo inside the app's own storage (it becomes a `source`).
abstract interface class PhotoStore {
  /// Copies the picked image into the app's storage and returns the new path.
  Future<String> keep(String pickedPath);

  /// Deletes every kept photo (« Supprimer toutes mes données »).
  Future<void> deleteAll();
}
