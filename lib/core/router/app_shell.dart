import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/palette.dart';
import '../theme/tokens.dart';
import '../ui/clay_button.dart';

/// The frame around the 4 tabs: the current tab, and the floating tab bar below.
///
/// [navigationShell] comes from go_router's StatefulShellRoute: it shows the
/// current tab and remembers each tab's own navigation stack.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.onCapture,
    this.overlay,
  });

  final StatefulNavigationShell navigationShell;

  /// Called by the yellow « + » (opens « Nouvelle planète »).
  final VoidCallback onCapture;

  /// Drawn above the tabs, under the bar (a `Positioned`): the gallery watcher's banner.
  final Widget? overlay;

  void _goToTab(int index) => navigationShell.goBranch(
        index,
        // Tapping the current tab again goes back to its first screen.
        initialLocation: index == navigationShell.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // the screens run under the floating bar
      body: overlay == null
          ? navigationShell
          : Stack(fit: StackFit.expand, children: [navigationShell, overlay!]),
      bottomNavigationBar: _TabBar(
        currentIndex: navigationShell.currentIndex,
        onTab: _goToTab,
        onCapture: onCapture,
      ),
    );
  }
}

/// Galaxie · Liste · [ + ] · Bibliothèque · Réglages (deck: « une barre de 5
/// onglets, toujours visible » and « le bouton jaune + ouvre la capture »).
class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.currentIndex,
    required this.onTab,
    required this.onCapture,
  });

  final int currentIndex;
  final ValueChanged<int> onTab;
  final VoidCallback onCapture;

  // Branch index → icon and label. The « + » is not a tab: it sits in the middle.
  static const _tabs = [
    (Icons.blur_circular, 'Galaxie'),
    (Icons.format_list_bulleted, 'Liste'),
    (Icons.local_library_outlined, 'Bibliothèque'),
    (Icons.tune, 'Réglages'),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget tab(int index) => Expanded(
          child: _TabButton(
            icon: _tabs[index].$1,
            label: _tabs[index].$2,
            selected: index == currentIndex,
            onTap: () => onTab(index),
          ),
        );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.sm),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: palette.navBar,
            borderRadius: BorderRadius.circular(Radii.navBar),
            border: Border.all(color: palette.surfaceBorder),
            boxShadow: Depth.button,
          ),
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
    final palette = context.palette;
    final color = selected ? palette.text : palette.textMuted;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.navBar),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
