import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../domain/demo_seeder.dart';
import 'onboarding_view_model.dart';

/// First launch (the router redirects here until onboarding is done):
/// 3 slides (« Passer » skips them), then « Ton premier cours ».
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

/// A title with an italic accent: « Capture *sans taper* ».
Widget accentTitle(BuildContext context, String plain, String italic, {TextAlign align = TextAlign.start}) {
  final style = Theme.of(context).textTheme.displayLarge;
  return Semantics(
    header: true,
    child: Text.rich(
      TextSpan(children: [
        TextSpan(text: plain),
        TextSpan(text: italic, style: serifItalic(style)),
      ]),
      textAlign: align,
      style: style,
    ),
  );
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  static const _slides = 3;
  final PageController _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) => _pages.animateToPage(
        page,
        duration: MediaQuery.disableAnimationsOf(context) ? const Duration(milliseconds: 1) : Motion.medium,
        curve: Motion.curve,
      );

  @override
  Widget build(BuildContext context) {
    final onSlides = _page < _slides;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.sm, 0),
                child: Row(
                  children: [
                    const _Logo(),
                    const Spacer(),
                    if (onSlides)
                      TextButton(onPressed: () => _goTo(_slides), child: const Text('Passer'))
                    else
                      const SizedBox(height: Sizes.minTapTarget),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    const _Slide(
                      illustration: _OrbitingPlanet(),
                      plain: 'Tes cours deviennent ',
                      italic: 'un ciel',
                      text: 'Chaque cours est une étoile, chaque concept une planète qui tourne autour.',
                    ),
                    const _Slide(
                      illustration: _NoteCard(),
                      plain: 'Capture ',
                      italic: 'sans taper',
                      text: 'Photographie le tableau ou importe un PDF. Le texte est lu sur ton '
                          'téléphone et devient des concepts.',
                    ),
                    const _Slide(
                      illustration: _MiniReview(),
                      plain: 'Deux minutes, ',
                      italic: 'au bon moment',
                      text: 'Constellate te dit quoi revoir et pourquoi. Pas de compte : tout '
                          'reste sur ton téléphone.',
                    ),
                    _FirstCourse(onBack: () => _goTo(_slides - 1)),
                  ],
                ),
              ),
              if (onSlides)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.lg),
                  child: Column(
                    children: [
                      _Dots(count: _slides, current: _page),
                      const SizedBox(height: Spacing.lg),
                      ClayButton(
                        label: 'Suivant',
                        variant: ClayButtonVariant.light,
                        expand: true,
                        onPressed: () => _goTo(_page + 1),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « ◎ Constellate » in italic serif.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.blur_circular, size: 20, color: palette.text),
        const SizedBox(width: Spacing.sm),
        Text('Constellate', style: serifItalic(Theme.of(context).textTheme.titleLarge)),
      ],
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.illustration, required this.plain, required this.italic, required this.text});

  final Widget illustration;
  final String plain;
  final String italic;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Center(child: illustration)),
          accentTitle(context, plain, italic),
          const SizedBox(height: Spacing.md),
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: Spacing.xl),
        ],
      ),
    );
  }
}

/// Page indicator: the current page is a longer bar (and it is said in words).
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      label: 'Page ${current + 1} sur $count',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.short,
              width: i == current ? 22 : 7,
              height: 7,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: i == current ? palette.text : palette.textMuted.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

/// « Ton premier cours »: name it, watch the star light up, « Allumer l'étoile ».
class _FirstCourse extends StatefulWidget {
  const _FirstCourse({required this.onBack});

  final VoidCallback onBack;

  @override
  State<_FirstCourse> createState() => _FirstCourseState();
}

class _FirstCourseState extends State<_FirstCourse> {
  static const _suggestions = ['Réseaux', 'Bases de données', 'Mathématiques', 'Électronique'];
  final TextEditingController _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {})); // the star's name follows the field
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  // No navigation here: once the onboarding is marked done, the router's redirect
  // leaves /onboarding for the Galaxie (the destination both actions return).
  // A second go() after the settings write would close a screen opened in
  // between, e.g. files shared to the app during the onboarding.
  Future<void> _go(Future<String?> Function() action) => action();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OnboardingViewModel>();
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final name = _name.text.trim();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: 'Retour',
              onPressed: widget.onBack,
              icon: const Icon(Icons.chevron_left),
              style: IconButton.styleFrom(backgroundColor: palette.surfaceStrong),
            ),
          ),
          const SizedBox(height: Spacing.sm),
          accentTitle(context, 'Ton premier ', 'cours'),
          const SizedBox(height: Spacing.sm),
          Text(
            'Chaque cours devient une étoile. Tes concepts graviteront autour.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: Spacing.xl),
          // The star preview, with the name being typed.
          Center(
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: palette.orbit)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CourseStar(size: 64),
                  Text(
                    name.isEmpty ? 'Ton cours' : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: serifItalic(textTheme.titleLarge).copyWith(fontSize: 18),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.xl),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Nom du cours', errorText: vm.error),
            onSubmitted: (_) => _go(() => vm.createFirstCourse(_name.text)),
          ),
          const SizedBox(height: Spacing.md),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final suggestion in _suggestions)
                ChoiceChip(
                  label: Text(suggestion),
                  selected: name == suggestion,
                  showCheckmark: false,
                  onSelected: (_) => _name.text = suggestion,
                ),
            ],
          ),
          const SizedBox(height: Spacing.xl),
          ClayButton(
            label: 'Allumer l\'étoile',
            expand: true,
            onPressed: vm.busy ? null : () => _go(() => vm.createFirstCourse(_name.text)),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            'Tu pourras ajouter d\'autres cours plus tard.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: Spacing.md),
          TextButton(
            onPressed: vm.busy ? null : () => _go(vm.exploreDemo),
            child: const Text('Explorer un cours démo'),
          ),
          if (vm.busy) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

/// Slide 1: a clay planet slowly orbiting a star (still when animations are reduced).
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
    const planetSize = 64.0;
    final palette = context.palette;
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
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: palette.orbit)),
                ),
                const CourseStar(size: 70),
                Transform.translate(offset: Offset(cos(angle), sin(angle)) * radius, child: child),
              ],
            );
          },
          child: ClayPlanet(params: _params, size: planetSize),
        ),
      ),
    );
  }
}

/// Slide 2: a photographed note becoming concepts (« 3 concepts trouvés »).
class _NoteCard extends StatelessWidget {
  const _NoteCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hand = serifItalic(textTheme.titleLarge).copyWith(color: Brand.navy);
    Widget pill(String text, Color color) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(Radii.chip),
            boxShadow: Depth.button,
          ),
          child: Text(text, style: textTheme.labelMedium?.copyWith(color: Brand.navy, fontWeight: FontWeight.w800)),
        );
    return ExcludeSemantics(
      child: SizedBox(
        width: 260,
        height: 220,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 40,
              top: 10,
              child: Transform.rotate(
                angle: -0.08,
                child: Container(
                  width: 170,
                  height: 190,
                  padding: const EdgeInsets.all(Spacing.lg),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FF),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: Depth.button,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TCP vs UDP', style: hand),
                      Text('– fiable, ordonné', style: hand.copyWith(fontSize: 15)),
                      Text('– rapide', style: hand.copyWith(fontSize: 15, color: const Color(0xFFC0306A))),
                      const Spacer(),
                      Text('3 concepts trouvés', style: textTheme.labelSmall?.copyWith(color: Brand.navy)),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(left: 0, top: 40, child: pill('Fiabilité', Brand.roseOubli)),
            Positioned(right: 0, bottom: 30, child: pill('Couche 4', Brand.glace)),
          ],
        ),
      ),
    );
  }
}

/// Slide 3: a small review card with the four grades.
class _MiniReview extends StatelessWidget {
  const _MiniReview();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget pill(String text, Color color) => Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: textTheme.labelSmall?.copyWith(color: Brand.navy, fontWeight: FontWeight.w800),
            ),
          ),
        );
    return ExcludeSemantics(
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(Spacing.lg),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F9FF),
          borderRadius: BorderRadius.circular(Radii.card),
          boxShadow: Depth.button,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Question', style: textTheme.labelSmall?.copyWith(color: Brand.navy)),
            const SizedBox(height: Spacing.sm),
            Text('Combien de couches compte le modèle OSI ?',
                style: textTheme.titleLarge?.copyWith(color: Brand.navy)),
            const SizedBox(height: Spacing.lg),
            Row(children: [
              pill('Oublié', Brand.roseOubli),
              pill('Hésitant', StatusColors.none),
              pill('Bien', const Color(0xFFFFE7A6)),
              pill('Facile', Brand.glace),
            ]),
          ],
        ),
      ),
    );
  }
}
