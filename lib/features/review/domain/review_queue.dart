import 'dart:math';

import 'concept_review_info.dart';

/// A session is meant to take about 2 minutes: at most this many cards.
const int maxCardsPerSession = 10;

/// The concepts due at [now], most important first (the Today list and the
/// review session use the same order).
///
/// Order: priority score P (highest first), then the oldest due date, then the
/// name, so the order is always the same for the same data.
List<ConceptReviewInfo> dueQueue(
  List<ConceptReviewInfo> infos,
  DateTime now, {
  int? limit,
}) {
  final due = [
    for (final info in infos)
      if (info.isDueAt(now)) (info: info, priority: info.priorityAt(now).total),
  ];
  due.sort((a, b) {
    final byPriority = b.priority.compareTo(a.priority);
    if (byPriority != 0) return byPriority;
    final byDue = a.info.schedule.dueAt.compareTo(b.info.schedule.dueAt);
    if (byDue != 0) return byDue;
    return a.info.concept.normalizedName.compareTo(b.info.concept.normalizedName);
  });
  final ordered = [for (final d in due) d.info];
  return limit == null || ordered.length <= limit ? ordered : ordered.sublist(0, limit);
}

/// About how long [cards] cards take (≈ 15 s each), for the « Réviser · 2 min »
/// labels. Always at least 1 minute.
int estimatedMinutes(int cards) => cards <= 0 ? 0 : max(1, (cards * 15 / 60).ceil());
