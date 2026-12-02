import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/settings/reminder_settings.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/surface_card.dart';
import '../../reminders/domain/reminder_notifier.dart';
import '../../reminders/domain/reminder_plan.dart';
import '../../review/domain/concept_review_info.dart';
import '../../review/domain/review_repository.dart';

/// Réglages → « Rappels »: the daily reminder switch (with what the next
/// reminder will say), its time and its days.
class RemindersCard extends StatefulWidget {
  const RemindersCard({super.key});

  @override
  State<RemindersCard> createState() => _RemindersCardState();
}

class _RemindersCardState extends State<RemindersCard> {
  // Created once: rebuilding the card must not open a new database stream.
  late final Stream<List<ConceptReviewInfo>> _infos = context.read<ReviewRepository>().watchReviewInfos();

  static const _days = [
    (1, 'L', 'Lundi'),
    (2, 'M', 'Mardi'),
    (3, 'M', 'Mercredi'),
    (4, 'J', 'Jeudi'),
    (5, 'V', 'Vendredi'),
    (6, 'S', 'Samedi'),
    (7, 'D', 'Dimanche'),
  ];

  Future<void> _switch(AppSettings settings, bool on) async {
    if (!on) return settings.setReminder(settings.reminder.copyWith(enabled: false));
    // The permission is asked only now, when the student wants reminders.
    final messenger = ScaffoldMessenger.of(context);
    final allowed = await context.read<ReminderNotifier>().requestPermission();
    if (!allowed) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Notifications refusées : autorise-les dans les réglages du téléphone.'),
      ));
      return;
    }
    await settings.setReminder(settings.reminder.copyWith(enabled: true));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final reminder = settings.reminder;
    final now = context.read<Clock>();
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      caption: 'Rappels',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder(
            stream: _infos,
            builder: (context, snapshot) {
              final infos = snapshot.data;
              final String subtitle;
              if (!reminder.enabled) {
                subtitle = 'Un rappel par jour, à l\'heure choisie, seulement s\'il y a quelque chose à revoir.';
              } else if (infos == null) {
                subtitle = 'Chaque jour choisi à ${reminder.timeLabel}.';
              } else {
                subtitle = reminderPreview(planReminders(settings: reminder, infos: infos, now: now()));
              }
              return SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Rappel quotidien'),
                subtitle: Text(subtitle),
                value: reminder.enabled,
                onChanged: (on) => _switch(settings, on),
              );
            },
          ),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final (hour, minute) in ReminderSettings.times)
                ChoiceChip(
                  label: Text(ReminderSettings(hour: hour, minute: minute).timeLabel),
                  selected: reminder.hour == hour && reminder.minute == minute,
                  showCheckmark: false,
                  onSelected: reminder.enabled
                      ? (_) => settings.setReminder(reminder.copyWith(hour: hour, minute: minute))
                      : null,
                ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (day, letter, name) in _days)
                _DayButton(
                  letter: letter,
                  name: name,
                  selected: reminder.weekdays.contains(day),
                  onTap: reminder.enabled
                      ? () => settings.setReminder(reminder.copyWith(
                            weekdays: reminder.weekdays.contains(day)
                                ? ({...reminder.weekdays}..remove(day))
                                : {...reminder.weekdays, day},
                          ))
                      : null,
                ),
            ],
          ),
          if (reminder.enabled && reminder.weekdays.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.sm),
              child: Text('Aucun jour choisi : pas de rappel.', style: textTheme.bodySmall),
            ),
        ],
      ),
    );
  }
}

/// « L », « M », … a round toggle; the screen reader says « Lundi, sélectionné ».
class _DayButton extends StatelessWidget {
  const _DayButton({required this.letter, required this.name, required this.selected, required this.onTap});

  final String letter;
  final String name;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onTap != null;
    return Semantics(
      label: name,
      button: true,
      selected: selected,
      enabled: enabled,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: Sizes.minTapTarget / 2,
        child: SizedBox.square(
          dimension: Sizes.minTapTarget,
          child: Center(
            child: AnimatedContainer(
              duration: Motion.short,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? Brand.white : Colors.transparent,
                border: Border.all(color: selected ? Brand.white : palette.surfaceBorder),
              ),
              child: Text(
                letter,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: selected ? Brand.navy : palette.textMuted,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
