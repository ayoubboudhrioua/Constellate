import 'dart:io';
import 'dart:ui' as ui;

import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import '../domain/pdf_pages.dart';

/// Renders PDF pages with `pdfrx` (PDFium, on the phone, no network), then
/// saves each one as a PNG in the app's temporary folder for ML Kit.
class PdfrxPageRenderer implements PdfPageRenderer {
  const PdfrxPageRenderer();

  /// Page width in pixels: sharp enough for printed text, light on memory.
  static const int _width = 1600;

  @override
  Future<({List<String> imagePaths, int pageCount})> renderPages(
    String pdfPath, {
    int maxPages = maxPdfPages,
  }) async {
    await pdfrxFlutterInitialize();
    final document = await PdfDocument.openFile(pdfPath);
    try {
      final folder = await Directory(
        '${(await getTemporaryDirectory()).path}/pdf_pages_${DateTime.now().microsecondsSinceEpoch}',
      ).create(recursive: true);
      final paths = <String>[];
      for (final page in document.pages.take(maxPages)) {
        final height = (_width * page.height / page.width).round();
        // White background: PDF pages are often transparent, and OCR wants dark on light.
        final rendered = await page.render(
          width: _width,
          height: height,
          fullWidth: _width.toDouble(),
          fullHeight: height.toDouble(),
          backgroundColor: 0xFFFFFFFF,
        );
        if (rendered == null) continue;
        final image = await rendered.createImage();
        rendered.dispose();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        if (png == null) continue;
        final file = File('${folder.path}/page_${page.pageNumber}.png');
        await file.writeAsBytes(png.buffer.asUint8List(), flush: true);
        paths.add(file.path);
      }
      return (imagePaths: paths, pageCount: document.pages.length);
    } finally {
      await document.dispose();
    }
  }
}
