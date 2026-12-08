/// The gallery's albums the watcher knows, and whether each one is read by
/// default. One list, one place: Réglages shows a switch per entry.
///
/// An album is recognized from the photo's folder (« DCIM/Camera/ »,
/// « Android/media/com.whatsapp/… ») and file name, case-insensitive.
library;

import '../../../core/settings/gallery_watch_settings.dart';
import 'gallery_asset.dart';

class GalleryAlbum {
  const GalleryAlbum({
    required this.key,
    required this.label,
    required this.defaultOn,
    this.pathWords = const [],
    this.exactFolders = const [],
  });

  /// Saved in the settings (never rename one without a migration of the settings).
  final String key;

  /// Shown in Réglages.
  final String label;

  /// Read without the student asking? Only the camera and the screenshots.
  final bool defaultOn;

  /// Words that, found anywhere in the folder path, mean this album.
  final List<String> pathWords;

  /// Folder names that must match a whole folder (« X » would match far too much as a word).
  final List<String> exactFolders;

  /// True when [asset] is in this album.
  bool contains(GalleryAsset asset) {
    final path = asset.relativePath.toLowerCase();
    final folders = path.split('/').where((f) => f.isNotEmpty).toSet();
    return pathWords.any(path.contains) || exactFolders.any(folders.contains);
  }
}

/// Messaging and social apps first (a « WhatsApp Camera » folder is WhatsApp,
/// not the camera), then downloads, screenshots, the camera. Anything else is
/// « Autres albums ».
const List<GalleryAlbum> galleryAlbums = [
  GalleryAlbum(key: 'whatsapp', label: 'WhatsApp', defaultOn: false, pathWords: ['whatsapp']),
  GalleryAlbum(key: 'telegram', label: 'Telegram', defaultOn: false, pathWords: ['telegram']),
  GalleryAlbum(key: 'messenger', label: 'Messenger', defaultOn: false, pathWords: ['messenger']),
  GalleryAlbum(key: 'instagram', label: 'Instagram', defaultOn: false, pathWords: ['instagram']),
  GalleryAlbum(key: 'snapchat', label: 'Snapchat', defaultOn: false, pathWords: ['snapchat']),
  GalleryAlbum(key: 'facebook', label: 'Facebook', defaultOn: false, pathWords: ['facebook']),
  GalleryAlbum(key: 'tiktok', label: 'TikTok', defaultOn: false, pathWords: ['tiktok']),
  GalleryAlbum(key: 'twitter', label: 'X / Twitter', defaultOn: false, pathWords: ['twitter'], exactFolders: ['x']),
  GalleryAlbum(
    key: 'downloads',
    label: 'Téléchargements',
    defaultOn: false,
    pathWords: ['download', 'téléchargement', 'telechargement'],
  ),
  GalleryAlbum(
    key: 'screenshots',
    label: 'Captures d\'écran',
    defaultOn: true,
    pathWords: ['screenshot', 'capture d\'écran', 'captures d\'écran', 'captures d’écran'],
  ),
  GalleryAlbum(key: 'camera', label: 'Appareil photo', defaultOn: true, pathWords: ['dcim/camera', 'camera']),
];

/// Every folder not in [galleryAlbums] (a scanner app, « Pictures/Notes »…).
/// Off by default: only the albums the student allowed are read.
const GalleryAlbum otherAlbums = GalleryAlbum(key: 'other', label: 'Autres albums', defaultOn: false);

/// The album [asset] belongs to: the first match in [galleryAlbums], else [otherAlbums].
GalleryAlbum albumOf(GalleryAsset asset) =>
    galleryAlbums.where((album) => album.contains(asset)).firstOrNull ?? otherAlbums;

/// Is [album] read, with the student's [settings]?
bool isAlbumOn(GalleryAlbum album, GalleryWatchSettings settings) => settings.albums[album.key] ?? album.defaultOn;

/// A screenshot (« Screenshot_… », « Capture d'écran… », a « Screenshots » folder):
/// it gets the stricter rules, because chats and memes are screenshots too.
bool looksLikeScreenshot(GalleryAsset asset) {
  final text = '${asset.relativePath}/${asset.fileName}'.toLowerCase();
  return text.contains('screenshot') || text.contains('capture');
}
