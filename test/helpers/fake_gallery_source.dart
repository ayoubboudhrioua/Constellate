import 'dart:async';
import 'dart:typed_data';

import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_asset.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_source.dart';

/// A gallery without a phone: a list of photos, an access state, and records of
/// what was asked. The default in screen tests (the feature is off there).
class FakeGallerySource implements GallerySource {
  FakeGallerySource({
    this.state = GalleryAccess.denied,
    this.answer = GalleryAccess.granted,
    List<GalleryAsset>? assets,
  }) : assets = assets ?? [];

  /// What [access] says.
  GalleryAccess state;

  /// What the student answers to the permission dialog.
  GalleryAccess answer;

  final List<GalleryAsset> assets;

  /// Photos deleted from the gallery since they were listed.
  final Set<String> gone = {};

  int permissionRequests = 0;
  int clearCacheCalls = 0;
  int settingsOpened = 0;
  int morePhotosChosen = 0;
  final _changes = StreamController<void>.broadcast();

  /// Simulates a new photo taken while the app is open.
  void emitChange() => _changes.add(null);

  @override
  Future<GalleryAccess> access() async => state;

  @override
  Future<GalleryAccess> requestAccess() async {
    permissionRequests++;
    return state = answer;
  }

  @override
  Future<List<GalleryAsset>> listSince(DateTime? since, {required int offset, required int limit}) async {
    final visible = [
      for (final a in assets)
        if (since == null || !a.takenAt.isBefore(since)) a,
    ]..sort((a, b) => a.takenAt.compareTo(b.takenAt));
    return visible.skip(offset).take(limit).toList();
  }

  /// The OCR fakes read the text by this path.
  @override
  Future<String?> filePath(String assetId) async => gone.contains(assetId) ? null : '/gallery/$assetId.jpg';

  @override
  Future<Uint8List?> thumbnail(String assetId) async => null;

  @override
  Stream<void> changes() => _changes.stream;

  @override
  Future<void> chooseMorePhotos() async => morePhotosChosen++;

  @override
  Future<void> openSystemSettings() async => settingsOpened++;

  @override
  Future<void> clearCache() async => clearCacheCalls++;
}

/// A camera photo taken at [takenAt], 3000 × 4000.
GalleryAsset cameraPhoto(String id, DateTime takenAt, {String path = 'DCIM/Camera/', String? name}) => GalleryAsset(
      id: id,
      takenAt: takenAt,
      mimeType: 'image/jpeg',
      width: 3000,
      height: 4000,
      relativePath: path,
      fileName: name ?? 'IMG_$id.jpg',
    );

/// A phone screenshot taken at [takenAt], 1080 × 2400.
GalleryAsset screenshot(String id, DateTime takenAt) => GalleryAsset(
      id: id,
      takenAt: takenAt,
      mimeType: 'image/png',
      width: 1080,
      height: 2400,
      relativePath: 'Pictures/Screenshots/',
      fileName: 'Screenshot_$id.png',
    );

/// OCR for the fake gallery: the text of each photo, by its id (from the path
/// [FakeGallerySource.filePath] gives). An id without text cannot be read.
class FakeGalleryOcr implements TextRecognitionService {
  FakeGalleryOcr(this.textById);

  final Map<String, List<String>> textById;

  @override
  Future<List<String>> recognizeLines(String imagePath) async {
    final lines = textById[imagePath.split('/').last.replaceAll('.jpg', '')];
    if (lines == null) throw StateError('unreadable');
    return lines;
  }
}
