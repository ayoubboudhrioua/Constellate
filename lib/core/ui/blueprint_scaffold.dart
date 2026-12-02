import 'package:flutter/material.dart';

import 'blueprint_background.dart';

/// The standard screen of the app: a Scaffold whose body sits on the blueprint
/// grid, with the grid also visible behind the (transparent) app bar.
class BlueprintScaffold extends StatelessWidget {
  const BlueprintScaffold({
    super.key,
    this.title,
    this.actions,
    this.leading,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  /// Null = no app bar (e.g. onboarding, review session).
  final String? title;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: title == null
          ? null
          : AppBar(title: Text(title!), actions: actions, leading: leading),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: BlueprintBackground(
        // SafeArea keeps content below the status bar and the app bar.
        child: SafeArea(bottom: false, child: body),
      ),
    );
  }
}
