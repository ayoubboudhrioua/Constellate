import 'package:flutter/foundation.dart';

import '../../../core/domain/course.dart';
import '../../../core/domain/source.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../domain/capture_importer.dart';
import '../domain/course_suggestion.dart';
import '../domain/document_sorter.dart';
import '../domain/pdf_pages.dart';
import '../domain/text_recognition.dart';

/// reading (« Tri en cours… ») → review (« Trie tes documents ») → done.
enum BatchPhase { reading, review, done, error }

/// One picked file, its verdict, and the student's choices.
class BatchItem {
  BatchItem({required this.path, required this.sorted, this.unreadable = false})
      : included = !unreadable && sorted.kind == DocumentKind.course,
        courseId = sorted.match?.courseId;

  /// The picked file (still outside the app: it is copied only if imported).
  final String path;
  final SortedDocument sorted;

  /// The file could not be opened (a protected PDF, a broken image).
  final bool unreadable;

  bool get isPdf => isPdfPath(path);

  /// Course material starts included, personal photos start left out.
  bool included;
  String? courseId;

  int get conceptCount => sorted.likelyConcepts.length;
}

/// What « Modeler » did, for the last step.
class BatchReport {
  const BatchReport({required this.created, required this.alreadyThere, required this.documents, required this.ignored});

  final int created;
  final int alreadyThere;

  /// Documents imported.
  final int documents;

  /// Files left out (personal or unreadable): nothing of them was kept.
  final int ignored;
}

/// ViewModel of « Import intelligent »: read every picked file on the phone,
/// sort course material from personal photos, suggest each one's course, then
/// turn the chosen ones into planets.
class BatchImportViewModel extends ChangeNotifier {
  BatchImportViewModel({
    required this.paths,
    required TextRecognitionService recognizer,
    required this._pdfs,
    required this._photos,
    required this._importer,
    required CourseRepository courses,
    required ConceptRepository concepts,
  })  : _ocr = recognizer,
        _courseRepo = courses,
        _conceptRepo = concepts {
    _readAll();
  }

  final List<String> paths;
  final TextRecognitionService _ocr;
  final PdfPageRenderer _pdfs;
  final PhotoStore _photos;
  final CaptureImporter _importer;
  final CourseRepository _courseRepo;
  final ConceptRepository _conceptRepo;

  BatchPhase _phase = BatchPhase.reading;
  final List<BatchItem> _items = [];
  final Map<BatchItem, List<List<String>>> _pages = {};
  List<Course> _courses = [];
  bool _saving = false;
  BatchReport? _report;

  BatchPhase get phase => _phase;
  List<BatchItem> get items => List.unmodifiable(_items);
  List<Course> get courses => _courses;
  bool get saving => _saving;
  BatchReport? get report => _report;

  /// How many files were read so far, for « Lecture 2 sur 5 ».
  int get readCount => _items.length;

  int get includedCount => _items.where((i) => i.included).length;
  int get plannedConcepts => _items.where((i) => i.included).fold(0, (sum, i) => sum + i.conceptCount);

  String? courseName(String? id) => _courses.where((c) => c.id == id).firstOrNull?.name;

  Future<void> _readAll() async {
    try {
      _courses = await _courseRepo.getCourses(includeArchived: false);
      final vocabulary = await _vocabulary();
      for (final path in paths) {
        try {
          final List<List<String>> pages;
          if (isPdfPath(path)) {
            final images = (await _pdfs.renderPages(path)).imagePaths;
            try {
              pages = [for (final image in images) await _ocr.recognizeLines(image)];
            } finally {
              await _pdfs.discardPages(images); // the rendered pages were only for the reading
            }
          } else {
            pages = [await _ocr.recognizeLines(path)];
          }
          final item = BatchItem(path: path, sorted: sortDocument(pages, courses: vocabulary));
          _pages[item] = pages;
          _items.add(item);
        } catch (_) {
          // One bad file does not stop the others.
          _items.add(BatchItem(
            path: path,
            unreadable: true,
            sorted: const SortedDocument(kind: DocumentKind.personal, concepts: []),
          ));
        }
        notifyListeners();
      }
      _phase = BatchPhase.review;
    } catch (_) {
      _phase = BatchPhase.error;
    }
    notifyListeners();
  }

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

  void setIncluded(BatchItem item, bool included) {
    if (item.unreadable) return;
    item.included = included;
    notifyListeners();
  }

  void setCourse(BatchItem item, String? courseId) {
    item.courseId = courseId;
    notifyListeners();
  }

  /// « Modeler N planètes »: each chosen file is copied into the app (it
  /// becomes the source) and its likely concepts become planets of its course.
  Future<void> create() async {
    if (_saving || includedCount == 0) return;
    _saving = true;
    notifyListeners();
    var created = 0;
    var alreadyThere = 0;
    try {
      for (final item in _items.where((i) => i.included)) {
        final concepts = item.sorted.likelyConcepts;
        if (concepts.isEmpty) continue;
        final kept = await _photos.keep(item.path);
        final pages = _pages[item] ?? const [];
        final result = await _importer.importLines(
          lines: [for (final c in concepts) c.name],
          definitions: {
            for (final c in concepts)
              if (c.definition.isNotEmpty) c.name: c.definition,
          },
          sourcePath: kept,
          sourceType: item.isPdf ? SourceType.pdf : SourceType.photo,
          rawText: [for (final page in pages) ...page].join('\n'),
          courseId: item.courseId,
        );
        created += result.created;
        alreadyThere += result.alreadyThere;
      }
      _report = BatchReport(
        created: created,
        alreadyThere: alreadyThere,
        documents: includedCount,
        ignored: _items.length - includedCount,
      );
      _phase = BatchPhase.done;
    } catch (_) {
      _phase = BatchPhase.error;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
