import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/concept_status_style.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/status_chip.dart';
import '../../../core/ui/status_message.dart';
import '../domain/sky_models.dart';
import 'sky_canvas.dart';
import 'sky_view_model.dart';

/// « Ciel »: one course as a constellation. Course chips on top, the sky (or its
/// list view) below. [courseId] comes from `/sky/:courseId`.
class SkyScreen extends StatelessWidget {
  const SkyScreen({super.key, this.courseId});

  final String? courseId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SkyViewModel(
        courseId: courseId,
        courses: context.read(),
        relations: context.read(),
        reviews: context.read(),
        now: context.read<Clock>(),
      ),
      child: const _SkyView(),
    );
  }
}

class _SkyView extends StatefulWidget {
  const _SkyView();

  @override
  State<_SkyView> createState() => _SkyViewState();
}

class _SkyViewState extends State<_SkyView> {
  /// « Recentrer » bumps this counter; the canvas listens and recentres.
  final ValueNotifier<int> _recenter = ValueNotifier(0);

  @override
  void dispose() {
    _recenter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SkyViewModel>();
    final sky = vm.sky;
    return BlueprintScaffold(
      title: 'Ciel',
      actions: [
        if (sky != null && !vm.listMode)
          IconButton(
            tooltip: 'Recentrer',
            icon: const Icon(Icons.center_focus_strong),
            onPressed: () => _recenter.value++,
          ),
        if (sky != null)
          IconButton(
            tooltip: vm.listMode ? 'Vue ciel' : 'Vue liste',
            icon: Icon(vm.listMode ? Icons.auto_awesome_outlined : Icons.view_list),
            onPressed: vm.toggleListMode,
          ),
      ],
      body: _body(context, vm, sky),
    );
  }

  Widget _body(BuildContext context, SkyViewModel vm, SkyCourse? sky) {
    if (vm.error != null) {
      return const StatusMessage.error(message: 'Impossible de charger le ciel.');
    }
    if (vm.isLoading) return const Center(child: CircularProgressIndicator());
    if (vm.courses.isEmpty) {
      return StatusMessage(
        icon: Icons.auto_awesome_outlined,
        message: 'Ton ciel est vide.\nCrée un cours dans la Bibliothèque.',
        actionLabel: 'Ouvrir la Bibliothèque',
        onAction: () => context.go(Routes.library),
      );
    }

    return Column(
      children: [
        _CourseChips(vm: vm),
        Expanded(
          child: sky!.concepts.isEmpty
              ? const StatusMessage(
                  icon: Icons.public,
                  message: 'Ce cours n\'a pas encore de concept.\nAjoute-en un avec le « + ».',
                )
              : vm.listMode
                  ? _SkyList(sky: sky)
                  : Stack(
                      children: [
                        Positioned.fill(
                          child: SkyCanvas(
                            // A new course = a new canvas (new layout, new view).
                            key: ValueKey(vm.selectedCourse!.id),
                            sky: sky,
                            recenterSignal: _recenter,
                            onPlanetSelected: (concept) => _showPlanetSheet(context, sky, concept),
                          ),
                        ),
                        Positioned(
                          left: Spacing.screen,
                          bottom: Spacing.lg,
                          child: IgnorePointer(
                            child: Text(
                              'PL. ${sky.plateNumber.toString().padLeft(2, '0')} — '
                              '${sky.name.toUpperCase()} · ${sky.concepts.length} CONCEPTS',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ),
                      ],
                    ),
        ),
      ],
    );
  }

  Future<void> _showPlanetSheet(BuildContext context, SkyCourse sky, SkyConcept concept) async {
    final choice = await showModalBottomSheet<_SheetChoice>(
      context: context,
      showDragHandle: true,
      builder: (_) => _PlanetSheet(course: sky, concept: concept),
    );
    if (!context.mounted || choice == null) return;
    switch (choice) {
      case _SheetChoice.open:
        await context.push(Routes.concept(concept.id));
      case _SheetChoice.review:
        await context.push(Routes.reviewConcept(concept.id));
    }
  }
}

class _CourseChips extends StatelessWidget {
  const _CourseChips({required this.vm});

  final SkyViewModel vm;

  @override
  Widget build(BuildContext context) {
    final selected = vm.selectedCourse;
    // 64 = 48 dp chip tap target + 2 × 8 padding (accessibility).
    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.screen, vertical: Spacing.sm),
        children: [
          for (final course in vm.courses)
            Padding(
              padding: const EdgeInsets.only(right: Spacing.sm),
              child: ChoiceChip(
                avatar: CourseStar(colorIndex: course.colorIndex, size: 18),
                label: Text(course.name),
                selected: course.id == selected?.id,
                onSelected: (_) => vm.select(course.id),
              ),
            ),
        ],
      ),
    );
  }
}

/// The accessible list version of the sky: same concepts, same statuses.
class _SkyList extends StatelessWidget {
  const _SkyList({required this.sky});

  final SkyCourse sky;

  @override
  Widget build(BuildContext context) {
    final concepts = [...sky.concepts]..sort((a, b) => a.box.compareTo(b.box));
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.xl),
      itemCount: concepts.length,
      separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
      itemBuilder: (context, index) {
        final concept = concepts[index];
        return Card(
          child: ListTile(
            leading: ClayPlanet(params: PlanetParams.fromId(concept.id), size: 44),
            title: Text(concept.name),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Row(
                children: [
                  StatusChip(status: concept.status, compact: true),
                  const SizedBox(width: Spacing.sm),
                  Text('BOX ${concept.box}', style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
            ),
            onTap: () => context.push(Routes.concept(concept.id)),
          ),
        );
      },
    );
  }
}

enum _SheetChoice { open, review }

class _PlanetSheet extends StatelessWidget {
  const _PlanetSheet({required this.course, required this.concept});

  final SkyCourse course;
  final SkyConcept concept;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final relations = course.edges
        .where((e) => e.fromId == concept.id || e.toId == concept.id)
        .length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.xl, 0, Spacing.xl, Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CONCEPT · ${course.name.toUpperCase()}', style: textTheme.labelSmall),
            const SizedBox(height: Spacing.sm),
            Text(concept.name, style: textTheme.headlineMedium),
            const SizedBox(height: Spacing.md),
            Row(
              children: [
                Icon(concept.status.icon, color: concept.status.color, size: 20),
                const SizedBox(width: Spacing.sm),
                Text(concept.status.label, style: textTheme.bodyLarge),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              'BOX ${concept.box} · $relations RELATION${relations == 1 ? '' : 'S'}',
              style: textTheme.labelMedium,
            ),
            const SizedBox(height: Spacing.xl),
            Row(
              children: [
                Expanded(
                  child: ClayButton(
                    label: 'Ouvrir',
                    variant: ClayButtonVariant.secondary,
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(_SheetChoice.open),
                  ),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: ClayButton(
                    label: 'Réviser maintenant',
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(_SheetChoice.review),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
