import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/camera.dart';
import '../domain/ocr_diagnostics.dart';

/// The phone's camera app, through `image_picker`.
class ImagePickerCamera implements CameraCapture {
  ImagePickerCamera([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> takePhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 2400, // enough for text, keeps files small
        imageQuality: 90,
      );
      return picked?.path;
    } on PlatformException catch (error) {
      logOcr(OcrStage.camera, error: error);
      if (error.code == 'camera_access_denied') throw const CameraRefused();
      rethrow;
    }
  }

  /// image_picker's README: on Android, call `retrieveLostData` at every start,
  /// because Android may destroy the app while the camera app is open.
  @override
  Future<String?> retrieveLostPhoto() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    final lost = await _picker.retrieveLostData();
    if (lost.isEmpty) return null;
    if (lost.exception != null) {
      logOcr(OcrStage.camera, error: lost.exception);
      return null;
    }
    final path = lost.file?.path ?? lost.files?.firstOrNull?.path;
    if (path != null) logOcr(OcrStage.camera); // « OCR camera: ok »: a lost photo came back
    return path;
  }
}
