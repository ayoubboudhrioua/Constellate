import 'dart:typed_data';

import 'gallery_asset.dart';

/// What Android lets the app see of the gallery.
enum GalleryAccess {
  /// Every photo.
  granted,

  /// Android 14+ « selected photos only »: just the photos the student chose.
  limited,

  /// Refused (or never asked): nothing is read.
  denied,
}

/// The phone's gallery. The app uses `photo_manager`; tests use a fake.
///
/// Everything stays on the phone: the photo is read where it is (its file is
/// never copied before the verdict), thumbnails are kept in memory only.
abstract interface class GallerySource {
  /// The current access, without asking.
  Future<GalleryAccess> access();

  /// Asks Android (the system dialog). Only called when the student switches the feature on.
  Future<GalleryAccess> requestAccess();

  /// Still images and other media taken at or after [since] (null: all the
  /// visible ones), **oldest first**, [limit] at a time from [offset].
  Future<List<GalleryAsset>> listSince(DateTime? since, {required int offset, required int limit});

  /// The photo's file, for the OCR to read in place; null if it is gone.
  Future<String?> filePath(String assetId);

  /// A small preview for the inbox (in memory), or null.
  Future<Uint8List?> thumbnail(String assetId);

  /// Emits when the gallery changes (a new photo…), while it is listened to.
  Stream<void> changes();

  /// Android 14+ with « selected photos only »: lets the student choose more photos.
  Future<void> chooseMorePhotos();

  /// Opens the app's page in Android's settings (to allow photos after a refusal).
  Future<void> openSystemSettings();

  /// Deletes the temporary copies the plugin may have made to read a photo
  /// (Android 10 only) and its thumbnail cache.
  Future<void> clearCache();
}
