import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept.dart';
import '../../../core/domain/course.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/pickers.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/status_chip.dart';
import '../../../core/ui/status_message.dart';
import 'concept_form_sheet.dart';
import 'library_view_model.dart';

/// « Bibliothèque »: every course and every concept, as lists (the accessible
/// counterpart of the Sky). Search, create, edit, archive, delete, merge.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LibraryViewModel(
        concepts: context.read(),
        courses: context.read(),
        reviews: context.read(),
        now: context.read<Clock>(),
      ),
      child: const _LibraryView(),
    );
  }
}

class _LibraryView extends StatelessWidget {
  const _LibraryView();

  @override
  Widget build(BuildContext context) {
    // watch = rebuild every time the ViewModel calls notifyListeners().
    final vm = context.watch<LibraryViewModel>();
    final onCourses = vm.segment == LibrarySegment.courses;

    return AppScaffold(
      caption: 'Tous tes cours, tous tes concepts',
      title: 'Bibliothèque',
      floatingActionButton: ClayButton(
        label: onCourses ? 'Nouveau cours' : 'Nouveau concept',
        icon: Icons.add,
        onPressed: () => onCourses ? _createCourse(context) : showConceptForm(context),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.screen, 0),
            child: TextField(
              onChanged: vm.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Rechercher',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Spacing.screen),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<LibrarySegment>(
                segments: const [
                  ButtonSegment(
                    value: LibrarySegment.courses,
                    label: Text('Cours'),
                    icon: Icon(Icons.star_outline),
                  ),
                  ButtonSegment(
                    value: LibrarySegment.concepts,
                    label: Text('Concepts'),
                    icon: Icon(Icons.public),
                  ),
                ],
                selected: {vm.segment},
                onSelectionChanged: (selection) => vm.setSegment(selection.single),
              ),
            ),
          ),
          Expanded(child: _content(context, vm)),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, LibraryViewModel vm) {
    if (vm.error != null) {
      return StatusMessage.error(
        message: 'Impossible de charger la bibliothèque.',
        onAction: vm.retry,
      );
    }
    if (vm.isLoading) return const Center(child: CircularProgressIndicator());

    if (vm.segment == LibrarySegment.courses) {
      if (!vm.hasCourses) {
        return const StatusMessage(
          icon: Icons.star_outline,
          message: 'Aucun cours pour l\'instant.\nCrée ton premier cours avec « Nouveau cours ».',
        );
      }
      final rows = vm.courseRows;
      if (rows.isEmpty) return _NoMatch(query: vm.query);
      return _list(context, [for (final row in rows) _CourseTile(row: row)]);
    }

    if (!vm.hasConcepts) {
      return const StatusMessage(
        icon: Icons.public,
        message: 'Aucun concept pour l\'instant.\nAjoute-en un avec « Nouveau concept » ou le « + ».',
      );
    }
    final rows = vm.conceptRows;
    if (rows.isEmpty) return _NoMatch(query: vm.query);
    return _list(context, [for (final row in rows) _ConceptTile(row: row)]);
  }

  /// Bottom padding leaves room for the floating button.
  // Bottom padding: the tab bar (and the phone's navigation bar), then room
  // for the « Nouveau … » button.
  Widget _list(BuildContext context, List<Widget> tiles) => ListView.separated(
        padding: EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, MediaQuery.paddingOf(context).bottom + 88),
        itemCount: tiles.length,
        separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
        itemBuilder: (_, index) => tiles[index],
      );

  Future<void> _createCourse(BuildContext context) async {
    final vm = context.read<LibraryViewModel>();
    final name = await showTextPrompt(
      context,
      title: 'Nouveau cours',
      label: 'Nom du cours',
      confirmLabel: 'Créer',
    );
    if (name != null) await vm.createCourse(name);
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) => StatusMessage(
        icon: Icons.search_off,
        message: 'Rien ne correspond à « ${query.trim()} ».',
      );
}

enum _CourseAction { rename, archive, delete }

class _CourseTile extends StatelessWidget {
  const _CourseTile({required this.row});

  final CourseSummary row;

  @override
  Widget build(BuildContext context) {
    final course = row.course;
    final count = row.conceptCount;
    return Card(
      child: ListTile(
        leading: CourseStar(size: 28),
        title: Text(course.name),
        subtitle: Text(
          '$count concept${count >= 2 ? 's' : ''}${course.archived ? ' · archivé' : ''}',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        // An archived course has no sky; open it from its menu after unarchiving.
        onTap: course.archived ? null : () => context.push(Routes.course(course.id)),
        trailing: PopupMenuButton<_CourseAction>(
          tooltip: 'Actions pour « ${course.name} »',
          onSelected: (action) => _onAction(context, action),
          itemBuilder: (_) => [
            const PopupMenuItem(value: _CourseAction.rename, child: Text('Renommer')),
            PopupMenuItem(
              value: _CourseAction.archive,
              child: Text(course.archived ? 'Désarchiver' : 'Archiver'),
            ),
            const PopupMenuItem(value: _CourseAction.delete, child: Text('Supprimer')),
          ],
        ),
      ),
    );
  }

  Future<void> _onAction(BuildContext context, _CourseAction action) async {
    final vm = context.read<LibraryViewModel>();
    final course = row.course;
    switch (action) {
      case _CourseAction.rename:
        final name = await showTextPrompt(
          context,
          title: 'Renommer le cours',
          label: 'Nom du cours',
          confirmLabel: 'Renommer',
          initialValue: course.name,
        );
        if (name != null) await vm.renameCourse(course.id, name);
      case _CourseAction.archive:
        await vm.setArchived(course.id, !course.archived);
      case _CourseAction.delete:
        final ok = await showConfirmDialog(
          context,
          title: 'Supprimer le cours « ${course.name} » ?',
          message: 'Ses concepts restent dans ta bibliothèque.',
          confirmLabel: 'Supprimer',
          destructive: true,
        );
        if (ok) await vm.deleteCourse(course.id);
    }
  }
}

enum _ConceptAction { edit, addToCourse, merge, delete }

class _ConceptTile extends StatelessWidget {
  const _ConceptTile({required this.row});

  final ConceptRowData row;

  @override
  Widget build(BuildContext context) {
    final concept = row.concept;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: ListTile(
        leading: ClayPlanet(params: row.params, size: 44),
        title: Text(concept.name),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: Spacing.xs),
          child: Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusChip(status: row.status, compact: true),
              if (row.courses.isNotEmpty)
                Text(
                  row.courses.map((c) => c.name.toUpperCase()).join(' · '),
                  style: textTheme.labelSmall,
                ),
            ],
          ),
        ),
        onTap: () => context.push(Routes.concept(concept.id)),
        trailing: PopupMenuButton<_ConceptAction>(
          tooltip: 'Actions pour « ${concept.name} »',
          onSelected: (action) => _onAction(context, action),
          itemBuilder: (_) => const [
            PopupMenuItem(value: _ConceptAction.edit, child: Text('Modifier')),
            PopupMenuItem(value: _ConceptAction.addToCourse, child: Text('Ajouter à un cours…')),
            PopupMenuItem(value: _ConceptAction.merge, child: Text('Fusionner dans…')),
            PopupMenuItem(value: _ConceptAction.delete, child: Text('Supprimer')),
          ],
        ),
      ),
    );
  }

  Future<void> _onAction(BuildContext context, _ConceptAction action) async {
    final vm = context.read<LibraryViewModel>();
    final concept = row.concept;
    final messenger = ScaffoldMessenger.of(context);
    switch (action) {
      case _ConceptAction.edit:
        await showConceptForm(context, concept: concept);
      case _ConceptAction.addToCourse:
        final course = await showCoursePicker(
          context,
          courses: vm.coursesWithout(concept.id),
          title: 'Ajouter « ${concept.name} » à…',
        );
        if (course != null) {
          await vm.linkToCourse(concept.id, course.id);
          messenger.showSnackBar(
            SnackBar(content: Text('« ${concept.name} » ajouté à « ${course.name} »')),
          );
        }
      case _ConceptAction.merge:
        await _merge(context, vm, concept);
      case _ConceptAction.delete:
        final ok = await showConfirmDialog(
          context,
          title: 'Supprimer « ${concept.name} » ?',
          message: 'Sa fiche, son historique de révision et ses relations seront supprimés. '
              'Ses cours et ses sources restent.',
          confirmLabel: 'Supprimer',
          destructive: true,
        );
        if (ok) await vm.deleteConcept(concept.id);
    }
  }

  /// One idea = one concept: « Routage IP » merged into « Routage ».
  Future<void> _merge(BuildContext context, LibraryViewModel vm, Concept concept) async {
    final messenger = ScaffoldMessenger.of(context);
    final target = await showConceptPicker(
      context,
      concepts: [
        for (final c in vm.allConcepts)
          if (c.id != concept.id) c,
      ],
      title: 'Fusionner « ${concept.name} » dans…',
    );
    if (target == null || !context.mounted) return;
    final ok = await showConfirmDialog(
      context,
      title: 'Fusionner dans « ${target.name} » ?',
      message: 'Les cours, sources et relations de « ${concept.name} » passent à '
          '« ${target.name} », puis « ${concept.name} » est supprimé.',
      confirmLabel: 'Fusionner',
    );
    if (!ok) return;
    await vm.merge(keepId: target.id, removeId: concept.id);
    messenger.showSnackBar(
      SnackBar(content: Text('« ${concept.name} » fusionné dans « ${target.name} »')),
    );
  }
}
