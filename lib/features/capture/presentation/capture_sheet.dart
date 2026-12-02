import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// What the user picked in the Capture sheet.
enum CaptureChoice { write, camera, gallery }

/// The sheet opened by the centre « + » of the bottom bar.
/// Returns the user's choice, or null if the sheet was dismissed.
Future<CaptureChoice?> showCaptureSheet(BuildContext context) {
  return showModalBottomSheet<CaptureChoice>(
    context: context,
    showDragHandle: true,
    builder: (context) => const _CaptureSheet(),
  );
}

class _CaptureSheet extends StatelessWidget {
  const _CaptureSheet();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CAPTURE', style: textTheme.labelMedium),
            const SizedBox(height: Spacing.sm),
            for (final (choice, icon, label) in const [
              (CaptureChoice.write, Icons.edit_outlined, 'Écrire un concept'),
              (CaptureChoice.camera, Icons.photo_camera_outlined, 'Photo du tableau'),
              (CaptureChoice.gallery, Icons.photo_library_outlined, 'Depuis la galerie'),
            ])
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                onTap: () => Navigator.of(context).pop(choice),
              ),
          ],
        ),
      ),
    );
  }
}
