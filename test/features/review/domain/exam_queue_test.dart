import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/domain/grade.dart';
import 'package:constellate/features/review/domain/concept_review_info.dart';
import 'package:constellate/features/review/domain/exam_queue.dart';
import 'package:constellate/features/review/domain/leitner_scheduler.dart';
import 'package:constellate/features/review/domain/schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime(2026, 12, 2, 10);

/// A concept of the course. [fresh] = never reviewed; [box]; [grades] = last answers.
ConceptReviewInfo info(String name, {bool fresh = false, int box = 2, List<Grade> grades = const [], bool due = false}) =>
    ConceptReviewInfo(
      concept: Concept(id: name, name: name, definition: '', createdAt: now),
      reviewItemId: 'item-$name',
      prompt: name,
      answer: '',
      schedule: ScheduleState(
        reviewItemId: 'item-$name',
        box: fresh ? 1 : box,
        // Due or not makes no difference to the exam order: every concept is in.
        dueAt: due ? now.subtract(const Duration(days: 1)) : now.add(const Duration(days: 5)),
        lapses: 0,
        algoVersion: LeitnerScheduler.algoVersion,
        lastReviewedAt: fresh ? null : now.subtract(const Duration(days: 3)),
      ),
      recentGrades: grades,
      courseIds: const ['c1'],
    );

List<String> names(List<ConceptReviewInfo> infos) => [for (final i in infos) i.concept.name];

void main() {
  test('never reviewed first, then fragile, then the lowest box; due or not', () {
    final queue = examQueue([
      info('Stable', box: 5),
      info('Boîte 3', box: 3, due: true),
      info('Fragile', box: 4, grades: const [Grade.again, Grade.good, Grade.hard]),
      info('Nouveau', fresh: true),
      info('Boîte 2', box: 2),
    ]);
    expect(names(queue), ['Nouveau', 'Fragile', 'Boîte 2', 'Boîte 3', 'Stable']);
  });

  test('one « Oublié » is not fragile (2 difficult answers in the last 5 are)', () {
    final queue = examQueue([
      info('Une erreur', box: 1, grades: const [Grade.again, Grade.good]),
      info('Deux erreurs', box: 3, grades: const [Grade.hard, Grade.again]),
    ]);
    expect(names(queue), ['Deux erreurs', 'Une erreur']);
  });

  test('inside a group: lowest box first, then by name (ignoring case)', () {
    final queue = examQueue([
      info('routage', box: 2),
      info('Métrique', box: 2),
      info('OSPF', box: 1),
      info('b-fragile', box: 3, grades: const [Grade.again, Grade.again]),
      info('a-fragile', box: 3, grades: const [Grade.hard, Grade.hard]),
    ]);
    expect(names(queue), ['a-fragile', 'b-fragile', 'OSPF', 'Métrique', 'routage']);
  });

  test('at most 20 cards: the 20 first by the rule', () {
    final many = [
      for (var i = 0; i < 25; i++) info('Stable ${i.toString().padLeft(2, '0')}', box: 5),
      info('Nouveau', fresh: true),
    ];
    final queue = examQueue(many);
    expect(queue, hasLength(maxExamCards));
    expect(queue.first.concept.name, 'Nouveau');
    expect(queue.last.concept.name, 'Stable 18');
  });

  test('an empty course gives an empty session', () {
    expect(examQueue(const []), isEmpty);
  });
}
