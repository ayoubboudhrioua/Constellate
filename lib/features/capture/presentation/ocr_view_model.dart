import 'package:flutter/foundation.dart';

import '../../../core/domain/course.dart';
import '../../library/domain/course_repository.dart';
import '../domain/capture_importer.dart';
import '../domain/text_recognition.dart';

enum OcrPhase { reading, empty, ready, error }

/// One recognized line: its (editable) text and whether it will become a concept.
class OcrLine {
  OcrLine(this.text);

  String text;
  bool selected = false;
}

/// ViewModel of « Photo du tableau »: read the photo, let the student choose
/// and correct lines, pick a course, then create the concepts.
class OcrViewModel extends ChangeNotifier {
  OcrViewModel({
    required this.imagePath,
    required TextRecognitionService recognizer,
    required CaptureImporter importer,
    required CourseRepository courses,
  })  : _ocr = recognizer,
        _conceptImporter = importer,
        _courseRepo = courses {
    _read();
  }

  final String imagePath;
  final TextRecognitionService _ocr;
  final CaptureImporter _conceptImporter;
  final CourseRepository _courseRepo;

  OcrPhase _phase = OcrPhase.reading;
  List<OcrLine> _lines = [];
  List<String> _rawLines = [];
  List<Course> _courses = [];
  String? _courseId;
  bool _saving = false;

  OcrPhase get phase => _phase;
  List<OcrLine> get lines => _lines;
  List<Course> get courses => _courses;
  String? get courseId => _courseId;
  bool get saving => _saving;
  int get selectedCount => _lines.where((l) => l.selected).length;

  Future<void> _read() async {
    try {
      _courses = await _courseRepo.getCourses(includeArchived: false);
      _courseId = _courses.firstOrNull?.id;
      _rawLines = await _ocr.recognizeLines(imagePath);
      _lines = [for (final text in cleanLines(_rawLines)) OcrLine(text)];
      _phase = _lines.isEmpty ? OcrPhase.empty : OcrPhase.ready;
    } catch (_) {
      _phase = OcrPhase.error;
    }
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

  void selectCourse(String? id) {
    _courseId = id;
    notifyListeners();
  }

  /// « Créer N concepts ». Returns what was done, or null if nothing was selected.
  Future<ImportReport?> create() async {
    final chosen = [for (final l in _lines) if (l.selected) l.text];
    if (chosen.isEmpty || _saving) return null;
    _saving = true;
    notifyListeners();
    try {
      return await _conceptImporter.importLines(
        lines: chosen,
        photoPath: imagePath,
        rawText: _rawLines.join('\n'),
        courseId: _courseId,
      );
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
