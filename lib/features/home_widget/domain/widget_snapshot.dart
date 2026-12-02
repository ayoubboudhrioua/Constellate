import 'dart:async';

import '../../../core/domain/clock.dart';
import '../../../core/domain/course.dart';
import '../../review/domain/concept_review_info.dart';
import '../../review/domain/review_queue.dart';

/// What the home-screen widget « À revoir en priorité » shows.
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.title,
    required this.subtitle,
    required this.countLine,
    required this.buttonLabel,
  });

  /// « Table de routage », or « Rien à revoir ».
  final String title;

  /// « Réseaux IP », or « Ton ciel est à jour. ».
  final String subtitle;

  /// « 7 planètes à revoir · environ 2 min », or empty.
  final String countLine;

  /// « Réviser · 2 min », or « Ouvrir ».
  final String buttonLabel;

  @override
  bool operator ==(Object other) =>
      other is WidgetSnapshot &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.countLine == countLine &&
      other.buttonLabel == buttonLabel;

  @override
  int get hashCode => Object.hash(title, subtitle, countLine, buttonLabel);
}

/// The widget's texts from the review state at [now]: the most urgent concept
/// (first of the same queue as the review session) and its course.
WidgetSnapshot widgetSnapshot({
  required List<ConceptReviewInfo> infos,
  required List<Course> courses,
  required DateTime now,
}) {
  final due = dueQueue(infos, now);
  if (due.isEmpty) {
    return WidgetSnapshot(
      title: 'Rien à revoir',
      subtitle: infos.isEmpty ? 'Ajoute un premier concept.' : 'Ton ciel est à jour.',
      countLine: '',
      buttonLabel: 'Ouvrir',
    );
  }
  final first = due.first;
  final courseNames = {for (final c in courses) c.id: c.name};
  final course = [
    for (final id in first.courseIds)
      if (courseNames[id] != null) courseNames[id]!,
  ];
  final minutes = estimatedMinutes(due.length.clamp(0, maxCardsPerSession));
  return WidgetSnapshot(
    title: first.concept.name,
    subtitle: course.isEmpty ? 'Sans cours' : course.join(' · '),
    countLine: '${due.length} planète${due.length >= 2 ? 's' : ''} à revoir · environ $minutes min',
    buttonLabel: 'Réviser · $minutes min',
  );
}

/// Draws the widget on the home screen. The app uses `home_widget`; tests use a fake.
abstract interface class HomeWidgetPublisher {
  Future<void> publish(WidgetSnapshot snapshot);
}

/// Keeps the home-screen widget in step with the reviews and the courses,
/// publishing only when its texts really change. Started once in main.dart.
///
/// The widget shows the state of the last time the app ran: Android cannot
/// run the scheduler in the background without the app.
class HomeWidgetSync {
  HomeWidgetSync({
    required Stream<List<ConceptReviewInfo>> infos,
    required Stream<List<Course>> courses,
    required this._publisher,
    required this._now,
  }) {
    _subscriptions.addAll([
      infos.listen((v) {
        _infos = v;
        _update();
      }),
      courses.listen((v) {
        _courses = v;
        _update();
      }),
    ]);
  }

  final HomeWidgetPublisher _publisher;
  final Clock _now;
  final List<StreamSubscription<Object>> _subscriptions = [];
  List<ConceptReviewInfo>? _infos;
  List<Course>? _courses;
  WidgetSnapshot? _published;
  Future<void> _queue = Future.value();

  /// The last snapshot drawn (null before the first one).
  WidgetSnapshot? get published => _published;

  /// Waits until every pending update has been published (for tests).
  Future<void> get idle => _queue;

  void _update() {
    final infos = _infos;
    final courses = _courses;
    if (infos == null || courses == null) return;
    _queue = _queue.then((_) async {
      final snapshot = widgetSnapshot(infos: infos, courses: courses, now: _now());
      if (snapshot == _published) return;
      try {
        await _publisher.publish(snapshot);
        _published = snapshot;
      } catch (_) {
        // No widget support (or no widget placed): never break the app.
      }
    });
  }

  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
  }
}
