import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/course.dart';
import '../../../core/domain/exam.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/status_chip.dart';
import '../../../core/ui/status_message.dart';
import '../../../core/ui/surface_card.dart';
import '../../library/domain/course_repository.dart';
import '../../library/presentation/concept_form_sheet.dart';
import '../../review/domain/exam_queue.dart';
import '../../review/domain/review_queue.dart';
import '../domain/sky_models.dart';
import 'galaxy_canvas.dart';
import 'galaxy_view_model.dart';

/// « Cours · étoile »: one course, its little solar system and the list of its
/// planets, with « Réviser Réseaux · 4 min » and a « + » to add a concept.
class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GalaxyViewModel(
        courses: context.read(),
        relations: context.read(),
        reviews: context.read(),
        now: context.read<Clock>(),
      ),
      child: _CourseView(courseId: courseId),
    );
  }
}

enum _CourseAction { rename, archive, delete }

class _CourseView extends StatelessWidget {
  const _CourseView({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GalaxyViewModel>();
    if (vm.error != null) {
      return const AppScaffold(body: StatusMessage.error(message: 'Impossible de charger ce cours.'));
    }
    if (vm.isLoading) return const AppScaffold(body: Center(child: CircularProgressIndicator()));
    final course = vm.course(courseId);
    final system = vm.system(courseId);
    if (course == null || system == null) {
      return const AppScaffold(
        body: StatusMessage(icon: Icons.star_border, message: 'Ce cours n\'existe plus.'),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final due = system.concepts.where((c) => c.isDue).length;
    final concepts = [...system.concepts]..sort((a, b) => a.box.compareTo(b.box));
    final count = concepts.length;
    final minutes = estimatedMinutes(due.clamp(0, maxCardsPerSession));

    return AppScaffold(
      caption: 'Étoile · cours',
      title: course.name,
      actions: [
        PopupMenuButton<_CourseAction>(
          tooltip: 'Actions du cours',
          icon: Icon(Icons.more_horiz, color: palette.text),
          onSelected: (action) => _onAction(context, action, course.name),
          itemBuilder: (_) => const [
            PopupMenuItem(value: _CourseAction.rename, child: Text('Renommer')),
            PopupMenuItem(value: _CourseAction.archive, child: Text('Archiver')),
            PopupMenuItem(value: _CourseAction.delete, child: Text('Supprimer')),
          ],
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.lg),
        children: [
          Text(
            '$count planète${count >= 2 ? 's' : ''} · $due à revoir',
            style: textTheme.bodyMedium?.copyWith(color: palette.textMuted),
          ),
          const SizedBox(height: Spacing.md),
          _ExamCard(course: course, planets: count),
          SizedBox(
            height: 230,
            child: GalaxyCanvas(
              systems: [system],
              relations: vm.relations,
              planetSize: 30,
              topPadding: 10,
              recenterSignal: const _NoSignal(),
              onPlanetTap: (id) => context.push(Routes.concept(id)),
              onPlanetLongPress: (id) => context.push(Routes.reviewConcept(id)),
              onStarTap: (_) {},
            ),
          ),
          Text('Planètes', style: textTheme.labelMedium?.copyWith(color: palette.textMuted)),
          const SizedBox(height: Spacing.sm),
          if (concepts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
              child: Text(
                'Pas encore de planète. Ajoute un concept avec le « + ».',
                style: textTheme.bodyMedium,
              ),
            ),
          for (final concept in concepts) _PlanetRow(concept: concept),
        ],
      ),
      bottom: Row(
        children: [
          Expanded(
            child: ClayButton(
              label: due == 0 ? 'Rien à revoir' : 'Réviser ${course.name} · $minutes min',
              expand: true,
              onPressed: due == 0 ? null : () => context.push(Routes.reviewCourse(courseId)),
            ),
          ),
          const SizedBox(width: Spacing.md),
          ClayButton.circle(
            icon: Icons.add,
            label: 'Ajouter un concept à ${course.name}',
            variant: ClayButtonVariant.light,
            diameter: Sizes.buttonHeight,
            onPressed: () => showConceptForm(context, initialCourseId: courseId),
          ),
        ],
      ),
    );
  }

  Future<void> _onAction(BuildContext context, _CourseAction action, String name) async {
    final courses = context.read<CourseRepository>();
    final router = GoRouter.of(context);
    switch (action) {
      case _CourseAction.rename:
        final newName = await showTextPrompt(
          context,
          title: 'Renommer le cours',
          label: 'Nom du cours',
          confirmLabel: 'Renommer',
          initialValue: name,
        );
        if (newName != null) await courses.rename(courseId, newName);
      case _CourseAction.archive:
        await courses.setArchived(courseId, true);
        router.pop();
      case _CourseAction.delete:
        final ok = await showConfirmDialog(
          context,
          title: 'Supprimer le cours « $name » ?',
          message: 'Ses concepts restent dans ta bibliothèque.',
          confirmLabel: 'Supprimer',
          destructive: true,
        );
        if (!ok) return;
        await courses.delete(courseId);
        router.pop();
    }
  }
}

/// « Mode examen » on the course page: « Préparer un examen » (pick a day), or
/// the exam ahead with « Révision d'examen ». Past the day it is « Préparer un
/// examen » again by itself: the old date is ignored (`exam.dart`).
class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.course, required this.planets});

  final Course course;
  final int planets;

  static final DateFormat _day = DateFormat('EEEE d MMMM', 'fr_FR');

  @override
  Widget build(BuildContext context) {
    final now = context.read<Clock>()();
    final days = daysUntilCourseExam(course, now);
    if (days == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: ClayButton(
          label: 'Préparer un examen',
          icon: Icons.event_outlined,
          variant: ClayButtonVariant.secondary,
          onPressed: () => _pickDay(context, now),
        ),
      );
    }
    final textTheme = Theme.of(context).textTheme;
    final cards = min(planets, maxExamCards);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: 'Examen le ${_day.format(course.examDate!)}, ${examCountdownSpoken(days)}',
            excludeSemantics: true,
            child: Row(
              children: [
                Icon(Icons.event_outlined, color: context.palette.text),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(
                    'Examen le ${_day.format(course.examDate!)} · ${examCountdown(days)}',
                    style: textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            'Toutes les planètes du cours : les nouvelles, puis les fragiles, puis les boîtes basses.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: Spacing.md),
          ClayButton(
            label: cards == 0
                ? 'Aucune planète à réviser'
                : 'Révision d\'examen · $cards carte${cards >= 2 ? 's' : ''}',
            variant: ClayButtonVariant.light,
            expand: true,
            onPressed: cards == 0 ? null : () => context.push(Routes.reviewExam(course.id)),
          ),
          Wrap(
            children: [
              TextButton(onPressed: () => _pickDay(context, now), child: const Text('Changer la date')),
              TextButton(
                onPressed: () => context.read<CourseRepository>().setExamDate(course.id, null),
                child: const Text('Retirer l\'examen'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Android's date picker: from today to one year ahead.
  Future<void> _pickDay(BuildContext context, DateTime now) async {
    final courses = context.read<CourseRepository>();
    final today = DateTime(now.year, now.month, now.day);
    final current = course.examDate;
    final day = await showDatePicker(
      context: context,
      initialDate: current != null && !current.isBefore(today) ? current : today.add(const Duration(days: 7)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'Date de l\'examen',
      confirmText: 'Enregistrer',
    );
    if (day != null) await courses.setExamDate(course.id, day);
  }
}

/// The small system never needs recentring.
class _NoSignal implements Listenable {
  const _NoSignal();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

/// « Modèle OSI · Sèche · 29 % › » in the mockup, with honest words.
class _PlanetRow extends StatelessWidget {
  const _PlanetRow({required this.concept});

  final SkyConcept concept;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return InkWell(
      onTap: () => context.push(Routes.concept(concept.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        child: Row(
          children: [
            ClayPlanet(params: PlanetParams.fromId(concept.id), status: concept.status, size: 40),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(concept.name, style: serifItalic(textTheme.titleLarge).copyWith(fontSize: 18)),
                  Text('Boîte ${concept.box}', style: textTheme.bodySmall),
                ],
              ),
            ),
            StatusChip(status: concept.status, compact: true),
            Icon(Icons.chevron_right, color: palette.textMuted),
          ],
        ),
      ),
    );
  }
}
