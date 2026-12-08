import '../../../core/domain/source.dart';
import '../../library/domain/concept_editor.dart';
import '../../library/domain/course_repository.dart';
import 'source_repository.dart';

/// What « Créer N concepts » did.
class ImportReport {
  const ImportReport({
    required this.created,
    required this.alreadyThere,
    this.sourceId,
    this.createdConceptIds = const [],
    this.linkedConceptIds = const [],
  });

  /// New concepts.
  final int created;

  /// Lines that matched an existing concept: linked (to the course) instead of duplicated.
  final int alreadyThere;

  /// The source made for the photo (or PDF).
  final String? sourceId;

  /// The concepts this import created (for « Retirer » in « Photos de cours automatiques »).
  final List<String> createdConceptIds;

  /// Existing concepts this import linked to the course; they were not in it before.
  final List<String> linkedConceptIds;
}

/// Turns the lines chosen on the OCR screen into concepts (with the definition
/// the document gave, when it gave one: [definitions] maps a line to it).
///
/// The photo (or PDF) becomes one source; each line becomes a concept (or, if
/// that concept already exists, it is linked to the course instead: one idea =
/// one concept), with an evidence link "this line of this photo".
class CaptureImporter {
  CaptureImporter({
    required this.editor,
    required this.courses,
    required this.sources,
  });

  final ConceptEditor editor;
  final CourseRepository courses;
  final SourceRepository sources;

  /// [sourcePath] is the kept photo (or PDF) inside the app; [sourceType] says which.
  Future<ImportReport> importLines({
    required List<String> lines,
    required String sourcePath,
    required String rawText,
    String? courseId,
    SourceType sourceType = SourceType.photo,
    Map<String, String> definitions = const {},
  }) async {
    final source = await sources.create(
      type: sourceType,
      localPath: sourcePath,
      rawText: rawText,
    );
    var created = 0;
    var alreadyThere = 0;
    final createdIds = <String>[];
    final linkedIds = <String>[];
    // What was already in the course, so « Retirer » only unlinks what this import linked.
    final inCourseBefore = courseId == null
        ? const <String>{}
        : {for (final link in await courses.getLinks()) if (link.courseId == courseId) link.conceptId};
    for (final line in lines) {
      final result = await editor.add(name: line, definition: definitions[line] ?? '', courseId: courseId);
      final String conceptId;
      switch (result) {
        case Saved(:final concept):
          created++;
          conceptId = concept.id;
          createdIds.add(concept.id);
        case DuplicateName(:final existing):
          alreadyThere++;
          conceptId = existing.id;
          if (courseId != null) {
            final newLink = !inCourseBefore.contains(conceptId) &&
                !createdIds.contains(conceptId) &&
                !linkedIds.contains(conceptId);
            await courses.link(courseId: courseId, conceptId: conceptId);
            if (newLink) linkedIds.add(conceptId);
          }
          // An existing concept without a definition gets the one the document gives.
          final definition = definitions[line];
          if (existing.definition.isEmpty && definition != null) {
            await editor.edit(existing.id, name: existing.name, definition: definition);
          }
        case InvalidName():
          continue;
      }
      await sources.addEvidence(conceptId: conceptId, sourceId: source.id, excerpt: line);
    }
    return ImportReport(
      created: created,
      alreadyThere: alreadyThere,
      sourceId: source.id,
      createdConceptIds: createdIds,
      linkedConceptIds: linkedIds,
    );
  }
}
