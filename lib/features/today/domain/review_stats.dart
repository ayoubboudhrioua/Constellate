// The two numbers of the Today stats strip, from the dates of past reviews.
// Pure Dart with an injected `now`, so tests can pick any day.

/// « RÉVISÉS 7J »: how many answers were given in the last [days] days.
int reviewsInLastDays(List<DateTime> reviewDates, DateTime now, {int days = 7}) {
  final since = now.subtract(Duration(days: days));
  return reviewDates.where((d) => d.isAfter(since) && !d.isAfter(now)).length;
}

/// « SÉRIE »: how many calendar days in a row have at least one review,
/// counting back from today. A streak is still alive if the last review was
/// yesterday (today is not over yet).
int streakDays(List<DateTime> reviewDates, DateTime now) {
  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  final days = {for (final d in reviewDates) day(d)};

  var cursor = day(now);
  if (!days.contains(cursor)) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1); // yesterday
    if (!days.contains(cursor)) return 0;
  }
  var streak = 0;
  while (days.contains(cursor)) {
    streak++;
    // DateTime(y, m, d - 1) handles month and year boundaries.
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}
