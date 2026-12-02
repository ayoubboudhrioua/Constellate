import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app_info.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/clock.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/plate_card.dart';
import '../../capture/domain/text_recognition.dart';
import '../../onboarding/domain/demo_seeder.dart';
import '../domain/data_control_repository.dart';
import '../domain/data_export.dart';

/// « Réglages »: comfort (reduce motion), data (demo reset, export, delete all), about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final textTheme = Theme.of(context).textTheme;
    return BlueprintScaffold(
      title: 'Réglages',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.screen, Spacing.xxl),
        children: [
          PlateCard(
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
          PlateCard(
            caption: 'Données',
            child: Column(
              children: [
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
          PlateCard(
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
    await context.read<DataControlRepository>().deleteAll();
    await photos.deleteAll();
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
