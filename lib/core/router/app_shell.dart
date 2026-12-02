import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/tokens.dart';
import '../ui/clay_button.dart';

/// The frame around the 4 tabs: the current tab on top, the bottom bar below.
///
/// [navigationShell] comes from go_router's StatefulShellRoute: it shows the
/// current tab and remembers each tab's own navigation stack.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.onCapture,
  });

  final StatefulNavigationShell navigationShell;

  /// Called by the centre « + » (opens Capture).
  final VoidCallback onCapture;

  void _goToTab(int index) => navigationShell.goBranch(
        index,
        // Tapping the current tab again goes back to its first screen.
        initialLocation: index == navigationShell.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: _BottomBar(
        currentIndex: navigationShell.currentIndex,
        onTab: _goToTab,
        onCapture: onCapture,
      ),
    );
  }
}

/// Aujourd'hui · Ciel · [ + ] · Bibliothèque · Réglages
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.currentIndex,
    required this.onTab,
    required this.onCapture,
  });

  final int currentIndex;
  final ValueChanged<int> onTab;
  final VoidCallback onCapture;

  // Branch index → icon and mono label. The « + » is not a tab: it sits in the middle.
  static const _tabs = [
    (Icons.wb_sunny_outlined, "AUJOURD'HUI"),
    (Icons.auto_awesome_outlined, 'CIEL'),
    (Icons.local_library_outlined, 'BIBLIOTHÈQUE'),
    (Icons.tune, 'RÉGLAGES'),
  ];

  @override
  Widget build(BuildContext context) {
    Widget tab(int index) => Expanded(
          child: _TabButton(
            icon: _tabs[index].$1,
            label: _tabs[index].$2,
            selected: index == currentIndex,
            onTap: () => onTab(index),
          ),
        );

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: BlueprintColors.plate,
        border: Border(top: BorderSide(color: BlueprintColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              tab(0),
              tab(1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
                child: ClayButton.circle(
                  icon: Icons.add,
                  label: 'Capturer un concept',
                  onPressed: onCapture,
                ),
              ),
              tab(2),
              tab(3),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? BlueprintColors.cyan : BlueprintColors.inkMuted;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Active indicator: a short cyan line above the icon (plus the color change).
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.short,
              width: selected ? 24 : 0,
              height: 2,
              margin: const EdgeInsets.only(bottom: Spacing.xs),
              color: BlueprintColors.cyan,
            ),
            Icon(icon, color: color),
            const SizedBox(height: Spacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontSize: 10, // the longest label, BIBLIOTHÈQUE, still fits a phone
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
