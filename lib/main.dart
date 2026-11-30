// Constellate: snippet gallery.
//
// This week the app is only a list of small demos ("snippets"). Each one lives in
// lib/snippets/<name>/ and is owned by one teammate. This file just lists them.
// TODO(mvp): replace this gallery with the go_router shell (Aujourd'hui · Ciel · + · Bibliothèque · Réglages).

import 'package:flutter/material.dart';

import 'shared/theme/theme.dart';
import 'shared/theme/tokens.dart';
import 'snippets/clay_planet/presentation/clay_planet_demo_screen.dart';
import 'snippets/concept_list/presentation/concept_list_demo_screen.dart';
import 'snippets/design_kit/presentation/design_kit_demo_screen.dart';
import 'snippets/mini_sky/presentation/mini_sky_demo_screen.dart';
import 'snippets/scheduler/presentation/scheduler_demo_screen.dart';

void main() {
  runApp(ConstellateApp(theme: buildConstellateTheme()));
}

class ConstellateApp extends StatelessWidget {
  // The theme is passed in so widget tests can use a plain theme
  // (google_fonts can't download fonts during `flutter test`).
  const ConstellateApp({super.key, required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Constellate',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: const SnippetGalleryScreen(),
    );
  }
}

/// One row of the gallery: a French title, a one-line description, and the demo screen to open.
class Snippet {
  const Snippet({
    required this.title,
    required this.description,
    required this.icon,
    required this.builder,
  });

  final String title;
  final String description;
  final IconData icon;
  final WidgetBuilder builder;
}

/// The five snippets, in the order of CLAUDE.md. Adding a snippet = adding one entry here.
final List<Snippet> snippets = [
  Snippet(
    title: 'Kit de design',
    description: 'Couleurs, typo, boutons en argile, cartes, statuts',
    icon: Icons.palette_outlined,
    builder: (_) => const DesignKitDemoScreen(),
  ),
  Snippet(
    title: 'Planètes en argile',
    description: '12 planètes uniques générées depuis un identifiant',
    icon: Icons.public,
    builder: (_) => const ClayPlanetDemoScreen(),
  ),
  Snippet(
    title: 'Mini ciel',
    description: 'Un cours, ses concepts en orbite et leurs relations',
    icon: Icons.auto_awesome_outlined,
    builder: (_) => const MiniSkyDemoScreen(),
  ),
  Snippet(
    title: 'Planificateur',
    description: 'Boîtes de Leitner, priorité et raisons de révision',
    icon: Icons.schedule,
    builder: (_) => const SchedulerDemoScreen(),
  ),
  Snippet(
    title: 'Liste des concepts',
    description: 'Ajouter, modifier, supprimer, sans doublons',
    icon: Icons.list_alt,
    builder: (_) => const ConceptListDemoScreen(),
  ),
];

class SnippetGalleryScreen extends StatelessWidget {
  const SnippetGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // TODO(snippet): wrap the body in BlueprintBackground once design_kit provides it.
    return Scaffold(
      appBar: AppBar(title: const Text('Constellate')),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.screen,
          vertical: Spacing.lg,
        ),
        itemCount: snippets.length,
        separatorBuilder: (_, _) => const SizedBox(height: Spacing.md),
        itemBuilder: (context, index) {
          final snippet = snippets[index];
          final number = (index + 1).toString().padLeft(2, '0');
          return Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              minTileHeight: Sizes.minTapTarget + Spacing.lg,
              leading: Icon(snippet.icon),
              title: Text(snippet.title),
              subtitle: Text(
                'SNIPPET $number · ${snippet.description}',
                style: textTheme.labelSmall,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: snippet.builder),
              ),
            ),
          );
        },
      ),
    );
  }
}
