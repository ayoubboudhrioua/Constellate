import '../../../core/database/app_database.dart';
import '../domain/data_control_repository.dart';

class DriftDataControlRepository implements DataControlRepository {
  DriftDataControlRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Map<String, Object?>> exportAll() async {
    // Drift row classes know how to turn themselves into JSON (dates as ISO text).
    Future<List<Map<String, Object?>>> rows(Future<List<dynamic>> query) async =>
        [for (final row in await query) (row.toJson() as Map<String, Object?>)];

    return {
      'courses': await rows(_db.select(_db.courses).get()),
      'concepts': await rows(_db.select(_db.concepts).get()),
      'course_concepts': await rows(_db.select(_db.courseConcepts).get()),
      'sources': await rows(_db.select(_db.sources).get()),
      'evidence_links': await rows(_db.select(_db.evidenceLinks).get()),
      'concept_edges': await rows(_db.select(_db.conceptEdges).get()),
      'review_items': await rows(_db.select(_db.reviewItems).get()),
      'review_events': await rows(_db.select(_db.reviewEvents).get()),
      'schedule_state': await rows(_db.select(_db.scheduleStates).get()),
      // Not `gallery_items`: it is bookkeeping (which gallery photos were already
      // looked at), not the student's content; ids of gallery photos mean nothing elsewhere.
    };
  }

  /// Children first, so no foreign key is ever left pointing at a deleted row.
  @override
  Future<void> deleteAll() => _db.transaction(() async {
        // The gallery watcher's memory goes too (it points to sources and courses).
        await _db.delete(_db.galleryItems).go();
        await _db.delete(_db.scheduleStates).go();
        await _db.delete(_db.reviewEvents).go();
        await _db.delete(_db.reviewItems).go();
        await _db.delete(_db.conceptEdges).go();
        await _db.delete(_db.evidenceLinks).go();
        await _db.delete(_db.courseConcepts).go();
        await _db.delete(_db.sources).go();
        await _db.delete(_db.concepts).go();
        await _db.delete(_db.courses).go();
      });
}
