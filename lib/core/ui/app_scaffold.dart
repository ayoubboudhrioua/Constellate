import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/palette.dart';
import '../theme/tokens.dart';
import 'app_background.dart';

/// What sits at the top-left of a screen (mockups: a round ‹ or × button).
enum HeaderLeading {
  /// ‹ when the screen can go back, nothing otherwise (tab roots).
  auto,
  back,
  close,
  none,
}

/// A round header button (‹, ×, search, compass...). Visible circle 40 dp,
/// touch area 48 dp.
class HeaderButton extends StatelessWidget {
  const HeaderButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 20, color: palette.text),
      style: IconButton.styleFrom(
        backgroundColor: palette.surfaceStrong,
        fixedSize: const Size.square(40),
        minimumSize: const Size.square(Sizes.minTapTarget),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

/// The standard screen of the mockups: the themed background, then a header
/// (round ‹ / × button, a small caption, a big Instrument Serif title, round
/// actions on the right) and the body. [bottom] is pinned under the body (a big
/// yellow button, for example).
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.title,
    this.titleWidget,
    this.caption,
    this.leading = HeaderLeading.auto,
    this.actions = const [],
    required this.body,
    this.bottom,
    this.floatingActionButton,
  });

  /// Big serif title, e.g. « Aujourd'hui ». Use [titleWidget] for an italic accent.
  final String? title;
  final Widget? titleWidget;

  /// Small line above the title, e.g. « Lundi 23 novembre ».
  final String? caption;
  final HeaderLeading leading;
  final List<Widget> actions;
  final Widget body;
  final Widget? bottom;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canPop = GoRouter.maybeOf(context)?.canPop() ?? Navigator.of(context).canPop();
    final showBack = leading == HeaderLeading.back || (leading == HeaderLeading.auto && canPop);

    Widget? leadingButton;
    if (showBack) {
      leadingButton = HeaderButton(
        icon: Icons.chevron_left,
        tooltip: 'Retour',
        onPressed: () => Navigator.of(context).maybePop(),
      );
    } else if (leading == HeaderLeading.close) {
      leadingButton = HeaderButton(
        icon: Icons.close,
        tooltip: 'Fermer',
        onPressed: () => Navigator.of(context).maybePop(),
      );
    }

    final hasHeader = leadingButton != null || actions.isNotEmpty || title != null ||
        titleWidget != null || caption != null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      // Lifted above whatever covers the bottom of the screen: the floating tab
      // bar on a tab, Android's own navigation bar (3 buttons or gesture pill).
      floatingActionButton: floatingActionButton == null
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
              child: floatingActionButton,
            ),
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasHeader)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Spacing.sm, Spacing.sm, Spacing.sm, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (leadingButton != null) leadingButton else const SizedBox(width: Spacing.md),
                      const Spacer(),
                      ...actions,
                    ],
                  ),
                ),
              if (caption != null || title != null || titleWidget != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (caption != null) Text(caption!, style: textTheme.labelSmall),
                      if (titleWidget != null)
                        titleWidget!
                      else if (title != null)
                        Semantics(header: true, child: Text(title!, style: textTheme.displayLarge)),
                    ],
                  ),
                ),
              Expanded(child: body),
              if (bottom != null)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.screen, Spacing.lg),
                    child: bottom,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
