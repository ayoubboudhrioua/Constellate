import 'dart:async';

import 'package:constellate/features/capture/domain/ocr_diagnostics.dart';
import 'package:constellate/features/capture/domain/reading_layout.dart';
import 'package:constellate/features/capture/domain/recognition_queue.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A recognizer whose readings the test finishes by hand, and which records
/// how many run at the same time.
class ControlledEngine implements RecognitionEngine {
  final pending = <String, Completer<TextReading>>{};
  final started = <String>[];
  int running = 0;
  int mostAtOnce = 0;
  int resets = 0;

  /// Paths whose next attempt fails (one entry = one failure).
  final failNext = <String>[];

  @override
  Future<TextReading> read(String imagePath) async {
    started.add(imagePath);
    running++;
    if (running > mostAtOnce) mostAtOnce = running;
    try {
      if (failNext.remove(imagePath)) throw PlatformException(code: 'TextRecognizerError');
      final done = pending[imagePath] = Completer<TextReading>();
      return await done.future;
    } finally {
      running--;
    }
  }

  void finish(String path, [List<String> lines = const ['OSPF']]) => pending.remove(path)!.complete(TextReading(lines));

  @override
  Future<void> reset() async => resets++;
}

void main() {
  group('diagnostics', () {
    test('one line per event: step, error type, size, counts; never the text or a path', () {
      final line = describeOcrEvent(
        OcrStage.read,
        error: PathNotFoundExceptionLike('/data/user/0/tn.supcom.constellate/cache/IMG_2041.jpg'),
        width: 4000,
        height: 3000,
        linesRead: 12,
        linesKept: 0,
      );
      expect(line, startsWith('OCR read: PathNotFoundExceptionLike'));
      expect(line, contains('4000×3000'));
      expect(line, contains('12 lines read'));
      expect(line, contains('0 kept'));
      expect(line, isNot(contains('IMG_2041')));
      expect(line, isNot(contains('/data/')));
    });

    test('URIs and Windows paths are hidden too; long messages are cut', () {
      expect(safeErrorMessage(StateError('cannot open content://media/external/images/1234')),
          'Bad state: cannot open <uri>');
      expect(safeErrorMessage(StateError(r'no C:\Users\me\photo.png here')), 'Bad state: no <path> here');
      expect(safeErrorMessage(StateError('x' * 400)).length, 161);
    });

    test('the log goes to the sink the app sets', () {
      final lines = <String>[];
      ocrLogSink = lines.add;
      addTearDown(() => ocrLogSink = (_) {});
      logOcr(OcrStage.spot, linesRead: 5, linesKept: 0);
      expect(lines, ['OCR spot: ok · 5 lines read · 0 kept']);
    });

    test('codes for the screens', () {
      expect(codeForReadingError(const RecognitionTimeout(Duration(seconds: 30))).label, 'OCR-DELAI');
      expect(codeForReadingError(const ImageUnreadable('png')).label, 'OCR-FICHIER');
      expect(codeForReadingError(PlatformException(code: 'TextRecognizerError')).label, 'OCR-LECTURE');
    });
  });

  group('reading order', () {
    // The page of the emulator test (5 lines, 1600 × 1100), turned by 0/90/180/270°.
    // Line i of the upright page has its centre at (800, 120 + 200 i).
    List<PlacedLine> turned(int degrees) {
      const lines = ['Réseaux IP', 'OSPF : protocole', 'Métrique : coût', 'Table de routage', 'Masque'];
      final placed = <PlacedLine>[];
      for (var i = 0; i < lines.length; i++) {
        final x = 800.0, y = 120.0 + 200 * i;
        final (cx, cy) = switch (degrees) {
          90 => (1100 - y, x), // turned clockwise: the first line ends up on the right
          180 => (1600 - x, 1100 - y),
          270 => (y, 1600 - x),
          _ => (x, y),
        };
        placed.add(PlacedLine(lines[i], centerX: cx, centerY: cy, angle: degrees > 180 ? degrees - 360.0 : degrees.toDouble()));
      }
      // ML Kit returns a page turned by 90° or 180° last line first.
      return degrees == 90 || degrees == 180 ? placed.reversed.toList() : placed;
    }

    test('a page turned by 0, 90, 180 or 270° is read top to bottom', () {
      for (final degrees in [0, 90, 180, 270]) {
        expect(inReadingOrder(turned(degrees)).first, 'Réseaux IP', reason: '$degrees°');
        expect(inReadingOrder(turned(degrees)).last, 'Masque', reason: '$degrees°');
      }
    });

    test('an upright page keeps ML Kit order (two columns are not mixed)', () {
      final lines = [
        const PlacedLine('gauche 1', centerX: 100, centerY: 100, angle: 1),
        const PlacedLine('gauche 2', centerX: 100, centerY: 200, angle: 0),
        const PlacedLine('droite 1', centerX: 600, centerY: 102, angle: -1),
      ];
      expect(inReadingOrder(lines), ['gauche 1', 'gauche 2', 'droite 1']);
    });

    test('the median angle treats -179° and 180° as the same tilt; no angle → none', () {
      PlacedLine at(double a) => PlacedLine('x', centerX: 0, centerY: 0, angle: a);
      expect(medianAngle([at(180), at(-179), at(180)]), closeTo(180, 1));
      expect(medianAngle([at(-90), at(-89), at(-90)]), -90);
      expect(medianAngle(const [PlacedLine('x', centerX: 0, centerY: 0)]), isNull);
    });

    test('mean confidence, or null when ML Kit gave none', () {
      expect(
        meanConfidence(const [
          PlacedLine('a', centerX: 0, centerY: 0, confidence: 0.8),
          PlacedLine('b', centerX: 0, centerY: 0, confidence: 0.6),
        ]),
        closeTo(0.7, 1e-9),
      );
      expect(meanConfidence(const [PlacedLine('a', centerX: 0, centerY: 0)]), isNull);
    });
  });

  group('reading size', () {
    test('a 50 MP photo is read at 2400 px on its long side, keeping its shape', () {
      expect(readingSize(8160, 6120), (width: 2400, height: 1800));
      expect(readingSize(3000, 4000), (width: 1800, height: 2400));
    });

    test('an image already small enough is read as it is', () {
      expect(readingSize(2400, 1800), isNull);
      expect(readingSize(1200, 900), isNull);
      expect(readingSize(0, 0), isNull);
    });
  });

  group('recognition queue', () {
    test('two readings never overlap', () async {
      final engine = ControlledEngine();
      final queue = RecognitionQueue(engine);
      final a = queue.read('a.jpg');
      final b = queue.read('b.jpg');
      await pumpEventQueue();
      expect(engine.started, ['a.jpg']);
      engine.finish('a.jpg');
      await pumpEventQueue();
      expect(engine.started, ['a.jpg', 'b.jpg']);
      engine.finish('b.jpg');
      await Future.wait([a, b]);
      expect(engine.mostAtOnce, 1);
    });

    test("the student's reading goes before the waiting background ones", () async {
      final engine = ControlledEngine();
      final queue = RecognitionQueue(engine);
      final first = queue.background.recognizeLines('gallery_1.jpg');
      final second = queue.background.recognizeLines('gallery_2.jpg');
      final mine = queue.read('camera.jpg');
      await pumpEventQueue();
      expect(queue.waiting, 2);
      engine.finish('gallery_1.jpg'); // already running: it ends first
      await pumpEventQueue();
      expect(engine.started, ['gallery_1.jpg', 'camera.jpg']);
      engine.finish('camera.jpg');
      await pumpEventQueue();
      engine.finish('gallery_2.jpg');
      await Future.wait([first, second, mine]);
      expect(engine.started, ['gallery_1.jpg', 'camera.jpg', 'gallery_2.jpg']);
    });

    test('one failure, then success: the recognizer is renewed and the reading tried again', () async {
      final engine = ControlledEngine()..failNext.add('a.jpg');
      final queue = RecognitionQueue(engine);
      final reading = queue.read('a.jpg');
      await pumpEventQueue();
      expect(engine.resets, 1);
      engine.finish('a.jpg', ['RIP']);
      expect((await reading).lines, ['RIP']);
      expect(engine.started, ['a.jpg', 'a.jpg']);
    });

    test('two failures: the error is reported, and the next reading still runs', () async {
      final engine = ControlledEngine()..failNext.addAll(['a.jpg', 'a.jpg']);
      final queue = RecognitionQueue(engine);
      await expectLater(queue.read('a.jpg'), throwsA(isA<PlatformException>()));
      final next = queue.read('b.jpg');
      await pumpEventQueue();
      engine.finish('b.jpg');
      expect((await next).lines, ['OSPF']);
    });

    test('a recognizer that never answers: timeout, retried once, then RecognitionTimeout', () async {
      final engine = ControlledEngine();
      // 50 ms here; 30 s in the app.
      final queue = RecognitionQueue(engine, timeout: const Duration(milliseconds: 50));
      final watch = Stopwatch()..start();
      await expectLater(queue.read('a.jpg'), throwsA(isA<RecognitionTimeout>()));
      expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(100)); // two attempts of 50 ms
      expect(engine.resets, 2); // after each attempt: the next reading starts with a new recognizer
      expect(engine.started, ['a.jpg', 'a.jpg']);
    });
  });
}

/// Stands in for dart:io's PathNotFoundException, whose message names the file.
class PathNotFoundExceptionLike implements Exception {
  PathNotFoundExceptionLike(this.path);

  final String path;

  @override
  String toString() => "PathNotFoundException: Cannot open file, path = '$path'";
}
