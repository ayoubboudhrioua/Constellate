import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../domain/demo_seeder.dart';
import 'onboarding_view_model.dart';

/// Shown on first launch (the router redirects here until onboarding is done).
/// Page 1: the idea. Page 2: create your first course, or explore the demo.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => OnboardingViewModel(
        settings: context.read<AppSettings>(),
        courses: context.read(),
        seeder: DemoSeeder(
          concepts: context.read(),
          courses: context.read(),
          relations: context.read(),
          reviews: context.read(),
          sources: context.read(),
          now: context.read<Clock>(),
        ),
      ),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final PageController _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() => _pages.animateToPage(
        1,
        duration: MediaQuery.disableAnimationsOf(context) ? const Duration(milliseconds: 1) : Motion.medium,
        curve: Motion.curve,
      );

  @override
  Widget build(BuildContext context) {
    return BlueprintScaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (page) => setState(() => _page = page),
              children: [
                _IdeaPage(onNext: _next),
                const _StartPage(),
              ],
            ),
          ),
          // Page indicator: icon + text, not only dots.
          Padding(
            padding: const EdgeInsets.only(bottom: Spacing.lg),
            child: Text(
              '${_page + 1} / 2',
              semanticsLabel: 'Page ${_page + 1} sur 2',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _IdeaPage extends StatelessWidget {
  const _IdeaPage({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(Spacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(child: Center(child: _OrbitingPlanet())),
          Text('Tes cours deviennent un ciel.', style: textTheme.displayLarge),
          const SizedBox(height: Spacing.md),
          Text(
            'Chaque cours est une étoile, chaque concept une planète. '
            'Deux minutes de révision, au bon moment, et rien ne se perd.',
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: Spacing.xl),
          ClayButton(label: 'Suivant', expand: true, onPressed: onNext),
        ],
      ),
    );
  }
}

class _StartPage extends StatefulWidget {
  const _StartPage();

  @override
  State<_StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<_StartPage> {
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _go(Future<String?> Function() action) async {
    final router = GoRouter.of(context);
    final destination = await action();
    if (destination != null) router.go(destination);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OnboardingViewModel>();
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Spacing.xxl),
          Text('Crée ton premier cours', style: textTheme.displayMedium),
          const SizedBox(height: Spacing.sm),
          Text(
            'Pas de compte : tout reste sur ton téléphone.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: Spacing.xl),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Nom du cours',
              hintText: 'Ex. : Réseaux IP',
              border: const OutlineInputBorder(),
              errorText: vm.error,
            ),
            onSubmitted: (_) => _go(() => vm.createFirstCourse(_name.text)),
          ),
          const SizedBox(height: Spacing.lg),
          ClayButton(
            label: 'Créer mon cours',
            expand: true,
            onPressed: vm.busy ? null : () => _go(() => vm.createFirstCourse(_name.text)),
          ),
          const SizedBox(height: Spacing.md),
          ClayButton(
            label: 'Explorer un cours démo',
            variant: ClayButtonVariant.secondary,
            expand: true,
            onPressed: vm.busy ? null : () => _go(vm.exploreDemo),
          ),
          if (vm.busy) ...[
            const SizedBox(height: Spacing.lg),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}

/// A clay planet slowly orbiting a star (12 s per turn). Still when
/// animations are reduced.
class _OrbitingPlanet extends StatefulWidget {
  const _OrbitingPlanet();

  @override
  State<_OrbitingPlanet> createState() => _OrbitingPlanetState();
}

class _OrbitingPlanetState extends State<_OrbitingPlanet> with SingleTickerProviderStateMixin {
  late final AnimationController _orbit =
      AnimationController(vsync: this, duration: const Duration(seconds: 12));
  static final PlanetParams _params = PlanetParams.fromId('b360b75a-f803-46ee-9d60-b7762f123ceb');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _orbit.stop();
    } else if (!_orbit.isAnimating) {
      _orbit.repeat();
    }
  }

  @override
  void dispose() {
    _orbit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const radius = 90.0;
    const planetSize = 72.0;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 2 * radius + planetSize,
        child: AnimatedBuilder(
          animation: _orbit,
          builder: (context, child) {
            final angle = -pi / 4 + _orbit.value * 2 * pi;
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 2 * radius,
                  height: 2 * radius,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: BlueprintColors.orbit),
                  ),
                ),
                const CourseStar(colorIndex: 5, size: 44),
                Transform.translate(
                  offset: Offset(cos(angle), sin(angle)) * radius,
                  child: child,
                ),
              ],
            );
          },
          child: ClayPlanet(params: _params, size: planetSize),
        ),
      ),
    );
  }
}
