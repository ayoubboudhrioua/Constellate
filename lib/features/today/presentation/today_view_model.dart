import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept_status.dart';
import '../../../core/domain/course.dart';
import '../../../core/domain/exam.dart';
import '../../../core/domain/planet_params.dart';
import '../../library/domain/course_repository.dart';
import '../../review/domain/concept_review_info.dart';
import '../../review/domain/review_queue.dart';
import '../../review/domain/review_repository.dart';

/// One concept in the « Liste » (Aujourd'hui).
class TodayItem {
  const TodayItem({
    required this.info,
    required this.params,
    required this.status,
    required this.reason,
    required this.courseNames,
    required this.isDue,
  });

  final ConceptReviewInfo info;
  final PlanetParams params;
  final ConceptStatus status;
  final String reason;
  final List<String> courseNames;
  final bool isDue;
}

/// A course whose exam is today or within 14 days (the Liste's countdown chip).
class ExamSoon {
  const ExamSoon({required this.course, required this.days});

  final Course course;

  /// 0 = today.
  final int days;
}

/// ViewModel of « Aujourd'hui »: what is due, in priority order, and why; then
/// every other concept, filterable by status.
class TodayViewModel extends ChangeNotifier {
  TodayViewModel({
    required ReviewRepository reviews,
    required CourseRepository courses,
    required Clock now,
  }) : _clock = now {
    void onError(Object e) {
      _error = e;
      notifyListeners();
    }

    _subscriptions.addAll([
      reviews.watchReviewInfos().listen((v) => _set(() => _infos = v), onError: onError),
      courses.watchCourses().listen((v) => _set(() => _courses = v), onError: onError),
    ]);
  }

  final Clock _clock;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  List<ConceptReviewInfo>? _infos;
  List<Course>? _courses;
  Object? _error;
  final Map<String, PlanetParams> _params = {};

  /// Null = « Toutes ».
  ConceptStatus? _filter;

  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }

  Object? get error => _error;
  bool get isLoading => _error == null && (_infos == null || _courses == null);
  DateTime get now => _clock();
  bool get hasConcepts => (_infos ?? const []).isNotEmpty;

  ConceptStatus? get filter => _filter;

  void setFilter(ConceptStatus? status) {
    _filter = status;
    notifyListeners();
  }

  TodayItem _item(ConceptReviewInfo info, Map<String, String> courseNames, bool due) => TodayItem(
        info: info,
        params: _params.putIfAbsent(info.concept.id, () => PlanetParams.fromId(info.concept.id)),
        status: info.statusAt(now),
        reason: info.reasonAt(now),
        courseNames: [
          for (final id in info.courseIds)
            if (courseNames[id] != null) courseNames[id]!,
        ],
        isDue: due,
      );

  /// Every concept: the due ones first, most important first (same order as the
  /// review session), then the others by their next review date.
  List<TodayItem> get allItems {
    final names = {for (final c in _courses ?? const <Course>[]) c.id: c.name};
    final due = dueQueue(_infos ?? const [], now);
    final dueIds = {for (final i in due) i.concept.id};
    final later = [
      for (final i in _infos ?? const <ConceptReviewInfo>[])
        if (!dueIds.contains(i.concept.id)) i,
    ]..sort((a, b) => a.schedule.dueAt.compareTo(b.schedule.dueAt));
    return [
      for (final i in due) _item(i, names, true),
      for (final i in later) _item(i, names, false),
    ];
  }

  /// The list under the filter chips.
  List<TodayItem> get visibleItems =>
      [for (final item in allItems) if (_filter == null || item.status == _filter) item];

  List<TodayItem> get dueItems => [for (final item in allItems) if (item.isDue) item];

  /// How many concepts have each status (the numbers on the filter chips).
  Map<ConceptStatus, int> get counts {
    final result = <ConceptStatus, int>{};
    for (final item in allItems) {
      result[item.status] = (result[item.status] ?? 0) + 1;
    }
    return result;
  }

  /// « Environ 8 min »: the first session (at most 10 cards).
  int get sessionMinutes => estimatedMinutes(dueItems.length.clamp(0, maxCardsPerSession));

  /// « Examen Réseaux IP · J-5 »: courses (not archived) whose exam is today or
  /// within 14 days, nearest first. Past the day a course is simply no longer here.
  List<ExamSoon> get examsSoon {
    final soon = [
      for (final course in _courses ?? const <Course>[])
        if (!course.archived && isExamSoon(course, now))
          ExamSoon(course: course, days: daysUntilCourseExam(course, now)!),
    ]..sort((a, b) {
        final byDays = a.days.compareTo(b.days);
        return byDays != 0 ? byDays : a.course.name.compareTo(b.course.name);
      });
    return soon;
  }

  /// When the next review is due, if nothing is due now.
  DateTime? get nextDue {
    DateTime? next;
    for (final info in _infos ?? const <ConceptReviewInfo>[]) {
      final due = info.schedule.dueAt;
      if (due.isAfter(now) && (next == null || due.isBefore(next))) next = due;
    }
    return next;
  }
}
