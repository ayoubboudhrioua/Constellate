import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept.dart';
import '../../../core/domain/concept_relation.dart';
import '../../../core/domain/course.dart';
import '../../concept_detail/domain/relation_repository.dart';
import '../../library/domain/course_repository.dart';
import '../../review/domain/concept_review_info.dart';
import '../../review/domain/review_queue.dart';
import '../../review/domain/review_repository.dart';
import '../domain/galaxy_layout.dart';
import '../domain/sky_models.dart';

/// ViewModel of « Galaxie » (home) and « Cours · étoile »: every active course
/// as a system of planets, with each concept's box and honest status.
class GalaxyViewModel extends ChangeNotifier {
  GalaxyViewModel({
    required CourseRepository courses,
    required RelationRepository relations,
    required ReviewRepository reviews,
    required Clock now,
  }) : _clock = now {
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

  /// Id of the system that gathers concepts linked to no course.
  static const String noCourseId = '_sans_cours';

  final Clock _clock;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  List<Course>? _courses;
  List<CourseLink>? _links;
  List<ConceptReviewInfo>? _infos;
  List<ConceptRelation>? _relations;
  Object? _error;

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

  List<Course> get courses => _courses ?? const [];
  bool get isEmpty => courses.isEmpty && (_infos ?? const []).isEmpty;

  List<Concept> get allConcepts => [for (final i in _infos ?? const <ConceptReviewInfo>[]) i.concept];

  /// How many concepts are due now (the « À revoir · 7 » chip).
  int get dueCount {
    final now = _clock();
    return (_infos ?? const <ConceptReviewInfo>[]).where((i) => i.isDueAt(now)).length;
  }

  List<ConceptRelation> get relations => _relations ?? const [];

  SkyConcept _sky(ConceptReviewInfo info, DateTime now) => SkyConcept(
        id: info.concept.id,
        name: info.concept.name,
        box: info.schedule.box,
        status: info.statusAt(now),
        isDue: info.isDueAt(now),
      );

  /// One system per active course (oldest first), then « Sans cours » if some
  /// concepts belong to no course.
  List<SkySystem> get systems {
    if (isLoading) return const [];
    final now = _clock();
    final byId = {for (final i in _infos!) i.concept.id: i};
    final linked = <String>{};
    final result = <SkySystem>[];
    for (final course in courses) {
      final ids = [
        for (final l in _links!)
          if (l.courseId == course.id) l.conceptId,
      ];
      linked.addAll(ids);
      final infos = [
        for (final id in ids)
          if (byId[id] != null) byId[id]!,
      ];
      result.add(SkySystem(
        id: course.id,
        name: course.name,
        concepts: [for (final info in infos) _sky(info, now)],
        spotlightId: dueQueue(infos, now).firstOrNull?.concept.id,
      ));
    }
    final archivedIds = {
      for (final l in _links!)
        if (!courses.any((c) => c.id == l.courseId)) l.conceptId,
    };
    final loose = [
      for (final info in _infos!)
        if (!linked.contains(info.concept.id) && !archivedIds.contains(info.concept.id))
          _sky(info, now),
    ];
    if (loose.isNotEmpty) {
      final looseInfos = [for (final c in loose) byId[c.id]!];
      result.add(SkySystem(
        id: noCourseId,
        name: 'Sans cours',
        concepts: loose,
        spotlightId: dueQueue(looseInfos, now).firstOrNull?.concept.id,
      ));
    }
    return result;
  }

  /// The most urgent concept of all (first of the review queue) and the system
  /// it turns in: what Mode Ciel guides you to. Null when nothing is due.
  ({String conceptId, String conceptName, String systemId})? get mostUrgent {
    if (isLoading) return null;
    final first = dueQueue(_infos!, _clock()).firstOrNull;
    if (first == null) return null;
    final id = first.concept.id;
    for (final s in systems) {
      if (s.concepts.any((c) => c.id == id)) {
        return (conceptId: id, conceptName: first.concept.name, systemId: s.id);
      }
    }
    return null; // only in an archived course
  }

  /// One course's system, for « Cours · étoile ».
  SkySystem? system(String courseId) {
    for (final s in systems) {
      if (s.id == courseId) return s;
    }
    return null;
  }

  Course? course(String courseId) {
    for (final c in courses) {
      if (c.id == courseId) return c;
    }
    return null;
  }
}
