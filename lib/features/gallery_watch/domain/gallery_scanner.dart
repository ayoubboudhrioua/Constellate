/// One scan of the gallery: steps A (pre-filter), B (OCR in place), C (policy)
/// and D (act) for each new photo, oldest first.
///
/// Pure Dart: the gallery, ML Kit, the database and the file copy are all
/// interfaces, so tests run it with fakes, an in-memory database and a fixed clock.
library;

import '../../../core/domain/clock.dart';
import '../../../core/settings/gallery_watch_settings.dart';
import '../../capture/domain/capture_importer.dart';
import '../../capture/domain/concept_spotter.dart';
import '../../capture/domain/course_suggestion.dart';
import '../../capture/domain/document_sorter.dart';
import '../../capture/domain/text_recognition.dart';
import 'auto_import_policy.dart';
import 'gallery_item.dart';
import 'gallery_prefilter.dart';
import 'gallery_repository.dart';
import 'gallery_source.dart';

/// At most this many photos are read (OCR) per scan, so a scan stays a matter
/// of seconds; the oldest go first and the rest wait for the next scan.
const int maxPhotosPerScan = 15;

/// « Analyser aussi les 7 derniers jours » looks this far back.
const Duration lastWeekWindow = Duration(days: 7);

/// The gallery is listed this many items at a time.
const int _pageSize = 100;

/// What one scan did.
class ScanReport {
  const ScanReport({
    this.added = 0,
    this.pending = 0,
    this.ignored = 0,
    this.unreadable = 0,
    this.morePhotosWaiting = false,
    this.cancelled = false,
  });

  /// Photos added to a course on their own.
  final int added;

  /// Photos waiting in « À vérifier ».
  final int pending;
  final int ignored;
  final int unreadable;

  /// The 15-photo cap was reached: the next scan goes on.
  final bool morePhotosWaiting;

  /// Stopped early (the app went to the background).
  final bool cancelled;

  int get read => added + pending + ignored + unreadable;
  bool get foundSomething => added > 0 || pending > 0;
}

class GalleryScanner {
  GalleryScanner({
    required this.source,
    required this.recognizer,
    required this.repository,
    required this.photos,
    required this.importer,
    required this.vocabulary,
    required this.now,
    required this.deleteFile,
  });

  final GallerySource source;
  final TextRecognitionService recognizer;
  final GalleryRepository repository;
  final PhotoStore photos;
  final CaptureImporter importer;

  /// The courses and their concepts' names, read again after each import.
  final Future<List<CourseVocabulary>> Function() vocabulary;
  final Clock now;

  /// Deletes a kept copy that ended up unused (an import that failed, « Retirer »).
  final Future<void> Function(String path) deleteFile;

  /// Reads the new photos taken at or after [readFrom] (any date with
  /// [GalleryAccess.limited]), until [maxPhotosPerScan] are read or
  /// [isCancelled] turns true. Checked between photos: a photo is saved whole
  /// or not at all, and an unsaved one is simply read again next time.
  Future<ScanReport> scan({
    required GalleryWatchSettings settings,
    required GalleryAccess access,
    required DateTime readFrom,
    required bool Function() isCancelled,
  }) async {
    final limited = access == GalleryAccess.limited;
    final seen = await repository.seenIds();
    var courses = await vocabulary();
    var added = 0, pending = 0, ignored = 0, unreadable = 0, read = 0;
    var more = false, cancelled = false;

    var offset = 0;
    scanning:
    while (true) {
      final page = await source.listSince(limited ? null : readFrom, offset: offset, limit: _pageSize);
      offset += page.length;
      for (final asset in page) {
        if (isCancelled()) {
          cancelled = true;
          break scanning;
        }
        final decision = prefilter(asset, seenIds: seen, readFrom: readFrom, settings: settings, limitedAccess: limited);
        if (decision is! ReadPhoto) continue;
        if (read == maxPhotosPerScan) {
          more = true;
          break scanning;
        }
        read++;

        final outcome = await _readOne(asset.id, decision.isScreenshot, courses, settings.mode, isCancelled);
        switch (outcome) {
          case GalleryVerdict.autoAdded:
            added++;
            courses = await vocabulary(); // the new concepts help file the next photos
          case GalleryVerdict.pending:
            pending++;
          case GalleryVerdict.ignored:
            ignored++;
          case GalleryVerdict.unreadable:
            unreadable++;
          case null: // cancelled while ML Kit was reading: nothing saved
            cancelled = true;
            break scanning;
          case GalleryVerdict.imported || GalleryVerdict.dismissed:
            break;
        }
        seen.add(asset.id);
      }
      if (page.length < _pageSize) break;
    }
    return ScanReport(
      added: added,
      pending: pending,
      ignored: ignored,
      unreadable: unreadable,
      morePhotosWaiting: more,
      cancelled: cancelled,
    );
  }

  /// Steps B, C and D for one photo. Returns its verdict, or null when the scan
  /// was cancelled before anything was saved.
  Future<GalleryVerdict?> _readOne(
    String assetId,
    bool isScreenshot,
    List<CourseVocabulary> courses,
    GalleryWatchMode mode,
    bool Function() isCancelled,
  ) async {
    final lines = await _readText(assetId);
    if (isCancelled()) return null;
    if (lines == null) {
      await _save(assetId, GalleryVerdict.unreadable, 'Impossible de lire cette photo.', isScreenshot);
      return GalleryVerdict.unreadable;
    }

    final verdict = decideAutoImport(lines.text, isScreenshot: isScreenshot, courses: courses);
    switch (verdict.decision) {
      case AutoImportDecision.ignore:
        // Only the id, the verdict and the reason: no copy, no text.
        await _save(assetId, GalleryVerdict.ignored, verdict.reason, isScreenshot);
        return GalleryVerdict.ignored;
      case AutoImportDecision.autoAdd when mode == GalleryWatchMode.automatic:
        await _import(
          assetId,
          path: lines.path,
          rawText: lines.text.join('\n'),
          concepts: verdict.concepts,
          courseId: verdict.courseId,
          verdict: GalleryVerdict.autoAdded,
          reason: verdict.reason,
          isScreenshot: isScreenshot,
        );
        return GalleryVerdict.autoAdded;
      case AutoImportDecision.autoAdd || AutoImportDecision.ask:
        await repository.save(GalleryItem(
          assetId: assetId,
          seenAt: now(),
          verdict: GalleryVerdict.pending,
          reason: verdict.reason,
          isScreenshot: isScreenshot,
          courseId: verdict.courseId,
          pending: PendingSuggestion(
            concepts: [for (final c in verdict.concepts) SuggestedConcept(c.name, definition: c.definition)],
            rawText: lines.text.join('\n'),
            courseId: verdict.courseId,
            // Sure cases (mode « Me demander ») and clear courses start included.
            checked: verdict.decision == AutoImportDecision.autoAdd || verdict.courseIsClear,
          ),
        ));
        return GalleryVerdict.pending;
    }
  }

  /// « Modeler » in « À vérifier »: adds a waiting photo with its suggested
  /// notions to [courseId]. Returns false when the photo is gone from the gallery.
  Future<bool> importPending(String assetId, {String? courseId}) async {
    final item = await repository.getItem(assetId);
    final pending = item?.pending;
    if (item == null || pending == null || item.verdict != GalleryVerdict.pending) return false;
    final path = await source.filePath(assetId);
    if (path == null) return false;
    await _import(
      assetId,
      path: path,
      rawText: pending.rawText,
      concepts: [for (final c in pending.concepts) SpottedConcept(c.name, definition: c.definition)],
      courseId: courseId,
      verdict: GalleryVerdict.imported,
      reason: item.reason,
      isScreenshot: item.isScreenshot,
    );
    return true;
  }

  /// « Voir quand même » → « Lire »: an ignored photo is read again and goes to
  /// « À vérifier » with every notion spotted (strong ones first), unchecked.
  /// Returns false when the photo is gone or has no notion at all.
  Future<bool> readAgain(String assetId) async {
    final item = await repository.getItem(assetId);
    if (item == null) return false;
    final lines = await _readText(assetId);
    if (lines == null) return false;
    final sorted = sortDocument([lines.text], courses: await vocabulary());
    if (sorted.concepts.isEmpty) return false;
    await repository.save(GalleryItem(
      assetId: assetId,
      seenAt: now(),
      verdict: GalleryVerdict.pending,
      reason: 'Repêchée : vérifie les notions.',
      isScreenshot: item.isScreenshot,
      courseId: sorted.match?.courseId,
      pending: PendingSuggestion(
        concepts: [for (final c in sorted.concepts) SuggestedConcept(c.name, definition: c.definition)],
        rawText: lines.text.join('\n'),
        courseId: sorted.match?.courseId,
      ),
    ));
    return true;
  }

  /// The photo's lines, read in place; null if it cannot be opened or read.
  Future<({String path, List<String> text})?> _readText(String assetId) async {
    try {
      final path = await source.filePath(assetId);
      if (path == null) return null;
      return (path: path, text: await recognizer.recognizeLines(path));
    } on Object {
      return null;
    }
  }

  /// Copies the photo into the app (it becomes the source) and imports the
  /// notions: the path « Import intelligent » uses. The import and its row are
  /// one transaction; if it fails, the copy is deleted.
  Future<void> _import(
    String assetId, {
    required String path,
    required String rawText,
    required List<SpottedConcept> concepts,
    required String? courseId,
    required GalleryVerdict verdict,
    required String reason,
    required bool isScreenshot,
  }) async {
    final kept = await photos.keep(path);
    try {
      await repository.atomically(() async {
        final report = await importer.importLines(
          lines: [for (final c in concepts) c.name],
          definitions: {
            for (final c in concepts)
              if (c.definition.isNotEmpty) c.name: c.definition,
          },
          sourcePath: kept,
          rawText: rawText,
          courseId: courseId,
        );
        await repository.save(GalleryItem(
          assetId: assetId,
          seenAt: now(),
          verdict: verdict,
          reason: reason,
          isScreenshot: isScreenshot,
          courseId: courseId,
          sourceId: report.sourceId,
          createdConceptIds: report.createdConceptIds,
          linkedConceptIds: report.linkedConceptIds,
        ));
      });
    } on Object {
      await deleteFile(kept);
      rethrow;
    }
  }

  Future<void> _save(String assetId, GalleryVerdict verdict, String reason, bool isScreenshot) =>
      repository.save(GalleryItem(
        assetId: assetId,
        seenAt: now(),
        verdict: verdict,
        reason: reason,
        isScreenshot: isScreenshot,
      ));
}
