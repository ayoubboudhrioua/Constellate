import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept_relation.dart';
import '../../../core/domain/course.dart';
import '../../concept_detail/domain/relation_repository.dart';
import '../../library/domain/course_repository.dart';
import '../../review/domain/concept_review_info.dart';
import '../../review/domain/review_repository.dart';
import '../domain/sky_models.dart';

/// ViewModel of the Ciel: which course is shown, and its constellation
/// (concepts with box + status, and the relations between them).
class SkyViewModel extends ChangeNotifier {
  SkyViewModel({
    String? courseId,
    required CourseRepository courses,
    required RelationRepository relations,
    required ReviewRepository reviews,
    required Clock now,
  })  : _selectedId = courseId,
        _clock = now {
    void onError(Object e) {
      _error = e;
      notifyListeners();
    }

    _subscriptions.addAll([
      courses
          .watchCourses(includeArchived: false)
          .listen((v) => _set(() => _courses = v), onError: onError),
      courses.watchLinks().listen((v) => _set(() => _links = v), onError: onError),
      reviews.watchReviewInfos().listen((v) => _set(() => _infos = v), onError: onError),
      relations.watchAll().listen((v) => _set(() => _relations = v), onError: onError),
    ]);
  }

  final Clock _clock;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  List<Course>? _courses;
  List<CourseLink>? _links;
  List<ConceptReviewInfo>? _infos;
  List<ConceptRelation>? _relations;
  Object? _error;
  String? _selectedId;
  bool _listMode = false;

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
  bool get isLoading =>
      _error == null &&
      (_courses == null || _links == null || _infos == null || _relations == null);

  /// Active (not archived) courses, for the chips at the top.
  List<Course> get courses => _courses ?? const [];

  /// The course asked for, or the first one if it doesn't exist (any more).
  Course? get selectedCourse {
    for (final c in courses) {
      if (c.id == _selectedId) return c;
    }
    return courses.firstOrNull;
  }

  /// « Vue liste »: the same concepts as an accessible list.
  bool get listMode => _listMode;

  void select(String courseId) {
    _selectedId = courseId;
    notifyListeners();
  }

  void toggleListMode() {
    _listMode = !_listMode;
    notifyListeners();
  }

  /// The selected course as a constellation. Null while loading or with no course.
  SkyCourse? get sky {
    final course = selectedCourse;
    if (course == null || isLoading) return null;
    final now = _clock();
    final conceptIds = {
      for (final l in _links!)
        if (l.courseId == course.id) l.conceptId,
    };
    final concepts = [
      for (final info in _infos!)
        if (conceptIds.contains(info.concept.id))
          SkyConcept(
            id: info.concept.id,
            name: info.concept.name,
            box: info.schedule.box,
            status: info.statusAt(now),
          ),
    ];
    return SkyCourse(
      name: course.name,
      plateNumber: courses.indexOf(course) + 1,
      concepts: concepts,
      edges: [
        // Only relations between two concepts of this course are drawn.
        for (final r in _relations!)
          if (conceptIds.contains(r.fromConceptId) && conceptIds.contains(r.toConceptId))
            SkyEdge(fromId: r.fromConceptId, toId: r.toConceptId, type: r.type),
      ],
    );
  }
}
