import 'package:flutter/foundation.dart';

import '../../../core/domain/course.dart';
import '../../../core/domain/source.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../domain/capture_importer.dart';
import '../domain/concept_spotter.dart';
import '../domain/course_suggestion.dart';
import '../domain/ocr_diagnostics.dart';
import '../domain/ocr_fallback.dart';
import '../domain/reading_layout.dart';
import '../domain/text_recognition.dart';

/// reading (« Lecture en cours… ») → review (« Vérifie avant de modeler ») →
/// done (« Une planète de plus »). Or: empty (no text at all) / error.
enum OcrPhase { reading, review, done, empty, error }

/// Where a line on the review screen comes from.
enum OcrLineKind {
  /// Found by the spotter (« Concepts repérés », « Peut-être aussi »), or added by hand.
  spotted,

  /// Text read but no concept spotted: a known concept or an acronym found in the sentences.
  suggestion,

  /// Text read but no concept spotted: one line as it was read (« Texte lu »).
  readLine,
}

/// The real steps of the reading, shown as a checklist.
enum ReadingStep { keepPhoto, readText, spotConcepts }

/// One spotted concept: its (editable) text and whether it will become a planet.
class OcrLine {
  OcrLine(this.text, {this.definition = '', this.likely = true, this.kind = OcrLineKind.spotted})
      : selected = likely && kind == OcrLineKind.spotted;

  /// From the spotter: strong candidates are likely concepts, weak ones maybe.
  OcrLine.spotted(SpottedConcept concept)
      : this(concept.name, definition: concept.definition, likely: concept.confidence == Confidence.strong);

  String text;

  /// The definition written in the document (« OSPF : protocole … »), or ''.
  final String definition;

  /// Likely concepts start selected; the others (« Peut-être aussi ») start aside.
  final bool likely;

  /// Suggestions and read lines always start aside: the student chooses.
  final OcrLineKind kind;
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
  bool _noConceptSpotted = false;
  bool _writingByHand = false;
  bool _unsure = false;
  OcrCode? _code;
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
  List<OcrLine> get likelyLines => [for (final l in _lines) if (l.kind == OcrLineKind.spotted && l.likely) l];
  List<OcrLine> get maybeLines => [for (final l in _lines) if (l.kind == OcrLineKind.spotted && !l.likely) l];

  /// Text was read but the spotter kept nothing: « Suggestions » and « Texte lu ».
  List<OcrLine> get suggestionLines => [for (final l in _lines) if (l.kind == OcrLineKind.suggestion) l];
  List<OcrLine> get readLines => [for (final l in _lines) if (l.kind == OcrLineKind.readLine) l];

  /// True when ML Kit read text in which no concept was spotted (a paragraph,
  /// an exercise sheet): the screen says so and lets the student choose.
  bool get noConceptSpotted => _noConceptSpotted;

  /// « Écrire les concepts »: the student types them; the image stays the source.
  bool get writingByHand => _writingByHand;

  /// ML Kit was not sure of its reading (often handwriting): the screen says so.
  bool get unsure => _unsure;

  /// The short code shown on the empty and error screens (« OCR-LECTURE »).
  OcrCode? get code => _code;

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
      final confidences = <double>[];
      for (final path in imagePaths) {
        final reading = await readImage(_ocr, path);
        _pages.add(reading.lines);
        if (reading.meanConfidence != null) confidences.add(reading.meanConfidence!);
      }
      _unsure = confidences.isNotEmpty && confidences.reduce((a, b) => a + b) / confidences.length < unsureReading;
      _setStep(ReadingStep.spotConcepts);
      // 3. Lines become candidate concepts (titles, dates, headers… are left out),
      //    and the words of the document point to a course.
      final knownNames = [for (final c in await _conceptRepo.getAll()) c.name];
      _lines = [
        for (final concept in spotConcepts(_pages, courseNames: [for (final c in _courses) c.name]))
          OcrLine.spotted(concept),
      ];
      _suggestion = suggestCourse(_rawText, await _vocabulary());
      if (_suggestion != null) _courseId = _suggestion!.courseId;
      if (!hasReadableText(_pages)) {
        // Nothing with letters at all: the reading really found no text.
        _phase = OcrPhase.empty;
        _code = OcrCode.empty;
      } else {
        if (_lines.isEmpty) {
          // Text was read, but none of it looks like a concept name (prose,
          // questions…): offer what is in it, nothing chosen in advance.
          _noConceptSpotted = true;
          _lines = [
            for (final name in suggestionsInText(_pages, knownNames: knownNames))
              OcrLine(name, likely: false, kind: OcrLineKind.suggestion),
            for (final line in linesRead(_pages)) OcrLine(line, likely: false, kind: OcrLineKind.readLine),
          ];
        }
        _phase = OcrPhase.review;
      }
      logOcr(OcrStage.spot,
          linesRead: _pages.fold<int>(0, (sum, page) => sum + page.length),
          linesKept: _noConceptSpotted ? 0 : _lines.length);
    } catch (error) {
      logOcr(OcrStage.read, error: error);
      _code = codeForReadingError(error);
      _phase = OcrPhase.error;
    }
    notifyListeners();
  }

  /// « Réessayer »: reads the same image(s) again.
  Future<void> retry() async {
    if (_phase != OcrPhase.error && _phase != OcrPhase.empty) return;
    _pages.clear();
    _lines = [];
    _noConceptSpotted = false;
    _unsure = false;
    _code = null;
    _phase = OcrPhase.reading;
    _step = ReadingStep.keepPhoto;
    notifyListeners();
    await _read();
  }

  /// « Écrire les concepts »: the review step with no line, for « + Ajouter ».
  /// The image is still saved as the concepts' source.
  void writeByHand() {
    _writingByHand = true;
    _noConceptSpotted = false;
    _lines = [];
    _phase = OcrPhase.review;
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
