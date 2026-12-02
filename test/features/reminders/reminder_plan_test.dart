import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/settings/reminder_settings.dart';
import 'package:constellate/features/reminders/domain/reminder_notifier.dart';
import 'package:constellate/features/reminders/domain/reminder_plan.dart';
import 'package:constellate/features/reminders/domain/reminder_scheduler.dart';
import 'package:constellate/features/review/domain/concept_review_info.dart';
import 'package:constellate/features/review/domain/leitner_scheduler.dart';
import 'package:constellate/features/review/domain/schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Wednesday 2 December 2026, 10:00.
final DateTime now = DateTime(2026, 12, 2, 10);

ConceptReviewInfo info(String name, {required DateTime dueAt, List<String> courseIds = const []}) =>
    ConceptReviewInfo(
      concept: Concept(id: name, name: name, definition: '', createdAt: now),
      reviewItemId: 'item-$name',
      prompt: name,
      answer: '',
      schedule: ScheduleState(
        reviewItemId: 'item-$name',
        box: 2,
        dueAt: dueAt,
        lapses: 0,
        algoVersion: LeitnerScheduler.algoVersion,
        lastReviewedAt: now.subtract(const Duration(days: 3)),
      ),
      importance: 0.5,
      recentGrades: const [],
      flagged: false,
      courseIds: courseIds,
    );

const on = ReminderSettings(enabled: true, hour: 18, minute: 0);

class RecordingNotifier implements ReminderNotifier {
  final plans = <List<PlannedReminder>>[];
  bool fail = false;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> replaceAll(List<PlannedReminder> plan) async {
    if (fail) throw StateError('plugin error');
    plans.add(plan);
  }
}

void main() {
  group('ReminderSettings', () {
    test('saved as text and read back', () {
      const s = ReminderSettings(enabled: true, hour: 7, minute: 30, weekdays: {1, 3, 5});
      expect(s.encode(), 'on|07:30|1,3,5');
      expect(ReminderSettings.decode(s.encode()), s);
    });

    test('missing or damaged text gives the defaults (off, 18:00, every day)', () {
      for (final text in [null, '', 'on|25:00|1', 'nonsense']) {
        expect(ReminderSettings.decode(text), const ReminderSettings());
      }
      expect(const ReminderSettings().weekdays, hasLength(7));
    });
  });

  group('planReminders', () {
    final dueNow = [info('Table de routage', dueAt: now)];

    test('switched off, or no day chosen: no reminder', () {
      expect(planReminders(settings: const ReminderSettings(), infos: dueNow, now: now), isEmpty);
      expect(
        planReminders(settings: on.copyWith(weekdays: {}), infos: dueNow, now: now),
        isEmpty,
      );
    });

    test('one reminder a day at the chosen time, starting today if it is still ahead', () {
      final plan = planReminders(settings: on, infos: dueNow, now: now);
      expect(plan.first.at, DateTime(2026, 12, 2, 18));
      expect(plan[1].at, DateTime(2026, 12, 3, 18));
      expect(plan, hasLength(reminderHorizonDays + 1));
      expect(plan.first.id, 20261202);
    });

    test('a time already passed today starts tomorrow', () {
      final plan = planReminders(settings: on.copyWith(hour: 7, minute: 30), infos: dueNow, now: now);
      expect(plan.first.at, DateTime(2026, 12, 3, 7, 30));
    });

    test('only the chosen weekdays', () {
      // Wednesday 2 Dec: Monday (1) and Friday (5) only.
      final plan = planReminders(settings: on.copyWith(weekdays: {1, 5}), infos: dueNow, now: now);
      expect(plan.map((r) => r.at.weekday).toSet(), {1, 5});
      expect(plan.first.at, DateTime(2026, 12, 4, 18)); // Friday
    });

    test('names the most urgent concept and the time it takes', () {
      final plan = planReminders(settings: on, infos: dueNow, now: now);
      expect(plan.first.title, '1 planète à revoir');
      expect(plan.first.body, 'Table de routage : 1 min ?');
      expect(reminderPreview(plan), '« Table de routage : 1 min ? »');
    });

    test('honest: no reminder on days when nothing will be due', () {
      final later = [info('OSPF', dueAt: DateTime(2026, 12, 5, 9))];
      final plan = planReminders(settings: on, infos: later, now: now);
      expect(plan.first.at, DateTime(2026, 12, 5, 18)); // nothing before Saturday
      expect(planReminders(settings: on, infos: const [], now: now), isEmpty);
      expect(reminderPreview(const []), 'Rien à revoir sur les prochains jours');
    });

    test('counts what will be due at that moment', () {
      final infos = [
        info('Table de routage', dueAt: now),
        info('OSPF', dueAt: DateTime(2026, 12, 3, 12)),
      ];
      final plan = planReminders(settings: on, infos: infos, now: now);
      expect(plan[0].title, '1 planète à revoir'); // today 18:00
      expect(plan[1].title, '2 planètes à revoir'); // tomorrow 18:00
    });
  });

  group('ReminderScheduler', () {
    test('plans once the reviews are loaded, then again when the settings change', () async {
      final notifier = RecordingNotifier();
      final infos = Stream.value([info('Table de routage', dueAt: now)]);
      final scheduler = ReminderScheduler(infos: infos, settings: on, notifier: notifier, now: () => now);
      addTearDown(scheduler.dispose);
      await Future<void>.delayed(Duration.zero);
      await scheduler.idle;
      expect(notifier.plans, hasLength(1));
      expect(notifier.plans.single.first.at, DateTime(2026, 12, 2, 18));

      scheduler.updateSettings(on.copyWith(hour: 21));
      await scheduler.idle;
      expect(notifier.plans.last.first.at, DateTime(2026, 12, 2, 21));

      scheduler.updateSettings(on.copyWith(enabled: false));
      await scheduler.idle;
      expect(notifier.plans.last, isEmpty); // switched off: everything cancelled
    });

    test('the same plan is not sent twice', () async {
      final notifier = RecordingNotifier();
      final scheduler = ReminderScheduler(
        infos: Stream.fromIterable([
          [info('Table de routage', dueAt: now)],
          [info('Table de routage', dueAt: now)],
        ]),
        settings: on,
        notifier: notifier,
        now: () => now,
      );
      addTearDown(scheduler.dispose);
      await Future<void>.delayed(Duration.zero);
      await scheduler.idle;
      expect(notifier.plans, hasLength(1));
    });

    test('a notification error never breaks the app; the next change tries again', () async {
      final notifier = RecordingNotifier()..fail = true;
      final scheduler = ReminderScheduler(
        infos: Stream.value([info('Table de routage', dueAt: now)]),
        settings: on,
        notifier: notifier,
        now: () => now,
      );
      addTearDown(scheduler.dispose);
      await Future<void>.delayed(Duration.zero);
      await scheduler.idle;
      expect(scheduler.applied, isNull);

      notifier.fail = false;
      scheduler.updateSettings(on.copyWith(hour: 21));
      await scheduler.idle;
      expect(scheduler.applied, isNotEmpty);
    });
  });
}
