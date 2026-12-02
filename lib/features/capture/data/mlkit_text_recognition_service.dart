import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../domain/text_recognition.dart';

/// Google ML Kit text recognition, Latin script, running on the phone with the
/// bundled model: no network, the photo never leaves the device.
// TODO(post-mvp): Arabic script once ML Kit supports it on-device.
class MlKitTextRecognitionService implements TextRecognitionService {
  @override
  Future<List<String>> recognizeLines(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(InputImage.fromFilePath(imagePath));
      return [
        for (final block in result.blocks)
          for (final line in block.lines) line.text,
      ];
    } finally {
      await recognizer.close(); // frees the native recognizer
    }
  }
}
