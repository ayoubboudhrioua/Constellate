import 'dart:io';
import 'dart:ui' as ui;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/ocr_diagnostics.dart';
import '../domain/reading_layout.dart';
import '../domain/recognition_queue.dart';
import '../domain/text_recognition.dart';

/// Google ML Kit text recognition, Latin script, running on the phone with the
/// bundled model: no network, the photo never leaves the device.
///
/// One recognizer is kept for every reading (see [RecognitionQueue], which
/// also adds the timeout and the retry). A big image is read from a copy at
/// most [maxReadingSide] px wide; the original stays the concept's source.
// TODO(post-mvp): Arabic script once ML Kit supports it on-device.
class MlKitRecognitionEngine implements RecognitionEngine {
  TextRecognizer? _recognizer;

  TextRecognizer get _current => _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);

  @override
  Future<TextReading> read(String imagePath) async {
    final watch = Stopwatch()..start();
    final prepared = await prepareForReading(imagePath);
    try {
      final RecognizedText result;
      try {
        result = await _current.processImage(InputImage.fromFilePath(prepared.path));
      } catch (error) {
        logOcr(OcrStage.read, error: error, width: prepared.width, height: prepared.height, took: watch.elapsed);
        rethrow;
      }
      final placed = [
        for (final block in result.blocks)
          for (final line in block.lines)
            PlacedLine(
              line.text,
              centerX: line.boundingBox.center.dx,
              centerY: line.boundingBox.center.dy,
              angle: line.angle,
              confidence: line.confidence,
            ),
      ];
      logOcr(OcrStage.read,
          width: prepared.width, height: prepared.height, linesRead: placed.length, took: watch.elapsed);
      return TextReading(inReadingOrder(placed), meanConfidence: meanConfidence(placed));
    } finally {
      if (prepared.temporary) await _deleteQuietly(prepared.path);
    }
  }

  @override
  Future<void> reset() async {
    final old = _recognizer;
    _recognizer = null;
    await old?.close(); // frees the native recognizer
  }
}

/// The app's recognizer: ML Kit behind the [RecognitionQueue] (one reading at
/// a time, the student first, 30 s timeout, one retry with a new recognizer).
class MlKitTextRecognitionService extends RecognitionQueue {
  MlKitTextRecognitionService() : super(MlKitRecognitionEngine());
}

/// The image to give ML Kit: the file itself when it is small enough (or when
/// its size cannot be known), else a PNG copy at [readingSize] in the
/// temporary folder ([temporary]: delete it after the reading).
Future<({String path, int? width, int? height, bool temporary})> prepareForReading(String imagePath) async {
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  try {
    buffer = await ui.ImmutableBuffer.fromFilePath(imagePath);
    descriptor = await ui.ImageDescriptor.encoded(buffer);
  } catch (error) {
    // Flutter cannot decode it (rare; ML Kit may still manage): read the original.
    logOcr(OcrStage.decode, error: error);
    descriptor?.dispose();
    buffer?.dispose();
    return (path: imagePath, width: null, height: null, temporary: false);
  }
  final width = descriptor.width, height = descriptor.height;
  final target = readingSize(width, height);
  if (target == null) {
    descriptor.dispose();
    buffer.dispose();
    return (path: imagePath, width: width, height: height, temporary: false);
  }
  try {
    final codec = await descriptor.instantiateCodec(targetWidth: target.width, targetHeight: target.height);
    final frame = await codec.getNextFrame();
    final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    final w = frame.image.width, h = frame.image.height;
    frame.image.dispose();
    codec.dispose();
    if (png == null) throw const ImageUnreadable('png');
    final folder = await getTemporaryDirectory();
    final copy = File('${folder.path}${Platform.pathSeparator}ocr_read_${DateTime.now().microsecondsSinceEpoch}.png');
    await copy.writeAsBytes(png.buffer.asUint8List(), flush: true);
    logOcr(OcrStage.decode, width: w, height: h);
    return (path: copy.path, width: w, height: h, temporary: true);
  } catch (error) {
    logOcr(OcrStage.decode, error: error, width: width, height: height);
    return (path: imagePath, width: width, height: height, temporary: false);
  } finally {
    descriptor.dispose();
    buffer.dispose();
  }
}

/// Copies left by a reading that was cut short (the app was closed): deleted at start.
Future<void> deleteReadingLeftovers(Directory temporaryFolder) async {
  if (!temporaryFolder.existsSync()) return;
  await for (final entity in temporaryFolder.list()) {
    final name = entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
    if (entity is File && name.startsWith('ocr_read_') && name.endsWith('.png')) await _deleteQuietly(entity.path);
  }
}

Future<void> _deleteQuietly(String path) async {
  try {
    await File(path).delete();
  } catch (_) {
    // Already gone.
  }
}
