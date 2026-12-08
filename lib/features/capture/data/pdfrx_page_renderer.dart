import 'dart:io';
import 'dart:ui' as ui;

import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import '../domain/pdf_pages.dart';

/// Renders PDF pages with `pdfrx` (PDFium, on the phone, no network), then
/// saves each one as a PNG in the app's temporary folder for ML Kit.
///
/// The PNGs are only for the reading: each PDF gets its own `pdf_pages_…`
/// folder, deleted once the OCR is done ([discardPages]), and any folder left
/// by a reading that was cut short is deleted at the next start ([deleteLeftovers]).
class PdfrxPageRenderer implements PdfPageRenderer {
  const PdfrxPageRenderer();

  /// Page width in pixels: sharp enough for printed text, light on memory.
  static const int _width = 1600;

  /// Start of the name of the folder that holds one PDF's page images.
  static const String folderPrefix = 'pdf_pages_';

  @override
  Future<({List<String> imagePaths, int pageCount})> renderPages(
    String pdfPath, {
    int maxPages = maxPdfPages,
  }) async {
    await pdfrxFlutterInitialize();
    final document = await PdfDocument.openFile(pdfPath);
    Directory? folder;
    try {
      folder = await Directory(
        '${(await getTemporaryDirectory()).path}/$folderPrefix${DateTime.now().microsecondsSinceEpoch}',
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
      if (paths.isEmpty) await _deletePagesFolder(folder); // nothing to read: nothing to keep
      return (imagePaths: paths, pageCount: document.pages.length);
    } catch (_) {
      if (folder != null) await _deletePagesFolder(folder); // no half-rendered pages left behind
      rethrow;
    } finally {
      await document.dispose();
    }
  }

  @override
  Future<void> discardPages(List<String> imagePaths) async {
    final folders = {for (final path in imagePaths) File(path).parent.path};
    for (final folder in folders) {
      await _deletePagesFolder(Directory(folder));
    }
  }

  /// Deletes every `pdf_pages_…` folder in [temporaryFolder]: pages of a reading
  /// that was cut short (app closed during the OCR). Called once at start.
  static Future<void> deleteLeftovers(Directory temporaryFolder) async {
    if (!await temporaryFolder.exists()) return;
    await for (final entity in temporaryFolder.list()) {
      if (entity is Directory) await _deletePagesFolder(entity);
    }
  }

  /// Deletes [folder] only if it is one of ours (`pdf_pages_…`), never anything else.
  static Future<void> _deletePagesFolder(Directory folder) async {
    final name = folder.path.split(RegExp(r'[/\\]')).lastWhere((part) => part.isNotEmpty, orElse: () => '');
    if (!name.startsWith(folderPrefix)) return;
    try {
      if (await folder.exists()) await folder.delete(recursive: true);
    } on FileSystemException {
      // Already gone, or the system cleared the cache: nothing left to do.
    }
  }
}
