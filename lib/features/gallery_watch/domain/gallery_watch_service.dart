import 'dart:async';
import 'dart:typed_data';

import '../../../core/domain/clock.dart';
import '../../../core/settings/gallery_watch_settings.dart';
import 'gallery_item.dart';
import 'gallery_repository.dart';
import 'gallery_scanner.dart';
import 'gallery_source.dart';

/// What the screens show of the watcher.
class GalleryWatchStatus {
  const GalleryWatchStatus({
    this.access,
    this.scanning = false,
    this.failed = false,
    this.newlyAdded = 0,
    this.newlyPending = 0,
    this.morePhotosWaiting = false,
  });

  /// Null until checked.
  final GalleryAccess? access;
  final bool scanning;

  /// The last scan stopped on an error.
  final bool failed;

  /// For the banner, since it was last dismissed or the inbox opened:
  /// « 2 photos de cours ajoutées · 1 à vérifier ».
  final int newlyAdded;
  final int newlyPending;

  /// The last scan reached the 15-photo cap.
  final bool morePhotosWaiting;

  bool get hasNews => newlyAdded > 0 || newlyPending > 0;

  GalleryWatchStatus copyWith({
    GalleryAccess? access,
    bool? scanning,
    bool? failed,
    int? newlyAdded,
    int? newlyPending,
    bool? morePhotosWaiting,
  }) =>
      GalleryWatchStatus(
        access: access ?? this.access,
        scanning: scanning ?? this.scanning,
        failed: failed ?? this.failed,
        newlyAdded: newlyAdded ?? this.newlyAdded,
        newlyPending: newlyPending ?? this.newlyPending,
        morePhotosWaiting: morePhotosWaiting ?? this.morePhotosWaiting,
      );
}

/// « Photos de cours automatiques »: runs the scans (one at a time), keeps
/// what the banner, the inbox and Réglages show, and the inbox's actions.
///
/// Pure Dart (streams, no Flutter): the app's shell starts the scans (app
/// start, resume, gallery change, « Analyser maintenant ») and cancels them
/// when the app goes to the background.
// TODO(post-mvp): WorkManager — scan while the app is closed (needs a background-work package).
class GalleryWatchService {
  GalleryWatchService({
    required this.source,
    required this.repository,
    required this.scanner,
    required this.settings,
    required this.saveSettings,
    required this.now,
  });

  final GallerySource source;
  final GalleryRepository repository;
  final GalleryScanner scanner;

  /// The current Réglages values (read at each scan).
  final GalleryWatchSettings Function() settings;
  final Future<void> Function(GalleryWatchSettings) saveSettings;
  final Clock now;

  final StreamController<GalleryWatchStatus> _changes = StreamController.broadcast();
  GalleryWatchStatus _status = const GalleryWatchStatus();
  Future<ScanReport?>? _running;
  bool _cancelRequested = false;
  bool _scanAgain = false;

  GalleryWatchStatus get status => _status;
  Stream<GalleryWatchStatus> get statusChanges => _changes.stream;

  void _set(GalleryWatchStatus value) {
    _status = value;
    if (!_changes.isClosed) _changes.add(value);
  }

  /// The current access, without asking (shown in Réglages).
  Future<GalleryAccess> checkAccess() async {
    final access = await _guard(source.access, GalleryAccess.denied);
    _set(_status.copyWith(access: access));
    return access;
  }

  /// Asks Android. Called only when the student switches the feature on.
  Future<GalleryAccess> requestAccess() async {
    final access = await _guard(source.requestAccess, GalleryAccess.denied);
    _set(_status.copyWith(access: access));
    return access;
  }

  Future<void> chooseMorePhotos() async {
    await _guard(source.chooseMorePhotos, null);
    await checkAccess();
  }

  Future<void> openSystemSettings() => _guard(source.openSystemSettings, null);

  /// Reads the new photos, if the feature is on and Android allows it. A scan
  /// requested while one runs is done right after it. Returns null when nothing ran.
  Future<ScanReport?> scan({bool lastWeek = false}) {
    if (!settings().enabled) return Future.value(null);
    if (_running != null) {
      _scanAgain = true;
      return _running!;
    }
    return _running = _scanLoop(lastWeek).whenComplete(() => _running = null);
  }

  Future<ScanReport?> _scanLoop(bool lastWeek) async {
    ScanReport? last;
    do {
      _scanAgain = false;
      last = await _scanOnce(lastWeek);
      lastWeek = false;
    } while (_scanAgain && !_cancelRequested && settings().enabled);
    return last;
  }

  Future<ScanReport?> _scanOnce(bool lastWeek) async {
    _cancelRequested = false;
    final access = await checkAccess();
    if (access == GalleryAccess.denied) return null;
    final current = settings();
    final readFrom = lastWeek ? now().subtract(lastWeekWindow) : (current.watchFrom ?? now());
    _set(_status.copyWith(scanning: true, failed: false));
    try {
      final report = await scanner.scan(
        settings: current,
        access: access,
        readFrom: readFrom,
        isCancelled: () => _cancelRequested || !settings().enabled,
      );
      _set(_status.copyWith(
        scanning: false,
        newlyAdded: _status.newlyAdded + report.added,
        newlyPending: _status.newlyPending + report.pending,
        morePhotosWaiting: report.morePhotosWaiting,
      ));
      return report;
    } on Object {
      _set(_status.copyWith(scanning: false, failed: true));
      return null;
    } finally {
      await _guard(source.clearCache, null); // Android 10's temporary copies
    }
  }

  /// The app went to the background: the scan stops after the current photo.
  void cancel() {
    if (_running != null) _cancelRequested = true;
  }

  /// The banner was closed, or the inbox opened.
  void markNewsSeen() => _set(_status.copyWith(newlyAdded: 0, newlyPending: 0));

  // -- Inbox ----------------------------------------------------------------

  Stream<List<GalleryItem>> watchItems() => repository.watchItems();

  Future<Uint8List?> thumbnail(String assetId) => _guard(() => source.thumbnail(assetId), null);

  /// « Retirer »: undoes an automatic add, and deletes the app's copy of the photo.
  Future<void> undo(String assetId) async {
    final keptCopy = await repository.undoImport(assetId);
    if (keptCopy != null) await scanner.deleteFile(keptCopy);
  }

  /// « Modeler »: adds a waiting photo to [courseId]. False if the photo is gone from the gallery.
  Future<bool> importPending(String assetId, {String? courseId}) =>
      scanner.importPending(assetId, courseId: courseId);

  /// « Mettre de côté »: the waiting photo is left out; its suggestions are cleared.
  Future<void> dismiss(String assetId) async {
    final item = await repository.getItem(assetId);
    if (item == null) return;
    await repository.save(GalleryItem(
      assetId: assetId,
      seenAt: item.seenAt,
      verdict: GalleryVerdict.dismissed,
      reason: 'Mise de côté.',
      isScreenshot: item.isScreenshot,
    ));
  }

  /// « Lire quand même » on an ignored photo.
  Future<bool> readAgain(String assetId) => scanner.readAgain(assetId);

  /// « Oublier les photos ignorées »: their ids go. So that they are not read
  /// again, the watch starts again from now.
  Future<int> forgetIgnored() async {
    final count = await repository.forgetIgnored();
    await saveSettings(settings().copyWith(watchFrom: now()));
    return count;
  }

  void dispose() => _changes.close();

  /// A plugin error never breaks the app: [fallback] instead.
  static Future<T> _guard<T>(Future<T> Function() call, T fallback) async {
    try {
      return await call();
    } on Object {
      return fallback;
    }
  }
}
