import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept_status.dart';
import '../../../core/domain/exam.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/concept_status_style.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/status_chip.dart';
import '../../../core/ui/status_message.dart';
import '../../library/presentation/concept_form_sheet.dart';
import 'today_view_model.dart';

/// « Liste · Aujourd'hui »: how many planets are due, the button to start, then
/// every planet (due ones first, by priority), filterable by status.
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

String _capitalized(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

class _TodayView extends StatelessWidget {
  const _TodayView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TodayViewModel>();
    return AppScaffold(
      caption: _capitalized(_dateFormat.format(vm.now)),
      title: "Aujourd'hui",
      actions: [
        HeaderButton(
          icon: Icons.explore_outlined,
          tooltip: 'Mode Ciel',
          onPressed: () => context.push(Routes.skyMode),
        ),
      ],
      body: switch (vm) {
        _ when vm.error != null =>
          const StatusMessage.error(message: 'Impossible de charger ta journée.'),
        _ when vm.isLoading => const Center(child: CircularProgressIndicator()),
        _ when !vm.hasConcepts => const _NoConcept(),
        _ => _content(context, vm),
      },
    );
  }

  Widget _content(BuildContext context, TodayViewModel vm) {
    final items = vm.visibleItems;
    return ListView(
      // Bottom padding: room for the floating tab bar (and the phone's navigation bar).
      padding: EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, MediaQuery.paddingOf(context).bottom + Spacing.xl),
      children: [
        if (vm.examsSoon.isNotEmpty) _ExamChips(exams: vm.examsSoon),
        _Hero(vm: vm),
        const SizedBox(height: Spacing.lg),
        _Filters(vm: vm),
        const SizedBox(height: Spacing.sm),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.xl),
            child: Text('Aucune planète dans ce filtre.', style: Theme.of(context).textTheme.bodyMedium),
          ),
        for (final item in items) _Row(item: item),
      ],
    );
  }
}

/// « 4 planètes à revoir · Environ 8 min · la plus prioritaire : … · Commencer ».
class _Hero extends StatelessWidget {
  const _Hero({required this.vm});

  final TodayViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final due = vm.dueItems;
    final next = vm.nextDue;
    final cluster = (due.isEmpty ? vm.allItems : due).take(3).toList();
    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: palette.surfaceStrong,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: palette.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // A little cluster of the first due planets.
              SizedBox(
                width: 68,
                height: 40,
                child: ExcludeSemantics(
                  child: Stack(
                    children: [
                      for (final (i, item) in cluster.indexed)
                        Positioned(
                          left: i * 16.0,
                          top: i.isOdd ? 6 : 0,
                          child: ClayPlanet(params: item.params, status: item.status, size: 34),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      due.isEmpty
                          ? 'Rien à revoir'
                          : '${due.length} planète${due.length >= 2 ? 's' : ''} à revoir',
                      style: textTheme.titleLarge,
                    ),
                    if (due.isNotEmpty)
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(text: 'Environ ${vm.sessionMinutes} min · la plus prioritaire : '),
                          TextSpan(
                            text: due.first.info.concept.name,
                            style: serifItalic(textTheme.bodyMedium).copyWith(fontSize: 15),
                          ),
                        ]),
                        style: textTheme.bodySmall,
                      )
                    else if (next != null)
                      Text('Prochaine révision : ${_dateFormat.format(next)}', style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          if (due.isNotEmpty) ...[
            const SizedBox(height: Spacing.lg),
            ClayButton(
              label: 'Commencer · ${vm.sessionMinutes} min',
              expand: true,
              onPressed: () => context.push(Routes.review),
            ),
          ],
        ],
      ),
    );
  }
}

/// « Examen Réseaux IP · J-5 »: one chip per exam in the next 14 days; a tap
/// starts that course's « Révision d'examen ».
class _ExamChips extends StatelessWidget {
  const _ExamChips({required this.exams});

  final List<ExamSoon> exams;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          for (final exam in exams)
            Semantics(
              label: 'Examen ${exam.course.name} ${examCountdownSpoken(exam.days)}. '
                  'Lancer la révision d\'examen',
              button: true,
              excludeSemantics: true,
              child: ActionChip(
                avatar: const Icon(Icons.event_outlined, size: 18),
                label: Text(examChipLabel(exam.course.name, exam.days)),
                onPressed: () => context.push(Routes.reviewExam(exam.course.id)),
              ),
            ),
        ],
      ),
    );
  }
}

/// « Toutes 12 · À revoir 2 · Fragiles 4 · … »
class _Filters extends StatelessWidget {
  const _Filters({required this.vm});

  final TodayViewModel vm;

  static const _order = [
    (ConceptStatus.due, 'À revoir'),
    (ConceptStatus.fragile, 'Fragiles'),
    (ConceptStatus.fresh, 'Nouveaux'),
    (ConceptStatus.stable, 'Stables'),
    (ConceptStatus.none, 'À jour'),
  ];

  @override
  Widget build(BuildContext context) {
    final counts = vm.counts;
    final total = counts.values.fold(0, (a, b) => a + b);
    Widget chip(String label, int count, ConceptStatus? status) => Padding(
          padding: const EdgeInsets.only(right: Spacing.sm),
          child: ChoiceChip(
            label: Text('$label  $count'),
            selected: vm.filter == status,
            showCheckmark: false,
            onSelected: (_) => vm.setFilter(status),
          ),
        );
    return SizedBox(
      height: Sizes.minTapTarget + 4,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          chip('Toutes', total, null),
          for (final (status, label) in _order)
            if ((counts[status] ?? 0) > 0) chip(label, counts[status]!, status),
        ],
      ),
    );
  }
}

/// « Modèle OSI · Réseaux · sèche · 29 % › » in the mockup, with honest words.
class _Row extends StatelessWidget {
  const _Row({required this.item});

  final TodayItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final subtitle = item.courseNames.isEmpty
        ? item.status.label.toLowerCase()
        : item.courseNames.join(' · ');
    return InkWell(
      onTap: () => context.push(Routes.concept(item.info.concept.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        child: Row(
          children: [
            ClayPlanet(params: item.params, status: item.status, size: 40),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.info.concept.name,
                    style: serifItalic(textTheme.titleLarge).copyWith(fontSize: 18),
                  ),
                  Text(subtitle, style: textTheme.bodySmall),
                  // Why it is due (honest, never « tu as oublié »).
                  if (item.isDue)
                    Text(item.reason, style: textTheme.bodySmall?.copyWith(color: palette.text)),
                ],
              ),
            ),
            StatusChip(status: item.status, compact: true),
            Icon(Icons.chevron_right, color: palette.textMuted),
          ],
        ),
      ),
    );
  }
}

class _NoConcept extends StatelessWidget {
  const _NoConcept();

  @override
  Widget build(BuildContext context) {
    return StatusMessage(
      icon: Icons.blur_circular,
      message: 'Rien à revoir. Ajoute un concept ou explore ta galaxie.',
      actionLabel: 'Ajouter un concept',
      onAction: () => showConceptForm(context),
    );
  }
}
