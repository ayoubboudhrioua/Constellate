/// « Photographier »: the phone's own camera app (no custom camera screen).
library;

import 'text_recognition.dart';

/// Opens the camera app and returns the photo. The app uses `image_picker`;
/// tests use a fake.
abstract interface class CameraCapture {
  /// The photo taken, or null when the student came back without one.
  /// Throws [CameraRefused] when the camera permission is refused.
  Future<String?> takePhoto();

  /// While the camera app is open, Android may stop Constellate to free
  /// memory. The photo then comes back at the next start, here (once), or null.
  Future<String?> retrieveLostPhoto();
}

/// The student (or the phone's settings) refused the camera to Constellate.
class CameraRefused implements Exception {
  const CameraRefused();
}

/// Holds a photo recovered at start until the OCR screen takes it (like the
/// share inbox for « Partager vers Constellate »).
class RecoveredPhotos {
  String? _path;

  bool get hasPhoto => _path != null;

  /// The kept photo, once; null if there is none (or it was already taken).
  String? take() {
    final path = _path;
    _path = null;
    return path;
  }

  void put(String keptPath) => _path = keptPath;
}

/// At start, on Android: asks the camera for a photo lost while the app was
/// stopped, keeps it in the app, then [open]s the OCR screen (which waits
/// for the onboarding when it is not done, like every opening request).
class LostPhotoRecovery {
  LostPhotoRecovery({required this.camera, required this.photos, required this.inbox, required this.open});

  final CameraCapture camera;
  final PhotoStore photos;
  final RecoveredPhotos inbox;
  final void Function() open;

  /// Returns true if a photo was recovered.
  Future<bool> start() async {
    try {
      final lost = await camera.retrieveLostPhoto();
      if (lost == null) return false;
      inbox.put(await photos.keep(lost));
      open();
      return true;
    } catch (_) {
      return false; // nothing to recover, or the file is gone: nothing to show
    }
  }
}
