import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/source.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/annotation_line.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/edge_type_style.dart';
import '../../../core/ui/grade_style.dart';
import '../../../core/ui/pickers.dart';
import '../../../core/ui/plate_card.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/status_chip.dart';
import '../../../core/ui/status_message.dart';
import '../../library/presentation/concept_form_sheet.dart';
import '../../review/domain/review_event.dart';
import '../domain/relation_repository.dart';
import 'concept_detail_view_model.dart';
import 'relation_picker.dart';

/// « Fiche concept »: one concept with its definition, courses, sources,
/// relations and review history, and the button to review it now.
class ConceptDetailScreen extends StatelessWidget {
  const ConceptDetailScreen({super.key, required this.conceptId});

  final String conceptId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ConceptDetailViewModel(
        conceptId: conceptId,
        concepts: context.read(),
        courses: context.read(),
        relations: context.read(),
        sources: context.read(),
        reviews: context.read(),
        now: context.read<Clock>(),
      ),
      child: const _ConceptDetailView(),
    );
  }
}

final DateFormat _dayFormat = DateFormat('EEEE d MMMM', 'fr_FR');
final DateFormat _shortFormat = DateFormat('d MMM', 'fr_FR');

class _ConceptDetailView extends StatelessWidget {
  const _ConceptDetailView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ConceptDetailViewModel>();

    if (vm.error != null) {
      return const BlueprintScaffold(
        title: 'Fiche concept',
        body: StatusMessage.error(message: 'Impossible de charger ce concept.'),
      );
    }
    if (vm.notFound) {
      return const BlueprintScaffold(
        title: 'Fiche concept',
        body: StatusMessage(icon: Icons.public_off, message: 'Ce concept n\'existe plus.'),
      );
    }
    if (vm.isLoading) {
      return const BlueprintScaffold(
        title: 'Fiche concept',
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final concept = vm.concept;
    return BlueprintScaffold(
      title: 'Fiche concept',
      actions: [
        IconButton(
          tooltip: 'Modifier',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => showConceptForm(context, concept: concept),
        ),
        IconButton(
          tooltip: 'Supprimer',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _delete(context, vm),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.screen, Spacing.xxl),
        children: [
          _Header(vm: vm),
          const SizedBox(height: Spacing.xl),
          _DefinitionCard(vm: vm),
          const SizedBox(height: Spacing.lg),
          _CoursesCard(vm: vm),
          const SizedBox(height: Spacing.lg),
          _SourcesCard(vm: vm),
          const SizedBox(height: Spacing.lg),
          _RelationsCard(vm: vm),
          const SizedBox(height: Spacing.lg),
          _ReviewCard(vm: vm),
          const SizedBox(height: Spacing.xl),
          ClayButton(
            label: 'Réviser ce concept',
            icon: Icons.play_arrow_rounded,
            expand: true,
            onPressed: () => context.push(Routes.reviewConcept(concept.id)),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, ConceptDetailViewModel vm) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Supprimer « ${vm.concept.name} » ?',
      message: 'Sa fiche, son historique de révision et ses relations seront supprimés. '
          'Ses cours et ses sources restent.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final router = GoRouter.of(context);
    await vm.delete();
    router.pop();
  }
}

/// Big planet on the grid, with annotation lines pointing at it, then the name.
class _Header extends StatelessWidget {
  const _Header({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClayPlanet(
              params: vm.params,
              status: vm.status,
              size: 140,
              semanticLabel: 'Planète de « ${vm.concept.name} »',
            ),
            const SizedBox(width: Spacing.sm),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnnotationLine(label: 'Définition', length: 40),
                  SizedBox(height: Spacing.md),
                  AnnotationLine(label: 'Sources', length: 56),
                  SizedBox(height: Spacing.md),
                  AnnotationLine(label: 'Relations', length: 40),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Text(vm.concept.name, style: Theme.of(context).textTheme.displayMedium),
        const SizedBox(height: Spacing.sm),
        StatusChip(status: vm.status),
      ],
    );
  }
}

class _DefinitionCard extends StatelessWidget {
  const _DefinitionCard({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    final definition = vm.concept.definition;
    return PlateCard(
      caption: 'Fig. 1 — Définition',
      child: definition.isEmpty
          ? TextButton.icon(
              onPressed: () => showConceptForm(context, concept: vm.concept),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Ajouter une définition'),
            )
          : Text(definition, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}

class _CoursesCard extends StatelessWidget {
  const _CoursesCard({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    return PlateCard(
      caption: 'Fig. 2 — Cours',
      child: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          for (final course in vm.linkedCourses)
            InputChip(
              avatar: CourseStar(colorIndex: course.colorIndex, size: 18),
              label: Text(course.name),
              deleteButtonTooltipMessage: 'Retirer de « ${course.name} »',
              onDeleted: () => vm.unlinkCourse(course.id),
            ),
          if (vm.availableCourses.isNotEmpty)
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: const Text('Ajouter à un cours'),
              onPressed: () async {
                final course = await showCoursePicker(context, courses: vm.availableCourses);
                if (course != null) await vm.linkCourse(course.id);
              },
            ),
          if (vm.linkedCourses.isEmpty && vm.availableCourses.isEmpty)
            const Text('Dans aucun cours.'),
        ],
      ),
    );
  }
}

class _SourcesCard extends StatelessWidget {
  const _SourcesCard({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return PlateCard(
      caption: 'Fig. 3 — D\'où vient ce concept ?',
      child: vm.evidence.isEmpty
          ? Text(
              'Ajouté à la main le ${_shortFormat.format(vm.concept.createdAt)}.',
              style: textTheme.bodyMedium,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final evidence in vm.evidence)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Spacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SourceThumbnail(source: evidence.source),
                        const SizedBox(width: Spacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('« ${evidence.excerpt} »', style: textTheme.bodyMedium),
                              const SizedBox(height: Spacing.xs),
                              Text(
                                '${evidence.source.type == SourceType.photo ? 'PHOTO' : 'NOTE'}'
                                ' · ${_shortFormat.format(evidence.source.createdAt).toUpperCase()}',
                                style: textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _SourceThumbnail extends StatelessWidget {
  const _SourceThumbnail({required this.source});

  final Source source;

  @override
  Widget build(BuildContext context) {
    final path = source.localPath;
    const fallback = SizedBox.square(
      dimension: 40,
      child: Icon(Icons.notes, color: BlueprintColors.inkMuted),
    );
    if (source.type != SourceType.photo || path == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.file(
        File(path),
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        semanticLabel: 'Photo source',
        // The file may have been removed from the phone.
        errorBuilder: (_, _, _) => const SizedBox.square(
          dimension: 40,
          child: Icon(Icons.broken_image_outlined, color: BlueprintColors.inkMuted),
        ),
      ),
    );
  }
}

class _RelationsCard extends StatelessWidget {
  const _RelationsCard({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final groups = vm.relationGroups;
    return PlateCard(
      caption: 'Fig. 4 — Relations',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (groups.isEmpty) const Text('Aucune relation pour l\'instant.'),
          for (final group in groups) ...[
            Text(group.type.title.toUpperCase(), style: textTheme.labelMedium),
            for (final item in group.items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${item.direction.phrase} → ${item.other.name}'),
                onTap: () => context.push(Routes.concept(item.other.id)),
                trailing: IconButton(
                  tooltip: 'Retirer la relation avec « ${item.other.name} »',
                  icon: const Icon(Icons.link_off),
                  onPressed: () => vm.removeRelation(item.relation.id),
                ),
              ),
            const SizedBox(height: Spacing.sm),
          ],
          TextButton.icon(
            onPressed: vm.otherConcepts.isEmpty ? null : () => _addRelation(context),
            icon: const Icon(Icons.add_link),
            label: const Text('Ajouter une relation'),
          ),
        ],
      ),
    );
  }

  Future<void> _addRelation(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final direction = await showRelationTypePicker(context, conceptName: vm.concept.name);
    if (direction == null || !context.mounted) return;
    final other = await showConceptPicker(
      context,
      concepts: vm.otherConcepts,
      title: '« ${vm.concept.name} » ${direction.phrase.toLowerCase()}…',
    );
    if (other == null) return;
    final result = await vm.addRelation(direction, other.id);
    if (result == AddRelationResult.duplicate) {
      messenger.showSnackBar(const SnackBar(content: Text('Cette relation existe déjà.')));
    }
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final info = vm.info;
    return PlateCard(
      caption: 'Fig. 5 — Révision',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (vm.history.isEmpty)
            const Text('Jamais révisé.')
          else
            Wrap(
              spacing: Spacing.xs,
              runSpacing: Spacing.xs,
              children: [for (final event in vm.history) _HistoryDot(event: event)],
            ),
          if (info != null) ...[
            const SizedBox(height: Spacing.md),
            Text(
              'BOX ${info.schedule.box} · LAPSES ${info.schedule.lapses}',
              style: textTheme.labelMedium,
            ),
            const SizedBox(height: Spacing.xs),
            Text(
              info.isDueAt(vm.now)
                  ? 'À revoir maintenant'
                  : 'Prochaine révision : ${_dayFormat.format(info.schedule.dueAt)}',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: Spacing.xs),
            Text(vm.reason ?? '', style: textTheme.bodyMedium),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Revoir en priorité'),
            subtitle: const Text('Monte dans la liste d\'Aujourd\'hui jusqu\'à la prochaine révision.'),
            value: vm.flagged,
            onChanged: vm.setFlagged,
          ),
        ],
      ),
    );
  }
}

/// One past answer: a colored dot with its letter (A / H / G / E).
class _HistoryDot extends StatelessWidget {
  const _HistoryDot({required this.event});

  final ReviewEvent event;

  @override
  Widget build(BuildContext context) {
    final grade = event.grade;
    final date = _shortFormat.format(event.reviewedAt);
    return Tooltip(
      message: '${grade.label} · $date',
      child: Semantics(
        label: '${grade.label}, le $date',
        excludeSemantics: true,
        child: Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: grade.color, shape: BoxShape.circle),
          child: Text(
            grade.letter,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: BlueprintColors.plateDeep),
          ),
        ),
      ),
    );
  }
}
