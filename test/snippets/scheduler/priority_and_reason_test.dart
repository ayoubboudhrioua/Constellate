import 'package:constellate/snippets/scheduler/domain/grade.dart';
import 'package:constellate/snippets/scheduler/domain/leitner_scheduler.dart';
import 'package:constellate/snippets/scheduler/domain/priority.dart';
import 'package:constellate/snippets/scheduler/domain/review_log.dart';
import 'package:constellate/snippets/scheduler/domain/review_reason.dart';
import 'package:constellate/snippets/scheduler/domain/schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime now = DateTime(2026, 12, 1, 9);

ScheduleState state({
  int box = 2,
  required DateTime dueAt,
  bool reviewedBefore = true,
}) =>
    ScheduleState(
      reviewItemId: 'item',
      box: box,
      dueAt: dueAt,
      lapses: 0,
      algoVersion: LeitnerScheduler.algoVersion,
      lastReviewedAt: reviewedBefore ? dueAt.subtract(const Duration(days: 1)) : null,
    );

void main() {
  group('priority score', () {
    test('weights sum to 1, so P stays between 0 and 1', () {
      const sum = Priority.weightUrgency +
          Priority.weightImportance +
          Priority.weightFragility +
          Priority.weightPrerequisite +
          Priority.weightFlag;
      expect(sum, closeTo(1, 1e-9));

      final max = Priority.score(
        PriorityInput(
          dueAt: now.subtract(const Duration(days: 30)),
          importance: 5, // out of range on purpose: gets clamped
          recentGrades: List.filled(5, Grade.again),
          prerequisiteOutDegree: 10,
          flagged: true,
        ),
        now,
      );
      expect(max.total, closeTo(1, 1e-9));
    });

    test('each factor is normalized 0–1', () {
      final score = Priority.score(
        PriorityInput(
          dueAt: now.subtract(const Duration(days: 7)),
          importance: 0.5,
          recentGrades: const [Grade.good, Grade.hard, Grade.again],
          prerequisiteOutDegree: 3,
        ),
        now,
      );
      expect(score.urgency, 1); // 7 days overdue = full urgency
      expect(score.importance, 0.5);
      expect(score.fragility, closeTo(2 / 5, 1e-9));
      expect(score.prerequisite, 1);
      expect(score.flag, 0);
    });

    test('not yet due means zero urgency', () {
      final score = Priority.score(
        PriorityInput(dueAt: now.add(const Duration(days: 2)), importance: 0),
        now,
      );
      expect(score.urgency, 0);
      expect(score.total, 0);
    });

    test('orders 3 sample items: overdue fragile > important > fresh', () {
      final items = {
        'Masque de sous-réseau': PriorityInput(
          dueAt: now,
          importance: 0.3,
        ),
        'OSPF': PriorityInput(
          dueAt: now.subtract(const Duration(days: 4)),
          importance: 0.6,
          recentGrades: const [Grade.again, Grade.hard, Grade.good],
        ),
        'Table de routage': PriorityInput(
          dueAt: now.subtract(const Duration(days: 1)),
          importance: 0.9,
          prerequisiteOutDegree: 1,
        ),
      };

      final ordered = items.keys.toList()
        ..sort((a, b) => Priority.score(items[b]!, now)
            .total
            .compareTo(Priority.score(items[a]!, now).total));

      expect(ordered, ['OSPF', 'Table de routage', 'Masque de sous-réseau']);
    });

    test('only the last 5 grades count for fragility', () {
      final grades = [Grade.again, Grade.again, ...List.filled(5, Grade.good)];
      expect(Priority.difficultRecalls(grades), 0);
      expect(Priority.isFragile(grades), isFalse);
      expect(Priority.isFragile([Grade.hard, Grade.good, Grade.again]), isTrue);
    });
  });

  group('reason strings', () {
    test('due today with 2 difficult recalls', () {
      expect(
        reviewReason(
          state: state(dueAt: now),
          now: now,
          recentGrades: const [Grade.hard, Grade.good, Grade.again],
        ),
        "À revoir aujourd'hui : 2 rappels difficiles récemment",
      );
    });

    test('overdue, singular and plural days', () {
      expect(
        reviewReason(state: state(dueAt: now.subtract(const Duration(days: 1))), now: now),
        'En retard de 1 jour : boîte 2',
      );
      expect(
        reviewReason(state: state(dueAt: now.subtract(const Duration(days: 3))), now: now),
        'En retard de 3 jours : boîte 2',
      );
    });

    test('new concept', () {
      expect(
        reviewReason(state: state(box: 1, dueAt: now, reviewedBefore: false), now: now),
        "À revoir aujourd'hui : nouveau concept, première révision",
      );
    });

    test('flag beats everything else', () {
      expect(
        reviewReason(
          state: state(dueAt: now),
          now: now,
          recentGrades: const [Grade.again, Grade.again],
          flagged: true,
        ),
        "À revoir aujourd'hui : tu as demandé à le revoir",
      );
    });

    test('prerequisite of other concepts', () {
      expect(
        reviewReason(state: state(dueAt: now), now: now, prerequisiteOutDegree: 1),
        "À revoir aujourd'hui : prérequis de 1 autre concept",
      );
      expect(
        reviewReason(state: state(dueAt: now), now: now, prerequisiteOutDegree: 2),
        "À revoir aujourd'hui : prérequis de 2 autres concepts",
      );
    });

    test('not due yet', () {
      expect(
        reviewReason(state: state(dueAt: now.add(const Duration(days: 1))), now: now),
        'Prochaine révision demain',
      );
      expect(
        reviewReason(state: state(dueAt: now.add(const Duration(days: 7))), now: now),
        'Prochaine révision dans 7 jours',
      );
    });

    test('never uses guilt wording', () {
      final reason = reviewReason(
        state: state(dueAt: now.subtract(const Duration(days: 30))),
        now: now,
        recentGrades: List.filled(5, Grade.again),
      );
      expect(reason.toLowerCase(), isNot(contains('oublié')));
    });
  });

  group('review log', () {
    test('records events in order, append-only', () {
      var nextId = 0;
      final log = ReviewLog(newId: () => 'event-${nextId++}');
      log.record(reviewItemId: 'a', grade: Grade.good, reviewedAt: now);
      log.record(reviewItemId: 'b', grade: Grade.again, reviewedAt: now);
      log.record(reviewItemId: 'a', grade: Grade.hard, reviewedAt: now);

      expect(log.events.map((e) => e.id), ['event-0', 'event-1', 'event-2']);
      expect(log.recentGrades('a'), [Grade.good, Grade.hard]);
      expect(() => log.events.removeLast(), throwsUnsupportedError);
      expect(() => log.events.clear(), throwsUnsupportedError);
    });

    test('recentGrades keeps only the last 5, oldest first', () {
      final log = ReviewLog();
      for (final grade in [Grade.again, ...List.filled(4, Grade.good), Grade.easy]) {
        log.record(reviewItemId: 'a', grade: grade, reviewedAt: now);
      }
      expect(log.recentGrades('a'), [...List.filled(4, Grade.good), Grade.easy]);
    });
  });
}
