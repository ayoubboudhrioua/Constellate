import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app_info.dart';
import '../../../core/domain/clock.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/dialogs.dart';
import '../../../core/ui/plate_card.dart';
import '../../onboarding/domain/demo_seeder.dart';
import '../domain/data_control_repository.dart';

/// « Réglages »: comfort (reduce motion), data (demo reset), about.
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
                // TODO(mvp): export and delete-all (feature 11, data control).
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
