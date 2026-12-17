/// A short report of each OCR step, so a failure on a phone can be told
/// apart from another: which step, which error, the image size and how many
/// lines were read and kept. **Never the text read, never a file path.**
///
/// The lines go to [ocrLogSink] (`debugPrint` in the app, so `adb logcat`
/// shows them); the error screens show the matching short code
/// (« Code : OCR-LECTURE ») for the student to report.
library;

import 'text_recognition.dart';

/// Where the capture went wrong, with the code shown on screen.
enum OcrCode {
  /// The camera could not be opened, or was refused.
  photo('OCR-PHOTO'),

  /// The file could not be kept, opened or decoded (a protected PDF, a broken image).
  file('OCR-FICHIER'),

  /// ML Kit failed while reading.
  reading('OCR-LECTURE'),

  /// ML Kit did not answer in time.
  timeout('OCR-DELAI'),

  /// The reading worked but found no text.
  empty('OCR-VIDE');

  const OcrCode(this.label);

  final String label;
}

/// The code for an error thrown while reading an image.
OcrCode codeForReadingError(Object error) => switch (error) {
      RecognitionTimeout() => OcrCode.timeout,
      ImageUnreadable() => OcrCode.file,
      _ => OcrCode.reading,
    };

/// The steps that are logged.
enum OcrStage { camera, keep, decode, read, spot }

/// Receives one line per event. The app sets it to `debugPrint` (main.dart);
/// it does nothing by default, so tests stay quiet.
void Function(String line) ocrLogSink = (_) {};

/// Logs one event, e.g.
/// `OCR read: ok · 2400×1800 · 12 lines read · 0 kept` or
/// `OCR read: PlatformException « TextRecognizerError » · 4000×3000`.
void logOcr(
  OcrStage stage, {
  Object? error,
  int? width,
  int? height,
  int? linesRead,
  int? linesKept,
  Duration? took,
}) {
  ocrLogSink(describeOcrEvent(
    stage,
    error: error,
    width: width,
    height: height,
    linesRead: linesRead,
    linesKept: linesKept,
    took: took,
  ));
}

/// The text of one log line (see [logOcr]); separate so it is unit-tested.
String describeOcrEvent(
  OcrStage stage, {
  Object? error,
  int? width,
  int? height,
  int? linesRead,
  int? linesKept,
  Duration? took,
}) {
  final parts = <String>[
    error == null ? 'ok' : '${error.runtimeType} « ${safeErrorMessage(error)} »',
    if (width != null && height != null) '$width×$height',
    if (linesRead != null) '$linesRead lines read',
    if (linesKept != null) '$linesKept kept',
    if (took != null) '${took.inMilliseconds} ms',
  ];
  return 'OCR ${stage.name}: ${parts.join(' · ')}';
}

/// The error's message without anything that looks like a file path or a
/// URI (an exception about a file often names it), cut at 160 characters.
String safeErrorMessage(Object error) {
  var text = error.toString().replaceAll(RegExp(r'\s+'), ' ');
  text = text.replaceAll(RegExp(r'''(file|content)://\S+'''), '<uri>');
  text = text.replaceAll(RegExp(r'''(?:[A-Za-z]:)?[\\/][^\s'",)]*[\\/][^\s'",)]*'''), '<path>');
  return text.length <= 160 ? text : '${text.substring(0, 160)}…';
}
