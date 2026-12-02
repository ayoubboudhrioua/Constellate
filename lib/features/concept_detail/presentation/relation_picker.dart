import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/edge_type_style.dart';

/// Step 1 of « Ajouter une relation »: how is « [conceptName] » related?
/// Each choice comes with its one-sentence explanation, so the student picks
/// the right type (e.g. « Ressemble à » is never a prerequisite).
Future<RelationDirection?> showRelationTypePicker(
  BuildContext context, {
  required String conceptName,
}) {
  return showModalBottomSheet<RelationDirection>(
    context: context,
    // Above the floating tab bar, which would otherwise cover the sheet.
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        // Only 8 choices: a plain scrolling Column builds them all at once.
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
                child: Text(
                  '« $conceptName »…',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              for (final choice in RelationDirection.choices)
                ListTile(
                  title: Text('${choice.phrase}…'),
                  subtitle: Text(choice.type.explanation),
                  trailing: Text(
                    choice.type.monoLabel,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  onTap: () => Navigator.of(context).pop(choice),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
