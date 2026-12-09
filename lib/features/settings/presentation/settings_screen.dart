import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app_info.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/clock.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/settings/gallery_watch_settings.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/course_star.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/surface_card.dart';
import '../../capture/domain/text_recognition.dart';
import '../../gallery_watch/domain/gallery_watch_service.dart';
import '../../onboarding/domain/demo_seeder.dart';
import '../domain/data_control_repository.dart';
import '../domain/data_export.dart';
import '../domain/study_export.dart';
import 'gallery_watch_card.dart';
import 'reminders_card.dart';
import 'study_export_collector.dart';

/// « Réglages · Ton espace, ton rythme »: appearance (Plan / Galaxie), reminders,
/// comfort (reduce motion), « Photos de cours automatiques », data
/// (offline, export, delete, demo), about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final textTheme = Theme.of(context).textTheme;
    return AppScaffold(
      caption: 'Ton espace, ton rythme',
      title: 'Réglages',
      body: ListView(
        // Bottom padding: room for the floating tab bar (and the phone's navigation bar).
        padding: EdgeInsets.fromLTRB(
            Spacing.screen, Spacing.sm, Spacing.screen, MediaQuery.paddingOf(context).bottom + Spacing.xl),
        children: [
          SurfaceCard(
            caption: 'Apparence',
            child: Row(
              children: [
                for (final appearance in Appearance.values) ...[
                  if (appearance != Appearance.plan) const SizedBox(width: Spacing.md),
                  Expanded(
                    child: _ThemeCard(
                      appearance: appearance,
                      selected: settings.appearance == appearance,
                      onTap: () => settings.setAppearance(appearance),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Spacing.lg),
          const RemindersCard(),
          const SizedBox(height: Spacing.lg),
          SurfaceCard(
            caption: 'Confort',
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Réduire les animations'),
              subtitle: const Text(
                'Les planètes restent immobiles et les cartes se fondent au lieu de se retourner. '
                'Le réglage du téléphone est aussi respecté.',
              ),
              value: settings.reduceMotion,
              onChanged: settings.setReduceMotion,
            ),
          ),
          const SizedBox(height: Spacing.lg),
          const GalleryWatchCard(),
          const SizedBox(height: Spacing.lg),
          SurfaceCard(
            caption: 'Données',
            child: Column(
              children: [
                // A statement, not a switch: Constellate is always offline.
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lock_outline),
                  title: Text("Hors ligne d'abord"),
                  subtitle: Text("Lecture et révisions sur le téléphone. Seul « Chercher sur Wikipédia » utilise internet, quand tu le demandes."),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restart_alt),
                  title: const Text('Réinitialiser les données de démo'),
                  subtitle: const Text('Efface tout et recharge les deux cours démo.'),
                  onTap: () => _resetDemo(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.ios_share),
                  title: const Text('Exporter mes données (JSON)'),
                  subtitle: const Text('Tous tes cours, concepts et révisions, dans un fichier que tu partages où tu veux.'),
                  onTap: () => _export(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.table_chart_outlined),
                  title: const Text('Exporter mes concepts (CSV)'),
                  subtitle: const Text('Un tableau pour Excel ou LibreOffice : une ligne par concept.'),
                  onTap: () => _exportText(context, markdown: false),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Exporter en fiches (Markdown)'),
                  subtitle: const Text('Tes cours et leurs concepts en texte, pour un carnet de notes.'),
                  onTap: () => _exportText(context, markdown: true),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
                  title: Text(
                    'Supprimer toutes mes données',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  subtitle: const Text('Efface tout de ce téléphone, photos comprises.'),
                  onTap: () => _deleteAll(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.lg),
          SurfaceCard(
            caption: 'À propos',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Version $appVersion ($appBuildNumber)', style: textTheme.bodyLarge),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline),
                  title: const Text('À propos de Constellate'),
                  onTap: () => _about(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _resetDemo(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Réinitialiser les données de démo ?',
      message: 'Tous tes cours, concepts et révisions seront effacés, puis les deux cours démo '
          'seront rechargés. Cette action est définitive.',
      confirmLabel: 'Réinitialiser',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final settings = context.read<AppSettings>();
    final now = context.read<Clock>();
    final seeder = DemoSeeder(
      concepts: context.read(),
      courses: context.read(),
      relations: context.read(),
      reviews: context.read(),
      sources: context.read(),
      now: context.read<Clock>(),
    );
    await context.read<DataControlRepository>().deleteAll();
    await seeder.seed();
    // The gallery watcher forgot which photos it had seen: it starts again from
    // now, so older photos are not filed a second time.
    await settings.setGalleryWatch(settings.galleryWatch.copyWith(watchFrom: now()));
    messenger.showSnackBar(const SnackBar(content: Text('Données de démo rechargées.')));
  }

  Future<void> _export(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final now = context.read<Clock>()();
    final exporter = context.read<DataExporter>();
    final schemaVersion = context.read<AppDatabase>().schemaVersion;
    try {
      final tables = await context.read<DataControlRepository>().exportAll();
      await exporter.shareJson(
        fileName: exportFileName(now),
        json: buildExportJson(
          tables,
          exportedAt: now,
          appVersion: appVersion,
          schemaVersion: schemaVersion,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text("L'export n'a pas pu être créé.")));
    }
  }

  /// « Exporter mes concepts (CSV) » / « Exporter en fiches (Markdown) »: the
  /// same share sheet as the JSON; no ids, no path, no settings.
  Future<void> _exportText(BuildContext context, {required bool markdown}) async {
    final messenger = ScaffoldMessenger.of(context);
    final now = context.read<Clock>()();
    final exporter = context.read<TextFileExporter>();
    try {
      final data = await collectStudyExport(
        reviews: context.read(),
        courses: context.read(),
        relations: context.read(),
        sources: context.read(),
        now: now,
      );
      if (markdown) {
        await exporter.shareText(
          fileName: markdownFileName(now),
          text: buildStudyMarkdown(courses: data.courses, concepts: data.concepts, exportedAt: now),
          mimeType: 'text/markdown',
        );
      } else {
        await exporter.shareText(
          fileName: csvFileName(now),
          text: buildConceptsCsv(data.concepts),
          mimeType: 'text/csv',
        );
      }
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text("L'export n'a pas pu être créé.")));
    }
  }

  /// Deletes everything on the phone (database rows and kept photos), then goes
  /// back to the first-launch onboarding.
  Future<void> _deleteAll(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Supprimer toutes mes données ?',
      message: 'Tous tes cours, concepts, photos et révisions seront effacés de ce téléphone. '
          "Cette action est définitive. Tu peux d'abord exporter tes données.",
      confirmLabel: 'Tout supprimer',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final settings = context.read<AppSettings>();
    final photos = context.read<PhotoStore>();
    context.read<GalleryWatchService>().cancel();
    await context.read<DataControlRepository>().deleteAll();
    await photos.deleteAll();
    // Nothing keeps watching the gallery after « Tout supprimer »: back to off.
    await settings.setGalleryWatch(const GalleryWatchSettings());
    // The router sees the flag change and shows the onboarding.
    await settings.setOnboardingDone(false);
  }

  void _about(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: appName,
      applicationVersion: '$appVersion ($appBuildNumber)',
      applicationLegalese: 'Projet de développement mobile, Sup\'COM.\n'
          'Ayoub Boudhrioua, Mohamed Amine El Ghezal, Abdelaziz Addali, Rana Touati.',
      children: const [
        SizedBox(height: Spacing.md),
        Text(
          'Un cours est une étoile, un concept une planète. Constellate fonctionne hors ligne : '
          'aucun compte, aucune donnée ne quitte ton téléphone.',
        ),
      ],
    );
  }
}

/// A small preview of one appearance (« Plan » grid, « Galaxie » stars).
class _ThemeCard extends StatelessWidget {
  const _ThemeCard({required this.appearance, required this.selected, required this.onTap});

  final Appearance appearance;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final preview = ConstellatePalette.of(appearance);
    final name = appearance == Appearance.plan ? 'Plan' : 'Galaxie';
    return Semantics(
      button: true,
      selected: selected,
      label: 'Thème $name',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(Spacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? Brand.soleil : context.palette.surfaceBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: preview.background,
                  ),
                ),
                child: const Center(child: CourseStar(size: 30)),
              ),
              const SizedBox(height: Spacing.sm),
              Text(name, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}
