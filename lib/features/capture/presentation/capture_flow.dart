import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/source.dart';
import '../../../core/router/routes.dart';
import '../../library/presentation/concept_form_sheet.dart';
import '../domain/pdf_pages.dart';
import '../domain/text_recognition.dart';
import 'capture_sheet.dart';
import 'ocr_screen.dart';

/// Photos are read with ML Kit, which only exists on phones.
bool get photoCaptureSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// What the centre « + » does once the user picked an option.
///
/// - « Écrire »: the concept form.
/// - « Photographier »: the phone's camera app, then the OCR screen.
/// - « Importer »: one or several images or PDFs from the phone's files. One
///   file goes to the OCR screen (a PDF's first pages are rendered first);
///   several go to « Import intelligent », which sorts them.
///
/// The picked file is kept in the app (it is the concept's source). No
/// permission is requested in advance: Android's pickers need none.
Future<void> startCapture(BuildContext context, CaptureChoice choice, {bool replace = false}) async {
  if (choice == CaptureChoice.write) {
    await showConceptForm(context);
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  if (!photoCaptureSupported) {
    messenger.showSnackBar(
      const SnackBar(content: Text('La lecture de photo n\'est disponible que sur téléphone.')),
    );
    return;
  }
  final photos = context.read<PhotoStore>();
  final pdfs = context.read<PdfPageRenderer>();
  final router = GoRouter.of(context);
  try {
    final CaptureInput input;
    if (choice == CaptureChoice.camera) {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 2400, // enough for text, keeps files small
        imageQuality: 90,
      );
      if (picked == null) return; // the user changed their mind
      input = CaptureInput.photo(await photos.keep(picked.path));
    } else {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
      );
      final paths = [for (final file in picked) if (file.path != null) file.path!];
      if (paths.isEmpty) return;
      if (paths.length > 1) {
        // Personal photos are not copied: only the chosen files are kept.
        await router.push(Routes.captureBatch, extra: paths);
        await forgetPickedCopies();
        return;
      }
      final String kept;
      try {
        kept = await photos.keep(paths.single);
      } finally {
        await forgetPickedCopies(); // the app has its own copy now; the picker's goes
      }
      if (isPdfPath(kept)) {
        final pages = await pdfs.renderPages(kept);
        if (pages.imagePaths.isEmpty) throw StateError('no page');
        input = CaptureInput(
          imagePaths: pages.imagePaths,
          sourcePath: kept,
          sourceType: SourceType.pdf,
          pageCount: pages.pageCount,
        );
      } else {
        input = CaptureInput.photo(kept);
      }
    }
    if (replace) {
      router.pushReplacement(Routes.captureOcr, extra: input);
    } else {
      await router.push(Routes.captureOcr, extra: input);
    }
  } catch (_) {
    messenger.showSnackBar(SnackBar(
      content: Text(choice == CaptureChoice.camera
          ? 'Impossible d\'ouvrir l\'appareil photo.'
          : 'Impossible d\'ouvrir ce fichier (PDF protégé ou abîmé ?).'),
    ));
  }
}

/// The file picker copies the picked files into the app's cache; once sorted,
/// those copies (personal photos included) are deleted.
Future<void> forgetPickedCopies() async {
  try {
    await FilePicker.clearTemporaryFiles();
  } catch (_) {
    // Nothing to clean on this platform.
  }
}
