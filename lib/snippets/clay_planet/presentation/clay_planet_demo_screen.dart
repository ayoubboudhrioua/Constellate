import 'package:flutter/material.dart';

import '../../../shared/theme/tokens.dart';
import '../domain/planet_params.dart';
import '../domain/planet_status.dart';
import '../domain/sample_concepts.dart';
import 'clay_planet.dart';
import 'planet_status_style.dart';

/// Demo of the `clay_planet` snippet: 12 planets from fixed ids, and a toggle
/// that adds status layers to show they never change the planet itself.
class ClayPlanetDemoScreen extends StatefulWidget {
  const ClayPlanetDemoScreen({super.key});

  @override
  State<ClayPlanetDemoScreen> createState() => _ClayPlanetDemoScreenState();
}

class _ClayPlanetDemoScreenState extends State<ClayPlanetDemoScreen> {
  bool _showStatus = false;

  // Computed once: the same id always gives the same params anyway.
  final List<PlanetParams> _params = [
    for (final concept in sampleConcepts) PlanetParams.fromId(concept.id),
  ];

  /// Demo statuses: cycles through the 4 real statuses.
  static const List<PlanetStatus> _demoStatuses = [
    PlanetStatus.due,
    PlanetStatus.fragile,
    PlanetStatus.stable,
    PlanetStatus.fresh,
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Planètes en argile')),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Afficher les statuts'),
            value: _showStatus,
            onChanged: (value) => setState(() => _showStatus = value),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(Spacing.screen),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 140,
                mainAxisSpacing: Spacing.lg,
                crossAxisSpacing: Spacing.md,
                childAspectRatio: 0.72,
              ),
              itemCount: sampleConcepts.length,
              itemBuilder: (context, index) {
                final concept = sampleConcepts[index];
                final status = _showStatus
                    ? _demoStatuses[index % _demoStatuses.length]
                    : PlanetStatus.none;
                return Column(
                  children: [
                    ClayPlanet(
                      params: _params[index],
                      status: status,
                      semanticLabel: _showStatus
                          ? '${concept.name}, ${status.label}'
                          : concept.name,
                    ),
                    const SizedBox(height: Spacing.xs),
                    // Visual text is excluded from semantics: the planet label already says it.
                    ExcludeSemantics(
                      child: Text(
                        concept.name.toUpperCase(),
                        style: textTheme.labelSmall,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_showStatus)
                      ExcludeSemantics(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(status.icon, size: 14, color: status.color),
                            const SizedBox(width: Spacing.xs),
                            Text(status.label, style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
