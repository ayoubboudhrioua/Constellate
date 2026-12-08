/// What kind of file a gallery item is (only still images are ever read).
enum GalleryMediaKind { image, video, other }

/// One photo of the phone's gallery, as the gallery describes it: no pixel and
/// no text, only what Android already knows (size, date, folder, file name).
class GalleryAsset {
  const GalleryAsset({
    required this.id,
    required this.takenAt,
    this.kind = GalleryMediaKind.image,
    this.mimeType,
    this.width = 0,
    this.height = 0,
    this.relativePath = '',
    this.fileName = '',
  });

  /// The gallery's own id (MediaStore id on Android): stored so a photo is
  /// never read twice.
  final String id;
  final DateTime takenAt;
  final GalleryMediaKind kind;

  /// « image/jpeg », « image/gif »… (null when Android does not say).
  final String? mimeType;

  /// In pixels; 0 when unknown.
  final int width;
  final int height;

  /// The folder, e.g. « DCIM/Camera/ » or « Pictures/WhatsApp/ ».
  final String relativePath;

  /// E.g. « IMG_20261208_101500.jpg », « Screenshot_20261208-101500.png ».
  final String fileName;

  /// The smaller side in pixels (0 when unknown).
  int get shortSide => width < height ? width : height;
}
