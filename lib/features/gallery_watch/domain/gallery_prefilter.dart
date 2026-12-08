/// Step A: which new photos are worth reading, decided **without reading a
/// pixel** (only the gallery's own facts: id, date, type, size, folder).
///
/// Pure Dart, deterministic. Each rule is one sentence, in this order:
/// 1. A photo already looked at is never read again.
/// 2. Only still images are read (no video, no GIF).
/// 3. Only photos taken after the switch-on (or in the last 7 days, when the
///    student asked for it). With « selected photos only », the student chose
///    each photo, so the date does not matter.
/// 4. A small image (short side under 600 px) is a sticker, a meme or a thumbnail.
/// 5. Albums switched off in Réglages (messaging apps, downloads… by default) are never read.
library;

import '../../../core/settings/gallery_watch_settings.dart';
import 'gallery_albums.dart';
import 'gallery_asset.dart';

/// A photo of course is big enough to read a board: 600 px on its short side
/// is already a small phone screenshot; stickers and thumbnails are smaller.
const int minShortSidePx = 600;

/// Why a photo is not read.
enum SkipReason {
  alreadySeen('Déjà regardée'),
  notStillImage('Pas une photo (vidéo, GIF…)'),
  beforeSwitchOn('Prise avant l\'activation'),
  tooSmall('Trop petite (autocollant, miniature…)'),
  albumOff('Album non surveillé');

  const SkipReason(this.label);

  /// French, for the inbox and the tests' readability.
  final String label;
}

/// The pre-filter's answer for one photo.
sealed class PrefilterDecision {
  const PrefilterDecision();
}

/// Worth reading with the OCR.
class ReadPhoto extends PrefilterDecision {
  const ReadPhoto({required this.isScreenshot});

  /// Screenshots get the stricter rules of step C.
  final bool isScreenshot;
}

/// Not read; nothing of it is kept.
class SkipPhoto extends PrefilterDecision {
  const SkipPhoto(this.reason);

  final SkipReason reason;
}

/// Decides for one [asset].
///
/// [readFrom] is the earliest date read: the switch-on instant, or 7 days ago
/// for « Analyser aussi les 7 derniers jours ». [limitedAccess] is Android's
/// « selected photos only » (then the date is not checked).
PrefilterDecision prefilter(
  GalleryAsset asset, {
  required Set<String> seenIds,
  required DateTime readFrom,
  required GalleryWatchSettings settings,
  bool limitedAccess = false,
}) {
  if (seenIds.contains(asset.id)) return const SkipPhoto(SkipReason.alreadySeen);
  if (!_isStillImage(asset)) return const SkipPhoto(SkipReason.notStillImage);
  if (!limitedAccess && asset.takenAt.isBefore(readFrom)) return const SkipPhoto(SkipReason.beforeSwitchOn);
  if (asset.shortSide > 0 && asset.shortSide < minShortSidePx) return const SkipPhoto(SkipReason.tooSmall);
  if (!isAlbumOn(albumOf(asset), settings)) return const SkipPhoto(SkipReason.albumOff);
  return ReadPhoto(isScreenshot: looksLikeScreenshot(asset));
}

bool _isStillImage(GalleryAsset asset) {
  if (asset.kind != GalleryMediaKind.image) return false;
  final mime = asset.mimeType?.toLowerCase() ?? '';
  final name = asset.fileName.toLowerCase();
  return mime != 'image/gif' && !name.endsWith('.gif');
}
