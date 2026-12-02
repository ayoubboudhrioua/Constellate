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

/// Turns raw OCR lines into candidate concept names: trimmed, spaces
/// collapsed, without empty lines, lines too short to be a concept, lines made
/// only of digits or punctuation, and duplicates (case ignored).
List<String> cleanLines(List<String> raw) {
  final seen = <String>{};
  final result = <String>[];
  for (final line in raw) {
    final text = line.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.length < 2) continue;
    if (!RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(text)) continue; // no letter at all
    if (seen.add(text.toLowerCase())) result.add(text);
  }
  return result;
}
