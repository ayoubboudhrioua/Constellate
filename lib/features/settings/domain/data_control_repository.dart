/// The student's control over their own data: everything can be exported, and
/// everything can be deleted.
abstract interface class DataControlRepository {
  /// Every table of the student's content as JSON-ready maps: `{"courses": [...], "concepts": [...], ...}`.
  /// Settings and the gallery watcher's bookkeeping (`gallery_items`) are not exported.
  Future<Map<String, Object?>> exportAll();

  /// Deletes every course, concept, source, relation and review, and which gallery
  /// photos were already looked at (settings stay).
  Future<void> deleteAll();
}
