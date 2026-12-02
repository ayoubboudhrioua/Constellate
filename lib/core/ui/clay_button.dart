import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tokens.dart';

enum ClayButtonVariant {
  /// Terracotta clay: the main action of a screen.
  primary,

  /// Plate blue with an ink border: a second choice.
  secondary,

  /// Text only, no clay: a quiet action (« Plus tard »).
  ghost,
}

/// A chunky clay button, 56 dp tall, with a darker "lip" under its face.
///
/// How the press works: the button is two layers. The bottom layer is the lip
/// (darker clay). The face sits on top of it, with 4 dp of lip showing below.
/// While pressed, the face moves down 3 dp, so only 1 dp of lip still shows:
/// it looks like pushing soft clay into the table.
/// With reduced motion, the face does not move; it just gets a little darker.
class ClayButton extends StatefulWidget {
  const ClayButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ClayButtonVariant.primary,
    this.icon,
    this.expand = false,
  }) : diameter = null;

  /// A round clay button showing only [icon] (e.g. the centre « + » of the bottom bar).
  /// [label] is not drawn: it is what screen readers announce.
  const ClayButton.circle({
    super.key,
    required IconData this.icon,
    required this.label,
    required this.onPressed,
    this.variant = ClayButtonVariant.primary,
    double this.diameter = Sizes.captureButton,
  }) : expand = false;

  /// Drawn text, or only the screen-reader label for [ClayButton.circle].
  final String label;

  /// Null = disabled.
  final VoidCallback? onPressed;
  final ClayButtonVariant variant;
  final IconData? icon;

  /// Take the full available width.
  final bool expand;

  /// Set only by [ClayButton.circle].
  final double? diameter;

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _onTapDown(TapDownDetails _) {
    _setPressed(true);
    HapticFeedback.lightImpact(); // felt when the clay goes down
  }

  void _onTapUp(TapUpDetails _) {
    _setPressed(false);
    widget.onPressed?.call(); // the action runs when the finger lifts
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final colors = _ClayButtonColors.of(widget.variant);
    final sink = _pressed && !reduceMotion;
    final face = _pressed && reduceMotion
        ? Color.lerp(colors.face, Colors.black, 0.15)!
        : colors.face;
    final diameter = widget.diameter;
    final radius = BorderRadius.circular(
      diameter != null ? diameter / 2 : Radii.clayButton,
    );
    final textStyle = Theme.of(context).textTheme.labelLarge
        ?.copyWith(color: colors.content);

    Widget button = SizedBox(
      height: diameter ?? Sizes.clayButtonHeight,
      width: diameter ?? (widget.expand ? double.infinity : null),
      // Bottom layer: the lip (and the soft clay shadow under the whole button).
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.lip,
          borderRadius: radius,
          boxShadow: colors.hasDepth ? ClayDepth.shadow : null,
        ),
        // The face sinks by changing the padding around it: 0 / 4 at rest, 3 / 1 pressed.
        child: AnimatedPadding(
          duration: reduceMotion ? Duration.zero : Motion.press,
          curve: Motion.curve,
          padding: EdgeInsets.only(
            top: sink ? Sizes.clayPressOffset : 0,
            bottom: sink
                ? Sizes.clayLip - Sizes.clayPressOffset
                : Sizes.clayLip,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              // Inner top highlight: lighter clay at the top fading to the face color.
              gradient: colors.hasDepth
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, 0.55],
                      colors: [
                        Color.alphaBlend(ClayColors.highlight, face),
                        face,
                      ],
                    )
                  : null,
              border: _focused
                  ? Border.all(
                      color: BlueprintColors.cyan,
                      width: 2,
                    ) // keyboard focus ring
                  : colors.border,
            ),
            child: diameter != null
                ? Icon(
                    widget.icon,
                    color: colors.content,
                    size: diameter * 0.45,
                  )
                : Center(
                    widthFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.xl,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, color: colors.content, size: 20),
                            const SizedBox(width: Spacing.sm),
                          ],
                          Flexible(
                            child: Text(
                              widget.label,
                              style: textStyle,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );

    if (!_enabled) button = Opacity(opacity: 0.45, child: button);

    // Keyboard (Enter / Space in Chrome), mouse cursor, screen readers, touch.
    return FocusableActionDetector(
      enabled: _enabled,
      mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowFocusHighlight: (focused) => setState(() => _focused = focused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onPressed?.call();
            return null;
          },
        ),
      },
      child: Semantics(
        button: true,
        enabled: _enabled,
        label: widget.label,
        excludeSemantics: true,
        onTap: widget.onPressed,
        child: GestureDetector(
          onTapDown: _enabled ? _onTapDown : null,
          onTapUp: _enabled ? _onTapUp : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          child: button,
        ),
      ),
    );
  }
}

/// Colors of each variant, all from tokens.dart.
class _ClayButtonColors {
  const _ClayButtonColors({
    required this.face,
    required this.lip,
    required this.content,
    required this.hasDepth,
    this.border,
  });

  final Color face;
  final Color lip;
  final Color content;
  final bool hasDepth;
  final Border? border;

  static _ClayButtonColors of(ClayButtonVariant variant) => switch (variant) {
    ClayButtonVariant.primary => _ClayButtonColors(
      face: ClayColors.terracotta,
      lip: Color.lerp(ClayColors.terracotta, Colors.black, 0.28)!,
      content: BlueprintColors.plateDeep,
      hasDepth: true,
    ),
    ClayButtonVariant.secondary => _ClayButtonColors(
      face: BlueprintColors.plate,
      lip: Color.lerp(BlueprintColors.plate, Colors.black, 0.4)!,
      content: BlueprintColors.ink,
      hasDepth: true,
      border: Border.all(color: BlueprintColors.inkMuted),
    ),
    ClayButtonVariant.ghost => const _ClayButtonColors(
      face: Colors.transparent,
      lip: Colors.transparent,
      content: BlueprintColors.cyan,
      hasDepth: false,
    ),
  };
}
