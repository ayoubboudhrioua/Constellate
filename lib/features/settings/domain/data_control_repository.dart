/// The student's control over their own data: everything can be exported, and
/// everything can be deleted.
abstract interface class DataControlRepository {
  /// Every table as JSON-ready maps: `{"courses": [...], "concepts": [...], ...}`.
  Future<Map<String, Object?>> exportAll();

  /// Deletes every course, concept, source, relation and review (settings stay).
  Future<void> deleteAll();
}
