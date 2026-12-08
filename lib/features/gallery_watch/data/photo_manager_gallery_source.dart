import 'dart:async';

import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';

import '../domain/gallery_asset.dart';
import '../domain/gallery_source.dart';

/// The phone's gallery through `photo_manager` (Android MediaStore), images only.
///
/// Nothing leaves the phone. The photo is read where it is: on Android 11+ the
/// plugin gives the gallery file's own path. On Android 10 it hands a temporary
/// copy instead (`pm_…` in the app's cache): [clearCache] deletes those after
/// every scan and at app start.
class PhotoManagerGallerySource implements GallerySource {
  const PhotoManagerGallerySource();

  /// Images only (READ_MEDIA_IMAGES, plus READ_MEDIA_VISUAL_USER_SELECTED on
  /// Android 14+), never the location of the photos.
  static const _images = PermissionRequestOption(
    androidPermission: AndroidPermission(type: RequestType.image, mediaLocation: false),
  );

  static GalleryAccess _toAccess(PermissionState state) => switch (state) {
        PermissionState.authorized => GalleryAccess.granted,
        PermissionState.limited => GalleryAccess.limited,
        _ => GalleryAccess.denied,
      };

  @override
  Future<GalleryAccess> access() async => _toAccess(await PhotoManager.getPermissionState(requestOption: _images));

  @override
  Future<GalleryAccess> requestAccess() async =>
      _toAccess(await PhotoManager.requestPermissionExtend(requestOption: _images));

  @override
  Future<List<GalleryAsset>> listSince(DateTime? since, {required int offset, required int limit}) async {
    final filter = FilterOptionGroup(
      // The size rule is ours (gallery_prefilter.dart); the file name is needed to spot screenshots.
      imageOption: const FilterOption(needTitle: true, sizeConstraint: SizeConstraint(ignoreSize: true)),
      createTimeCond: DateTimeCond(
        min: since ?? DateTimeCond.zero,
        max: DateTime.now().add(const Duration(days: 1)),
      ),
      orders: const [OrderOption(type: OrderOptionType.createDate, asc: true)], // oldest first
    );
    final assets = await PhotoManager.getAssetListRange(
      start: offset,
      end: offset + limit,
      type: RequestType.image,
      filterOption: filter,
    );
    return [for (final asset in assets) _toGalleryAsset(asset)];
  }

  static GalleryAsset _toGalleryAsset(AssetEntity asset) => GalleryAsset(
        id: asset.id,
        takenAt: asset.createDateTime,
        kind: switch (asset.type) {
          AssetType.image => GalleryMediaKind.image,
          AssetType.video => GalleryMediaKind.video,
          _ => GalleryMediaKind.other,
        },
        mimeType: asset.mimeType,
        width: asset.width,
        height: asset.height,
        relativePath: asset.relativePath ?? '',
        fileName: asset.title ?? '',
      );

  @override
  Future<String?> filePath(String assetId) async {
    final asset = await AssetEntity.fromId(assetId);
    return (await asset?.file)?.path;
  }

  @override
  Future<Uint8List?> thumbnail(String assetId) async {
    final asset = await AssetEntity.fromId(assetId);
    return asset?.thumbnailDataWithSize(const ThumbnailSize.square(160), quality: 80);
  }

  @override
  Stream<void> changes() {
    late final StreamController<void> controller;
    void onChange(MethodCall _) => controller.add(null);
    controller = StreamController<void>(
      onListen: () {
        PhotoManager.addChangeCallback(onChange);
        PhotoManager.startChangeNotify();
      },
      onCancel: () {
        PhotoManager.removeChangeCallback(onChange);
        return PhotoManager.stopChangeNotify();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> chooseMorePhotos() => PhotoManager.presentLimited(type: RequestType.image);

  @override
  Future<void> openSystemSettings() => PhotoManager.openSetting();

  @override
  Future<void> clearCache() => PhotoManager.clearFileCache();
}
