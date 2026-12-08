import 'gallery_item.dart';

/// The watcher's memory (`gallery_items`): which gallery photos were already
/// looked at, and what became of each one.
abstract interface class GalleryRepository {
  /// Every photo already looked at, so none is read twice.
  Future<Set<String>> seenIds();

  /// Saves (or replaces) the row of [item.assetId].
  Future<void> save(GalleryItem item);

  Future<GalleryItem?> getItem(String assetId);

  /// Every row, newest first, re-emitted after every change.
  Stream<List<GalleryItem>> watchItems();

  /// « Oublier les photos ignorées »: deletes the ignored and unreadable rows. Returns how many.
  Future<int> forgetIgnored();

  /// « Retirer » an added photo (see `planUndo`): deletes its source, its
  /// evidence, the concepts it created that nothing else holds, and the course
  /// links it made; the row becomes « dismissed » so the photo is not read again.
  /// Returns the kept copy of the photo (to delete), or null.
  Future<String?> undoImport(String assetId);

  /// Runs [action] in one database transaction: all of it is saved, or nothing.
  Future<T> atomically<T>(Future<T> Function() action);
}
