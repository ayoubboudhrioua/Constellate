import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/tokens.dart';
import '../domain/grade.dart';
import 'scheduler_demo_view_model.dart';

/// Demo of the `scheduler` snippet: grade one concept, move a fake clock,
/// and watch its Leitner box and due date change.
class SchedulerDemoScreen extends StatelessWidget {
  const SchedulerDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SchedulerDemoViewModel(),
      child: const _SchedulerDemoView(),
    );
  }
}

extension on Grade {
  String get label => switch (this) {
        Grade.again => 'À revoir',
        Grade.hard => 'Difficile',
        Grade.good => 'Bien',
        Grade.easy => 'Facile',
      };
}

/// `<1 J` for "same day", otherwise `3 J`.
String _intervalLabel(int days) => days == 0 ? '<1 J' : '$days J';

final DateFormat _dateFormat = DateFormat('dd/MM HH:mm');

class _SchedulerDemoView extends StatelessWidget {
  const _SchedulerDemoView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SchedulerDemoViewModel>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Planificateur')),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.screen),
        children: [
          // Fake clock.
          Row(
            children: [
              Expanded(
                child: Text(
                  'HORLOGE · J+${vm.dayOf(vm.now)} · ${_dateFormat.format(vm.now)}',
                  style: textTheme.labelMedium,
                ),
              ),
              OutlinedButton.icon(
                onPressed: vm.advanceOneDay,
                icon: const Icon(Icons.update),
                label: const Text('+1 jour'),
              ),
            ],
          ),
          const SizedBox(height: Spacing.lg),
          _ConceptCard(vm: vm),
          const SizedBox(height: Spacing.lg),
          // Grade buttons, each with the interval it would give.
          Row(
            children: [
              for (final grade in Grade.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: Sizes.clayButtonHeight,
                          child: FilledButton(
                            // TODO(mvp): use ClayButton from design_kit.
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: () => vm.grade(grade),
                            child: Text(grade.label, textAlign: TextAlign.center),
                          ),
                        ),
                        const SizedBox(height: Spacing.xs),
                        Text(
                          _intervalLabel(vm.nextIntervalDays(grade)),
                          style: textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Spacing.xl),
          Text('JOURNAL', style: textTheme.labelMedium),
          const SizedBox(height: Spacing.sm),
          if (vm.entries.isEmpty)
            Text('Aucune révision pour l\'instant.', style: textTheme.bodySmall),
          for (final entry in vm.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
              child: Text(
                'J+${vm.dayOf(entry.event.reviewedAt)} · '
                '${entry.event.grade.label.toUpperCase()} → '
                'BOX ${entry.stateAfter.box} · '
                'DUE J+${vm.dayOf(entry.stateAfter.dueAt)} '
                '(${_dateFormat.format(entry.stateAfter.dueAt)})',
                style: textTheme.labelSmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _ConceptCard extends StatelessWidget {
  const _ConceptCard({required this.vm});

  final SchedulerDemoViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = vm.state;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CONCEPT · RÉSEAUX IP', style: textTheme.labelSmall),
            const SizedBox(height: Spacing.sm),
            Text('OSPF', style: textTheme.headlineMedium),
            const SizedBox(height: Spacing.md),
            Text(
              'BOX ${state.box} · DUE J+${vm.dayOf(state.dueAt)} · LAPSES ${state.lapses}',
              style: textTheme.labelMedium,
            ),
            const SizedBox(height: Spacing.md),
            // Status: always icon + text, never color alone.
            Row(
              children: [
                Icon(
                  vm.isDue ? Icons.schedule : Icons.check_circle_outline,
                  color: vm.isDue ? StatusColors.due : StatusColors.stable,
                  size: 20,
                ),
                const SizedBox(width: Spacing.sm),
                Text(vm.isDue ? 'À revoir' : 'Pas encore dû'),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Text(vm.reason, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
