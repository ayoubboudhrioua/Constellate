import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/tokens.dart';
import '../domain/gallery_watch_service.dart';

/// A new photo often comes in bursts (several shots of the board): the scan
/// waits this long after the last gallery change.
const Duration galleryChangeDebounce = Duration(seconds: 2);

/// Lives in the shell (under the tabs): tells the gallery watcher when to look,
/// and shows the banner on Galaxie and Liste after a scan that found something.
///
/// When Constellate looks (honest about Android's limits): after the first
/// frame (never blocking it), each time the app comes back to the foreground,
/// on a gallery change while it is open. Not while it is closed. A scan stops
/// when the app goes to the background.
class GalleryWatchHost extends StatefulWidget {
  const GalleryWatchHost({super.key, required this.showBanner});

  /// True on Galaxie and Liste.
  final bool showBanner;

  @override
  State<GalleryWatchHost> createState() => _GalleryWatchHostState();
}

class _GalleryWatchHostState extends State<GalleryWatchHost> {
  late final GalleryWatchService _service = context.read<GalleryWatchService>();
  late final AppSettings _settings = context.read<AppSettings>();
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<void>? _changes;
  Timer? _debounce;
  bool _resumed = true;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _resumed = true;
        _scan();
        _followChanges();
      },
      onHide: () {
        _resumed = false;
        _service.cancel();
        _followChanges();
      },
    );
    _settings.addListener(_followChanges);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scan();
      _followChanges();
    });
  }

  void _scan() {
    if (_settings.galleryWatch.enabled) unawaited(_service.scan());
  }

  /// Listens to the gallery only while the feature is on and the app is open.
  void _followChanges() {
    if (!mounted) return;
    final follow = _settings.galleryWatch.enabled && _resumed;
    if (follow && _changes == null) {
      _changes = _service.source.changes().listen((_) {
        _debounce?.cancel();
        _debounce = Timer(galleryChangeDebounce, _scan);
      }, onError: (_) {});
    } else if (!follow && _changes != null) {
      _debounce?.cancel();
      unawaited(_changes!.cancel());
      _changes = null;
    }
  }

  @override
  void dispose() {
    _settings.removeListener(_followChanges);
    _lifecycle.dispose();
    _debounce?.cancel();
    unawaited(_changes?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Above the tab bar, and above the Galaxie's « Aujourd'hui » row.
    final bottom = MediaQuery.paddingOf(context).bottom + 56;
    return Positioned(
      left: Spacing.lg,
      right: Spacing.lg,
      bottom: bottom,
      child: StreamBuilder<GalleryWatchStatus>(
        stream: _service.statusChanges,
        initialData: _service.status,
        builder: (context, snapshot) {
          final status = snapshot.data ?? _service.status;
          if (!widget.showBanner || !status.hasNews) return const SizedBox.shrink();
          return GalleryBanner(
            status: status,
            onOpen: () {
              _service.markNewsSeen();
              context.push(Routes.captureGallery);
            },
            onClose: _service.markNewsSeen,
          );
        },
      ),
    );
  }
}

/// « 2 photos de cours ajoutées · 1 à vérifier »: opens the inbox.
class GalleryBanner extends StatelessWidget {
  const GalleryBanner({super.key, required this.status, required this.onOpen, required this.onClose});

  final GalleryWatchStatus status;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = bannerText(status.newlyAdded, status.newlyPending);
    return Material(
      color: palette.navBar,
      borderRadius: BorderRadius.circular(Radii.card),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(color: palette.surfaceBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: '$text. Ouvrir les photos repérées.',
                excludeSemantics: true,
                child: InkWell(
                  onTap: onOpen,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Sizes.minTapTarget),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, 0, Spacing.sm),
                      child: Row(
                        children: [
                          const Icon(Icons.photo_library_outlined, size: 20),
                          const SizedBox(width: Spacing.sm),
                          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleSmall)),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Fermer',
              icon: const Icon(Icons.close),
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

/// « 2 photos de cours ajoutées · 1 à vérifier », « 1 photo de cours ajoutée », « 3 photos à vérifier ».
String bannerText(int added, int pending) {
  String photos(int n) => n >= 2 ? '$n photos' : '$n photo';
  final parts = [
    if (added > 0) '${photos(added)} de cours ajoutée${added >= 2 ? 's' : ''}',
    if (pending > 0) added > 0 ? '$pending à vérifier' : '${photos(pending)} à vérifier',
  ];
  return parts.join(' · ');
}
