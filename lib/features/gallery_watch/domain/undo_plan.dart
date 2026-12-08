/// « Retirer »: what undoing an automatic add removes, and what it must keep.
///
/// Pure Dart. The photo's source and its evidence links always go. Then:
/// - a concept the import **created** goes too, unless it has another source
///   or has been reviewed (then it belongs to the student now, and stays);
/// - an existing concept the import **linked** to the course is only unlinked
///   from that course; a concept that was in the course before is not touched.
class UndoPlan {
  const UndoPlan({required this.deleteConceptIds, required this.unlinkConceptIds});

  /// Concepts deleted with their review card (none of them was ever reviewed).
  final List<String> deleteConceptIds;

  /// Concepts unlinked from the photo's course.
  final List<String> unlinkConceptIds;
}

/// [withOtherSource]: concepts that keep evidence from another source once this
/// photo's evidence is gone. [reviewed]: concepts with at least one review event.
/// [existing]: concepts still in the database (one may have been deleted since).
UndoPlan planUndo({
  required List<String> createdConceptIds,
  required List<String> linkedConceptIds,
  required Set<String> withOtherSource,
  required Set<String> reviewed,
  required Set<String> existing,
}) {
  return UndoPlan(
    deleteConceptIds: [
      for (final id in createdConceptIds)
        if (existing.contains(id) && !withOtherSource.contains(id) && !reviewed.contains(id)) id,
    ],
    unlinkConceptIds: [
      for (final id in linkedConceptIds)
        if (existing.contains(id)) id,
    ],
  );
}
