import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:constellate/features/capture/data/mlkit_text_recognition_service.dart';
import 'package:constellate/features/capture/domain/reading_layout.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

// The OCR path on a real Android build, with the real ML Kit:
// a printed page turned by 0/90/180/270° is read in order, and a 50 MP image
// is read from a 2400 px copy that is deleted afterwards.
//
//   flutter test integration_test/ocr_reliability_test.dart -d <device>

const pageLines = [
  'Réseaux IP',
  'OSPF : protocole de routage à état de liens',
  "Métrique : coût d'une route",
  'Table de routage',
  'Masque de sous-réseau',
];

/// Draws [lines] on a white page (1600 × 1100 upright), turned clockwise by
/// [quarterTurns] × 90°, and saves it as a PNG of [scale] times that size.
Future<String> drawPage(
  String path, {
  List<String> lines = pageLines,
  int quarterTurns = 0,
  double scale = 1,
  String? fontFamily,
}) async {
  final w = 1600.0 * scale, h = 1100.0 * scale;
  final turned = quarterTurns.isOdd;
  final outW = turned ? h : w, outH = turned ? w : h;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawRect(ui.Rect.fromLTWH(0, 0, outW, outH), ui.Paint()..color = const ui.Color(0xFFFFFFFF))
    ..translate(outW / 2, outH / 2)
    ..rotate(quarterTurns * pi / 2)
    ..translate(-w / 2, -h / 2);
  var y = 80.0 * scale;
  for (final line in lines) {
    final paragraph = (ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 64 * scale, fontFamily: fontFamily))
          ..pushStyle(ui.TextStyle(color: const ui.Color(0xFF111111), fontFamily: fontFamily))
          ..addText(line))
        .build()
      ..layout(ui.ParagraphConstraints(width: w - 160 * scale));
    canvas.drawParagraph(paragraph, ui.Offset(80 * scale, y));
    y += paragraph.height + 60 * scale;
  }
  final image = await recorder.endRecording().toImage(outW.round(), outH.round());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  File(path).writeAsBytesSync(png!.buffer.asUint8List());
  return path;
}

String folded(String s) => s.toLowerCase().replaceAll(RegExp(r'\s+'), '');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a page turned by 0, 90, 180 or 270° is read whole and in order', (tester) async {
    final dir = await getTemporaryDirectory();
    final ocr = MlKitTextRecognitionService();
    for (final turns in [0, 1, 2, 3]) {
      final reading = await ocr.read(await drawPage('${dir.path}/page_$turns.png', quarterTurns: turns));
      final lines = reading.lines.map(folded).toList();
      expect(lines, hasLength(pageLines.length), reason: '${turns * 90}°: ${reading.lines}');
      expect(lines.first, contains('réseauxip'), reason: '${turns * 90}°: ${reading.lines}');
      expect(lines.last, contains('masque'), reason: '${turns * 90}°: ${reading.lines}');
      expect(reading.meanConfidence, greaterThan(0.6), reason: '${turns * 90}°');
    }
  });

  testWidgets('a 50 MP image is read from a 2400 px copy, deleted afterwards', (tester) async {
    final dir = await getTemporaryDirectory();
    final big = await drawPage('${dir.path}/big.png', scale: 5.1); // 8160 × 5610
    final prepared = await prepareForReading(big);
    expect((prepared.width, prepared.height), (2400, 1650));
    expect(prepared.temporary, isTrue);
    File(prepared.path).deleteSync();

    final watch = Stopwatch()..start();
    final lines = await MlKitTextRecognitionService().recognizeLines(big);
    // ignore: avoid_print
    print('50 MP read in ${watch.elapsedMilliseconds} ms');
    expect(lines.map(folded).join(' '), contains('tablederoutage'));
    final leftovers = dir.listSync().where((f) => f.path.contains('ocr_read_'));
    expect(leftovers, isEmpty);
  });

  testWidgets('script lettering: how sure ML Kit is (for the « Lecture peu sûre » threshold)', (tester) async {
    final dir = await getTemporaryDirectory();
    final ocr = MlKitTextRecognitionService();
    final printed = await ocr.read(await drawPage('${dir.path}/printed.png'));
    final cursive = await ocr.read(await drawPage('${dir.path}/cursive.png', fontFamily: 'cursive'));
    // ignore: avoid_print
    print('confidence printed ${printed.meanConfidence} · cursive ${cursive.meanConfidence} ${cursive.lines}');
    expect(printed.meanConfidence, greaterThan(unsureReading));
    expect(cursive.meanConfidence, lessThan(unsureReading)); // the screen would say « Lecture peu sûre »
  });

  testWidgets('readings asked at once run one after the other and all succeed', (tester) async {
    final dir = await getTemporaryDirectory();
    final ocr = MlKitTextRecognitionService();
    final path = await drawPage('${dir.path}/queue.png');
    final readings = await Future.wait([
      ocr.read(path),
      ocr.background.recognizeLines(path).then(TextReading.new),
      ocr.read(path),
    ]);
    for (final r in readings) {
      expect(r.lines.map(folded).join(' '), contains('tablederoutage'));
    }
  });
}
