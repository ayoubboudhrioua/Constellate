import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept_status.dart';
import '../../../core/domain/course.dart';
import '../../../core/domain/planet_params.dart';
import '../../library/domain/course_repository.dart';
import '../../review/domain/concept_review_info.dart';
import '../../review/domain/review_queue.dart';
import '../../review/domain/review_repository.dart';
import '../domain/review_stats.dart';

/// One due concept in the Today list.
class TodayItem {
  const TodayItem({
    required this.info,
    required this.params,
    required this.status,
    required this.reason,
    required this.courseNames,
  });

  final ConceptReviewInfo info;
  final PlanetParams params;
  final ConceptStatus status;
  final String reason;
  final List<String> courseNames;
}

/// ViewModel of « Aujourd'hui »: what is due, in priority order, and why.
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
      reviews.watchReviewDates().listen((v) => _set(() => _dates = v), onError: onError),
      courses.watchCourses().listen((v) => _set(() => _courses = v), onError: onError),
    ]);
  }

  final Clock _clock;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  List<ConceptReviewInfo>? _infos;
  List<DateTime>? _dates;
  List<Course>? _courses;
  Object? _error;
  final Map<String, PlanetParams> _params = {};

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
  bool get isLoading => _error == null && (_infos == null || _dates == null || _courses == null);

  DateTime get now => _clock();

  /// « Bonjour » until 18:00, then « Bonsoir ».
  String get greeting => now.hour >= 5 && now.hour < 18 ? 'Bonjour' : 'Bonsoir';

  bool get hasConcepts => (_infos ?? const []).isNotEmpty;

  /// Due concepts, most important first (same order as the review session).
  List<TodayItem> get dueItems {
    final names = {for (final c in _courses ?? const <Course>[]) c.id: c.name};
    final now = this.now;
    return [
      for (final info in dueQueue(_infos ?? const [], now))
        TodayItem(
          info: info,
          params: _params.putIfAbsent(info.concept.id, () => PlanetParams.fromId(info.concept.id)),
          status: info.statusAt(now),
          reason: info.reasonAt(now),
          courseNames: [
            for (final id in info.courseIds)
              if (names[id] != null) names[id]!,
          ],
        ),
    ];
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

  int get reviewedLast7Days => reviewsInLastDays(_dates ?? const [], now);
  int get streak => streakDays(_dates ?? const [], now);
}
