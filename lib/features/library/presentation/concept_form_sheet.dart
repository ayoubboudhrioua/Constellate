import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/concept.dart';
import '../../../core/domain/course.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/clay_button.dart';
import '../domain/concept_editor.dart';
import '../domain/concept_repository.dart';
import '../domain/course_repository.dart';

/// Opens the concept form: create ([concept] == null) or edit.
///
/// Used by the Bibliothèque, the Capture « + » and the Fiche concept. When the
/// name already exists, the form offers to open that concept (its Fiche) or to
/// add it to the chosen course, instead of creating a duplicate.
Future<void> showConceptForm(
  BuildContext context, {
  Concept? concept,
  String? initialCourseId,
}) async {
  final editor = ConceptEditor(
    context.read<ConceptRepository>(),
    context.read<CourseRepository>(),
    now: context.read<Clock>(),
  );
  final courses = await context.read<CourseRepository>().getCourses(includeArchived: false);
  if (!context.mounted) return;

  final result = await showModalBottomSheet<_FormExit>(
    context: context,
    // Above the floating tab bar, which would otherwise cover « Enregistrer ».
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ConceptFormSheet(
      concept: concept,
      courses: courses,
      initialCourseId: initialCourseId,
      editor: editor,
    ),
  );
  if (!context.mounted || result == null) return;

  final messenger = ScaffoldMessenger.of(context);
  switch (result) {
    case _OpenExisting(:final concept):
      await context.push(Routes.concept(concept.id));
    case _LinkedExisting(:final concept, :final course):
      messenger.showSnackBar(
        SnackBar(content: Text('« ${concept.name} » ajouté à « ${course.name} »')),
      );
    case _SavedNew():
      break;
  }
}

/// How the sheet was closed (besides "dismissed").
sealed class _FormExit {
  const _FormExit();
}

class _SavedNew extends _FormExit {
  const _SavedNew();
}

class _OpenExisting extends _FormExit {
  const _OpenExisting(this.concept);
  final Concept concept;
}

class _LinkedExisting extends _FormExit {
  const _LinkedExisting(this.concept, this.course);
  final Concept concept;
  final Course course;
}

/// The bottom sheet itself: name, definition, and (when creating) a course.
class ConceptFormSheet extends StatefulWidget {
  const ConceptFormSheet({
    super.key,
    this.concept,
    required this.courses,
    this.initialCourseId,
    required this.editor,
  });

  final Concept? concept;

  /// Active courses offered in the « Cours » menu (creation only).
  final List<Course> courses;
  final String? initialCourseId;
  final ConceptEditor editor;

  @override
  State<ConceptFormSheet> createState() => _ConceptFormSheetState();
}

class _ConceptFormSheetState extends State<ConceptFormSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.concept?.name);
  late final TextEditingController _definition =
      TextEditingController(text: widget.concept?.definition);
  late String? _courseId = widget.initialCourseId;
  String? _error;
  Concept? _duplicate;
  bool _saving = false;

  bool get _isEdit => widget.concept != null;

  Course? get _course {
    for (final c in widget.courses) {
      if (c.id == _courseId) return c;
    }
    return null;
  }

  @override
  void dispose() {
    _name.dispose();
    _definition.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final result = _isEdit
        ? await widget.editor.edit(widget.concept!.id, name: _name.text, definition: _definition.text)
        : await widget.editor.add(name: _name.text, definition: _definition.text, courseId: _courseId);
    if (!mounted) return;
    switch (result) {
      case Saved():
        Navigator.of(context).pop(const _SavedNew());
      case DuplicateName(:final existing):
        setState(() {
          _saving = false;
          _duplicate = existing;
          _error = 'Ce concept existe déjà';
        });
      case InvalidName(:final message):
        setState(() {
          _saving = false;
          _duplicate = null;
          _error = message;
        });
    }
  }

  Future<void> _linkDuplicate(Concept existing, Course course) async {
    await widget.editor.linkToCourse(conceptId: existing.id, courseId: course.id);
    if (mounted) Navigator.of(context).pop(_LinkedExisting(existing, course));
  }

  @override
  Widget build(BuildContext context) {
    final duplicate = _duplicate;
    final course = _course;

    return Padding(
      // Move up with the keyboard.
      padding: EdgeInsets.fromLTRB(
        Spacing.xl,
        0,
        Spacing.xl,
        Spacing.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEdit ? 'Modifier le concept' : 'Nouveau concept',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: Spacing.lg),
            TextField(
              controller: _name,
              autofocus: !_isEdit,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Nom',
                border: const OutlineInputBorder(),
                errorText: _error,
              ),
              // Typing again clears the error.
              onChanged: (_) {
                if (_error != null) setState(() => _error = _duplicate = null);
              },
            ),
            if (duplicate != null) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.open_in_new),
                  label: Text('Ouvrir « ${duplicate.name} »'),
                  onPressed: () => Navigator.of(context).pop(_OpenExisting(duplicate)),
                ),
              ),
              if (course != null && !_isEdit)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    icon: const Icon(Icons.link),
                    label: Text('Ajouter « ${duplicate.name} » à « ${course.name} »'),
                    onPressed: () => _linkDuplicate(duplicate, course),
                  ),
                ),
            ],
            const SizedBox(height: Spacing.md),
            TextField(
              controller: _definition,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Définition',
                border: OutlineInputBorder(),
              ),
            ),
            if (!_isEdit && widget.courses.isNotEmpty) ...[
              const SizedBox(height: Spacing.md),
              DropdownButtonFormField<String?>(
                initialValue: _courseId,
                decoration: const InputDecoration(
                  labelText: 'Cours',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Aucun cours')),
                  for (final c in widget.courses)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (value) => setState(() => _courseId = value),
              ),
            ],
            const SizedBox(height: Spacing.lg),
            ClayButton(
              label: 'Enregistrer',
              expand: true,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
