import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/status_message.dart';
import '../../../core/ui/surface_card.dart';
import '../../library/domain/course_repository.dart';
import '../domain/gallery_item.dart';
import '../domain/gallery_watch_service.dart';
import 'gallery_inbox_view_model.dart';

/// « Photos repérées » (`/capture/gallery`): what « Photos de cours
/// automatiques » found in the gallery. Added photos can be removed, waiting
/// ones checked, ignored ones read anyway.
class GalleryInboxScreen extends StatelessWidget {
  const GalleryInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GalleryInboxViewModel(
        service: context.read<GalleryWatchService>(),
        courses: context.read<CourseRepository>(),
      ),
      child: const _InboxView(),
    );
  }
}

class _InboxView extends StatelessWidget {
  const _InboxView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GalleryInboxViewModel>();
    final textTheme = Theme.of(context).textTheme;
    final count = vm.plannedConcepts;
    return AppScaffold(
      caption: 'Photos de cours automatiques',
      titleWidget: Text.rich(
        TextSpan(children: [
          const TextSpan(text: 'Photos '),
          TextSpan(text: 'repérées', style: serifItalic(textTheme.displayLarge)),
        ]),
        style: textTheme.displayLarge,
      ),
      body: switch (vm.phase) {
        InboxPhase.loading => const Center(child: CircularProgressIndicator()),
        InboxPhase.error => const StatusMessage.error(message: 'Impossible de charger les photos repérées.'),
        InboxPhase.ready when vm.isEmpty => const StatusMessage(
            icon: Icons.photo_library_outlined,
            message: 'Aucune photo repérée pour l\'instant. Photographie un tableau ou une diapo : '
                'Constellate la verra à ta prochaine visite.',
          ),
        InboxPhase.ready => _Sections(vm: vm),
      },
      bottom: vm.phase == InboxPhase.ready && vm.pending.isNotEmpty
          ? ClayButton(
              label: count == 0 ? 'Rien à modeler' : 'Modeler $count planète${count >= 2 ? 's' : ''}',
              expand: true,
              onPressed: count == 0 || vm.busy ? null : () => _import(context, vm),
            )
          : null,
    );
  }

  Future<void> _import(BuildContext context, GalleryInboxViewModel vm) async {
    final messenger = ScaffoldMessenger.of(context);
    final missing = await vm.importChecked();
    messenger.showSnackBar(SnackBar(
      content: Text(missing == 0
          ? 'Planètes ajoutées à leur cours.'
          : '$missing photo${missing >= 2 ? 's' : ''} introuvable${missing >= 2 ? 's' : ''} dans la galerie.'),
    ));
  }
}

class _Sections extends StatelessWidget {
  const _Sections({required this.vm});

  final GalleryInboxViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: Spacing.lg, bottom: Spacing.sm),
          child: Text(text, style: textTheme.titleMedium),
        );
    final ignoredCount = vm.ignored.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.xl),
      children: [
        Text(
          'Tout est lu sur ton téléphone. Les photos personnelles ne sont jamais copiées.',
          style: textTheme.bodySmall,
        ),
        if (vm.added.isNotEmpty) ...[
          heading('Ajoutées automatiquement'),
          for (final item in vm.added) _AddedRow(vm: vm, item: item),
        ],
        if (vm.pending.isNotEmpty) ...[
          heading('À vérifier'),
          for (final item in vm.pending) _PendingCard(vm: vm, item: item),
        ],
        if (ignoredCount > 0) ...[
          const SizedBox(height: Spacing.lg),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xs),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.visibility_off_outlined),
                  title: Text('$ignoredCount photo${ignoredCount >= 2 ? 's' : ''} ignorée${ignoredCount >= 2 ? 's' : ''}'),
                  subtitle: const Text('Personnelles ou sans texte de cours : rien n\'en a été gardé.'),
                  trailing: TextButton(
                    onPressed: vm.toggleIgnored,
                    child: Text(vm.showIgnored ? 'Masquer' : 'Voir quand même'),
                  ),
                ),
                if (vm.showIgnored)
                  for (final item in vm.ignored) _IgnoredRow(vm: vm, item: item),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A photo added on its own: its course, why, and « Retirer ».
class _AddedRow extends StatelessWidget {
  const _AddedRow({required this.vm, required this.item});

  final GalleryInboxViewModel vm;
  final GalleryItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final course = vm.courseName(item.courseId) ?? 'Sans cours';
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: SurfaceCard(
        padding: const EdgeInsets.all(Spacing.md),
        child: Row(
          children: [
            _Thumbnail(vm: vm, item: item),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CourseStar(size: 14),
                      const SizedBox(width: Spacing.xs),
                      Flexible(child: Text(course, style: textTheme.titleSmall, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  Text(item.reason, style: textTheme.bodySmall),
                ],
              ),
            ),
            TextButton(
              onPressed: vm.busy ? null : () => _undo(context),
              child: const Text('Retirer'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _undo(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Retirer cette photo ?',
      message: 'Les planètes qu\'elle a créées disparaissent, sauf celles déjà révisées ou venues '
          'd\'ailleurs. La photo reste dans ta galerie.',
      confirmLabel: 'Retirer',
      destructive: true,
    );
    if (ok) await vm.undo(item);
  }
}

/// A photo waiting for a check: include switch, course chips, its notions.
class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.vm, required this.item});

  final GalleryInboxViewModel vm;
  final GalleryItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final choice = vm.choiceFor(item);
    final concepts = item.pending!.concepts;
    final names = '${concepts.take(4).map((c) => c.name).join(', ')}${concepts.length > 4 ? '…' : ''}';
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: SurfaceCard(
        padding: const EdgeInsets.all(Spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Thumbnail(vm: vm, item: item),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.help_outline, size: 16),
                          const SizedBox(width: Spacing.xs),
                          Text('À vérifier', style: textTheme.titleSmall),
                        ],
                      ),
                      Text(item.reason, style: textTheme.labelSmall),
                    ],
                  ),
                ),
                Switch(
                  value: choice.included,
                  onChanged: concepts.isEmpty ? null : (on) => vm.setIncluded(item, on),
                ),
                IconButton(
                  tooltip: 'Mettre de côté',
                  icon: const Icon(Icons.close),
                  onPressed: vm.busy ? null : () => vm.dismiss(item),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              '${concepts.length} notion${concepts.length >= 2 ? 's' : ''} : $names',
              style: textTheme.bodySmall,
            ),
            if (choice.included) ...[
              const SizedBox(height: Spacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final course in vm.courses)
                      Padding(
                        padding: const EdgeInsets.only(right: Spacing.sm),
                        child: ChoiceChip(
                          avatar: const CourseStar(size: 14),
                          label: Text(course.name),
                          selected: choice.courseId == course.id,
                          showCheckmark: false,
                          onSelected: (_) => vm.setCourse(item, course.id),
                        ),
                      ),
                    ChoiceChip(
                      label: const Text('Aucun cours'),
                      selected: choice.courseId == null,
                      showCheckmark: false,
                      onSelected: (_) => vm.setCourse(item, null),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// An ignored photo, shown on demand: why, and « Lire quand même ».
class _IgnoredRow extends StatelessWidget {
  const _IgnoredRow({required this.vm, required this.item});

  final GalleryInboxViewModel vm;
  final GalleryItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Row(
        children: [
          _Thumbnail(vm: vm, item: item),
          const SizedBox(width: Spacing.md),
          Expanded(child: Text(item.reason, style: Theme.of(context).textTheme.bodySmall)),
          TextButton(
            onPressed: vm.busy || item.verdict == GalleryVerdict.unreadable ? null : () => _read(context),
            child: const Text('Lire quand même'),
          ),
        ],
      ),
    );
  }

  Future<void> _read(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final found = await vm.readAgain(item);
    if (!found) {
      messenger.showSnackBar(const SnackBar(content: Text('Aucune notion trouvée sur cette photo.')));
    }
  }
}

/// The gallery's own small preview (in memory, nothing copied).
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.vm, required this.item});

  final GalleryInboxViewModel vm;
  final GalleryItem item;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: context.palette.surfaceStrong,
      child: Icon(item.isScreenshot ? Icons.smartphone : Icons.photo_outlined),
    );
    return Semantics(
      image: true,
      label: item.isScreenshot ? 'Capture d\'écran' : 'Photo',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox.square(
          dimension: 48,
          child: FutureBuilder<Uint8List?>(
            future: vm.thumbnail(item.assetId),
            builder: (context, snapshot) {
              final bytes = snapshot.data;
              if (bytes == null) return placeholder;
              return Image.memory(bytes, fit: BoxFit.cover, cacheWidth: 96, errorBuilder: (_, _, _) => placeholder);
            },
          ),
        ),
      ),
    );
  }
}
