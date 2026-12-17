import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/source.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/status_message.dart';
import '../../library/domain/concept_editor.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../domain/capture_importer.dart';
import '../domain/course_suggestion.dart';
import '../domain/ocr_diagnostics.dart';
import '../domain/pdf_pages.dart';
import '../domain/source_repository.dart';
import '../domain/text_recognition.dart';
import 'capture_flow.dart';
import 'capture_sheet.dart';
import 'ocr_view_model.dart';

/// What the capture flow hands to the OCR screen: the image(s) to read, and the
/// kept file to save as the source (a photo, or a PDF whose pages were rendered).
class CaptureInput {
  const CaptureInput({
    required this.imagePaths,
    required this.sourcePath,
    this.sourceType = SourceType.photo,
    this.pageCount,
  });

  /// A photo alone.
  CaptureInput.photo(String path) : this(imagePaths: [path], sourcePath: path);

  final List<String> imagePaths;
  final String sourcePath;
  final SourceType sourceType;

  /// For a PDF: how many pages it has (only the first ones are read).
  final int? pageCount;

  /// « Seules les 5 premières pages sur 12 ont été lues. », or null.
  String? get partialReadNote {
    final total = pageCount;
    if (total == null || total <= imagePaths.length) return null;
    return 'Seules les ${imagePaths.length} premières pages sur $total ont été lues.';
  }
}

/// The photo / PDF flow: « Lecture en cours… » → « Vérifie avant de modeler » →
/// « Une planète de plus ».
class OcrScreen extends StatelessWidget {
  const OcrScreen({super.key, this.input});

  final CaptureInput? input;

  @override
  Widget build(BuildContext context) {
    final input = this.input;
    if (input == null) {
      return const AppScaffold(
        body: StatusMessage(icon: Icons.image_not_supported_outlined, message: 'Aucune image.'),
      );
    }
    final courses = context.read<CourseRepository>();
    final pdfs = context.read<PdfPageRenderer>();
    return ChangeNotifierProvider(
      create: (context) => OcrViewModel(
        imagePaths: input.imagePaths,
        sourcePath: input.sourcePath,
        sourceType: input.sourceType,
        // A PDF's pages were rendered only for this reading.
        discardImages: input.sourceType == SourceType.pdf ? () => pdfs.discardPages(input.imagePaths) : null,
        recognizer: context.read<TextRecognitionService>(),
        courses: courses,
        concepts: context.read<ConceptRepository>(),
        importer: CaptureImporter(
          editor: ConceptEditor(context.read<ConceptRepository>(), courses, now: context.read<Clock>()),
          courses: courses,
          sources: context.read<SourceRepository>(),
        ),
      ),
      child: _OcrView(note: input.partialReadNote),
    );
  }
}

class _OcrView extends StatelessWidget {
  const _OcrView({this.note});

  /// Said on the review step, e.g. when only a PDF's first pages were read.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OcrViewModel>();
    return switch (vm.phase) {
      OcrPhase.reading => _Reading(vm: vm),
      OcrPhase.review => _Review(vm: vm, note: note),
      OcrPhase.done => _Done(vm: vm),
      OcrPhase.empty => _Problem(
          vm: vm,
          icon: Icons.text_fields,
          message: 'Aucun texte reconnu.\nEssaie avec plus de lumière, ou cadre le tableau de plus près.',
        ),
      OcrPhase.error => _Problem(
          vm: vm,
          icon: Icons.error_outline,
          message: switch (vm.code) {
            OcrCode.timeout => 'La lecture a pris trop de temps.',
            OcrCode.file => 'Impossible d\'ouvrir cette image.',
            _ => 'La lecture de l\'image a échoué.',
          },
          canRetry: true,
        ),
    };
  }
}

/// No text, or a failed reading: what happened, its short code (to report
/// it), and three ways on: read the same image again, take another photo, or
/// type the concepts (the image is still kept as their source).
class _Problem extends StatelessWidget {
  const _Problem({required this.vm, required this.icon, required this.message, this.canRetry = false});

  final OcrViewModel vm;
  final IconData icon;
  final String message;
  final bool canRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final code = vm.code;
    return AppScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: context.palette.textMuted),
              const SizedBox(height: Spacing.lg),
              Text(message, textAlign: TextAlign.center, style: textTheme.bodyLarge),
              if (code != null) ...[
                const SizedBox(height: Spacing.sm),
                Text('Code : ${code.label}', textAlign: TextAlign.center, style: textTheme.labelSmall),
              ],
              const SizedBox(height: Spacing.xl),
              if (canRetry) ...[
                ClayButton(label: 'Réessayer', expand: true, onPressed: vm.retry),
                const SizedBox(height: Spacing.md),
              ],
              ClayButton(
                label: 'Reprendre une photo',
                variant: canRetry ? ClayButtonVariant.secondary : ClayButtonVariant.primary,
                expand: true,
                onPressed: () => startCapture(context, CaptureChoice.camera, replace: true),
              ),
              const SizedBox(height: Spacing.md),
              ClayButton(
                label: 'Écrire les concepts',
                variant: ClayButtonVariant.ghost,
                expand: true,
                onPressed: vm.writeByHand,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Step 1: « Lecture en cours… · Sur ton téléphone · rien n'est envoyé ».
class _Reading extends StatelessWidget {
  const _Reading({required this.vm});

  final OcrViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    const steps = [
      (ReadingStep.keepPhoto, 'Garder l\'image sur le téléphone'),
      (ReadingStep.readText, 'Lire l\'écriture'),
      (ReadingStep.spotConcepts, 'Repérer les concepts'),
    ];
    return AppScaffold(
      title: 'Lecture en cours…',
      caption: 'Sur ton téléphone · rien n\'est envoyé',
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
        children: [
          Center(child: _PhotoCard(path: vm.imagePaths.first)),
          const SizedBox(height: Spacing.xl),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: vm.progress,
              minHeight: 4,
              backgroundColor: palette.surfaceStrong,
            ),
          ),
          const SizedBox(height: Spacing.lg),
          for (final (step, label) in steps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
              child: Row(
                children: [
                  Icon(
                    step.index < vm.step.index
                        ? Icons.check_circle
                        : step == vm.step
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                    color: step.index <= vm.step.index ? Brand.soleil : palette.textMuted,
                    size: 22,
                  ),
                  const SizedBox(width: Spacing.md),
                  Text(label, style: textTheme.bodyMedium),
                ],
              ),
            ),
          const SizedBox(height: Spacing.lg),
          Text('${(vm.progress * 100).round()} %', textAlign: TextAlign.center, style: textTheme.labelMedium),
        ],
      ),
    );
  }
}

/// The photographed page, slightly tilted, with a yellow scan line.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.05,
      child: Container(
        width: 220,
        height: 170,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F9FF),
          borderRadius: BorderRadius.circular(14),
          boxShadow: Depth.button,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              File(path),
              // A 220 px preview: never decode a 50 MP photo at full size for it.
              cacheWidth: (220 * MediaQuery.devicePixelRatioOf(context)).round(),
              fit: BoxFit.cover,
              semanticLabel: 'L\'image à lire',
              errorBuilder: (_, _, _) => const Icon(Icons.image_outlined, color: Brand.navy, size: 48),
            ),
            Align(
              alignment: const Alignment(0, 0.6),
              child: Container(height: 3, color: Brand.soleil.withValues(alpha: 0.8)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Step 2: « Vérifie avant de modeler »: the course, then the spotted concepts.
class _Review extends StatelessWidget {
  const _Review({required this.vm, this.note});

  final OcrViewModel vm;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = vm.selectedCount;
    return AppScaffold(
      caption: 'Étape 2 sur 2',
      titleWidget: Text.rich(
        TextSpan(children: [
          const TextSpan(text: 'Vérifie avant de '),
          TextSpan(text: 'modeler', style: serifItalic(textTheme.displayLarge)),
        ]),
        style: textTheme.displayLarge,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
        children: [
          Text('Autour de l\'étoile', style: textTheme.labelMedium),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final course in vm.courses)
                ChoiceChip(
                  avatar: const CourseStar(size: 14),
                  label: Text(course.name),
                  selected: vm.courseId == course.id,
                  showCheckmark: false,
                  onSelected: (_) => vm.selectCourse(course.id),
                ),
              ChoiceChip(
                label: const Text('Aucun cours'),
                selected: vm.courseId == null,
                showCheckmark: false,
                onSelected: (_) => vm.selectCourse(null),
              ),
            ],
          ),
          if (vm.suggestedCourse != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.sm),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_outlined, size: 16, color: context.palette.textMuted),
                  const SizedBox(width: Spacing.xs),
                  Expanded(child: Text(courseReason(vm.suggestedCourse!.name, vm.suggestion!), style: textTheme.bodySmall)),
                ],
              ),
            ),
          const SizedBox(height: Spacing.xl),
          if (vm.unsure) ...[
            _Note(
              icon: Icons.gesture,
              text: 'Lecture peu sûre (écriture à la main ?) : la lecture est faite pour le texte imprimé. '
                  'Vérifie chaque ligne.',
            ),
            const SizedBox(height: Spacing.md),
          ],
          if (vm.noConceptSpotted || vm.writingByHand) ...[
            _Note(
              icon: Icons.info_outline,
              text: vm.writingByHand
                  ? 'Écris toi-même les concepts de cette image : elle sera gardée comme source.'
                  : 'Texte lu, mais aucun concept repéré. Choisis toi-même ce qui compte.',
            ),
            const SizedBox(height: Spacing.md),
            Text('Tes concepts · ${vm.likelyLines.length}', style: textTheme.labelMedium),
          ] else ...[
            Text('Concepts repérés · ${vm.likelyLines.length}', style: textTheme.labelMedium),
            const SizedBox(height: Spacing.xs),
            // Honest: the reading can be wrong, the student checks.
            Text(
              "Touche un concept pour le corriger, × pour l'écarter.",
              style: textTheme.bodySmall,
            ),
          ],
          if (vm.lines.any((l) => l.definition.isNotEmpty))
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Row(
                children: [
                  Icon(Icons.notes, size: 16, color: context.palette.textMuted),
                  const SizedBox(width: Spacing.xs),
                  Expanded(child: Text('Définition trouvée dans le document : elle sera gardée.', style: textTheme.bodySmall)),
                ],
              ),
            ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Text(note!, style: textTheme.bodySmall),
            ),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final line in vm.likelyLines) _chip(context, line),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('Ajouter'),
                onPressed: () => _add(context),
              ),
            ],
          ),
          if (vm.suggestionLines.isNotEmpty) ...[
            const SizedBox(height: Spacing.xl),
            Text('Suggestions · ${vm.suggestionLines.length}', style: textTheme.labelMedium),
            const SizedBox(height: Spacing.xs),
            Text('Tes concepts et les sigles trouvés dans le texte : touche + pour en garder un.',
                style: textTheme.bodySmall),
            const SizedBox(height: Spacing.sm),
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [for (final line in vm.suggestionLines) _chip(context, line)],
            ),
          ],
          if (vm.readLines.isNotEmpty) ...[
            const SizedBox(height: Spacing.xl),
            Text('Texte lu · ${vm.readLines.length}', style: textTheme.labelMedium),
            const SizedBox(height: Spacing.xs),
            Text('Touche une ligne pour la raccourcir en nom de concept.', style: textTheme.bodySmall),
            const SizedBox(height: Spacing.sm),
            for (final line in vm.readLines) _ReadLineRow(line: line, onEdit: () => _edit(context, line), onToggle: () => vm.toggle(line)),
          ],
          if (vm.maybeLines.isNotEmpty) ...[
            const SizedBox(height: Spacing.xl),
            Text('Peut-être aussi · ${vm.maybeLines.length}', style: textTheme.labelMedium),
            const SizedBox(height: Spacing.xs),
            Text('Titres et lignes moins sûres, mises de côté : touche + pour en garder une.', style: textTheme.bodySmall),
            const SizedBox(height: Spacing.sm),
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [for (final line in vm.maybeLines) _chip(context, line)],
            ),
          ],
          const SizedBox(height: Spacing.lg),
        ],
      ),
      bottom: ClayButton(
        label: count == 0 ? 'Choisis des concepts' : 'Modeler $count planète${count >= 2 ? 's' : ''}',
        expand: true,
        onPressed: count == 0 || vm.saving ? null : vm.create,
      ),
    );
  }

  Widget _chip(BuildContext context, OcrLine line) {
    final textTheme = Theme.of(context).textTheme;
    final IconData icon = line.selected ? Icons.close : (line.likely ? Icons.undo : Icons.add);
    return InputChip(
      avatar: line.definition.isEmpty
          ? null
          : Icon(Icons.notes, size: 14, color: line.selected ? Brand.navy : null, semanticLabel: 'avec définition'),
      // A kept concept is a white chip: navy text on it.
      label: Text(
        line.text,
        style: textTheme.labelMedium?.copyWith(
          color: line.selected ? Brand.navy : context.palette.textMuted,
          // Struck out only when the student set aside a likely concept.
          decoration: !line.selected && line.likely ? TextDecoration.lineThrough : null,
        ),
      ),
      selected: line.selected,
      showCheckmark: false,
      onPressed: () => _edit(context, line),
      deleteButtonTooltipMessage: line.selected ? 'Écarter « ${line.text} »' : 'Garder « ${line.text} »',
      deleteIcon: Icon(icon, size: 16),
      onDeleted: () => vm.toggle(line),
    );
  }

  Future<void> _edit(BuildContext context, OcrLine line) async {
    final text = await showTextPrompt(
      context,
      title: 'Corriger le concept',
      label: 'Texte',
      confirmLabel: 'Valider',
      initialValue: line.text,
    );
    if (text != null) vm.edit(line, text);
  }

  Future<void> _add(BuildContext context) async {
    final text = await showTextPrompt(
      context,
      title: 'Ajouter un concept',
      label: 'Nom du concept',
      confirmLabel: 'Ajouter',
    );
    if (text != null) vm.add(text);
  }
}

/// A small icon + sentence, for what the student should know on the review step.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: context.palette.textMuted),
        const SizedBox(width: Spacing.sm),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ],
    );
  }
}

/// One line of « Texte lu »: tap to shorten it into a concept name, + to keep it as it is.
class _ReadLineRow extends StatelessWidget {
  const _ReadLineRow({required this.line, required this.onEdit, required this.onToggle});

  final OcrLine line;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onEdit,
      borderRadius: BorderRadius.circular(Radii.button),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Text(
                line.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: line.selected ? FontWeight.w800 : null,
                  color: line.selected ? null : context.palette.textMuted,
                ),
              ),
            ),
            IconButton(
              tooltip: line.selected ? 'Écarter « ${line.text} »' : 'Garder « ${line.text} »',
              icon: Icon(line.selected ? Icons.check_circle : Icons.add_circle_outline),
              onPressed: onToggle,
            ),
          ],
        ),
      ),
    );
  }
}

/// Step 3: « Une planète de plus ».
class _Done extends StatelessWidget {
  const _Done({required this.vm});

  final OcrViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final report = vm.report!;
    final names = vm.createdNames;
    final total = names.length;
    final course = vm.course;
    final sentence = total == 1
        ? '« ${names.first} » tourne ${course == null ? 'dans ta galaxie' : 'autour de ${course.name}'}.'
        : '$total concepts tournent ${course == null ? 'dans ta galaxie' : 'autour de ${course.name}'}.';
    return AppScaffold(
      leading: HeaderLeading.none,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
        child: Column(
          children: [
            const Spacer(),
            const _NewPlanetIllustration(),
            const SizedBox(height: Spacing.xl),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: total == 1 ? 'Une planète ' : '$total planètes '),
                TextSpan(text: 'de plus', style: serifItalic(textTheme.displayLarge)),
              ]),
              textAlign: TextAlign.center,
              style: textTheme.displayLarge,
            ),
            const SizedBox(height: Spacing.sm),
            Text(sentence, textAlign: TextAlign.center, style: textTheme.bodyMedium),
            const SizedBox(height: Spacing.lg),
            Wrap(
              spacing: Spacing.sm,
              alignment: WrapAlignment.center,
              children: [
                if (report.created > 0) Chip(label: Text('${report.created} créé${report.created >= 2 ? 's' : ''}')),
                if (report.alreadyThere > 0)
                  Chip(
                    label: Text('${report.alreadyThere} déjà présent${report.alreadyThere >= 2 ? 's' : ''}'
                        '${course != null ? ', ajouté${report.alreadyThere >= 2 ? 's' : ''} au cours' : ''}'),
                  ),
                if (report.created > 0) const Chip(label: Text('1re révision aujourd\'hui')),
              ],
            ),
            const Spacer(),
            ClayButton(
              label: 'Voir dans la galaxie',
              expand: true,
              onPressed: () => context.go(Routes.galaxy),
            ),
            const SizedBox(height: Spacing.md),
            ClayButton(
              label: 'Capturer une autre note',
              variant: ClayButtonVariant.secondary,
              expand: true,
              onPressed: () => startCapture(context, CaptureChoice.camera, replace: true),
            ),
            SizedBox(height: MediaQuery.paddingOf(context).bottom + Spacing.lg),
          ],
        ),
      ),
    );
  }
}

/// The star with a new planet arriving on its orbit (dashed trail).
class _NewPlanetIllustration extends StatelessWidget {
  const _NewPlanetIllustration();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 200,
        child: CustomPaint(
          painter: _TrailPainter(palette.orbit),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const CourseStar(size: 76),
              Positioned(
                right: 18,
                top: 18,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment(-0.35, -0.4),
                      colors: [Color(0xFFE4FBF4), Color(0xFF9FDCC9)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.42;
    canvas.drawCircle(center, radius, Paint()
      ..style = PaintingStyle.stroke
      ..color = color);
    // A dashed arc: the path of the new planet.
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Brand.soleil.withValues(alpha: 0.8);
    for (var a = -pi * 0.95; a < -pi * 0.3; a += 0.18) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), a, 0.09, false, paint);
    }
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) => oldDelegate.color != color;
}

/// Why a course was pre-selected, in words: « 3 notions de « Réseaux IP »
/// reconnues dans ce document. » (or the course name itself, when no concept matched).
String courseReason(String courseName, CourseMatch match) {
  final known = match.knownConcepts.length;
  if (known == 0) return 'Le document parle de « $courseName » : cours choisi pour toi.';
  return '$known notion${known >= 2 ? 's' : ''} de « $courseName » reconnue${known >= 2 ? 's' : ''} '
      'dans ce document : cours choisi pour toi.';
}
