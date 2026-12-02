import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tokens.dart';

enum ClayButtonVariant {
  /// Yellow « Soleil »: the main action of a screen (« Commencer · 2 min »).
  primary,

  /// White: a calm main action (« Suivant », « Voir la réponse »).
  light,

  /// Outlined, transparent: a second choice (« Retour à la galaxie »).
  secondary,

  /// Text only: a quiet action (« Passer »).
  ghost,
}

/// A thick rounded button (charte: « boutons épais avec ombre portée »), 52 dp
/// tall, with a darker "lip" under its face.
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
    this.sublabel,
    this.color,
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
  })  : expand = false,
        sublabel = null,
        color = null;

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

  /// A small second line under the label (« Demain » under « Hésitant »).
  final String? sublabel;

  /// Overrides the face color (the pastel grade pills of the review).
  final Color? color;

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
    final colors = _ClayButtonColors.of(widget.variant, widget.color);
    final sink = _pressed && !reduceMotion;
    final face = _pressed && reduceMotion
        ? Color.lerp(colors.face, Colors.black, 0.15)!
        : colors.face;
    final diameter = widget.diameter;
    final radius = BorderRadius.circular(
      diameter != null ? diameter / 2 : Radii.button,
    );
    final textStyle = Theme.of(context).textTheme.labelLarge
        ?.copyWith(color: colors.content);

    Widget button = SizedBox(
      height: diameter ?? (widget.sublabel != null ? 60 : Sizes.buttonHeight),
      width: diameter ?? (widget.expand ? double.infinity : null),
      // Bottom layer: the lip (and the soft clay shadow under the whole button).
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.lip,
          borderRadius: radius,
          boxShadow: colors.hasDepth ? Depth.button : null,
        ),
        // The face sinks by changing the padding around it: 0 / 4 at rest, 3 / 1 pressed.
        child: AnimatedPadding(
          duration: reduceMotion ? Duration.zero : Motion.press,
          curve: Motion.curve,
          padding: EdgeInsets.only(
            top: sink ? Sizes.pressOffset : 0,
            bottom: sink ? Sizes.buttonLip - Sizes.pressOffset : Sizes.buttonLip,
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
                        Color.alphaBlend(const Color(0x40FFFFFF), face),
                        face,
                      ],
                    )
                  : null,
              border: _focused
                  ? Border.all(
                      color: Brand.ciel,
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
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.sublabel != null ? Spacing.sm : Spacing.xl,
                      ),
                      child: widget.sublabel != null
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(widget.label, style: textStyle?.copyWith(fontSize: 15), maxLines: 1),
                                Text(
                                  widget.sublabel!,
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.content),
                                  maxLines: 1,
                                ),
                              ],
                            )
                          : Row(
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

  static _ClayButtonColors of(ClayButtonVariant variant, Color? color) => switch (variant) {
        ClayButtonVariant.primary => _ClayButtonColors(
            face: color ?? Brand.soleil,
            lip: color == null ? Brand.soleilLip : Color.lerp(color, Brand.navy, 0.25)!,
            content: Brand.navy,
            hasDepth: true,
          ),
        ClayButtonVariant.light => _ClayButtonColors(
            face: color ?? Brand.white,
            lip: Color.lerp(color ?? Brand.white, Brand.ciel, 0.55)!,
            content: Brand.navy,
            hasDepth: true,
          ),
        ClayButtonVariant.secondary => _ClayButtonColors(
            face: Colors.transparent,
            lip: Colors.transparent,
            content: Brand.white,
            hasDepth: false,
            border: Border.all(color: const Color(0x99FFFFFF), width: 1.2),
          ),
        ClayButtonVariant.ghost => const _ClayButtonColors(
            face: Colors.transparent,
            lip: Colors.transparent,
            content: Brand.white,
            hasDepth: false,
          ),
      };
}
