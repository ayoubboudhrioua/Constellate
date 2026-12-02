import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept.dart';
import '../../../core/domain/concept_relation.dart';
import '../../../core/domain/concept_status.dart';
import '../../../core/domain/course.dart';
import '../../../core/domain/edge_type.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/domain/source.dart';
import '../../../core/ui/edge_type_style.dart';
import '../../capture/domain/source_repository.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../../review/domain/concept_review_info.dart';
import '../../review/domain/review_event.dart';
import '../../review/domain/review_repository.dart';
import '../domain/relation_repository.dart';

/// One relation as shown on the Fiche: « Nécessite → Table de routage ».
class RelationItem {
  const RelationItem({
    required this.relation,
    required this.direction,
    required this.other,
  });

  final ConceptRelation relation;
  final RelationDirection direction;
  final Concept other;
}

/// The relations of one type, e.g. « Prérequis ».
class RelationGroup {
  const RelationGroup(this.type, this.items);

  final EdgeType type;
  final List<RelationItem> items;
}

/// ViewModel of the Fiche concept: one concept and everything around it.
class ConceptDetailViewModel extends ChangeNotifier {
  ConceptDetailViewModel({
    required this.conceptId,
    required ConceptRepository concepts,
    required CourseRepository courses,
    required RelationRepository relations,
    required SourceRepository sources,
    required ReviewRepository reviews,
    required Clock now,
  })  : _courseRepo = courses,
        _relationRepo = relations,
        _reviewRepo = reviews,
        _conceptRepo = concepts,
        _clock = now,
        params = PlanetParams.fromId(conceptId) {
    void onError(Object e) {
      _error = e;
      notifyListeners();
    }

    _subscriptions.addAll([
      concepts.watchById(conceptId).listen((c) => _set(() {
            _concept = c;
            _conceptLoaded = true;
          }), onError: onError),
      concepts.watchAll().listen((v) => _set(() => _allConcepts = v), onError: onError),
      reviews.watchReviewInfos().listen(
          (infos) => _set(() => _info = infos.where((i) => i.concept.id == conceptId).firstOrNull),
          onError: onError),
      relations.watchAll().listen(
          (v) => _set(() => _relations = v.where((r) => r.touches(conceptId)).toList()),
          onError: onError),
      sources.watchEvidence(conceptId).listen((v) => _set(() => _evidence = v), onError: onError),
      reviews.watchHistory(conceptId).listen((v) => _set(() => _history = v), onError: onError),
      courses.watchCourses().listen((v) => _set(() => _courses = v), onError: onError),
      courses.watchLinks().listen(
          (v) => _set(() => _linkedCourseIds = {
                for (final l in v)
                  if (l.conceptId == conceptId) l.courseId,
              }),
          onError: onError),
    ]);
  }

  final String conceptId;
  final PlanetParams params;
  final ConceptRepository _conceptRepo;
  final CourseRepository _courseRepo;
  final RelationRepository _relationRepo;
  final ReviewRepository _reviewRepo;
  final Clock _clock;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  Concept? _concept;
  bool _conceptLoaded = false;
  List<Concept>? _allConcepts;
  ConceptReviewInfo? _info;
  List<ConceptRelation>? _relations;
  List<Evidence>? _evidence;
  List<ReviewEvent>? _history;
  List<Course>? _courses;
  Set<String>? _linkedCourseIds;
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

  // ---- State ----

  Object? get error => _error;

  bool get isLoading =>
      _error == null &&
      (!_conceptLoaded ||
          _allConcepts == null ||
          _relations == null ||
          _evidence == null ||
          _history == null ||
          _courses == null ||
          _linkedCourseIds == null);

  /// The concept was deleted (or the link was wrong).
  bool get notFound => _conceptLoaded && _concept == null;

  Concept get concept => _concept!;
  ConceptReviewInfo? get info => _info;
  DateTime get now => _clock();
  ConceptStatus get status => _info?.statusAt(now) ?? ConceptStatus.fresh;
  String? get reason => _info?.reasonAt(now);
  bool get flagged => _info?.flagged ?? false;

  List<Evidence> get evidence => _evidence ?? const [];
  List<ReviewEvent> get history => _history ?? const [];

  List<Course> get linkedCourses => [
        for (final c in _courses ?? const <Course>[])
          if (_linkedCourseIds!.contains(c.id)) c,
      ];

  List<Course> get availableCourses => [
        for (final c in _courses ?? const <Course>[])
          if (!c.archived && !_linkedCourseIds!.contains(c.id)) c,
      ];

  /// Every other concept (targets for a new relation).
  List<Concept> get otherConcepts => [
        for (final c in _allConcepts ?? const <Concept>[])
          if (c.id != conceptId) c,
      ];

  /// Relations grouped by type, in the enum's order; empty groups are left out.
  List<RelationGroup> get relationGroups {
    final byId = {for (final c in _allConcepts ?? const <Concept>[]) c.id: c};
    final groups = <RelationGroup>[];
    for (final type in EdgeType.values) {
      final items = <RelationItem>[];
      for (final r in _relations ?? const <ConceptRelation>[]) {
        final other = byId[r.otherEnd(conceptId)];
        if (r.type != type || other == null) continue;
        items.add(RelationItem(
          relation: r,
          direction: RelationDirection(type, outgoing: r.fromConceptId == conceptId),
          other: other,
        ));
      }
      if (items.isNotEmpty) groups.add(RelationGroup(type, items));
    }
    return groups;
  }

  // ---- Actions ----

  /// Adds "this concept [direction] other".
  Future<AddRelationResult> addRelation(RelationDirection direction, String otherId) {
    final (from, to) =
        direction.outgoing ? (conceptId, otherId) : (otherId, conceptId);
    return _relationRepo.add(fromConceptId: from, toConceptId: to, type: direction.type);
  }

  Future<void> removeRelation(String relationId) => _relationRepo.remove(relationId);

  Future<void> linkCourse(String courseId) =>
      _courseRepo.link(courseId: courseId, conceptId: conceptId);

  Future<void> unlinkCourse(String courseId) =>
      _courseRepo.unlink(courseId: courseId, conceptId: conceptId);

  Future<void> setFlagged(bool value) => _reviewRepo.setFlagged(conceptId, value);

  Future<void> delete() => _conceptRepo.delete(conceptId);
}
