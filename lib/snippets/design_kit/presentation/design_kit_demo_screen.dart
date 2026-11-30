import 'package:flutter/material.dart';

import '../../../shared/theme/tokens.dart';
import '../domain/review_status.dart';
import 'annotation_line.dart';
import 'blueprint_background.dart';
import 'clay_button.dart';
import 'plate_card.dart';
import 'status_chip.dart';

/// Demo of the `design_kit` snippet: every component and every variant on the
/// blueprint background, plus the palette and the 3 fonts, to check the art direction.
class DesignKitDemoScreen extends StatefulWidget {
  const DesignKitDemoScreen({super.key});

  @override
  State<DesignKitDemoScreen> createState() => _DesignKitDemoScreenState();
}

class _DesignKitDemoScreenState extends State<DesignKitDemoScreen> {
  int _presses = 0;

  void _press() => setState(() => _presses++);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      extendBodyBehindAppBar: true, // so the grid also shows behind the app bar
      appBar: AppBar(title: const Text('Kit de design')),
      body: BlueprintBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(Spacing.screen),
            children: [
              PlateCard(
                caption: 'Fig. 1 — Boutons en argile',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClayButton(
                      label: 'Commencer la révision',
                      icon: Icons.play_arrow_rounded,
                      expand: true,
                      onPressed: _press,
                    ),
                    const SizedBox(height: Spacing.lg),
                    ClayButton(
                      label: 'Explorer un cours démo',
                      variant: ClayButtonVariant.secondary,
                      expand: true,
                      onPressed: _press,
                    ),
                    const SizedBox(height: Spacing.lg),
                    Wrap(
                      spacing: Spacing.md,
                      runSpacing: Spacing.md,
                      children: [
                        ClayButton(
                          label: 'Plus tard',
                          variant: ClayButtonVariant.ghost,
                          onPressed: _press,
                        ),
                        const ClayButton(label: 'Désactivé', onPressed: null),
                      ],
                    ),
                    const SizedBox(height: Spacing.md),
                    Text(
                      'PRESSIONS · $_presses   ANIMATIONS RÉDUITES · ${reduceMotion ? 'OUI' : 'NON'}',
                      style: textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.xl),
              PlateCard(
                caption: 'Fig. 2 — Statuts',
                child: Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final status in ReviewStatus.values) StatusChip(status: status),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.xl),
              const PlateCard(
                caption: 'Fig. 3 — Annotations',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnnotationLine(label: 'Définition'),
                    SizedBox(height: Spacing.md),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AnnotationLine(
                        label: 'Sources',
                        pointing: AnnotationPointing.right,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.xl),
              PlateCard(
                caption: 'Fig. 4 — Palette',
                child: Wrap(
                  spacing: Spacing.lg,
                  runSpacing: Spacing.lg,
                  children: [
                    for (final (name, color) in _swatches) _Swatch(name: name, color: color),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.xl),
              PlateCard(
                caption: 'Fig. 5 — Typographie',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tes cours deviennent un ciel.', style: textTheme.headlineMedium),
                    const SizedBox(height: Spacing.sm),
                    Text(
                      'Atkinson Hyperlegible, choisie pour la lisibilité du texte courant.',
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: Spacing.sm),
                    Text('PL. 03 — RÉSEAUX IP · BOX 2 · DUE J+1', style: textTheme.labelMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const List<(String, Color)> _swatches = [
  ('terracotta', ClayColors.terracotta),
  ('ochre', ClayColors.ochre),
  ('lavender', ClayColors.lavender),
  ('sage', ClayColors.sage),
  ('rose', ClayColors.rose),
  ('butter', ClayColors.butter),
  ('plate', BlueprintColors.plate),
  ('plateRaised', BlueprintColors.plateRaised),
  ('ink', BlueprintColors.ink),
  ('cyan', BlueprintColors.cyan),
];

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: BlueprintColors.hairline),
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            name.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
