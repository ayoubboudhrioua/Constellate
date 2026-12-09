import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/row_mappers.dart';
import '../../../core/domain/edge_type.dart';
import '../../../core/domain/grade.dart';
import '../domain/concept_review_info.dart';
import '../domain/leitner_scheduler.dart';
import '../domain/priority.dart';
import '../domain/review_event.dart';
import '../domain/review_repository.dart';
import '../domain/schedule_state.dart';

class DriftReviewRepository implements ReviewRepository {
  DriftReviewRepository(this._db, {String Function()? newId})
      : _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final String Function() _newId;

  /// Re-runs [getReviewInfos] whenever one of the tables it reads changes.
  /// The "SELECT 1" query returns nothing useful: it only tells Drift which
  /// tables to watch (`readsFrom`).
  @override
  Stream<List<ConceptReviewInfo>> watchReviewInfos() => _db
      .customSelect('SELECT 1', readsFrom: {
        _db.concepts,
        _db.reviewItems,
        _db.scheduleStates,
        _db.reviewEvents,
        _db.courseConcepts,
        _db.conceptEdges,
      })
      .watch()
      .asyncMap((_) => getReviewInfos());

  @override
  Future<List<ConceptReviewInfo>> getReviewInfos() async {
    // 1. Each concept with its review card and schedule.
    final cards = await (_db.select(_db.concepts).join([
      innerJoin(_db.reviewItems, _db.reviewItems.conceptId.equalsExp(_db.concepts.id)),
      innerJoin(_db.scheduleStates,
          _db.scheduleStates.reviewItemId.equalsExp(_db.reviewItems.id)),
    ])
          ..orderBy([OrderingTerm.asc(_db.concepts.normalizedName)]))
        .get();

    // 2. Grades per review card, oldest first.
    final events = await (_db.select(_db.reviewEvents)
          ..orderBy([(e) => OrderingTerm.asc(e.reviewedAt)]))
        .get();
    final gradesByItem = <String, List<Grade>>{};
    for (final e in events) {
      gradesByItem.putIfAbsent(e.reviewItemId, () => []).add(e.grade);
    }

    // 3. Courses (and the highest importance) per concept.
    final links = await _db.select(_db.courseConcepts).get();
    final coursesByConcept = <String, List<String>>{};
    final importanceByConcept = <String, double>{};
    for (final link in links) {
      coursesByConcept.putIfAbsent(link.conceptId, () => []).add(link.courseId);
      importanceByConcept[link.conceptId] =
          max(importanceByConcept[link.conceptId] ?? 0, link.importance);
    }

    // 4. How many concepts each one is a prerequisite of (similarTo never counts).
    final prerequisites = await (_db.select(_db.conceptEdges)
          ..where((e) => e.type.equalsValue(EdgeType.prerequisiteOf)))
        .get();
    final outDegree = <String, int>{};
    for (final edge in prerequisites) {
      outDegree[edge.fromConceptId] = (outDegree[edge.fromConceptId] ?? 0) + 1;
    }

    return [
      for (final row in cards)
        _info(
          row.readTable(_db.concepts),
          row.readTable(_db.reviewItems),
          row.readTable(_db.scheduleStates),
          grades: gradesByItem[row.readTable(_db.reviewItems).id] ?? const [],
          courseIds: coursesByConcept[row.readTable(_db.concepts).id] ?? const [],
          importance: importanceByConcept[row.readTable(_db.concepts).id],
          outDegree: outDegree[row.readTable(_db.concepts).id] ?? 0,
        ),
    ];
  }

  ConceptReviewInfo _info(
    ConceptRow concept,
    ReviewItemRow item,
    ScheduleStateRow schedule, {
    required List<Grade> grades,
    required List<String> courseIds,
    required double? importance,
    required int outDegree,
  }) =>
      ConceptReviewInfo(
        concept: concept.toDomain(),
        reviewItemId: item.id,
        prompt: item.prompt,
        answer: item.answer,
        schedule: _toState(schedule),
        flagged: schedule.flagged,
        recentGrades: grades.length <= Priority.fragilityWindow
            ? grades
            : grades.sublist(grades.length - Priority.fragilityWindow),
        importance: importance ?? 0.5,
        prerequisiteOutDegree: outDegree,
        courseIds: courseIds,
      );

  ScheduleState _toState(ScheduleStateRow row) => ScheduleState(
        reviewItemId: row.reviewItemId,
        box: row.box,
        dueAt: row.dueAt,
        lastReviewedAt: row.lastReviewedAt,
        lapses: row.lapses,
        algoVersion: row.algoVersion,
      );

  @override
  Future<ScheduleState> recordGrade({
    required String reviewItemId,
    required Grade grade,
    required DateTime at,
  }) =>
      _db.transaction(() async {
        final row = await (_db.select(_db.scheduleStates)
              ..where((s) => s.reviewItemId.equals(reviewItemId)))
            .getSingle();
        final next = LeitnerScheduler(now: () => at).apply(_toState(row), grade);

        // 1. The fact: appended, never changed afterwards.
        await _db.into(_db.reviewEvents).insert(ReviewEventsCompanion.insert(
              id: _newId(),
              reviewItemId: reviewItemId,
              grade: grade,
              reviewedAt: at,
            ));
        // 2. The consequence: the new box and due date.
        await (_db.update(_db.scheduleStates)..where((s) => s.reviewItemId.equals(reviewItemId)))
            .write(ScheduleStatesCompanion(
          box: Value(next.box),
          dueAt: Value(next.dueAt),
          lastReviewedAt: Value(next.lastReviewedAt),
          lapses: Value(next.lapses),
          algoVersion: Value(next.algoVersion),
          flagged: const Value(false),
        ));
        return next;
      });

  @override
  Stream<List<ReviewEvent>> watchHistory(String conceptId) {
    final query = _db.select(_db.reviewEvents).join([
      innerJoin(_db.reviewItems, _db.reviewItems.id.equalsExp(_db.reviewEvents.reviewItemId)),
    ])
      ..where(_db.reviewItems.conceptId.equals(conceptId))
      ..orderBy([OrderingTerm.asc(_db.reviewEvents.reviewedAt)]);
    return query.watch().map((rows) => [
          for (final row in rows)
            ReviewEvent(
              id: row.readTable(_db.reviewEvents).id,
              reviewItemId: row.readTable(_db.reviewEvents).reviewItemId,
              grade: row.readTable(_db.reviewEvents).grade,
              reviewedAt: row.readTable(_db.reviewEvents).reviewedAt,
            ),
        ]);
  }

  @override
  Future<int> countAnswers(String conceptId) async {
    final count = _db.reviewEvents.id.count();
    final query = _db.selectOnly(_db.reviewEvents).join([
      innerJoin(_db.reviewItems, _db.reviewItems.id.equalsExp(_db.reviewEvents.reviewItemId), useColumns: false),
    ])
      ..addColumns([count])
      ..where(_db.reviewItems.conceptId.equals(conceptId));
    return (await query.getSingle()).read(count) ?? 0;
  }

  @override
  Stream<List<DateTime>> watchReviewDates() {
    final query = _db.selectOnly(_db.reviewEvents)..addColumns([_db.reviewEvents.reviewedAt]);
    return query.watch().map((rows) => [
          for (final row in rows) row.read(_db.reviewEvents.reviewedAt)!,
        ]);
  }

  @override
  Future<void> setFlagged(String conceptId, bool flagged) async {
    final item = await (_db.select(_db.reviewItems)..where((r) => r.conceptId.equals(conceptId)))
        .getSingle();
    await (_db.update(_db.scheduleStates)..where((s) => s.reviewItemId.equals(item.id)))
        .write(ScheduleStatesCompanion(flagged: Value(flagged)));
  }
}
