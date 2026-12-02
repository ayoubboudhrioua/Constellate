import 'package:constellate/snippets/scheduler/domain/grade.dart';
import 'package:constellate/snippets/scheduler/domain/leitner_scheduler.dart';
import 'package:constellate/snippets/scheduler/domain/schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// A clock we control: tests move it forward instead of waiting.
class FakeClock {
  DateTime now = DateTime(2026, 12, 1, 9);
  void advanceDays(int days) => now = now.add(Duration(days: days));
}

void main() {
  late FakeClock clock;
  late LeitnerScheduler scheduler;

  setUp(() {
    clock = FakeClock();
    scheduler = LeitnerScheduler(now: () => clock.now);
  });

  ScheduleState inBox(int box, {int lapses = 0}) => ScheduleState(
        reviewItemId: 'item',
        box: box,
        dueAt: clock.now,
        lapses: lapses,
        algoVersion: LeitnerScheduler.algoVersion,
      );

  group('start', () {
    test('a new concept starts in box 1, due now, never reviewed', () {
      final state = scheduler.start('item');
      expect(state.box, 1);
      expect(state.dueAt, clock.now);
      expect(state.lapses, 0);
      expect(state.isNew, isTrue);
      expect(state.algoVersion, 'leitner-v1');
      expect(scheduler.isDue(state), isTrue);
    });
  });

  group('every grade from every box', () {
    // box -> (expected box, expected days until due) for each grade.
    const expected = {
      Grade.again: {1: (1, 0), 2: (1, 0), 3: (1, 0), 4: (1, 0), 5: (1, 0)},
      Grade.hard: {1: (1, 1), 2: (2, 1), 3: (3, 1), 4: (4, 3), 5: (5, 7)},
      Grade.good: {1: (2, 1), 2: (3, 3), 3: (4, 7), 4: (5, 14), 5: (5, 14)},
      Grade.easy: {1: (3, 3), 2: (4, 7), 3: (5, 14), 4: (5, 14), 5: (5, 14)},
    };

    for (final MapEntry(key: grade, value: byBox) in expected.entries) {
      for (final MapEntry(key: box, value: (newBox, days)) in byBox.entries) {
        test('${grade.name} from box $box -> box $newBox, due in $days d', () {
          final next = scheduler.apply(inBox(box), grade);
          expect(next.box, newBox);
          expect(next.dueAt, clock.now.add(Duration(days: days)));
          expect(next.lastReviewedAt, clock.now);
          expect(scheduler.nextIntervalDays(box, grade), days);
        });
      }
    }
  });

  group('box limits', () {
    test('good and easy never go above box 5', () {
      expect(scheduler.apply(inBox(5), Grade.good).box, 5);
      expect(scheduler.apply(inBox(4), Grade.easy).box, 5);
      expect(scheduler.apply(inBox(5), Grade.easy).box, 5);
    });

    test('again and hard never go below box 1', () {
      expect(scheduler.apply(inBox(1), Grade.again).box, 1);
      expect(scheduler.apply(inBox(1), Grade.hard).box, 1);
    });
  });

  group('lapses', () {
    test('again increments lapses', () {
      final next = scheduler.apply(inBox(4, lapses: 2), Grade.again);
      expect(next.lapses, 3);
    });

    test('hard, good and easy keep lapses unchanged', () {
      for (final grade in [Grade.hard, Grade.good, Grade.easy]) {
        expect(scheduler.apply(inBox(3, lapses: 2), grade).lapses, 2);
      }
    });
  });

  group('hard interval minimum', () {
    test('hard waits at least 1 day, even in box 1 (interval 0) and box 2 (1/2)', () {
      expect(scheduler.nextIntervalDays(1, Grade.hard), 1);
      expect(scheduler.nextIntervalDays(2, Grade.hard), 1);
    });
  });

  group('days passing (fake clock)', () {
    test('good in box 1: not due today, due tomorrow', () {
      final state = scheduler.apply(scheduler.start('item'), Grade.good);
      expect(scheduler.isDue(state), isFalse);

      clock.advanceDays(1);
      expect(scheduler.isDue(state), isTrue);
    });

    test('a full good streak climbs to box 5 over 25 days', () {
      var state = scheduler.start('item');
      var days = 0;
      while (state.box < 5) {
        state = scheduler.apply(state, Grade.good);
        final wait = state.dueAt.difference(clock.now).inDays;
        clock.advanceDays(wait);
        days += wait;
      }
      // Box 1 -> 2 -> 3 -> 4 -> 5 waits 1 + 3 + 7 + 14 days.
      expect(days, 25);
    });

    test('apply never changes the state it receives', () {
      final before = scheduler.start('item');
      scheduler.apply(before, Grade.easy);
      expect(before.box, 1);
      expect(before.isNew, isTrue);
    });
  });
}
