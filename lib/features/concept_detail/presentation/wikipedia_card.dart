import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept.dart';
import '../../../core/domain/course.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/surface_card.dart';
import '../../library/domain/concept_editor.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../../wikipedia/domain/encyclopedia.dart';
import 'wikipedia_panel_view_model.dart';

/// « Wikipédia » on the Planète page: a summary of the concept, « Utiliser
/// comme définition », and « Notions voisines » (related articles that are not
/// concepts yet) to add in one tap. Uses the internet only when asked.
class WikipediaCard extends StatelessWidget {
  const WikipediaCard({super.key, required this.concept, this.course});

  final Concept concept;

  /// Where a neighbour goes when added (the concept's first course).
  final Course? course;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => WikipediaPanelViewModel(
        encyclopedia: context.read<Encyclopedia>(),
        editor: ConceptEditor(
          context.read<ConceptRepository>(),
          context.read<CourseRepository>(),
          now: context.read<Clock>(),
        ),
        concepts: context.read<ConceptRepository>(),
      ),
      child: _WikipediaPanel(concept: concept, course: course),
    );
  }
}

class _WikipediaPanel extends StatelessWidget {
  const _WikipediaPanel({required this.concept, this.course});

  final Concept concept;
  final Course? course;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WikipediaPanelViewModel>();
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall;

    Widget searchButton(String label) => Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => vm.search(concept),
            icon: const Icon(Icons.travel_explore, size: 18),
            label: Text(label),
          ),
        );

    final Widget child = switch (vm.state) {
      WikiState.idle => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Un résumé de l\'encyclopédie, et les notions voisines à découvrir.', style: textTheme.bodyMedium),
            const SizedBox(height: Spacing.xs),
            // Honest: this is the one thing that leaves the phone.
            Text('Le nom du concept est envoyé à Wikipédia ; rien d\'autre.', style: muted),
            const SizedBox(height: Spacing.md),
            searchButton('Chercher sur Wikipédia'),
          ],
        ),
      WikiState.loading => const Padding(
          padding: EdgeInsets.all(Spacing.md),
          child: Center(child: CircularProgressIndicator()),
        ),
      WikiState.offline => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wikipédia n\'est pas joignable : vérifie ta connexion. Le reste de l\'app marche hors ligne.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: Spacing.md),
            searchButton('Réessayer'),
          ],
        ),
      WikiState.busy => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wikipédia est très sollicité en ce moment : réessaie dans une minute.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: Spacing.md),
            searchButton('Réessayer'),
          ],
        ),
      WikiState.nothingFound => Text(
          'Wikipédia n\'a pas d\'article pour « ${concept.name} ».',
          style: textTheme.bodyMedium,
        ),
      WikiState.found => _Found(vm: vm, concept: concept, course: course),
    };

    return SurfaceCard(caption: 'Wikipédia', child: child);
  }
}

class _Found extends StatelessWidget {
  const _Found({required this.vm, required this.concept, this.course});

  final WikipediaPanelViewModel vm;
  final Concept concept;
  final Course? course;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final summary = vm.summary!;
    final definition = summary.shortDefinition();
    final alreadyUsed = concept.definition.trim() == definition;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(summary.title, style: serifItalic(textTheme.titleLarge)),
        if (summary.description.isNotEmpty) Text(summary.description, style: textTheme.labelSmall),
        const SizedBox(height: Spacing.sm),
        Text(definition, style: textTheme.bodyMedium),
        const SizedBox(height: Spacing.xs),
        Text(summary.credit, style: textTheme.labelSmall),
        const SizedBox(height: Spacing.md),
        if (!alreadyUsed)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _useAsDefinition(context),
              icon: const Icon(Icons.notes, size: 18),
              label: Text(concept.definition.isEmpty ? 'Utiliser comme définition' : 'Remplacer ma définition'),
            ),
          )
        else
          Row(
            children: [
              const Icon(Icons.check_circle_outline, size: 18),
              const SizedBox(width: Spacing.xs),
              Text('C\'est ta définition.', style: textTheme.bodySmall),
            ],
          ),
        if (vm.neighbours.isNotEmpty) ...[
          const SizedBox(height: Spacing.lg),
          Text('Notions voisines', style: textTheme.labelMedium),
          const SizedBox(height: Spacing.xs),
          Text(
            course == null
                ? 'Touche + pour en faire une planète, × si ce n\'est pas pour toi.'
                : 'Touche + pour l\'ajouter à « ${course!.name} », × si ce n\'est pas pour toi.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final title in vm.neighbours)
                InputChip(
                  avatar: vm.busyNeighbour == title
                      ? const SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(Icons.add, size: 16, color: context.palette.text, semanticLabel: 'Ajouter'),
                  label: Text(title),
                  onPressed: vm.busyNeighbour == null ? () => _add(context, title) : null,
                  deleteButtonTooltipMessage: 'Pas pour moi : « $title »',
                  onDeleted: () => vm.dismiss(title),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _useAsDefinition(BuildContext context) async {
    if (concept.definition.isNotEmpty) {
      final ok = await showConfirmDialog(
        context,
        title: 'Remplacer ta définition ?',
        message: 'Ta définition actuelle sera remplacée par le résumé de Wikipédia.',
        confirmLabel: 'Remplacer',
      );
      if (!ok) return;
    }
    await vm.useAsDefinition(concept);
  }

  Future<void> _add(BuildContext context, String title) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await vm.addNeighbour(title, courseId: course?.id);
    final where = course == null ? 'ta galaxie' : '« ${course!.name} »';
    messenger.showSnackBar(SnackBar(
      content: Text(switch (result) {
        null => 'Wikipédia n\'est pas joignable : réessaie plus tard.',
        Saved() => '« $title » ajouté à $where.',
        DuplicateName(:final existing) => '« ${existing.name} » existe déjà${course == null ? '' : ' : ajouté à $where'}.',
        InvalidName(:final message) => message,
      }),
    ));
  }
}
