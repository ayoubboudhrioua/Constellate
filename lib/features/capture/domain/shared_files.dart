import 'dart:async';

/// « Partager vers Constellate »: files another app shared with us (Files,
/// Gallery, WhatsApp…), already checked and copied by the Android side
/// (`SharedFilesReceiver.kt`).
///
/// Pure Dart: what a shared batch is, why a file was refused (in French), and
/// when to open the import screen.

/// At most this many files per share (the Android side refuses the rest).
const int maxSharedFiles = 20;

/// At most this size per file: 50 Mo (the Android side refuses bigger ones).
const int maxSharedFileBytes = 50 * 1024 * 1024;

/// Why a shared file was left out.
enum ShareRefusal {
  /// Not an image (JPEG, PNG, WebP, HEIC) or a PDF, or its content does not match its type.
  type('type'),

  /// Bigger than 50 Mo.
  tooBig('tooBig'),

  /// Past the 20th file.
  tooMany('tooMany'),

  /// The other app did not let us read it.
  unreadable('unreadable');

  const ShareRefusal(this.code);

  /// The name the Android side uses.
  final String code;

  static ShareRefusal? fromCode(Object? code) {
    for (final refusal in values) {
      if (refusal.code == code) return refusal;
    }
    return null;
  }
}

/// The files of one share: the copies we can import, and how many were refused, by reason.
class SharedBatch {
  const SharedBatch({required this.paths, this.refused = const {}});

  /// Reads the Android side's answer `{paths: [...], refused: {type: 2}}`.
  /// Anything unexpected is ignored rather than trusted.
  factory SharedBatch.fromChannel(Object? answer) {
    if (answer is! Map) return const SharedBatch(paths: []);
    final rawPaths = answer['paths'];
    final paths = [
      if (rawPaths is List)
        for (final path in rawPaths)
          if (path is String && path.isNotEmpty) path,
    ];
    final refused = <ShareRefusal, int>{};
    final rawRefused = answer['refused'];
    if (rawRefused is Map) {
      rawRefused.forEach((code, count) {
        final refusal = ShareRefusal.fromCode(code);
        if (refusal != null && count is int && count > 0) refused[refusal] = count;
      });
    }
    // The Android side caps at 20 already; this keeps the rule true on the Dart side too.
    if (paths.length > maxSharedFiles) {
      refused[ShareRefusal.tooMany] = (refused[ShareRefusal.tooMany] ?? 0) + paths.length - maxSharedFiles;
      paths.removeRange(maxSharedFiles, paths.length);
    }
    return SharedBatch(paths: paths, refused: refused);
  }

  final List<String> paths;
  final Map<ShareRefusal, int> refused;

  /// What to tell the student about the refused files, or null if none was refused.
  String? get refusalMessage => describeRefusals(refused);
}

/// One French sentence per reason, e.g. « 2 fichiers ignorés : seuls les images
/// et les PDF peuvent être importés. »
String? describeRefusals(Map<ShareRefusal, int> refused) {
  final sentences = <String>[];
  for (final refusal in ShareRefusal.values) {
    final count = refused[refusal] ?? 0;
    if (count <= 0) continue;
    final files = count == 1 ? '1 fichier ignoré' : '$count fichiers ignorés';
    sentences.add(switch (refusal) {
      ShareRefusal.type => '$files : seuls les images et les PDF peuvent être importés.',
      ShareRefusal.tooBig => '$files : plus de 50 Mo.',
      ShareRefusal.tooMany => '$files : $maxSharedFiles fichiers au plus à la fois.',
      ShareRefusal.unreadable => '$files : l\'autre application n\'a pas permis de le lire.',
    });
  }
  return sentences.isEmpty ? null : sentences.join('\n');
}

/// Where shared files wait (the Android side, behind a MethodChannel).
abstract interface class ShareInbox {
  /// True if files were shared and not taken yet (asked once at start).
  Future<bool> hasPending();

  /// The shared files, once copied; null if nothing waits.
  Future<SharedBatch?> take();

  /// Fires when files are shared while the app is running.
  Stream<void> get arrivals;

  /// Deletes the copies of [batch] (once imported, or left aside).
  Future<void> forget(SharedBatch batch);
}

/// Opens the import screen when files are shared: once at start if some wait,
/// then each time new ones arrive. [open] asks the app for the route
/// (`ConstellateApp.routeRequests`), which waits for the onboarding if needed.
class SharedFilesWatcher {
  SharedFilesWatcher({required this.inbox, required this.open});

  final ShareInbox inbox;
  final void Function() open;
  StreamSubscription<void>? _arrivals;

  Future<void> start() async {
    // At a cold start Android sends « arrived » before Dart listens; the channel
    // keeps that message and delivers it now. It is the same share `hasPending`
    // reports: open once, not twice.
    var answered = false;
    var arrivedMeanwhile = false;
    _arrivals = inbox.arrivals.listen((_) {
      if (answered) {
        open();
      } else {
        arrivedMeanwhile = true;
      }
    }, onError: (_) {});
    var pending = false;
    try {
      pending = await inbox.hasPending();
    } catch (_) {
      // No Android side (tests, other platforms): nothing was shared.
    }
    answered = true;
    if (pending || arrivedMeanwhile) open();
  }

  Future<void> dispose() async => _arrivals?.cancel();
}
