import 'package:flutter/material.dart';

import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';

/// What the student picked in « Nouvelle planète ».
enum CaptureChoice { camera, import, write }

/// « Nouvelle planète · D'où vient ton concept ? », opened by the yellow « + ».
/// Returns the choice, or null if the sheet was dismissed.
Future<CaptureChoice?> showCaptureSheet(BuildContext context) {
  return showModalBottomSheet<CaptureChoice>(
    context: context,
    // Above the floating tab bar, which would otherwise cover the sheet.
    useRootNavigator: true,
    showDragHandle: true,
    builder: (context) => const _CaptureSheet(),
  );
}

class _CaptureSheet extends StatelessWidget {
  const _CaptureSheet();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(children: [
                          const TextSpan(text: 'Nouvelle '),
                          TextSpan(text: 'planète', style: serifItalic(textTheme.displayMedium)),
                        ]),
                        style: textTheme.displayMedium,
                      ),
                      Text('D\'où vient ton concept ?', style: textTheme.bodySmall),
                    ],
                  ),
                ),
                HeaderButton(
                  icon: Icons.close,
                  tooltip: 'Fermer',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: Spacing.lg),
            const _Option(
              choice: CaptureChoice.camera,
              icon: Icons.photo_camera_outlined,
              title: 'Photographier',
              subtitle: 'Tableau, cahier, polycopié',
              highlighted: true,
            ),
            const _Option(
              choice: CaptureChoice.import,
              icon: Icons.image_outlined,
              title: 'Importer',
              subtitle: 'Images ou PDF : plusieurs à la fois, triés pour toi',
            ),
            const _Option(
              choice: CaptureChoice.write,
              icon: Icons.edit_outlined,
              title: 'Écrire',
              subtitle: 'Une note rapide au clavier',
            ),
            const SizedBox(height: Spacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 14, color: palette.textMuted),
                const SizedBox(width: Spacing.xs),
                Text('Lecture 100 % hors ligne, sur ton téléphone', style: textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.choice,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.highlighted = false,
  });

  final CaptureChoice choice;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.surfaceBorder),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: highlighted ? Brand.soleil : palette.surfaceStrong,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: highlighted ? Brand.navy : palette.text),
          ),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          trailing: Icon(Icons.chevron_right, color: palette.textMuted),
          onTap: () => Navigator.of(context).pop(choice),
        ),
      ),
    );
  }
}
