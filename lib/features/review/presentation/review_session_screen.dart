import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/grade.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/grade_style.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/status_message.dart';
import 'review_session_view_model.dart';

/// « Révision 2 min »: question → réponse → « Retour en orbite », card after card.
/// With [conceptId], only that concept; with [courseId], that course's due concepts.
class ReviewSessionScreen extends StatelessWidget {
  const ReviewSessionScreen({super.key, this.conceptId, this.courseId});

  final String? conceptId;
  final String? courseId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ReviewSessionViewModel(
        conceptId: conceptId,
        courseId: courseId,
        reviews: context.read(),
        sources: context.read(),
        now: context.read<Clock>(),
      ),
      child: const _SessionView(),
    );
  }
}

/// Leaves the session: back where we came from, or to the galaxy.
void _leave(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.galaxy);
  }
}

/// `Aujourd'hui`, `Demain`, `Dans 3 j`.
String nextVisitLabel(int days) => switch (days) {
      <= 0 => 'Aujourd\'hui',
      1 => 'Demain',
      _ => 'Dans $days j',
    };

class _SessionView extends StatelessWidget {
  const _SessionView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewSessionViewModel>();
    return AppScaffold(
      leading: HeaderLeading.none,
      body: Padding(
        // Full screen: keep the buttons above Android's navigation bar.
        padding: EdgeInsets.fromLTRB(
            Spacing.screen, 0, Spacing.screen, Spacing.lg + MediaQuery.paddingOf(context).bottom),
        child: switch (vm.phase) {
          SessionPhase.loading => const Center(child: CircularProgressIndicator()),
          SessionPhase.error => StatusMessage.error(
              message: 'Impossible de préparer la session.',
              onAction: () => _leave(context),
            ),
          SessionPhase.empty => StatusMessage(
              icon: Icons.check_circle_outline,
              message: 'Rien à revoir pour l\'instant.',
              actionLabel: 'Retour',
              onAction: () => _leave(context),
            ),
          SessionPhase.orbit => const _Orbit(),
          SessionPhase.question || SessionPhase.answer => const _CardStep(),
        },
      ),
    );
  }
}

class _CardStep extends StatelessWidget {
  const _CardStep();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewSessionViewModel>();
    final revealed = vm.phase == SessionPhase.answer;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopBar(vm: vm),
        const SizedBox(height: Spacing.md),
        Text(
          '${vm.current.info.concept.name} · carte ${vm.index + 1} sur ${vm.cards.length}',
          style: textTheme.labelMedium,
        ),
        const SizedBox(height: Spacing.sm),
        // As in the mockups, the card leaves some sky between it and the buttons.
        Expanded(flex: 3, child: _FlipCard(vm: vm, revealed: revealed)),
        const Spacer(),
        if (!revealed)
          ClayButton(
            label: 'Voir la réponse',
            variant: ClayButtonVariant.light,
            expand: true,
            onPressed: vm.reveal,
          )
        else ...[
          Text('Tu t\'en souvenais ?', textAlign: TextAlign.center, style: textTheme.bodySmall),
          const SizedBox(height: Spacing.sm),
          _GradePills(vm: vm),
        ],
      ],
    );
  }
}

/// ×, the progress segments (one per card) and the 2:00 timer.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.vm});

  final ReviewSessionViewModel vm;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        HeaderButton(icon: Icons.close, tooltip: 'Fermer la session', onPressed: () => _leave(context)),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Semantics(
            label: 'Carte ${vm.index + 1} sur ${vm.cards.length}',
            excludeSemantics: true,
            child: Row(
              children: [
                for (var i = 0; i < vm.cards.length; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: i <= vm.index ? Brand.soleil : palette.surfaceStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: Spacing.sm),
        const _Timer(),
      ],
    );
  }
}

/// « 2:00 »: a gentle countdown. Nothing happens at 0:00: it only shows the time.
class _Timer extends StatefulWidget {
  const _Timer();

  @override
  State<_Timer> createState() => _TimerState();
}

class _TimerState extends State<_Timer> {
  static const _total = Duration(minutes: 2);
  final Stopwatch _watch = Stopwatch()..start();
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = _total - _watch.elapsed;
    final seconds = max(0, left.inSeconds);
    final text = '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Semantics(
      label: 'Temps conseillé restant : $text',
      excludeSemantics: true,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Brand.soleil, width: 2),
        ),
        child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: context.palette.text,
              fontWeight: FontWeight.w800,
            )),
      ),
    );
  }
}

/// The white card: the question on the front, the answer on the back. It
/// flips when the answer is shown (or cross-fades if animations are reduced).
class _FlipCard extends StatelessWidget {
  const _FlipCard({required this.vm, required this.revealed});

  final ReviewSessionViewModel vm;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final card = vm.current;
    final textTheme = Theme.of(context).textTheme;
    const ink = Brand.navy; // dark text on the white card
    final caption = textTheme.labelSmall?.copyWith(color: ink.withValues(alpha: 0.7));

    final face = revealed
        ? _WhiteCard(
            key: ValueKey('back-${vm.index}'),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Réponse', style: caption),
                  const SizedBox(height: Spacing.xs),
                  Text(card.info.prompt, style: textTheme.displayMedium?.copyWith(color: ink)),
                  const SizedBox(height: Spacing.md),
                  Text(
                    card.info.answer.isEmpty ? 'Pas encore de définition.' : card.info.answer,
                    style: textTheme.bodyLarge?.copyWith(color: ink),
                  ),
                  if (card.excerpt != null) ...[
                    const SizedBox(height: Spacing.lg),
                    Text(
                      '« ${card.excerpt} »',
                      style: serifItalic(textTheme.bodyMedium).copyWith(color: ink.withValues(alpha: 0.75)),
                    ),
                  ],
                ],
              ),
            ),
          )
        : GestureDetector(
            key: ValueKey('front-${vm.index}'),
            onTap: vm.reveal,
            child: _WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Question', style: caption),
                  Expanded(
                    child: Center(
                      child: Text.rich(
                        TextSpan(children: [
                          const TextSpan(text: 'Que sais-tu de '),
                          TextSpan(text: card.info.prompt, style: serifItalic(textTheme.displayMedium).copyWith(color: ink)),
                          const TextSpan(text: ' ?'),
                        ]),
                        textAlign: TextAlign.center,
                        style: textTheme.displayMedium?.copyWith(color: ink),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.autorenew, size: 16, color: ink),
                      const SizedBox(width: Spacing.xs),
                      Text('Touche pour retourner', style: caption),
                    ],
                  ),
                ],
              ),
            ),
          );

    return AnimatedSwitcher(
      duration: reduceMotion ? Motion.short : Motion.medium,
      switchInCurve: Motion.curve,
      transitionBuilder: (child, animation) {
        if (reduceMotion) return FadeTransition(opacity: animation, child: child);
        // The new face turns from edge-on (90°) to flat (0°).
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY((1 - animation.value) * pi / 2),
            child: child,
          ),
        );
      },
      child: face,
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity, // the card fills the space between header and buttons
      padding: const EdgeInsets.all(Spacing.xl),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8FF),
        borderRadius: BorderRadius.circular(Radii.card),
        boxShadow: Depth.button,
      ),
      child: child,
    );
  }
}

/// Oublié · Hésitant · Bien · Facile, each with when the concept comes back.
class _GradePills extends StatelessWidget {
  const _GradePills({required this.vm});

  final ReviewSessionViewModel vm;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final grade in Grade.values) ...[
          if (grade != Grade.again) const SizedBox(width: Spacing.sm),
          Expanded(
            child: ClayButton(
              label: grade.label,
              sublabel: nextVisitLabel(vm.nextIntervalDays(grade)),
              variant: ClayButtonVariant.light,
              color: grade.color,
              expand: true,
              onPressed: vm.saving ? null : () => vm.grade(grade),
            ),
          ),
        ],
      ],
    );
  }
}

/// « Retour en orbite »: what this answer changed, then the next card.
class _Orbit extends StatelessWidget {
  const _Orbit();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewSessionViewModel>();
    final outcome = vm.lastOutcome!;
    final textTheme = Theme.of(context).textTheme;
    final again = outcome.grade == Grade.again;
    final next = vm.nextCard;
    final count = vm.outcomes.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: HeaderButton(icon: Icons.close, tooltip: 'Fermer la session', onPressed: () => _leave(context)),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _OrbitIllustration(conceptId: vm.current.info.concept.id),
              const SizedBox(height: Spacing.xl),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: again ? 'Une orbite ' : 'Retour en '),
                  TextSpan(text: again ? 'plus courte' : 'orbite', style: serifItalic(textTheme.displayLarge)),
                ]),
                textAlign: TextAlign.center,
                style: textTheme.displayLarge,
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                again
                    ? '« ${outcome.conceptName} » repasse en boîte 1 : on le revoit bientôt.'
                    : '« ${outcome.conceptName} » a retrouvé son relief.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: Spacing.xl),
              Row(
                children: [
                  Expanded(child: _Tile(caption: 'Boîte', from: '${outcome.fromBox}', value: '${outcome.toBox}')),
                  const SizedBox(width: Spacing.md),
                  Expanded(child: _Tile(caption: 'Prochaine visite', value: nextVisitLabel(outcome.nextInDays))),
                ],
              ),
              if (next == null) ...[
                const SizedBox(height: Spacing.lg),
                Text(
                  'Session terminée · $count concept${count >= 2 ? 's' : ''} révisé${count >= 2 ? 's' : ''}',
                  style: textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (next != null) ...[
          ClayButton(
            label: 'Suivante : ${next.info.concept.name}',
            expand: true,
            onPressed: vm.next,
          ),
          const SizedBox(height: Spacing.md),
        ],
        ClayButton(
          label: 'Retour à la galaxie',
          variant: next == null ? ClayButtonVariant.primary : ClayButtonVariant.secondary,
          expand: true,
          onPressed: () => context.go(Routes.galaxy),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.caption, required this.value, this.from});

  final String caption;
  final String value;

  /// When set, the tile reads « from → value » (the arrow is an icon: the fonts have no → glyph).
  final String? from;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(caption, style: textTheme.labelSmall),
          if (from == null)
            Text(value, style: textTheme.titleMedium)
          else
            Semantics(
              label: '$from vers $value',
              excludeSemantics: true,
              child: Row(children: [
                Text(from!, style: textTheme.titleMedium),
                Icon(Icons.arrow_forward, size: 16, color: palette.text),
                Text(value, style: textTheme.titleMedium),
              ]),
            ),
        ],
      ),
    );
  }
}

/// The star with the planet back on its orbit.
class _OrbitIllustration extends StatelessWidget {
  const _OrbitIllustration({required this.conceptId});

  final String conceptId;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 170,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: palette.orbit)),
            ),
            const CourseStar(size: 70),
            Transform.translate(
              offset: const Offset(10, 58),
              child: ClayPlanet(params: PlanetParams.fromId(conceptId), size: 46),
            ),
          ],
        ),
      ),
    );
  }
}
