import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/plate_card.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/status_chip.dart';
import '../../../core/ui/status_message.dart';
import '../../library/presentation/concept_form_sheet.dart';
import '../../review/domain/review_queue.dart';
import 'today_view_model.dart';

/// « Aujourd'hui »: how many concepts are due, the button to start, then each
/// due concept with its honest reason, most important first.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TodayViewModel(
        reviews: context.read(),
        courses: context.read(),
        now: context.read<Clock>(),
      ),
      child: const _TodayView(),
    );
  }
}

final DateFormat _dateFormat = DateFormat('EEEE d MMMM', 'fr_FR');

class _TodayView extends StatelessWidget {
  const _TodayView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TodayViewModel>();
    return BlueprintScaffold(
      title: "Aujourd'hui",
      body: switch (vm) {
        _ when vm.error != null =>
          const StatusMessage.error(message: 'Impossible de charger ta journée.'),
        _ when vm.isLoading => const Center(child: CircularProgressIndicator()),
        _ => _content(context, vm),
      },
    );
  }

  Widget _content(BuildContext context, TodayViewModel vm) {
    final textTheme = Theme.of(context).textTheme;
    final items = vm.dueItems;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.screen, Spacing.xxl),
      children: [
        Text(vm.greeting, style: textTheme.displayLarge),
        Text(_dateFormat.format(vm.now).toUpperCase(), style: textTheme.labelMedium),
        const SizedBox(height: Spacing.xl),
        if (items.isEmpty)
          _EmptyDay(vm: vm)
        else ...[
          _Hero(items: items),
          const SizedBox(height: Spacing.lg),
          _Stats(vm: vm),
          const SizedBox(height: Spacing.xl),
          Text('PRIORITÉ ESTIMÉE', style: textTheme.labelMedium),
          const SizedBox(height: Spacing.sm),
          for (final item in items) _DueTile(item: item),
        ],
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.items});

  final List<TodayItem> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = items.length;
    return PlateCard(
      caption: 'Fig. 1 — À revoir',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count concept${count >= 2 ? 's' : ''} à revoir',
            style: textTheme.displayMedium,
          ),
          const SizedBox(height: Spacing.md),
          ExcludeSemantics(
            child: Wrap(
              spacing: Spacing.xs,
              children: [
                for (final item in items.take(8)) ClayPlanet(params: item.params, size: 28),
              ],
            ),
          ),
          if (count > maxCardsPerSession) ...[
            const SizedBox(height: Spacing.sm),
            Text(
              'Les $maxCardsPerSession plus prioritaires d\'abord.',
              style: textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: Spacing.lg),
          ClayButton(
            label: 'Commencer la révision (≈ 2 min)',
            icon: Icons.play_arrow_rounded,
            expand: true,
            onPressed: () => context.push(Routes.review),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.vm});

  final TodayViewModel vm;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    return Wrap(
      spacing: Spacing.xl,
      children: [
        Text(
          'RÉVISÉS 7J · ${vm.reviewedLast7Days}',
          semanticsLabel: '${vm.reviewedLast7Days} révisions ces 7 derniers jours',
          style: style,
        ),
        Text(
          'SÉRIE · ${vm.streak} J',
          semanticsLabel: 'Série de ${vm.streak} jours',
          style: style,
        ),
      ],
    );
  }
}

class _DueTile extends StatelessWidget {
  const _DueTile({required this.item});

  final TodayItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: Card(
        child: ListTile(
          leading: ClayPlanet(params: item.params, status: item.status, size: 44),
          title: Text(item.info.concept.name),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: Spacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: Spacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusChip(status: item.status, compact: true),
                    if (item.courseNames.isNotEmpty)
                      Text(
                        item.courseNames.map((n) => n.toUpperCase()).join(' · '),
                        style: textTheme.labelSmall,
                      ),
                  ],
                ),
                const SizedBox(height: Spacing.xs),
                Text(item.reason, style: textTheme.bodyMedium),
              ],
            ),
          ),
          onTap: () => context.push(Routes.concept(item.info.concept.id)),
        ),
      ),
    );
  }
}

/// Nothing due: a calm planet, the next due date, and two ways to go on.
class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.vm});

  final TodayViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final next = vm.nextDue;
    return Column(
      children: [
        const SizedBox(height: Spacing.xl),
        ClayPlanet(params: PlanetParams.fromId('constellate-calm'), size: 140),
        const SizedBox(height: Spacing.lg),
        Text(
          'Rien à revoir. Ajoute un concept ou explore ton ciel.',
          textAlign: TextAlign.center,
          style: textTheme.titleMedium,
        ),
        if (next != null) ...[
          const SizedBox(height: Spacing.sm),
          Text(
            'Prochaine révision : ${_dateFormat.format(next)}',
            style: textTheme.bodyMedium,
          ),
        ],
        if (vm.hasConcepts) ...[
          const SizedBox(height: Spacing.lg),
          _Stats(vm: vm),
        ],
        const SizedBox(height: Spacing.xl),
        ClayButton(
          label: 'Ajouter un concept',
          icon: Icons.add,
          expand: true,
          onPressed: () => showConceptForm(context),
        ),
        const SizedBox(height: Spacing.md),
        ClayButton(
          label: 'Explorer le ciel',
          variant: ClayButtonVariant.secondary,
          expand: true,
          onPressed: () => context.go(Routes.sky),
        ),
      ],
    );
  }
}
