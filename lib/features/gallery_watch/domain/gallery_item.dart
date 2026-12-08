import 'dart:convert';

/// What became of a photo the watcher looked at. Stored by name: never rename
/// a value without a migration.
enum GalleryVerdict {
  /// Added on its own (mode « Automatique »); « Retirer » undoes it.
  autoAdded,

  /// Waits in « À vérifier ».
  pending,

  /// Judged personal or without text: only its id, this verdict and the reason are kept.
  ignored,

  /// The file could not be opened or read.
  unreadable,

  /// Added by the student from « À vérifier ».
  imported,

  /// Set aside by the student, or removed after an automatic add.
  dismissed,
}

/// One notion suggested for a photo in « À vérifier ».
class SuggestedConcept {
  const SuggestedConcept(this.name, {this.definition = ''});

  final String name;
  final String definition;
}

/// What a photo in « À vérifier » would add. Kept only while it waits, cleared
/// once the student decides.
class PendingSuggestion {
  const PendingSuggestion({
    required this.concepts,
    required this.rawText,
    this.courseId,
    this.checked = false,
  });

  final List<SuggestedConcept> concepts;

  /// The text read, saved with the source if the student adds the photo. Only
  /// photos that look like course material are ever pending: a personal photo's
  /// text is never stored.
  final String rawText;
  final String? courseId;

  /// Starts included (« Modeler » takes it) when the course was clear.
  final bool checked;

  String encode() => jsonEncode({
        'concepts': [
          for (final c in concepts) {'name': c.name, if (c.definition.isNotEmpty) 'definition': c.definition},
        ],
        'rawText': rawText,
        if (courseId != null) 'courseId': courseId,
        'checked': checked,
      });

  /// Null when [text] is missing or damaged.
  static PendingSuggestion? decode(String? text) {
    if (text == null) return null;
    try {
      final json = jsonDecode(text) as Map<String, Object?>;
      return PendingSuggestion(
        concepts: [
          for (final c in json['concepts'] as List)
            SuggestedConcept((c as Map)['name'] as String, definition: c['definition'] as String? ?? ''),
        ],
        rawText: json['rawText'] as String? ?? '',
        courseId: json['courseId'] as String?,
        checked: json['checked'] == true,
      );
    } on Object {
      return null;
    }
  }
}

/// One row of `gallery_items`: a photo the watcher already looked at.
class GalleryItem {
  const GalleryItem({
    required this.assetId,
    required this.seenAt,
    required this.verdict,
    required this.reason,
    this.isScreenshot = false,
    this.courseId,
    this.sourceId,
    this.pending,
    this.createdConceptIds = const [],
    this.linkedConceptIds = const [],
  });

  /// The gallery's id: the photo itself stays in the gallery.
  final String assetId;
  final DateTime seenAt;
  final GalleryVerdict verdict;

  /// French, shown in the inbox (« 3 notions de Réseaux IP repérées. »).
  final String reason;
  final bool isScreenshot;

  /// The course it was filed in (added photos) or suggested for (pending ones).
  final String? courseId;

  /// The source the import created (added photos only).
  final String? sourceId;

  /// Only for [GalleryVerdict.pending].
  final PendingSuggestion? pending;

  /// For « Retirer »: the concepts this import created…
  final List<String> createdConceptIds;

  /// …and the existing concepts it linked to the course (they were not in it before).
  final List<String> linkedConceptIds;
}
