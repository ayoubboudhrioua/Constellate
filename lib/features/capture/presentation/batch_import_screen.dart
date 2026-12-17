import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/status_message.dart';
import '../../../core/ui/surface_card.dart';
import '../../library/domain/concept_editor.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../domain/capture_importer.dart';
import '../domain/document_sorter.dart';
import '../domain/ocr_diagnostics.dart';
import '../domain/pdf_pages.dart';
import '../domain/source_repository.dart';
import '../domain/text_recognition.dart';
import 'batch_import_view_model.dart';
import 'capture_flow.dart';

/// « Import intelligent »: several images or PDFs picked at once. Each one is
/// read on the phone, sorted (course material or personal photo) and given
/// its course; the student checks, then « Modeler » imports the chosen ones.
class BatchImportScreen extends StatelessWidget {
  const BatchImportScreen({super.key, required this.paths});

  final List<String> paths;

  @override
  Widget build(BuildContext context) {
    final courses = context.read<CourseRepository>();
    return ChangeNotifierProvider(
      create: (context) => BatchImportViewModel(
        paths: paths,
        recognizer: context.read<TextRecognitionService>(),
        pdfs: context.read<PdfPageRenderer>(),
        photos: context.read<PhotoStore>(),
        courses: courses,
        concepts: context.read<ConceptRepository>(),
        importer: CaptureImporter(
          editor: ConceptEditor(context.read<ConceptRepository>(), courses, now: context.read<Clock>()),
          courses: courses,
          sources: context.read<SourceRepository>(),
        ),
      ),
      child: const _BatchView(),
    );
  }
}

class _BatchView extends StatelessWidget {
  const _BatchView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BatchImportViewModel>();
    return switch (vm.phase) {
      BatchPhase.reading => _Reading(vm: vm),
      BatchPhase.review => _Review(vm: vm),
      BatchPhase.done => _Done(vm: vm),
      BatchPhase.error => AppScaffold(
          body: StatusMessage.error(
            message: 'Le tri des documents a échoué.',
            onAction: () => context.pop(),
          ),
        ),
    };
  }
}

/// « Tri en cours… · document 2 sur 5 ».
class _Reading extends StatelessWidget {
  const _Reading({required this.vm});

  final BatchImportViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = vm.paths.length;
    return AppScaffold(
      caption: 'Sur ton téléphone · rien n\'est envoyé',
      title: 'Tri en cours…',
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Spacing.xl),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: total == 0 ? null : vm.readCount / total,
                minHeight: 4,
                backgroundColor: context.palette.surfaceStrong,
              ),
            ),
            const SizedBox(height: Spacing.lg),
            Text(
              'Document ${(vm.readCount + 1).clamp(1, total)} sur $total : lecture du texte, '
              'puis tri entre cours et photos personnelles.',
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// « Trie tes documents »: one card per file, with its verdict and course.
class _Review extends StatelessWidget {
  const _Review({required this.vm});

  final BatchImportViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = vm.plannedConcepts;
    final personal = vm.items.where((i) => !i.included).length;
    return AppScaffold(
      caption: 'Import intelligent',
      titleWidget: Text.rich(
        TextSpan(children: [
          const TextSpan(text: 'Trie tes '),
          TextSpan(text: 'documents', style: serifItalic(textTheme.displayLarge)),
        ]),
        style: textTheme.displayLarge,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
        children: [
          // Honest: simple rules on the text read, so the student checks.
          Text(
            'Les documents de cours sont rangés dans leur cours ; les photos personnelles sont '
            'mises de côté et ne sont pas copiées. Vérifie, puis modèle.',
            style: textTheme.bodySmall,
          ),
          if (personal > 0)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Text(
                '$personal mis de côté.',
                style: textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: Spacing.lg),
          for (final item in vm.items)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.md),
              child: _ItemCard(vm: vm, item: item),
            ),
        ],
      ),
      bottom: ClayButton(
        label: count == 0 ? 'Rien à modeler' : 'Modeler $count planète${count >= 2 ? 's' : ''}',
        expand: true,
        onPressed: count == 0 || vm.saving ? null : vm.create,
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.vm, required this.item});

  final BatchImportViewModel vm;
  final BatchItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final name = item.path.split(RegExp(r'[/\\]')).last;
    final concepts = item.sorted.likelyConcepts;
    final verdict = item.unreadable
        ? 'Illisible'
        : item.sorted.kind == DocumentKind.course
            ? 'Document de cours'
            : 'Photo personnelle';
    final detail = item.unreadable
        ? 'Impossible d\'ouvrir ce fichier (PDF protégé ou abîmé ?).'
        : item.sorted.textWithoutConcepts
            ? 'Texte lu, aucun concept repéré.'
            : concepts.isEmpty
            ? 'Pas de notion de cours repérée.'
            : '${concepts.length} concept${concepts.length >= 2 ? 's' : ''} : '
                '${concepts.take(4).map((c) => c.name).join(', ')}${concepts.length > 4 ? '…' : ''}';
    return SurfaceCard(
      padding: const EdgeInsets.all(Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Thumbnail(item: item),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          item.unreadable
                              ? Icons.error_outline
                              : item.sorted.kind == DocumentKind.course
                                  ? Icons.school_outlined
                                  : Icons.person_outline,
                          size: 16,
                        ),
                        const SizedBox(width: Spacing.xs),
                        Text(verdict, style: textTheme.titleSmall),
                      ],
                    ),
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.labelSmall),
                  ],
                ),
              ),
              Switch(
                value: item.included,
                onChanged: item.unreadable || concepts.isEmpty ? null : (on) => vm.setIncluded(item, on),
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          Text(detail, style: textTheme.bodySmall),
          if (item.sorted.textWithoutConcepts)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _openInReading(context, item),
                icon: const Icon(Icons.text_snippet_outlined, size: 18),
                label: const Text('Ouvrir dans la lecture'),
              ),
            ),
          if (item.included) ...[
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
                        selected: item.courseId == course.id,
                        showCheckmark: false,
                        onSelected: (_) => vm.setCourse(item, course.id),
                      ),
                    ),
                  ChoiceChip(
                    label: const Text('Aucun cours'),
                    selected: item.courseId == null,
                    showCheckmark: false,
                    onSelected: (_) => vm.setCourse(item, null),
                  ),
                ],
              ),
            ),
            if (item.sorted.match != null && item.courseId == item.sorted.match!.courseId)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: Text(
                  'Cours reconnu à ses mots : ${vm.courseName(item.courseId)}.',
                  style: textTheme.labelSmall,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// The OCR screen for this one file: there the student picks the concepts
/// among the lines read. Only then is the file copied into the app.
Future<void> _openInReading(BuildContext context, BatchItem item) async {
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final input = await keepForReading(
      item.path,
      photos: context.read<PhotoStore>(),
      pdfs: context.read<PdfPageRenderer>(),
    );
    await router.push(Routes.captureOcr, extra: input);
  } catch (error) {
    logOcr(OcrStage.keep, error: error);
    messenger.showSnackBar(SnackBar(
      content: Text('Impossible d\'ouvrir ce fichier (Code : ${OcrCode.file.label})'),
    ));
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.item});

  final BatchItem item;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: 48,
        child: item.isPdf
            ? ColoredBox(
                color: context.palette.surfaceStrong,
                child: const Icon(Icons.picture_as_pdf_outlined, semanticLabel: 'PDF'),
              )
            : Image.file(
                File(item.path),
                fit: BoxFit.cover,
                cacheWidth: 96,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: context.palette.surfaceStrong,
                  child: const Icon(Icons.image_outlined),
                ),
              ),
      ),
    );
  }
}

/// « 12 planètes de plus · 3 documents rangés, 2 photos mises de côté ».
class _Done extends StatelessWidget {
  const _Done({required this.vm});

  final BatchImportViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final report = vm.report!;
    final total = report.created + report.alreadyThere;
    return AppScaffold(
      leading: HeaderLeading.none,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: total == 1 ? 'Une planète ' : '$total planètes '),
                TextSpan(text: 'de plus', style: serifItalic(textTheme.displayLarge)),
              ]),
              textAlign: TextAlign.center,
              style: textTheme.displayLarge,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              batchSummary(report),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            const Spacer(),
            ClayButton(
              label: 'Voir dans la galaxie',
              expand: true,
              onPressed: () {
                forgetPickedCopies(); // the picker's copies, personal photos included
                context.go(Routes.galaxy);
              },
            ),
            SizedBox(height: MediaQuery.paddingOf(context).bottom + Spacing.lg),
          ],
        ),
      ),
    );
  }
}

/// « 3 documents rangés · 4 nouveaux concepts, 2 déjà présents · 2 mis de côté, rien n'en a été gardé. »
String batchSummary(BatchReport report) {
  String plural(int n, String word) => '$n $word${n >= 2 ? 's' : ''}';
  final parts = [
    '${plural(report.documents, 'document')} rangé${report.documents >= 2 ? 's' : ''}',
    plural(report.created, 'nouveau concept').replaceFirst('nouveau concepts', 'nouveaux concepts') +
        (report.alreadyThere > 0 ? ', ${report.alreadyThere} déjà présent${report.alreadyThere >= 2 ? 's' : ''}' : ''),
    if (report.ignored > 0) '${report.ignored} mis de côté, rien n\'en a été gardé',
  ];
  return '${parts.join(' · ')}.';
}
