import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/domain/grade.dart';
import 'package:constellate/features/review/domain/concept_review_info.dart';
import 'package:constellate/features/review/domain/leitner_scheduler.dart';
import 'package:constellate/features/review/domain/review_queue.dart';
import 'package:constellate/features/review/domain/schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime now = DateTime(2026, 12, 2, 10);

ConceptReviewInfo info(
  String name, {
  required Duration dueAgo,
  double importance = 0.5,
  List<Grade> grades = const [],
  bool flagged = false,
}) =>
    ConceptReviewInfo(
      concept: Concept(id: name, name: name, definition: '', createdAt: now),
      reviewItemId: 'item-$name',
      prompt: name,
      answer: '',
      schedule: ScheduleState(
        reviewItemId: 'item-$name',
        box: 2,
        dueAt: now.subtract(dueAgo),
        lapses: 0,
        algoVersion: LeitnerScheduler.algoVersion,
        lastReviewedAt: now.subtract(const Duration(days: 10)),
      ),
      importance: importance,
      recentGrades: grades,
      flagged: flagged,
    );

void main() {
  test('only due concepts, highest priority first', () {
    final queue = dueQueue([
      info('Pas encore', dueAgo: const Duration(days: -2)),
      info('Important', dueAgo: Duration.zero, importance: 1),
      info('En retard', dueAgo: const Duration(days: 5)),
      info('Fragile', dueAgo: Duration.zero, grades: const [Grade.again, Grade.hard, Grade.again]),
    ], now);
    expect(queue.map((i) => i.concept.name), ['En retard', 'Important', 'Fragile']);
  });

  test('equal priorities: oldest due date, then name', () {
    final queue = dueQueue([
      info('B', dueAgo: Duration.zero),
      info('A', dueAgo: Duration.zero),
    ], now);
    expect(queue.map((i) => i.concept.name), ['A', 'B']);
  });

  test('a session takes at most 10 cards', () {
    final many = [for (var i = 0; i < 25; i++) info('C$i', dueAgo: Duration(hours: i))];
    expect(dueQueue(many, now, limit: maxCardsPerSession), hasLength(10));
    expect(dueQueue(many, now), hasLength(25));
  });
}
