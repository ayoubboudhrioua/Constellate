import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/plate_card.dart';
import '../../../core/ui/status_message.dart';
import '../../library/domain/concept_editor.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../domain/capture_importer.dart';
import '../domain/source_repository.dart';
import '../domain/text_recognition.dart';
import 'ocr_view_model.dart';

/// « Photo du tableau »: the photo, its recognized lines as chips to select and
/// correct, a course, and « Créer N concepts ».
class OcrScreen extends StatelessWidget {
  const OcrScreen({super.key, this.imagePath});

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path == null) {
      return const BlueprintScaffold(
        title: 'Photo du tableau',
        body: StatusMessage(icon: Icons.image_not_supported_outlined, message: 'Aucune photo.'),
      );
    }
    final courses = context.read<CourseRepository>();
    return ChangeNotifierProvider(
      create: (context) => OcrViewModel(
        imagePath: path,
        recognizer: context.read<TextRecognitionService>(),
        courses: courses,
        importer: CaptureImporter(
          editor: ConceptEditor(context.read<ConceptRepository>(), courses, now: context.read<Clock>()),
          courses: courses,
          sources: context.read<SourceRepository>(),
        ),
      ),
      child: const _OcrView(),
    );
  }
}

class _OcrView extends StatelessWidget {
  const _OcrView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OcrViewModel>();
    final textTheme = Theme.of(context).textTheme;

    return BlueprintScaffold(
      title: 'Photo du tableau',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.screen, Spacing.xxl),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Radii.card),
            child: Image.file(
              File(vm.imagePath),
              height: 200,
              fit: BoxFit.cover,
              semanticLabel: 'La photo prise',
              errorBuilder: (_, _, _) => const SizedBox(
                height: 120,
                child: Icon(Icons.broken_image_outlined, color: BlueprintColors.inkMuted, size: 48),
              ),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          switch (vm.phase) {
            OcrPhase.reading => const Padding(
                padding: EdgeInsets.all(Spacing.xl),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: Spacing.md),
                    Text('Lecture du texte…'),
                  ],
                ),
              ),
            OcrPhase.error => StatusMessage.error(
                message: 'La lecture de la photo a échoué.',
                onAction: () => context.pop(),
              ),
            OcrPhase.empty => StatusMessage(
                icon: Icons.text_fields,
                message: 'Aucun texte reconnu.\nEssaie avec plus de lumière, ou cadre le tableau de plus près.',
                actionLabel: 'Reprendre une photo',
                onAction: () => context.pop(),
              ),
            OcrPhase.ready => _Lines(vm: vm, textTheme: textTheme),
          },
        ],
      ),
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines({required this.vm, required this.textTheme});

  final OcrViewModel vm;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final count = vm.selectedCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PlateCard(
          caption: 'Lignes reconnues',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Honest: recognition can be wrong, the student checks.
              Text(
                'Touche les lignes qui sont des concepts. La lecture peut se tromper : '
                'corrige avec le crayon.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: Spacing.md),
              Wrap(
                spacing: Spacing.sm,
                runSpacing: Spacing.sm,
                children: [
                  for (final line in vm.lines)
                    InputChip(
                      label: Text(line.text),
                      selected: line.selected,
                      onSelected: (_) => vm.toggle(line),
                      deleteIcon: const Icon(Icons.edit, size: 18),
                      deleteButtonTooltipMessage: 'Corriger « ${line.text} »',
                      onDeleted: () => _edit(context, line),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.lg),
        DropdownButtonFormField<String?>(
          initialValue: vm.courseId,
          decoration: const InputDecoration(labelText: 'Cours', border: OutlineInputBorder()),
          items: [
            const DropdownMenuItem(value: null, child: Text('Aucun cours')),
            for (final c in vm.courses) DropdownMenuItem(value: c.id, child: Text(c.name)),
          ],
          onChanged: vm.selectCourse,
        ),
        const SizedBox(height: Spacing.lg),
        ClayButton(
          label: count == 0
              ? 'Choisis des lignes'
              : 'Créer $count concept${count >= 2 ? 's' : ''}',
          expand: true,
          onPressed: count == 0 || vm.saving ? null : () => _create(context),
        ),
      ],
    );
  }

  Future<void> _edit(BuildContext context, OcrLine line) async {
    final text = await showTextPrompt(
      context,
      title: 'Corriger la ligne',
      label: 'Texte',
      confirmLabel: 'Valider',
      initialValue: line.text,
    );
    if (text != null) vm.edit(line, text);
  }

  Future<void> _create(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final courseId = vm.courseId;
    final report = await vm.create();
    if (report == null) return;
    final parts = [
      if (report.created > 0)
        '${report.created} concept${report.created >= 2 ? 's' : ''} créé${report.created >= 2 ? 's' : ''}',
      if (report.alreadyThere > 0)
        '${report.alreadyThere} déjà présent${report.alreadyThere >= 2 ? 's' : ''}'
            '${courseId != null ? ', ajouté${report.alreadyThere >= 2 ? 's' : ''} au cours' : ''}',
    ];
    messenger.showSnackBar(SnackBar(content: Text(parts.join(' · '))));
    router.go(courseId != null ? Routes.skyCourse(courseId) : Routes.library);
  }
}
