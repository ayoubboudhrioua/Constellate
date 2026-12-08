import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../library/domain/concept_repository.dart';
import '../domain/gallery_item.dart';
import '../domain/gallery_repository.dart';
import '../domain/undo_plan.dart';

class DriftGalleryRepository implements GalleryRepository {
  /// [concepts] deletes a concept with its review card; on the same database,
  /// its own transaction joins the one of [undoImport].
  DriftGalleryRepository(this._db, {required this._concepts});

  final AppDatabase _db;
  final ConceptRepository _concepts;

  @override
  Future<Set<String>> seenIds() async {
    final query = _db.selectOnly(_db.galleryItems)..addColumns([_db.galleryItems.assetId]);
    return {...await query.map((row) => row.read(_db.galleryItems.assetId)!).get()};
  }

  @override
  Future<void> save(GalleryItem item) => _db.into(_db.galleryItems).insertOnConflictUpdate(
        GalleryItemsCompanion.insert(
          assetId: item.assetId,
          seenAt: item.seenAt,
          verdict: item.verdict.name,
          reason: Value(item.reason),
          isScreenshot: Value(item.isScreenshot),
          courseId: Value(item.courseId),
          sourceId: Value(item.sourceId),
          // Only a waiting photo keeps suggestions (and the text read).
          pendingJson: Value(item.verdict == GalleryVerdict.pending ? item.pending?.encode() : null),
          createdConceptIds: Value(_ids(item.createdConceptIds)),
          linkedConceptIds: Value(_ids(item.linkedConceptIds)),
        ),
      );

  @override
  Future<GalleryItem?> getItem(String assetId) async =>
      (await (_db.select(_db.galleryItems)..where((g) => g.assetId.equals(assetId))).getSingleOrNull())
          ?.toDomain();

  @override
  Stream<List<GalleryItem>> watchItems() =>
      (_db.select(_db.galleryItems)..orderBy([(g) => OrderingTerm.desc(g.seenAt)]))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<int> forgetIgnored() => (_db.delete(_db.galleryItems)
        ..where((g) => g.verdict.isIn([GalleryVerdict.ignored.name, GalleryVerdict.unreadable.name])))
      .go();

  @override
  Future<T> atomically<T>(Future<T> Function() action) => _db.transaction(action);

  @override
  Future<String?> undoImport(String assetId) => _db.transaction(() async {
        final item = await getItem(assetId);
        if (item == null || (item.verdict != GalleryVerdict.autoAdded && item.verdict != GalleryVerdict.imported)) {
          return null;
        }
        String? keptCopy;
        final sourceId = item.sourceId;
        if (sourceId != null) {
          keptCopy = (await (_db.select(_db.sources)..where((s) => s.id.equals(sourceId))).getSingleOrNull())
              ?.localPath;
          // The photo's evidence goes first (it references the source).
          await (_db.delete(_db.evidenceLinks)..where((e) => e.sourceId.equals(sourceId))).go();
        }

        final created = item.createdConceptIds;
        final plan = planUndo(
          createdConceptIds: created,
          linkedConceptIds: item.linkedConceptIds,
          withOtherSource: await _conceptsWithEvidence(created),
          reviewed: await _reviewedConcepts(created),
          existing: await _existingConcepts([...created, ...item.linkedConceptIds]),
        );
        for (final id in plan.deleteConceptIds) {
          await _concepts.delete(id); // with its review card; joins this transaction
        }
        final courseId = item.courseId;
        if (courseId != null && plan.unlinkConceptIds.isNotEmpty) {
          await (_db.delete(_db.courseConcepts)
                ..where((l) => l.courseId.equals(courseId) & l.conceptId.isIn(plan.unlinkConceptIds)))
              .go();
        }
        if (sourceId != null) await (_db.delete(_db.sources)..where((s) => s.id.equals(sourceId))).go();

        // Remembered as set aside, so the photo is not read again.
        await save(GalleryItem(
          assetId: assetId,
          seenAt: item.seenAt,
          verdict: GalleryVerdict.dismissed,
          reason: 'Retirée.',
          isScreenshot: item.isScreenshot,
        ));
        return keptCopy;
      });

  Future<Set<String>> _conceptsWithEvidence(List<String> ids) async {
    if (ids.isEmpty) return {};
    final query = _db.selectOnly(_db.evidenceLinks, distinct: true)
      ..addColumns([_db.evidenceLinks.conceptId])
      ..where(_db.evidenceLinks.conceptId.isIn(ids));
    return {...await query.map((row) => row.read(_db.evidenceLinks.conceptId)!).get()};
  }

  Future<Set<String>> _reviewedConcepts(List<String> ids) async {
    if (ids.isEmpty) return {};
    final query = _db.selectOnly(_db.reviewEvents, distinct: true).join([
      innerJoin(_db.reviewItems, _db.reviewItems.id.equalsExp(_db.reviewEvents.reviewItemId), useColumns: false),
    ])
      ..addColumns([_db.reviewItems.conceptId])
      ..where(_db.reviewItems.conceptId.isIn(ids));
    return {...await query.map((row) => row.read(_db.reviewItems.conceptId)!).get()};
  }

  Future<Set<String>> _existingConcepts(List<String> ids) async {
    if (ids.isEmpty) return {};
    final query = _db.selectOnly(_db.concepts)
      ..addColumns([_db.concepts.id])
      ..where(_db.concepts.id.isIn(ids));
    return {...await query.map((row) => row.read(_db.concepts.id)!).get()};
  }

  static String? _ids(List<String> ids) => ids.isEmpty ? null : jsonEncode(ids);
}

extension on GalleryItemRow {
  GalleryItem toDomain() => GalleryItem(
        assetId: assetId,
        seenAt: seenAt,
        verdict: GalleryVerdict.values.asNameMap()[verdict] ?? GalleryVerdict.ignored,
        reason: reason,
        isScreenshot: isScreenshot,
        courseId: courseId,
        sourceId: sourceId,
        pending: PendingSuggestion.decode(pendingJson),
        createdConceptIds: _decodeIds(createdConceptIds),
        linkedConceptIds: _decodeIds(linkedConceptIds),
      );

  static List<String> _decodeIds(String? json) {
    if (json == null) return const [];
    try {
      return [for (final id in jsonDecode(json) as List) id as String];
    } on Object {
      return const [];
    }
  }
}
