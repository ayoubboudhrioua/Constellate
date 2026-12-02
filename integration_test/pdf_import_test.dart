import 'dart:convert';
import 'dart:io';

import 'package:constellate/features/capture/data/mlkit_text_recognition_service.dart';
import 'package:constellate/features/capture/data/pdfrx_page_renderer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

// The whole PDF path on a real Android build: a PDF written here is rendered
// by PDFium (pdfrx), then read by ML Kit, all on the phone.
//
//   flutter test integration_test/pdf_import_test.dart -d <device>

/// A valid one-page PDF per page text, with big Helvetica text (xref offsets computed).
List<int> tinyPdf(List<String> pageTexts) {
  final objects = <String>[];
  final pageIds = [for (var i = 0; i < pageTexts.length; i++) 4 + 2 * i];
  objects.add('<< /Type /Catalog /Pages 2 0 R >>');
  objects.add('<< /Type /Pages /Kids [${pageIds.map((id) => '$id 0 R').join(' ')}] /Count ${pageTexts.length} >>');
  objects.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>');
  for (final (i, text) in pageTexts.indexed) {
    final content = 'BT /F1 72 Tf 60 400 Td ($text) Tj ET';
    objects.add('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
        '/Resources << /Font << /F1 3 0 R >> >> /Contents ${pageIds[i] + 1} 0 R >>');
    objects.add('<< /Length ${content.length} >>\nstream\n$content\nendstream');
  }
  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (final (i, body) in objects.indexed) {
    offsets.add(latin1.encode(out.toString()).length);
    out.write('${i + 1} 0 obj\n$body\nendobj\n');
  }
  final xref = latin1.encode(out.toString()).length;
  out.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    out.write('${o.toString().padLeft(10, '0')} 00000 n \n');
  }
  out.write('trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
  return latin1.encode(out.toString());
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a PDF page is rendered, then its text is read', (tester) async {
    final dir = await getTemporaryDirectory();
    final pdf = File('${dir.path}/cours.pdf')..writeAsBytesSync(tinyPdf(['OSPF', 'RIP', 'BGP']));

    final pages = await const PdfrxPageRenderer().renderPages(pdf.path, maxPages: 2);
    expect(pages.pageCount, 3);
    expect(pages.imagePaths, hasLength(2)); // only the first 2 asked
    expect(File(pages.imagePaths.first).lengthSync(), greaterThan(1000));

    final ocr = MlKitTextRecognitionService();
    expect(await ocr.recognizeLines(pages.imagePaths[0]), contains('OSPF'));
    expect(await ocr.recognizeLines(pages.imagePaths[1]), contains('RIP'));
  });
}
