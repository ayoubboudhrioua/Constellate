import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/router/routes.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/settings/gallery_watch_settings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/surface_card.dart';
import '../../gallery_watch/domain/gallery_albums.dart';
import '../../gallery_watch/domain/gallery_source.dart';
import '../../gallery_watch/domain/gallery_watch_service.dart';

/// Réglages → « Photos de cours automatiques »: the switch (it asks for the
/// gallery only now), the mode, the albums read, and the scans on demand.
class GalleryWatchCard extends StatefulWidget {
  const GalleryWatchCard({super.key});

  @override
  State<GalleryWatchCard> createState() => _GalleryWatchCardState();
}

class _GalleryWatchCardState extends State<GalleryWatchCard> {
  late final GalleryWatchService _service = context.read<GalleryWatchService>();

  @override
  void initState() {
    super.initState();
    // Android's answer may have changed in its settings since: checked only when the feature is on.
    if (context.read<AppSettings>().galleryWatch.enabled) _service.checkAccess();
  }

  Future<void> _switch(AppSettings settings, bool on) async {
    final current = settings.galleryWatch;
    if (!on) {
      _service.cancel();
      return settings.setGalleryWatch(current.copyWith(enabled: false));
    }
    // The gallery permission is asked only now, when the student wants the feature.
    final messenger = ScaffoldMessenger.of(context);
    final now = context.read<Clock>();
    final access = await _service.requestAccess();
    if (access == GalleryAccess.denied) {
      messenger.showSnackBar(SnackBar(
        content: const Text('Accès aux photos refusé : autorise-le dans les réglages du téléphone.'),
        action: SnackBarAction(label: 'Réglages', onPressed: _service.openSystemSettings),
      ));
      return;
    }
    // Only photos taken from now on: no silent back-scan of the gallery.
    await settings.setGalleryWatch(current.copyWith(enabled: true, watchFrom: now()));
  }

  Future<void> _scan({bool lastWeek = false}) async {
    final messenger = ScaffoldMessenger.of(context);
    final report = await _service.scan(lastWeek: lastWeek);
    if (report == null) return;
    final found = report.added + report.pending;
    messenger.showSnackBar(SnackBar(
      content: Text(found == 0
          ? 'Aucune nouvelle photo de cours.'
          : '$found photo${found >= 2 ? 's' : ''} de cours repérée${found >= 2 ? 's' : ''}.'),
    ));
  }

  Future<void> _forget() async {
    final messenger = ScaffoldMessenger.of(context);
    final count = await _service.forgetIgnored();
    messenger.showSnackBar(SnackBar(
      content: Text('$count photo${count >= 2 ? 's' : ''} oubliée${count >= 2 ? 's' : ''}.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final watch = settings.galleryWatch;
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      caption: 'Photos de cours automatiques',
      child: StreamBuilder<GalleryWatchStatus>(
        stream: _service.statusChanges,
        initialData: _service.status,
        builder: (context, snapshot) {
          final status = snapshot.data ?? _service.status;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ranger mes photos de cours'),
                subtitle: Text(watch.enabled
                    ? 'Constellate regarde tes nouvelles photos quand tu l\'ouvres.'
                    : 'Tableau, diapo, polycopié : Constellate les repère dans ta galerie et les range '
                        'dans le bon cours. Les selfies, les memes et les conversations sont laissés de côté.'),
                value: watch.enabled,
                onChanged: (on) => _switch(settings, on),
              ),
              // Honest, always visible.
              Text(
                'Tout est lu sur ton téléphone. Les photos personnelles ne sont jamais copiées.',
                style: textTheme.bodySmall,
              ),
              if (watch.enabled) ...[
                const SizedBox(height: Spacing.sm),
                _AccessLine(access: status.access, service: _service),
                const SizedBox(height: Spacing.md),
                Text('Quand une photo de cours est sûre', style: textTheme.titleSmall),
                const SizedBox(height: Spacing.xs),
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final (mode, label) in const [
                      (GalleryWatchMode.automatic, 'Automatique'),
                      (GalleryWatchMode.ask, 'Me demander à chaque fois'),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: watch.mode == mode,
                        showCheckmark: false,
                        onSelected: (_) => settings.setGalleryWatch(watch.copyWith(mode: mode)),
                      ),
                  ],
                ),
                const SizedBox(height: Spacing.md),
                Text('Albums lus', style: textTheme.titleSmall),
                for (final album in [...galleryAlbums.reversed, otherAlbums])
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(album.label),
                    value: isAlbumOn(album, watch),
                    onChanged: (on) => settings.setGalleryWatch(watch.copyWith(albums: {...watch.albums, album.key: on})),
                  ),
                const SizedBox(height: Spacing.sm),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: status.scanning
                      ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.image_search),
                  title: Text(status.scanning ? 'Analyse en cours…' : 'Analyser maintenant'),
                  subtitle: status.morePhotosWaiting
                      ? const Text('D\'autres photos attendent : 15 au plus par analyse.')
                      : null,
                  enabled: !status.scanning,
                  onTap: _scan,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history),
                  title: const Text('Analyser aussi les 7 derniers jours'),
                  enabled: !status.scanning,
                  onTap: () => _scan(lastWeek: true),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Voir les photos repérées'),
                  onTap: () => context.push(Routes.captureGallery),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: const Text('Oublier les photos ignorées'),
                  subtitle: const Text('Efface ce que Constellate retient d\'elles ; elles ne seront pas relues.'),
                  enabled: !status.scanning,
                  onTap: _forget,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Granted / « Seulement les photos que tu as choisies » / refused, always with an icon.
class _AccessLine extends StatelessWidget {
  const _AccessLine({required this.access, required this.service});

  final GalleryAccess? access;
  final GalleryWatchService service;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (access) {
      null => (Icons.hourglass_empty, 'Vérification de l\'accès aux photos…'),
      GalleryAccess.granted => (Icons.check_circle_outline, 'Accès aux photos autorisé.'),
      GalleryAccess.limited => (Icons.photo_size_select_actual_outlined, 'Seulement les photos que tu as choisies.'),
      GalleryAccess.denied => (Icons.block, 'Accès aux photos refusé : rien n\'est lu.'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: Spacing.sm),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
          ],
        ),
        if (access == GalleryAccess.limited)
          TextButton(onPressed: service.chooseMorePhotos, child: const Text('Choisir d\'autres photos')),
        if (access == GalleryAccess.denied)
          TextButton(onPressed: service.openSystemSettings, child: const Text('Ouvrir les réglages du téléphone')),
      ],
    );
  }
}
