import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/domain/source.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/pickers.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/status_chip.dart';
import '../../../core/ui/status_message.dart';
import '../../../core/ui/surface_card.dart';
import '../../library/presentation/concept_form_sheet.dart';
import '../domain/relation_repository.dart';
import 'concept_detail_view_model.dart';
import 'relation_picker.dart';
import 'review_timeline.dart';
import 'wikipedia_card.dart';

/// « Planète »: one concept — its planet, when it was last reviewed and where
/// it comes from, its history, the concepts it is linked to, its definition and
/// courses, and « Réviser · 2 min ».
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

enum _Action { edit, delete }

class _ConceptDetailView extends StatelessWidget {
  const _ConceptDetailView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ConceptDetailViewModel>();

    if (vm.error != null) {
      return const AppScaffold(body: StatusMessage.error(message: 'Impossible de charger ce concept.'));
    }
    if (vm.notFound) {
      return const AppScaffold(
        body: StatusMessage(icon: Icons.public_off, message: 'Ce concept n\'existe plus.'),
      );
    }
    if (vm.isLoading) return const AppScaffold(body: Center(child: CircularProgressIndicator()));

    final concept = vm.concept;
    final firstCourse = vm.linkedCourses.isEmpty ? null : vm.linkedCourses.first;
    return AppScaffold(
      actions: [
        if (firstCourse != null)
          // « ● Réseaux »: back to the course's star.
          ActionChip(
            avatar: const CourseStar(size: 16),
            label: Text(firstCourse.name),
            onPressed: () => context.push(Routes.course(firstCourse.id)),
          ),
        PopupMenuButton<_Action>(
          tooltip: 'Actions du concept',
          icon: Icon(Icons.more_horiz, color: context.palette.text),
          onSelected: (action) => switch (action) {
            _Action.edit => showConceptForm(context, concept: concept),
            _Action.delete => _delete(context, vm),
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: _Action.edit, child: Text('Modifier')),
            PopupMenuItem(value: _Action.delete, child: Text('Supprimer')),
          ],
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.lg),
        children: [
          _Header(vm: vm),
          const SizedBox(height: Spacing.xl),
          _HistoryCard(vm: vm),
          const SizedBox(height: Spacing.lg),
          _LinkedTo(vm: vm),
          const SizedBox(height: Spacing.lg),
          _DefinitionCard(vm: vm),
          const SizedBox(height: Spacing.lg),
          WikipediaCard(key: ValueKey(concept.id), concept: concept, course: firstCourse),
          const SizedBox(height: Spacing.lg),
          _SourcesCard(vm: vm),
          const SizedBox(height: Spacing.lg),
          _CoursesCard(vm: vm),
          const SizedBox(height: Spacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Revoir en priorité'),
            subtitle: const Text('Monte dans la liste d\'Aujourd\'hui jusqu\'à la prochaine révision.'),
            value: vm.flagged,
            onChanged: vm.setFlagged,
          ),
        ],
      ),
      bottom: ClayButton(
        label: 'Réviser · 2 min',
        expand: true,
        onPressed: () => context.push(Routes.reviewConcept(concept.id)),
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

/// Big planet, the name, « Revue il y a 10 jours · source : photo du 14 oct. », the status.
class _Header extends StatelessWidget {
  const _Header({required this.vm});

  final ConceptDetailViewModel vm;

  String get _lastSeen {
    final last = vm.info?.schedule.lastReviewedAt;
    final parts = <String>[
      if (last == null)
        'Jamais révisé'
      else
        switch (vm.now.difference(last).inDays) {
          0 => 'Revu aujourd\'hui',
          1 => 'Revu hier',
          final d => 'Revu il y a $d jours',
        },
    ];
    final evidence = vm.evidence;
    if (evidence.isNotEmpty) {
      final source = evidence.first.source;
      final kind = source.type == SourceType.photo ? 'photo' : 'note';
      parts.add('source : $kind du ${_shortFormat.format(source.createdAt)}');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(Spacing.sm),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: palette.orbit),
          ),
          child: ClayPlanet(
            params: vm.params,
            status: vm.status,
            size: 120,
            semanticLabel: 'Planète de « ${vm.concept.name} »',
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Semantics(
          header: true,
          child: Text(vm.concept.name, textAlign: TextAlign.center, style: textTheme.displayLarge),
        ),
        const SizedBox(height: Spacing.xs),
        Text(_lastSeen, textAlign: TextAlign.center, style: textTheme.bodySmall),
        const SizedBox(height: Spacing.sm),
        StatusChip(status: vm.status),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final info = vm.info;
    final next = info?.schedule.dueAt;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Historique', style: textTheme.titleLarge),
              const Spacer(),
              if (info != null)
                Text(
                  info.isDueAt(vm.now) ? 'À revoir maintenant' : 'Prochaine : ${_dayFormat.format(next!)}',
                  style: textTheme.labelSmall,
                ),
            ],
          ),
          ReviewTimeline(events: vm.history, now: vm.now, nextDue: next),
          if (vm.reason != null) Text(vm.reason!, style: textTheme.bodySmall),
          if (info != null)
            Text(
              'Boîte ${info.schedule.box} sur 5 · ${info.schedule.lapses} oubli${info.schedule.lapses >= 2 ? 's' : ''}',
              style: textTheme.labelSmall,
            ),
        ],
      ),
    );
  }
}

/// « Liée à »: chips of the related concepts, and « Relier » to add one.
class _LinkedTo extends StatelessWidget {
  const _LinkedTo({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Liée à', style: textTheme.labelMedium),
        const SizedBox(height: Spacing.sm),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            for (final group in vm.relationGroups)
              for (final item in group.items)
                InputChip(
                  avatar: ClayPlanet(params: PlanetParams.fromId(item.other.id), size: 18),
                  label: Text('${item.direction.phrase.toLowerCase()} ${item.other.name}'),
                  onPressed: () => context.push(Routes.concept(item.other.id)),
                  deleteButtonTooltipMessage: 'Retirer la relation avec « ${item.other.name} »',
                  onDeleted: () => vm.removeRelation(item.relation.id),
                ),
            ActionChip(
              avatar: const Icon(Icons.add_link, size: 16),
              label: const Text('Relier'),
              onPressed: vm.otherConcepts.isEmpty ? null : () => _addRelation(context),
            ),
          ],
        ),
      ],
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

class _DefinitionCard extends StatelessWidget {
  const _DefinitionCard({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    final definition = vm.concept.definition;
    return SurfaceCard(
      caption: 'Définition',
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

class _SourcesCard extends StatelessWidget {
  const _SourcesCard({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SurfaceCard(
      caption: 'D\'où vient ce concept ?',
      child: vm.evidence.isEmpty
          ? Text('Ajouté à la main le ${_shortFormat.format(vm.concept.createdAt)}.', style: textTheme.bodyMedium)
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
                              Text(
                                '${switch (evidence.source.type) {
                                  SourceType.photo => 'Photo',
                                  SourceType.pdf => 'PDF',
                                  SourceType.manual => 'Note',
                                }} du ${_shortFormat.format(evidence.source.createdAt)}',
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
    final muted = context.palette.textMuted;
    final path = source.localPath;
    final fallback = SizedBox.square(dimension: 40, child: Icon(Icons.notes, color: muted));
    if (source.type == SourceType.manual || path == null) return fallback;
    if (source.type == SourceType.pdf) {
      return Semantics(
        label: 'PDF source',
        child: SizedBox.square(dimension: 40, child: Icon(Icons.picture_as_pdf_outlined, color: muted)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        File(path),
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        semanticLabel: 'Image source',
        // The file may have been removed from the phone.
        errorBuilder: (_, _, _) =>
            SizedBox.square(dimension: 40, child: Icon(Icons.broken_image_outlined, color: muted)),
      ),
    );
  }
}

class _CoursesCard extends StatelessWidget {
  const _CoursesCard({required this.vm});

  final ConceptDetailViewModel vm;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      caption: 'Autour des étoiles',
      child: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          for (final course in vm.linkedCourses)
            InputChip(
              avatar: const CourseStar(size: 16),
              label: Text(course.name),
              deleteButtonTooltipMessage: 'Retirer de « ${course.name} »',
              onDeleted: () => vm.unlinkCourse(course.id),
            ),
          if (vm.availableCourses.isNotEmpty)
            ActionChip(
              avatar: const Icon(Icons.add, size: 16),
              label: const Text('Ajouter à un cours'),
              onPressed: () async {
                final course = await showCoursePicker(context, courses: vm.availableCourses);
                if (course != null) await vm.linkCourse(course.id);
              },
            ),
          if (vm.linkedCourses.isEmpty && vm.availableCourses.isEmpty) const Text('Dans aucun cours.'),
        ],
      ),
    );
  }
}
