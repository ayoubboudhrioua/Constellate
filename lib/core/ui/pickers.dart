import 'package:flutter/material.dart';

import '../domain/concept.dart';
import '../domain/course.dart';
import '../theme/tokens.dart';
import 'course_star.dart';

/// Lets the user pick one course from [courses]. Returns null if dismissed.
Future<Course?> showCoursePicker(
  BuildContext context, {
  required List<Course> courses,
  String title = 'Choisir un cours',
}) {
  return showModalBottomSheet<Course>(
    context: context,
    // Above the floating tab bar, which would otherwise cover the sheet.
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _PickerFrame(
      title: title,
      emptyMessage: 'Aucun cours. Crée d\'abord un cours dans la Bibliothèque.',
      children: [
        for (final course in courses)
          ListTile(
            leading: CourseStar(),
            title: Text(course.name),
            onTap: () => Navigator.of(context).pop(course),
          ),
      ],
    ),
  );
}

/// Lets the user pick one concept, with a search field. Returns null if dismissed.
Future<Concept?> showConceptPicker(
  BuildContext context, {
  required List<Concept> concepts,
  String title = 'Choisir un concept',
}) {
  return showModalBottomSheet<Concept>(
    context: context,
    // Above the floating tab bar, which would otherwise cover the sheet.
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _ConceptPicker(title: title, concepts: concepts),
  );
}

class _ConceptPicker extends StatefulWidget {
  const _ConceptPicker({required this.title, required this.concepts});

  final String title;
  final List<Concept> concepts;

  @override
  State<_ConceptPicker> createState() => _ConceptPickerState();
}

class _ConceptPickerState extends State<_ConceptPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = normalizeConceptName(_query);
    final visible = widget.concepts.where((c) => c.normalizedName.contains(q)).toList();
    return _PickerFrame(
      title: widget.title,
      emptyMessage: 'Aucun concept ne correspond.',
      header: TextField(
        autofocus: false,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Rechercher',
        ),
        onChanged: (value) => setState(() => _query = value),
      ),
      children: [
        for (final concept in visible)
          ListTile(
            title: Text(concept.name),
            subtitle: concept.definition.isEmpty
                ? null
                : Text(concept.definition, maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () => Navigator.of(context).pop(concept),
          ),
      ],
    );
  }
}

class _PickerFrame extends StatelessWidget {
  const _PickerFrame({
    required this.title,
    required this.emptyMessage,
    required this.children,
    this.header,
  });

  final String title;
  final String emptyMessage;
  final List<Widget> children;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
                child: Text(title, style: Theme.of(context).textTheme.titleLarge),
              ),
              if (header != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      Spacing.screen, Spacing.md, Spacing.screen, 0),
                  child: header,
                ),
              const SizedBox(height: Spacing.sm),
              if (children.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(Spacing.screen),
                  child: Text(emptyMessage, textAlign: TextAlign.center),
                )
              else
                Flexible(child: ListView(shrinkWrap: true, children: children)),
            ],
          ),
        ),
      ),
    );
  }
}
