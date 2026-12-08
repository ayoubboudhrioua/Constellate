import 'package:flutter/foundation.dart';

import '../../../core/domain/course.dart';
import '../../../core/domain/source.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../domain/capture_importer.dart';
import '../domain/concept_spotter.dart';
import '../domain/course_suggestion.dart';
import '../domain/text_recognition.dart';

/// reading (« Lecture en cours… ») → review (« Vérifie avant de modeler ») →
/// done (« Une planète de plus »). Or: empty (no text found) / error.
enum OcrPhase { reading, review, done, empty, error }

/// The real steps of the reading, shown as a checklist.
enum ReadingStep { keepPhoto, readText, spotConcepts }

/// One spotted concept: its (editable) text and whether it will become a planet.
class OcrLine {
  OcrLine(this.text, {this.definition = '', this.likely = true}) : selected = likely;

  /// From the spotter: strong candidates are likely concepts, weak ones maybe.
  OcrLine.spotted(SpottedConcept concept)
      : this(concept.name, definition: concept.definition, likely: concept.confidence == Confidence.strong);

  String text;

  /// The definition written in the document (« OSPF : protocole … »), or ''.
  final String definition;

  /// Likely concepts start selected; the others (« Peut-être aussi ») start aside.
  final bool likely;
  bool selected;
}

/// ViewModel of the capture flow: read the image(s), let the student check and
/// correct the concepts, pick a course, then create the planets.
class OcrViewModel extends ChangeNotifier {
  OcrViewModel({
    required this.imagePaths,
    required this.sourcePath,
    this.sourceType = SourceType.photo,
    required TextRecognitionService recognizer,
    required CaptureImporter importer,
    required CourseRepository courses,
    required ConceptRepository concepts,
    this.discardImages,
  })  : _ocr = recognizer,
        _conceptImporter = importer,
        _courseRepo = courses,
        _conceptRepo = concepts {
    _read();
  }

  /// One image for a photo; one per page for an imported PDF.
  final List<String> imagePaths;

  /// The kept photo or PDF, saved as the concepts' source.
  final String sourcePath;
  final SourceType sourceType;

  /// Deletes [imagePaths] when the screen closes, if they are temporary (a
  /// PDF's rendered pages). A photo is the source itself: it is kept.
  final Future<void> Function()? discardImages;
  final TextRecognitionService _ocr;
  final CaptureImporter _conceptImporter;
  final CourseRepository _courseRepo;
  final ConceptRepository _conceptRepo;

  OcrPhase _phase = OcrPhase.reading;
  ReadingStep _step = ReadingStep.keepPhoto;
  List<OcrLine> _lines = [];
  final List<List<String>> _pages = []; // lines read on each image
  CourseMatch? _suggestion;
  List<Course> _courses = [];
  String? _courseId;
  bool _saving = false;
  ImportReport? _report;
  bool _disposed = false;

  OcrPhase get phase => _phase;
  ReadingStep get step => _step;
  List<OcrLine> get lines => _lines;

  /// « Concepts repérés »: the likely ones; « Peut-être aussi »: the others.
  List<OcrLine> get likelyLines => [for (final l in _lines) if (l.likely) l];
  List<OcrLine> get maybeLines => [for (final l in _lines) if (!l.likely) l];

  /// The course recognized from the document's words, pre-selected.
  CourseMatch? get suggestion => _suggestion;
  Course? get suggestedCourse =>
      _suggestion == null ? null : _courses.where((c) => c.id == _suggestion!.courseId).firstOrNull;
  String get _rawText => [for (final page in _pages) ...page].join('\n');
  List<Course> get courses => _courses;
  String? get courseId => _courseId;
  Course? get course => _courses.where((c) => c.id == _courseId).firstOrNull;
  bool get saving => _saving;
  ImportReport? get report => _report;
  int get selectedCount => _lines.where((l) => l.selected).length;
  List<String> get createdNames => [for (final l in _lines) if (l.selected) l.text];
  Map<String, String> get _definitions => {
        for (final l in _lines)
          if (l.selected && l.definition.isNotEmpty) l.text: l.definition,
      };

  /// 0 to 1, for the progress bar (one third per finished step).
  double get progress => switch (_phase) {
        OcrPhase.reading => _step.index / ReadingStep.values.length,
        _ => 1,
      };

  Future<void> _read() async {
    try {
      // 1. The image is already kept in the app (see capture_flow.dart).
      _courses = await _courseRepo.getCourses(includeArchived: false);
      _courseId = _courses.firstOrNull?.id;
      _setStep(ReadingStep.readText);
      // 2. ML Kit reads each image, on the phone.
      for (final path in imagePaths) {
        _pages.add(await _ocr.recognizeLines(path));
      }
      _setStep(ReadingStep.spotConcepts);
      // 3. Lines become candidate concepts (titles, dates, headers… are left out),
      //    and the words of the document point to a course.
      _lines = [
        for (final concept in spotConcepts(_pages, courseNames: [for (final c in _courses) c.name]))
          OcrLine.spotted(concept),
      ];
      _suggestion = suggestCourse(_rawText, await _vocabulary());
      if (_suggestion != null) _courseId = _suggestion!.courseId;
      _phase = _lines.isEmpty ? OcrPhase.empty : OcrPhase.review;
    } catch (_) {
      _phase = OcrPhase.error;
    }
    notifyListeners();
  }

  /// Each course with the names of its concepts, for [suggestCourse].
  Future<List<CourseVocabulary>> _vocabulary() async {
    final names = {for (final c in await _conceptRepo.getAll()) c.id: c.name};
    final links = await _courseRepo.getLinks();
    return [
      for (final course in _courses)
        CourseVocabulary(
          id: course.id,
          name: course.name,
          conceptNames: [
            for (final link in links)
              if (link.courseId == course.id && names[link.conceptId] != null) names[link.conceptId]!,
          ],
        ),
    ];
  }

  void _setStep(ReadingStep step) {
    _step = step;
    notifyListeners();
  }

  void toggle(OcrLine line) {
    line.selected = !line.selected;
    notifyListeners();
  }

  /// The student corrects what the recognition misread. An emptied line is removed.
  void edit(OcrLine line, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      _lines.remove(line);
    } else {
      line.text = trimmed;
      line.selected = true; // correcting a line means you want it
    }
    notifyListeners();
  }

  /// « + Ajouter »: a concept the reading missed.
  void add(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _lines.add(OcrLine(trimmed));
    notifyListeners();
  }

  void selectCourse(String? id) {
    _courseId = id;
    notifyListeners();
  }

  /// « Modeler N planètes ». Returns false if nothing was selected.
  Future<bool> create() async {
    final chosen = createdNames;
    if (chosen.isEmpty || _saving) return false;
    _saving = true;
    notifyListeners();
    try {
      _report = await _conceptImporter.importLines(
        lines: chosen,
        sourcePath: sourcePath,
        sourceType: sourceType,
        rawText: _rawText,
        definitions: _definitions,
        courseId: _courseId,
      );
      _phase = OcrPhase.done;
      return true;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// The screen closed (saved, cancelled, error or « Reprendre une photo »):
  /// the temporary page images go. A reading still running then ends quietly.
  @override
  void dispose() {
    _disposed = true;
    discardImages?.call();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}
