import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/grade.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/grade_style.dart';
import '../../../core/ui/plate_card.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/status_message.dart';
import 'review_session_view_model.dart';

/// « Révision »: full screen, minimal. Prompt → « Afficher la réponse » →
/// 4 grades → next card → summary. With [conceptId], only that concept.
class ReviewSessionScreen extends StatelessWidget {
  const ReviewSessionScreen({super.key, this.conceptId});

  final String? conceptId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ReviewSessionViewModel(
        conceptId: conceptId,
        reviews: context.read(),
        sources: context.read(),
        now: context.read<Clock>(),
      ),
      child: const _SessionView(),
    );
  }
}

/// Leaves the session: back where we came from, or to Today.
void _leave(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.today);
  }
}

String _intervalLabel(int days) => days == 0 ? '<1 J' : '$days J';

/// French: singular for 0 and 1 (« 0 redescend »), plural from 2.
String _plural(int n, String one, String many) => n >= 2 ? many : one;

class _SessionView extends StatelessWidget {
  const _SessionView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewSessionViewModel>();
    return BlueprintScaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.screen, Spacing.lg),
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
          SessionPhase.done => const _Summary(),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopBar(vm: vm),
        const SizedBox(height: Spacing.xl),
        Expanded(child: Center(child: _FlipCard(vm: vm, revealed: revealed))),
        const SizedBox(height: Spacing.xl),
        if (!revealed)
          ClayButton(label: 'Afficher la réponse', expand: true, onPressed: vm.reveal)
        else
          _GradeButtons(vm: vm),
      ],
    );
  }
}

/// Close button, progress as small planets filling up, and « 2 / 7 ».
class _TopBar extends StatelessWidget {
  const _TopBar({required this.vm});

  final ReviewSessionViewModel vm;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Fermer la session',
          icon: const Icon(Icons.close),
          onPressed: () => _leave(context),
        ),
        Expanded(
          child: ExcludeSemantics(
            child: Wrap(
              spacing: 2,
              children: [
                for (var i = 0; i < vm.cards.length; i++)
                  Opacity(
                    opacity: i <= vm.index ? 1 : 0.3,
                    child: ClayPlanet(
                      params: PlanetParams.fromId(vm.cards[i].info.concept.id),
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Text(
          '${vm.index + 1} / ${vm.cards.length}',
          semanticsLabel: 'Carte ${vm.index + 1} sur ${vm.cards.length}',
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ],
    );
  }
}

/// The clay slab: the prompt on the front, the answer on the back.
/// It flips when the answer is shown, or cross-fades if animations are reduced.
class _FlipCard extends StatelessWidget {
  const _FlipCard({required this.vm, required this.revealed});

  final ReviewSessionViewModel vm;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final card = vm.current;
    final textTheme = Theme.of(context).textTheme;
    const ink = BlueprintColors.plateDeep; // dark text on light clay

    final face = revealed
        ? _ClaySlab(
            key: ValueKey('back-${vm.index}'),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.info.prompt, style: textTheme.headlineSmall?.copyWith(color: ink)),
                  const SizedBox(height: Spacing.md),
                  Text(
                    card.info.answer.isEmpty ? 'Pas encore de définition.' : card.info.answer,
                    style: textTheme.bodyLarge?.copyWith(color: ink),
                  ),
                  if (card.excerpt != null) ...[
                    const SizedBox(height: Spacing.md),
                    Text(
                      'SOURCE : « ${card.excerpt} »',
                      style: textTheme.labelSmall?.copyWith(color: ink.withValues(alpha: 0.75)),
                    ),
                  ],
                ],
              ),
            ),
          )
        : _ClaySlab(
            key: ValueKey('front-${vm.index}'),
            child: Center(
              child: Text(
                card.info.prompt,
                textAlign: TextAlign.center,
                style: textTheme.displayMedium?.copyWith(color: ink),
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

class _ClaySlab extends StatelessWidget {
  const _ClaySlab({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 220, maxHeight: 420),
      padding: const EdgeInsets.all(Spacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.card),
        boxShadow: ClayDepth.shadow,
        // Light clay with the top highlight, and a darker lip at the bottom.
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.5, 0.97, 1],
          colors: [
            Color.alphaBlend(ClayColors.highlight, ClayColors.butter),
            ClayColors.butter,
            ClayColors.butter,
            Color.lerp(ClayColors.butter, Colors.black, 0.25)!,
          ],
        ),
      ),
      child: child,
    );
  }
}

/// À revoir · Difficile · Bien · Facile, each with the wait it would give.
/// Laid out 2 × 2 so each clay button stays big enough on a phone.
class _GradeButtons extends StatelessWidget {
  const _GradeButtons({required this.vm});

  final ReviewSessionViewModel vm;

  @override
  Widget build(BuildContext context) {
    Widget button(Grade grade) => Expanded(
          child: Column(
            children: [
              ClayButton(
                label: grade.label,
                variant: grade == Grade.good ? ClayButtonVariant.primary : ClayButtonVariant.secondary,
                expand: true,
                onPressed: vm.saving ? null : () => vm.grade(grade),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                _intervalLabel(vm.nextIntervalDays(grade)),
                semanticsLabel: 'Prochaine révision dans ${vm.nextIntervalDays(grade)} jours',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        );

    return Column(
      children: [
        Row(children: [button(Grade.again), const SizedBox(width: Spacing.md), button(Grade.hard)]),
        const SizedBox(height: Spacing.md),
        Row(children: [button(Grade.good), const SizedBox(width: Spacing.md), button(Grade.easy)]),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewSessionViewModel>();
    final textTheme = Theme.of(context).textTheme;
    final count = vm.outcomes.length;
    return ListView(
      children: [
        const SizedBox(height: Spacing.xl),
        Text('Session terminée', style: textTheme.displayLarge),
        const SizedBox(height: Spacing.sm),
        Text(
          '$count ${_plural(count, 'concept révisé', 'concepts révisés')} · '
          '${vm.movedUp} ${_plural(vm.movedUp, 'monte', 'montent')} · '
          '${vm.movedDown} ${_plural(vm.movedDown, 'redescend', 'redescendent')}',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: Spacing.xl),
        PlateCard(
          caption: 'Ce qui a bougé',
          child: Column(
            children: [
              for (final o in vm.outcomes)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                  child: Row(
                    children: [
                      Expanded(child: Text(o.conceptName)),
                      Text(o.grade.label, style: textTheme.bodySmall),
                      const SizedBox(width: Spacing.md),
                      Text('BOX ${o.fromBox} → ${o.toBox}', style: textTheme.labelMedium),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.xl),
        ClayButton(
          label: 'Retour à Aujourd\'hui',
          expand: true,
          onPressed: () => context.go(Routes.today),
        ),
      ],
    );
  }
}
