import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/domain/concept.dart';
import '../data/demo_concepts.dart';
import '../domain/in_memory_concept_repository.dart';
import 'concept_form_sheet.dart';
import 'concept_list_view_model.dart';

/// Demo of the `concept_list` snippet: add, edit, delete and search concepts,
/// with Provider + a ChangeNotifier ViewModel over an in-memory repository.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Provider creates the ViewModel once and gives it to every widget below.
    return ChangeNotifierProvider(
      create: (_) =>
          ConceptListViewModel(InMemoryConceptRepository(demoConcepts()))..load(),
      child: const _ConceptListView(),
    );
  }
}

class _ConceptListView extends StatelessWidget {
  const _ConceptListView();

  /// Opens the form. If the user picks « Ouvrir » on a duplicate, opens that concept instead.
  Future<void> _openForm(BuildContext context, {Concept? concept}) async {
    final vm = context.read<ConceptListViewModel>();
    final openInstead = await showModalBottomSheet<Concept>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ConceptFormSheet(
        concept: concept,
        onSave: (name, definition) => concept == null
            ? vm.add(name: name, definition: definition)
            : vm.edit(concept.id, name: name, definition: definition),
      ),
    );
    if (openInstead != null && context.mounted) {
      await _openForm(context, concept: openInstead);
    }
  }

  Future<void> _confirmDelete(BuildContext context, Concept concept) async {
    final vm = context.read<ConceptListViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Supprimer « ${concept.name} » ?'),
        content: const Text('Ce concept et sa définition seront supprimés.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await vm.delete(concept.id);
  }

  @override
  Widget build(BuildContext context) {
    // watch = rebuild this widget every time the ViewModel calls notifyListeners().
    final vm = context.watch<ConceptListViewModel>();

    return BlueprintScaffold(
      title: 'Bibliothèque',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                Spacing.screen, Spacing.sm, Spacing.screen, Spacing.md),
            child: TextField(
              onChanged: vm.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Rechercher un concept',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: _buildList(context, vm)),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, ConceptListViewModel vm) {
    if (vm.isLoading) return const Center(child: CircularProgressIndicator());

    final concepts = vm.concepts;
    if (concepts.isEmpty) {
      return _EmptyState(
        message: vm.isEmpty
            ? 'Aucun concept pour l\'instant.\nAjoute ton premier concept avec « Ajouter ».'
            : 'Aucun concept ne correspond à « ${vm.query.trim()} ».',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, 96),
      itemCount: concepts.length,
      separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
      itemBuilder: (context, index) {
        final concept = concepts[index];
        return Card(
          child: ListTile(
            title: Text(concept.name),
            subtitle: Text(
              concept.definition.isEmpty ? 'Pas encore de définition' : concept.definition,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => _openForm(context, concept: concept),
            trailing: IconButton(
              tooltip: 'Supprimer « ${concept.name} »', // also the screen-reader label
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, concept),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_outlined, size: 48, color: BlueprintColors.inkMuted),
            const SizedBox(height: Spacing.lg),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
