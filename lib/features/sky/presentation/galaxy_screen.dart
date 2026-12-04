import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/pickers.dart';
import '../../../core/ui/status_message.dart';
import '../../library/domain/course_repository.dart';
import 'galaxy_canvas.dart';
import 'galaxy_view_model.dart';

/// « Galaxie » (home): every course is a star with its planets, on one map.
/// Search a concept, see how many are due, open a course, a planet, or review
/// one with a long press.
class GalaxyScreen extends StatelessWidget {
  const GalaxyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GalaxyViewModel(
        courses: context.read(),
        relations: context.read(),
        reviews: context.read(),
        now: context.read<Clock>(),
      ),
      child: const _GalaxyView(),
    );
  }
}

class _GalaxyView extends StatefulWidget {
  const _GalaxyView();

  @override
  State<_GalaxyView> createState() => _GalaxyViewState();
}

class _GalaxyViewState extends State<_GalaxyView> {
  /// The recentre button bumps this counter; the canvas listens and recentres.
  final ValueNotifier<int> _recenter = ValueNotifier(0);

  @override
  void dispose() {
    _recenter.dispose();
    super.dispose();
  }

  Future<void> _search(BuildContext context, GalaxyViewModel vm) async {
    final router = GoRouter.of(context);
    final concept = await showConceptPicker(
      context,
      concepts: vm.allConcepts,
      title: 'Rechercher un concept',
    );
    if (concept != null) router.push(Routes.concept(concept.id));
  }

  Future<void> _createCourse(BuildContext context) async {
    final courses = context.read<CourseRepository>();
    final router = GoRouter.of(context);
    final name = await showTextPrompt(
      context,
      title: 'Allumer une étoile',
      label: 'Nom du cours',
      confirmLabel: 'Allumer',
    );
    if (name == null) return;
    final course = await courses.create(name);
    router.push(Routes.course(course.id));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GalaxyViewModel>();
    final textTheme = Theme.of(context).textTheme;
    // Just above the floating tab bar (paddingOf = the space it covers).
    final bottomInset = MediaQuery.paddingOf(context).bottom + Spacing.md;

    Widget body;
    if (vm.error != null) {
      body = const StatusMessage.error(message: 'Impossible de charger ta galaxie.');
    } else if (vm.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CourseStar(size: 96),
              const SizedBox(height: Spacing.lg),
              Text('Ta galaxie est vide.', style: textTheme.displayMedium),
              const SizedBox(height: Spacing.sm),
              Text('Chaque cours devient une étoile.', style: textTheme.bodyMedium),
              const SizedBox(height: Spacing.xl),
              ClayButton(
                label: 'Allumer une étoile',
                expand: true,
                onPressed: () => _createCourse(context),
              ),
            ],
          ),
        ),
      );
    } else {
      body = GalaxyCanvas(
        systems: vm.systems,
        relations: vm.relations,
        recenterSignal: _recenter,
        topPadding: 130,
        bottomPadding: bottomInset + 70,
        onPlanetTap: (id) => context.push(Routes.concept(id)),
        onPlanetLongPress: (id) => context.push(Routes.reviewConcept(id)),
        onStarTap: (id) {
          if (id != GalaxyViewModel.noCourseId) context.push(Routes.course(id));
        },
      );
    }

    final showControls = !vm.isLoading && vm.error == null && !vm.isEmpty;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Stack(
          children: [
            Positioned.fill(child: body),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.sm, Spacing.sm, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _SearchPill(onTap: () => _search(context, vm))),
                        HeaderButton(
                          icon: Icons.explore_outlined,
                          tooltip: 'Mode Ciel',
                          onPressed: () => context.push(Routes.skyMode),
                        ),
                      ],
                    ),
                    if (showControls && vm.dueCount > 0) ...[
                      const SizedBox(height: Spacing.sm),
                      ActionChip(
                        label: Text('À revoir en priorité · ${vm.dueCount}'),
                        avatar: const Icon(Icons.schedule, size: 16),
                        onPressed: () => context.push(Routes.review),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (showControls)
              Positioned(
                left: Spacing.lg,
                right: Spacing.sm,
                bottom: bottomInset,
                child: Row(
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.today_outlined, size: 16),
                      label: const Text('Aujourd\'hui'),
                      onPressed: () => context.go(Routes.today),
                    ),
                    const Spacer(),
                    HeaderButton(
                      icon: Icons.my_location,
                      tooltip: 'Recentrer',
                      onPressed: () => _recenter.value++,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// « Rechercher un concept… » (opens the concept search).
class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: 'Rechercher un concept',
      excludeSemantics: true,
      child: Material(
        color: palette.surfaceStrong,
        shape: StadiumBorder(side: BorderSide(color: palette.surfaceBorder)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: Sizes.minTapTarget,
            child: Row(
              children: [
                const SizedBox(width: Spacing.lg),
                Icon(Icons.search, size: 18, color: palette.textMuted),
                const SizedBox(width: Spacing.sm),
                Flexible(
                  child: Text(
                    'Rechercher un concept…',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: palette.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
