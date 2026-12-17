import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/source.dart';
import '../../../core/router/routes.dart';
import '../../library/presentation/concept_form_sheet.dart';
import '../domain/camera.dart';
import '../domain/ocr_diagnostics.dart';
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
  final camera = context.read<CameraCapture>();
  final router = GoRouter.of(context);
  void tell(String message, OcrCode code) =>
      messenger.showSnackBar(SnackBar(content: Text('$message (Code : ${code.label})')));
  try {
    final CaptureInput input;
    if (choice == CaptureChoice.camera) {
      final String? picked;
      try {
        picked = await camera.takePhoto();
      } on CameraRefused {
        tell('L\'appareil photo est refusé à Constellate : autorise-le dans les réglages d\'Android.', OcrCode.photo);
        return;
      } catch (error) {
        logOcr(OcrStage.camera, error: error);
        tell('Impossible d\'ouvrir l\'appareil photo.', OcrCode.photo);
        return;
      }
      if (picked == null) return; // the user changed their mind
      input = CaptureInput.photo(await photos.keep(picked));
    } else {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        // HEIC/HEIF: what many phones' cameras save (« Partager » accepted them already).
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'],
      );
      final paths = [for (final file in picked) if (file.path != null) file.path!];
      if (paths.isEmpty) return;
      if (paths.length > 1) {
        // Personal photos are not copied: only the chosen files are kept.
        await router.push(Routes.captureBatch, extra: paths);
        await forgetPickedCopies();
        return;
      }
      try {
        input = await keepForReading(paths.single, photos: photos, pdfs: pdfs);
      } finally {
        await forgetPickedCopies(); // the app has its own copy now; the picker's goes
      }
    }
    if (replace) {
      router.pushReplacement(Routes.captureOcr, extra: input);
    } else {
      await router.push(Routes.captureOcr, extra: input);
    }
  } catch (error) {
    // Keeping the photo or the file, or rendering a PDF, failed.
    logOcr(OcrStage.keep, error: error);
    tell(
      choice == CaptureChoice.camera
          ? 'Impossible de garder la photo sur le téléphone.'
          : 'Impossible d\'ouvrir ce fichier (PDF protégé ou abîmé ?).',
      OcrCode.file,
    );
  }
}

/// Copies [path] into the app (it becomes the concepts' source) and prepares
/// what the OCR screen reads: the photo itself, or a PDF's rendered pages.
Future<CaptureInput> keepForReading(String path, {required PhotoStore photos, required PdfPageRenderer pdfs}) async {
  final kept = await photos.keep(path);
  if (!isPdfPath(kept)) return CaptureInput.photo(kept);
  final pages = await pdfs.renderPages(kept);
  if (pages.imagePaths.isEmpty) throw StateError('no page');
  return CaptureInput(
    imagePaths: pages.imagePaths,
    sourcePath: kept,
    sourceType: SourceType.pdf,
    pageCount: pages.pageCount,
  );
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
