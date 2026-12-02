import 'package:flutter/foundation.dart';

import '../../../core/domain/course.dart';
import '../../../core/domain/source.dart';
import '../../library/domain/course_repository.dart';
import '../domain/capture_importer.dart';
import '../domain/text_recognition.dart';

/// reading (« Lecture en cours… ») → review (« Vérifie avant de modeler ») →
/// done (« Une planète de plus »). Or: empty (no text found) / error.
enum OcrPhase { reading, review, done, empty, error }

/// The real steps of the reading, shown as a checklist.
enum ReadingStep { keepPhoto, readText, spotConcepts }

/// One spotted concept: its (editable) text and whether it will become a planet.
class OcrLine {
  OcrLine(this.text);

  String text;

  /// Every spotted line starts selected: the student removes the wrong ones.
  bool selected = true;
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
  })  : _ocr = recognizer,
        _conceptImporter = importer,
        _courseRepo = courses {
    _read();
  }

  /// One image for a photo; one per page for an imported PDF.
  final List<String> imagePaths;

  /// The kept photo or PDF, saved as the concepts' source.
  final String sourcePath;
  final SourceType sourceType;
  final TextRecognitionService _ocr;
  final CaptureImporter _conceptImporter;
  final CourseRepository _courseRepo;

  OcrPhase _phase = OcrPhase.reading;
  ReadingStep _step = ReadingStep.keepPhoto;
  List<OcrLine> _lines = [];
  final List<String> _rawLines = [];
  List<Course> _courses = [];
  String? _courseId;
  bool _saving = false;
  ImportReport? _report;

  OcrPhase get phase => _phase;
  ReadingStep get step => _step;
  List<OcrLine> get lines => _lines;
  List<Course> get courses => _courses;
  String? get courseId => _courseId;
  Course? get course => _courses.where((c) => c.id == _courseId).firstOrNull;
  bool get saving => _saving;
  ImportReport? get report => _report;
  int get selectedCount => _lines.where((l) => l.selected).length;
  List<String> get createdNames => [for (final l in _lines) if (l.selected) l.text];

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
        _rawLines.addAll(await _ocr.recognizeLines(path));
      }
      _setStep(ReadingStep.spotConcepts);
      // 3. Lines become candidate concepts.
      _lines = [for (final text in cleanLines(_rawLines)) OcrLine(text)];
      _phase = _lines.isEmpty ? OcrPhase.empty : OcrPhase.review;
    } catch (_) {
      _phase = OcrPhase.error;
    }
    notifyListeners();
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
        rawText: _rawLines.join('\n'),
        courseId: _courseId,
      );
      _phase = OcrPhase.done;
      return true;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
