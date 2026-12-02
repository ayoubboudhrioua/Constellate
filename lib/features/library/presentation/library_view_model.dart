import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept.dart';
import '../../../core/domain/concept_status.dart';
import '../../../core/domain/course.dart';
import '../../../core/domain/planet_params.dart';
import '../../review/domain/review_repository.dart';
import '../domain/concept_repository.dart';
import '../domain/course_repository.dart';

enum LibrarySegment { courses, concepts }

/// One line of the Concepts list.
class ConceptRowData {
  const ConceptRowData({
    required this.concept,
    required this.params,
    required this.status,
    required this.courses,
  });

  final Concept concept;
  final PlanetParams params;
  final ConceptStatus status;
  final List<Course> courses;
}

/// ViewModel of the Bibliothèque (MVVM).
///
/// It listens to 4 streams (concepts, courses, links, review infos). Each time
/// one emits, the latest values are kept and the screen is told to rebuild
/// (notifyListeners). The lists the screen shows are computed from them.
class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel({
    required ConceptRepository concepts,
    required CourseRepository courses,
    required ReviewRepository reviews,
    required Clock now,
  })  : _conceptRepo = concepts,
        _courseRepo = courses,
        _reviewRepo = reviews,
        _clock = now {
    _subscribe();
  }

  final ConceptRepository _conceptRepo;
  final CourseRepository _courseRepo;
  final ReviewRepository _reviewRepo;
  final Clock _clock;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  List<Concept>? _concepts;
  List<Course>? _courses;
  List<CourseLink>? _links;
  Map<String, ConceptStatus>? _statusById;
  Object? _error;

  /// Planet params are computed once per concept (SHA-256), not on every rebuild.
  final Map<String, PlanetParams> _params = {};

  LibrarySegment _segment = LibrarySegment.courses;
  String _query = '';

  void _subscribe() {
    void onError(Object error) {
      _error = error;
      notifyListeners();
    }

    _subscriptions.addAll([
      _conceptRepo.watchAll().listen((v) => _set(() => _concepts = v), onError: onError),
      _courseRepo.watchCourses().listen((v) => _set(() => _courses = v), onError: onError),
      _courseRepo.watchLinks().listen((v) => _set(() => _links = v), onError: onError),
      _reviewRepo.watchReviewInfos().listen(
            (infos) => _set(() => _statusById = {
                  for (final info in infos) info.concept.id: info.statusAt(_clock()),
                }),
            onError: onError,
          ),
    ]);
  }

  /// Keeps the latest value of one stream. An error stays visible until
  /// « Réessayer », even if the other streams keep sending data.
  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  /// « Réessayer » after an error.
  void retry() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _subscriptions.clear();
    _error = null;
    notifyListeners();
    _subscribe();
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }

  // ---- State read by the screen ----

  Object? get error => _error;
  bool get isLoading =>
      _error == null &&
      (_concepts == null || _courses == null || _links == null || _statusById == null);

  LibrarySegment get segment => _segment;
  String get query => _query;

  bool get hasCourses => (_courses ?? const []).isNotEmpty;
  bool get hasConcepts => (_concepts ?? const []).isNotEmpty;

  List<Concept> get allConcepts => _concepts ?? const [];

  /// Courses that can receive concepts (not archived).
  List<Course> get activeCourses => [
        for (final c in _courses ?? const <Course>[])
          if (!c.archived) c,
      ];

  /// Courses matching the search; archived ones last.
  List<CourseSummary> get courseRows {
    final q = normalizeConceptName(_query);
    final counts = <String, int>{};
    for (final link in _links ?? const <CourseLink>[]) {
      counts[link.courseId] = (counts[link.courseId] ?? 0) + 1;
    }
    final rows = [
      for (final course in _courses ?? const <Course>[])
        if (course.name.toLowerCase().contains(q))
          CourseSummary(course: course, conceptCount: counts[course.id] ?? 0),
    ];
    rows.sort((a, b) => (a.course.archived ? 1 : 0).compareTo(b.course.archived ? 1 : 0));
    return rows;
  }

  /// Concepts matching the search, sorted by name, with status and courses.
  List<ConceptRowData> get conceptRows {
    final q = normalizeConceptName(_query);
    final courseById = {for (final c in _courses ?? const <Course>[]) c.id: c};
    final coursesByConcept = <String, List<Course>>{};
    for (final link in _links ?? const <CourseLink>[]) {
      final course = courseById[link.courseId];
      if (course != null) coursesByConcept.putIfAbsent(link.conceptId, () => []).add(course);
    }
    return [
      for (final concept in _concepts ?? const <Concept>[])
        if (concept.normalizedName.contains(q))
          ConceptRowData(
            concept: concept,
            params: _params.putIfAbsent(concept.id, () => PlanetParams.fromId(concept.id)),
            status: _statusById?[concept.id] ?? ConceptStatus.fresh,
            courses: coursesByConcept[concept.id] ?? const [],
          ),
    ];
  }

  /// Active courses this concept is not in yet (for « Ajouter à un cours »).
  List<Course> coursesWithout(String conceptId) {
    final linked = {
      for (final l in _links ?? const <CourseLink>[])
        if (l.conceptId == conceptId) l.courseId,
    };
    return [
      for (final c in activeCourses)
        if (!linked.contains(c.id)) c,
    ];
  }

  // ---- Actions ----

  void setSegment(LibrarySegment segment) {
    _segment = segment;
    notifyListeners();
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  Future<Course> createCourse(String name) => _courseRepo.create(name);
  Future<void> renameCourse(String id, String name) => _courseRepo.rename(id, name);
  Future<void> setArchived(String id, bool archived) => _courseRepo.setArchived(id, archived);
  Future<void> deleteCourse(String id) => _courseRepo.delete(id);

  Future<void> linkToCourse(String conceptId, String courseId) =>
      _courseRepo.link(courseId: courseId, conceptId: conceptId);

  Future<void> deleteConcept(String id) => _conceptRepo.delete(id);

  /// [removeId] is merged into [keepId] (see ConceptRepository.merge).
  Future<void> merge({required String keepId, required String removeId}) =>
      _conceptRepo.merge(keepId: keepId, removeId: removeId);
}
