/// Turns a PDF into page images that the OCR can read, on the phone.
abstract interface class PdfPageRenderer {
  /// Renders the first [maxPages] pages of [pdfPath] as PNG files.
  ///
  /// Returns their paths and how many pages the PDF has, so the screen can say
  /// honestly when only the first pages were read. Throws if the PDF cannot be
  /// opened (damaged, or protected by a password).
  Future<({List<String> imagePaths, int pageCount})> renderPages(String pdfPath, {int maxPages});

  /// Deletes page images made by [renderPages], once the OCR has read them.
  /// The PDF itself (the concept's source) is kept. Paths it did not make are left alone.
  Future<void> discardPages(List<String> imagePaths);
}

/// How many pages of a PDF are read: enough for a course handout, and the
/// reading stays a matter of seconds.
const int maxPdfPages = 5;

/// True for a file name that looks like a PDF (« Cours 3.PDF »).
bool isPdfPath(String path) => path.toLowerCase().endsWith('.pdf');
