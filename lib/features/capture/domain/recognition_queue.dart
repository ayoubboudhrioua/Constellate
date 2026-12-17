/// One text recognizer for the whole app, used one reading at a time.
///
/// Why: the OCR screen, « Import intelligent » and the gallery watcher all
/// read images, and the watcher scans when the app comes back to the front,
/// which is exactly when the camera returns a photo. Two readings at once, or
/// a recognizer created and closed for every image, are avoidable risks; a
/// recognizer that never answers would leave « Lecture en cours… » forever.
///
/// Rules, each unit-tested:
/// - readings run one after the other, never two at once;
/// - the student's readings go before the waiting background ones;
/// - a reading longer than [timeout] fails with [RecognitionTimeout];
/// - after a failure the engine is reset (a new recognizer) and the reading is
///   tried once more; a second failure is reported.
library;

import 'dart:async';

import 'text_recognition.dart';

/// What actually reads an image (ML Kit in the app, a fake in tests).
abstract interface class RecognitionEngine {
  Future<TextReading> read(String imagePath);

  /// Drops the current recognizer; the next [read] starts a fresh one.
  Future<void> reset();
}

class RecognitionQueue implements ScoredTextRecognition {
  RecognitionQueue(this._engine, {this.timeout = const Duration(seconds: 30)});

  final RecognitionEngine _engine;

  /// The longest a single attempt may take.
  final Duration timeout;

  final List<_Job> _waiting = [];
  bool _running = false;

  /// The same queue, for the gallery watcher: its readings wait for the student's.
  late final TextRecognitionService background = _BackgroundView(this);

  /// How many readings wait (the running one excluded).
  int get waiting => _waiting.length;

  @override
  Future<List<String>> recognizeLines(String imagePath) async => (await read(imagePath)).lines;

  @override
  Future<TextReading> read(String imagePath, {ReadingPriority priority = ReadingPriority.student}) {
    final job = _Job(imagePath, priority);
    if (priority == ReadingPriority.student) {
      // After the other student readings, before every background one.
      final firstBackground = _waiting.indexWhere((j) => j.priority == ReadingPriority.background);
      _waiting.insert(firstBackground == -1 ? _waiting.length : firstBackground, job);
    } else {
      _waiting.add(job);
    }
    unawaited(_drain());
    return job.done.future;
  }

  Future<void> _drain() async {
    if (_running) return;
    _running = true;
    try {
      while (_waiting.isNotEmpty) {
        final job = _waiting.removeAt(0);
        try {
          job.done.complete(await _readWithRetry(job.path));
        } catch (error, stack) {
          job.done.completeError(error, stack);
        }
      }
    } finally {
      _running = false;
    }
  }

  Future<TextReading> _readWithRetry(String path) async {
    try {
      return await _attempt(path);
    } catch (_) {
      await _resetQuietly();
      try {
        return await _attempt(path);
      } catch (_) {
        await _resetQuietly(); // the next reading starts clean
        rethrow;
      }
    }
  }

  Future<TextReading> _attempt(String path) =>
      _engine.read(path).timeout(timeout, onTimeout: () => throw RecognitionTimeout(timeout));

  Future<void> _resetQuietly() async {
    try {
      await _engine.reset().timeout(const Duration(seconds: 5));
    } catch (_) {
      // A recognizer that cannot even close: the next attempt makes a new one anyway.
    }
  }
}

class _Job {
  _Job(this.path, this.priority);

  final String path;
  final ReadingPriority priority;
  final Completer<TextReading> done = Completer<TextReading>();
}

class _BackgroundView implements TextRecognitionService {
  _BackgroundView(this._queue);

  final RecognitionQueue _queue;

  @override
  Future<List<String>> recognizeLines(String imagePath) async =>
      (await _queue.read(imagePath, priority: ReadingPriority.background)).lines;
}
