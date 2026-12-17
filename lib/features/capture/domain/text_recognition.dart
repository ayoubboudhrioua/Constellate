/// Reads the text of a photo, line by line. The app uses ML Kit (on the phone,
/// offline, Latin script); tests use a fake.
abstract interface class TextRecognitionService {
  Future<List<String>> recognizeLines(String imagePath);
}

/// Who asked for a reading. The student waits on the OCR screen; the gallery
/// watcher does not, so its readings go after (see `RecognitionQueue`).
enum ReadingPriority { student, background }

/// One reading of one image: the lines, and how sure ML Kit was.
class TextReading {
  const TextReading(this.lines, {this.meanConfidence});

  final List<String> lines;

  /// The average of ML Kit's per-line confidence (0 to 1), or null when the
  /// recognizer gives none (a test fake). Printed text is read near 0.8–0.9.
  final double? meanConfidence;
}

/// A recognizer that also gives the reading's confidence and takes a
/// priority. The app's recognizer is one; a plain [TextRecognitionService]
/// (tests) is read through [readImage].
abstract interface class ScoredTextRecognition implements TextRecognitionService {
  Future<TextReading> read(String imagePath, {ReadingPriority priority = ReadingPriority.student});
}

/// Reads [imagePath] with [service], with its confidence when it has one.
Future<TextReading> readImage(TextRecognitionService service, String imagePath) async {
  if (service is ScoredTextRecognition) return service.read(imagePath);
  return TextReading(await service.recognizeLines(imagePath));
}

/// The reading took longer than allowed (the recognizer never answered).
class RecognitionTimeout implements Exception {
  const RecognitionTimeout(this.after);

  final Duration after;

  @override
  String toString() => 'RecognitionTimeout(${after.inSeconds} s)';
}

/// The image file could not be opened or decoded.
class ImageUnreadable implements Exception {
  const ImageUnreadable(this.reason);

  final String reason;

  @override
  String toString() => 'ImageUnreadable($reason)';
}

/// Keeps the original photo inside the app's own storage (it becomes a `source`).
abstract interface class PhotoStore {
  /// Copies the picked image into the app's storage and returns the new path.
  Future<String> keep(String pickedPath);

  /// Deletes every kept photo (« Supprimer toutes mes données »).
  Future<void> deleteAll();
}
