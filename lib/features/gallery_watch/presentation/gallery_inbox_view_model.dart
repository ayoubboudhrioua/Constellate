import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/domain/course.dart';
import '../../library/domain/course_repository.dart';
import '../domain/gallery_item.dart';
import '../domain/gallery_watch_service.dart';

enum InboxPhase { loading, ready, error }

/// The student's choice for one photo in « À vérifier ».
class PendingChoice {
  PendingChoice({required this.included, required this.courseId});

  bool included;
  String? courseId;
}

/// ViewModel of the inbox « Photos repérées »: what was added on its own (and
/// can be removed), what waits for a check, and what was ignored (and can be
/// read anyway).
class GalleryInboxViewModel extends ChangeNotifier {
  GalleryInboxViewModel({required GalleryWatchService service, required CourseRepository courses})
      : _service = service {
    service.markNewsSeen(); // the banner has done its job
    _items = service.watchItems().listen(_onItems, onError: (_) => _fail());
    _courseSub = courses.watchCourses(includeArchived: false).listen((value) {
      _courses = value;
      notifyListeners();
    }, onError: (_) => _fail());
  }

  final GalleryWatchService _service;
  late final StreamSubscription<List<GalleryItem>> _items;
  late final StreamSubscription<List<Course>> _courseSub;
  final Map<String, Future<Uint8List?>> _thumbnails = {};
  final Map<String, PendingChoice> _choices = {};

  InboxPhase _phase = InboxPhase.loading;
  List<GalleryItem> _added = [];
  List<GalleryItem> _pending = [];
  List<GalleryItem> _ignored = [];
  List<Course> _courses = [];
  bool _showIgnored = false;
  bool _busy = false;

  InboxPhase get phase => _phase;

  /// « Ajoutées automatiquement ».
  List<GalleryItem> get added => _added;

  /// « À vérifier ».
  List<GalleryItem> get pending => _pending;

  /// Ignored or unreadable: « N photos ignorées », collapsed.
  List<GalleryItem> get ignored => _ignored;
  List<Course> get courses => _courses;
  bool get showIgnored => _showIgnored;
  bool get busy => _busy;
  bool get isEmpty => _added.isEmpty && _pending.isEmpty && _ignored.isEmpty;

  PendingChoice choiceFor(GalleryItem item) => _choices.putIfAbsent(
        item.assetId,
        () => PendingChoice(included: item.pending?.checked ?? false, courseId: item.pending?.courseId),
      );

  /// How many planets « Modeler » would add.
  int get plannedConcepts => _pending
      .where((item) => choiceFor(item).included)
      .fold(0, (sum, item) => sum + (item.pending?.concepts.length ?? 0));

  String? courseName(String? id) => _courses.where((c) => c.id == id).firstOrNull?.name;

  /// From the gallery, in memory: nothing is copied.
  Future<Uint8List?> thumbnail(String assetId) => _thumbnails.putIfAbsent(assetId, () => _service.thumbnail(assetId));

  void _onItems(List<GalleryItem> items) {
    _added = [for (final i in items) if (i.verdict == GalleryVerdict.autoAdded) i];
    _pending = [for (final i in items) if (i.verdict == GalleryVerdict.pending && i.pending != null) i];
    _ignored = [
      for (final i in items)
        if (i.verdict == GalleryVerdict.ignored || i.verdict == GalleryVerdict.unreadable) i,
    ];
    _choices.removeWhere((id, _) => !_pending.any((i) => i.assetId == id));
    _phase = InboxPhase.ready;
    notifyListeners();
  }

  void _fail() {
    _phase = InboxPhase.error;
    notifyListeners();
  }

  void toggleIgnored() {
    _showIgnored = !_showIgnored;
    notifyListeners();
  }

  void setIncluded(GalleryItem item, bool included) {
    choiceFor(item).included = included;
    notifyListeners();
  }

  void setCourse(GalleryItem item, String? courseId) {
    choiceFor(item).courseId = courseId;
    notifyListeners();
  }

  /// « Retirer ».
  Future<void> undo(GalleryItem item) => _run(() => _service.undo(item.assetId));

  /// « Mettre de côté ».
  Future<void> dismiss(GalleryItem item) => _run(() => _service.dismiss(item.assetId));

  /// « Lire quand même »: false when nothing to learn was found (or the photo is gone).
  Future<bool> readAgain(GalleryItem item) async {
    var found = false;
    await _run(() async => found = await _service.readAgain(item.assetId));
    return found;
  }

  /// « Modeler N planètes »: adds every included photo to its chosen course.
  /// Returns how many photos could not be added (deleted from the gallery since).
  Future<int> importChecked() async {
    var missing = 0;
    await _run(() async {
      for (final item in [..._pending]) {
        final choice = choiceFor(item);
        if (!choice.included) continue;
        final ok = await _service.importPending(item.assetId, courseId: choice.courseId);
        if (!ok) missing++;
      }
    });
    return missing;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    notifyListeners();
    try {
      await action();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_items.cancel());
    unawaited(_courseSub.cancel());
    super.dispose();
  }
}
