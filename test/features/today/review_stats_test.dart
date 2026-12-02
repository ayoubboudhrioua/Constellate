import 'package:constellate/features/today/domain/review_stats.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime now = DateTime(2026, 12, 2, 10);
DateTime daysAgo(int d, [int hour = 9]) => DateTime(2026, 12, 2 - d, hour);

void main() {
  group('reviews in the last 7 days', () {
    test('counts answers newer than 7 days, not older, not in the future', () {
      final dates = [daysAgo(0), daysAgo(1), daysAgo(6), daysAgo(8), now.add(const Duration(hours: 1))];
      expect(reviewsInLastDays(dates, now), 3);
    });

    test('no review: 0', () => expect(reviewsInLastDays(const [], now), 0));
  });

  group('streak', () {
    test('consecutive days ending today', () {
      expect(streakDays([daysAgo(0), daysAgo(1), daysAgo(1, 20), daysAgo(2)], now), 3);
    });

    test('still alive if the last review was yesterday', () {
      expect(streakDays([daysAgo(1), daysAgo(2)], now), 2);
    });

    test('broken by a missing day', () {
      expect(streakDays([daysAgo(0), daysAgo(2), daysAgo(3)], now), 1);
      expect(streakDays([daysAgo(2), daysAgo(3)], now), 0);
    });

    test('crosses a month boundary', () {
      final firstOfMonth = DateTime(2026, 12, 1, 9);
      expect(
        streakDays([firstOfMonth, DateTime(2026, 11, 30, 9), DateTime(2026, 11, 29, 9)],
            DateTime(2026, 12, 1, 18)),
        3,
      );
    });
  });
}
