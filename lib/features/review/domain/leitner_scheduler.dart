import 'dart:math';

import '../../../core/domain/grade.dart';
import 'schedule_state.dart';

/// Deterministic Leitner scheduler, algoVersion "leitner-v1" (see "Review rules" in README.md).
///
/// The clock is injected (`now`), so tests can pretend days have passed
/// without waiting: `LeitnerScheduler(now: () => fakeDate)`.
class LeitnerScheduler {
  LeitnerScheduler({required this.now});

  static const String algoVersion = 'leitner-v1';
  static const int minBox = 1;
  static const int maxBox = 5;

  /// Days until the next review for each box: box1 = 0 (same day), box2 = 1,
  /// box3 = 3, box4 = 7, box5 = 14. Index 0 is box 1.
  static const List<int> intervalDays = [0, 1, 3, 7, 14];

  /// The injected clock.
  final DateTime Function() now;

  static int intervalForBox(int box) => intervalDays[box - 1];

  /// A new concept starts in box 1 and is due right now.
  ScheduleState start(String reviewItemId) => ScheduleState(
        reviewItemId: reviewItemId,
        box: minBox,
        dueAt: now(),
        lapses: 0,
        algoVersion: algoVersion,
      );

  /// Returns the new state after the student answered [grade]. [state] is not modified.
  ScheduleState apply(ScheduleState state, Grade grade) {
    final reviewedAt = now();
    final (box, days) = _next(state.box, grade);
    return ScheduleState(
      reviewItemId: state.reviewItemId,
      box: box,
      dueAt: reviewedAt.add(Duration(days: days)),
      lastReviewedAt: reviewedAt,
      lapses: grade == Grade.again ? state.lapses + 1 : state.lapses,
      algoVersion: algoVersion,
    );
  }

  /// Days until the next review if [grade] is chosen while in [box].
  /// Used for the small labels under the grade buttons (`<1 J`, `1 J`, `3 J`...).
  int nextIntervalDays(int box, Grade grade) => _next(box, grade).$2;

  bool isDue(ScheduleState state) => !state.dueAt.isAfter(now());

  /// The whole algorithm: (current box, grade) -> (new box, days until due).
  (int, int) _next(int box, Grade grade) {
    switch (grade) {
      case Grade.again:
        // Back to box 1, review again the same day.
        return (minBox, intervalForBox(minBox));
      case Grade.hard:
        // Same box, half the interval (whole days, rounded down), at least 1 day.
        return (box, max(1, intervalForBox(box) ~/ 2));
      case Grade.good:
        final newBox = min(box + 1, maxBox);
        return (newBox, intervalForBox(newBox));
      case Grade.easy:
        final newBox = min(box + 2, maxBox);
        return (newBox, intervalForBox(newBox));
    }
  }
}
