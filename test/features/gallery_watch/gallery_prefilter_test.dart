import 'package:constellate/core/settings/gallery_watch_settings.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_albums.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_asset.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_prefilter.dart';
import 'package:flutter_test/flutter_test.dart';

/// Step A: read or skip, from the gallery's facts only.
void main() {
  final switchOn = DateTime(2026, 12, 8, 9);
  const settings = GalleryWatchSettings(enabled: true);

  GalleryAsset photo({
    String id = 'p1',
    DateTime? takenAt,
    GalleryMediaKind kind = GalleryMediaKind.image,
    String mime = 'image/jpeg',
    int width = 3000,
    int height = 4000,
    String path = 'DCIM/Camera/',
    String name = 'IMG_20261208_101500.jpg',
  }) =>
      GalleryAsset(
        id: id,
        takenAt: takenAt ?? DateTime(2026, 12, 8, 10),
        kind: kind,
        mimeType: mime,
        width: width,
        height: height,
        relativePath: path,
        fileName: name,
      );

  PrefilterDecision decide(GalleryAsset asset, {Set<String> seen = const {}, bool limited = false}) =>
      prefilter(asset, seenIds: seen, readFrom: switchOn, settings: settings, limitedAccess: limited);

  void expectSkip(PrefilterDecision decision, SkipReason reason) {
    expect(decision, isA<SkipPhoto>());
    expect((decision as SkipPhoto).reason, reason);
  }

  void expectRead(PrefilterDecision decision, {required bool screenshot}) {
    expect(decision, isA<ReadPhoto>());
    expect((decision as ReadPhoto).isScreenshot, screenshot);
  }

  test('a new camera photo is read, not as a screenshot', () {
    expectRead(decide(photo()), screenshot: false);
  });

  test('a screenshot is read and marked', () {
    expectRead(
      decide(photo(path: 'Pictures/Screenshots/', name: 'Screenshot_20261208-101500.png', mime: 'image/png')),
      screenshot: true,
    );
    expectRead(decide(photo(path: 'DCIM/Screenshots/', name: 'Capture d\'écran 2026-12-08.png')), screenshot: true);
  });

  final cases = <String, (GalleryAsset, SkipReason)>{
    'already seen': (photo(id: 'seen'), SkipReason.alreadySeen),
    'a video': (photo(kind: GalleryMediaKind.video, mime: 'video/mp4', name: 'VID.mp4'), SkipReason.notStillImage),
    'a GIF': (photo(mime: 'image/gif', name: 'funny.gif'), SkipReason.notStillImage),
    'taken before the switch-on': (photo(takenAt: DateTime(2026, 12, 7, 18)), SkipReason.beforeSwitchOn),
    'a 400 px image': (photo(width: 400, height: 400), SkipReason.tooSmall),
    'in WhatsApp': (photo(path: 'Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images/'), SkipReason.albumOff),
    'in Telegram': (photo(path: 'Pictures/Telegram/'), SkipReason.albumOff),
    'in Messenger': (photo(path: 'Pictures/Messenger/'), SkipReason.albumOff),
    'in Instagram': (photo(path: 'Pictures/Instagram/'), SkipReason.albumOff),
    'in Snapchat': (photo(path: 'DCIM/Snapchat/'), SkipReason.albumOff),
    'in Facebook': (photo(path: 'DCIM/Facebook/'), SkipReason.albumOff),
    'in TikTok': (photo(path: 'DCIM/TikTok/'), SkipReason.albumOff),
    'in X / Twitter': (photo(path: 'Pictures/X/'), SkipReason.albumOff),
    'in Twitter': (photo(path: 'Pictures/Twitter/'), SkipReason.albumOff),
    'in Downloads': (photo(path: 'Download/'), SkipReason.albumOff),
    'in another album': (photo(path: 'Pictures/Notes/'), SkipReason.albumOff),
  };
  for (final entry in cases.entries) {
    test('skipped: ${entry.key}', () {
      expectSkip(decide(entry.value.$1, seen: {'seen'}), entry.value.$2);
    });
  }

  test('a photo with an unknown size is not skipped for its size', () {
    expectRead(decide(photo(width: 0, height: 0)), screenshot: false);
  });

  test('« selected photos only »: the student chose it, so its date does not matter', () {
    expectRead(decide(photo(takenAt: DateTime(2026, 1, 1)), limited: true), screenshot: false);
  });

  test('the student can switch an album on or off', () {
    final whatsapp = photo(path: 'Pictures/WhatsApp/');
    final on = prefilter(whatsapp,
        seenIds: const {},
        readFrom: switchOn,
        settings: const GalleryWatchSettings(enabled: true, albums: {'whatsapp': true}));
    expectRead(on, screenshot: false);
    final cameraOff = prefilter(photo(),
        seenIds: const {},
        readFrom: switchOn,
        settings: const GalleryWatchSettings(enabled: true, albums: {'camera': false}));
    expectSkip(cameraOff, SkipReason.albumOff);
  });

  group('albums', () {
    test('only the camera and the screenshots are on by default', () {
      expect([for (final a in galleryAlbums) if (a.defaultOn) a.key], ['screenshots', 'camera']);
      expect(otherAlbums.defaultOn, isFalse);
    });

    final expected = <String, String>{
      'Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Camera/': 'whatsapp',
      'Pictures/WhatsApp/': 'whatsapp',
      'Pictures/Telegram/': 'telegram',
      'Pictures/Messenger/': 'messenger',
      'Pictures/Instagram/': 'instagram',
      'DCIM/Snapchat/': 'snapchat',
      'DCIM/Facebook/': 'facebook',
      'Movies/TikTok/': 'tiktok',
      'Pictures/X/': 'twitter',
      'Pictures/Twitter/': 'twitter',
      'Download/': 'downloads',
      'Pictures/Téléchargements/': 'downloads',
      'Pictures/Screenshots/': 'screenshots',
      'DCIM/Screenshots/': 'screenshots',
      'DCIM/Camera/': 'camera',
      'dcim/camera/': 'camera',
      'Pictures/Xiaomi/': 'other',
      'Pictures/Notes/': 'other',
    };
    for (final entry in expected.entries) {
      test('${entry.key} → ${entry.value}', () {
        expect(albumOf(GalleryAsset(id: 'a', takenAt: switchOn, relativePath: entry.key)).key, entry.value);
      });
    }
  });
}
