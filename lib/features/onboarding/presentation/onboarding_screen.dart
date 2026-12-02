import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/settings/app_settings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/clay_button.dart';

/// Shown on first launch (the router redirects here until onboarding is done).
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BlueprintScaffold(
      body: Padding(
        padding: const EdgeInsets.all(Spacing.screen),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tes cours deviennent un ciel.', style: textTheme.displayLarge),
            const SizedBox(height: Spacing.xl),
            ClayButton(
              label: 'Commencer',
              expand: true,
              // Setting the flag makes the router leave the onboarding.
              onPressed: () => context.read<AppSettings>().setOnboardingDone(true),
            ),
          ],
        ),
      ),
    );
  }
}
