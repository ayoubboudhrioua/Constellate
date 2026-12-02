import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../library/presentation/concept_form_sheet.dart';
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
/// - « Photographier » / « Importer »: pick a picture, keep a copy in
///   the app, then open the OCR screen. The camera app is only opened when the
///   user asks for it (no permission is requested in advance).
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
  final router = GoRouter.of(context);
  try {
    final picked = await ImagePicker().pickImage(
      source: choice == CaptureChoice.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 2400, // enough for text, keeps files small
      imageQuality: 90,
    );
    if (picked == null) return; // the user changed their mind
    final kept = await photos.keep(picked.path);
    final input = CaptureInput.photo(kept);
    if (replace) {
      router.pushReplacement(Routes.captureOcr, extra: input);
    } else {
      await router.push(Routes.captureOcr, extra: input);
    }
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Impossible d\'ouvrir l\'appareil photo ou la galerie.')),
    );
  }
}
