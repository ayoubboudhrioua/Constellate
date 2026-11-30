import 'package:flutter/material.dart';

import '../../../shared/theme/tokens.dart';
import '../domain/concept.dart';
import 'concept_list_view_model.dart';

/// Bottom sheet to create ([concept] == null) or edit a concept.
///
/// It pops with:
///   - null when saved or cancelled,
///   - an existing Concept when the user chose « Ouvrir » on a duplicate name.
class ConceptFormSheet extends StatefulWidget {
  const ConceptFormSheet({super.key, this.concept, required this.onSave});

  final Concept? concept;
  final Future<SaveResult> Function(String name, String definition) onSave;

  @override
  State<ConceptFormSheet> createState() => _ConceptFormSheetState();
}

class _ConceptFormSheetState extends State<ConceptFormSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.concept?.name);
  late final TextEditingController _definition =
      TextEditingController(text: widget.concept?.definition);
  String? _error;
  Concept? _duplicate;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _definition.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final result = await widget.onSave(_name.text, _definition.text);
    if (!mounted) return;
    switch (result) {
      case Saved():
        Navigator.of(context).pop();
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

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.concept != null;
    final duplicate = _duplicate;

    return Padding(
      // Move up with the keyboard.
      padding: EdgeInsets.fromLTRB(
        Spacing.xl,
        0,
        Spacing.xl,
        Spacing.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isEdit ? 'Modifier le concept' : 'Nouveau concept',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: Spacing.lg),
          TextField(
            controller: _name,
            autofocus: !isEdit,
            textInputAction: TextInputAction.next,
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
          if (duplicate != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: Text('Ouvrir « ${duplicate.name} »'),
                onPressed: () => Navigator.of(context).pop(duplicate),
              ),
            ),
          const SizedBox(height: Spacing.md),
          TextField(
            controller: _definition,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Définition',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          SizedBox(
            height: Sizes.clayButtonHeight,
            child: FilledButton(
              // TODO(mvp): ClayButton from the shared UI kit.
              onPressed: _saving ? null : _save,
              child: const Text('Enregistrer'),
            ),
          ),
        ],
      ),
    );
  }
}
