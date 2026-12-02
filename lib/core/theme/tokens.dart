// Design tokens for Constellate, copied from docs/design-brief.md.
//
// Rule: widgets never hardcode a hex color, size or duration. They read it from here.
// Colors with an "@ N%" opacity in the brief are written as ARGB hex, where the first
// two hex digits are the alpha (for example 0xA6 = 166 = 65% of 255).

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// Blueprint colors: the flat "cyanotype paper" world (information, structure).
abstract final class BlueprintColors {
  static const Color plateDeep = Color(0xFF0B2340); // app background
  static const Color plate = Color(0xFF12355E); // cards, sheets, nav bar
  static const Color plateRaised = Color(0xFF1A4677); // hover / selected surfaces
  static const Color ink = Color(0xFFEAF2F8); // primary text, line art
  static const Color inkMuted = Color(0xA6EAF2F8); // ink @ 65%: secondary text
  static const Color gridLine = Color(0x12EAF2F8); // ink @ 7%: background grid
  static const Color gridLineMajor = Color(0x1FEAF2F8); // ink @ 12%: every 4th grid line
  static const Color hairline = Color(0x2EEAF2F8); // ink @ 18%: 1 dp border of flat surfaces
  static const Color grain = Color(0x0AEAF2F8); // ink @ 4%: very faint paper-grain dots
  static const Color cyan = Color(0xFF6FD3F0); // links, focus rings, active nav, orbit/edge lines
  static const Color orbit = Color(0x666FD3F0); // cyan @ 40%: dashed orbits on the Sky
}

/// Clay colors: the tactile 3D world (things you can touch, planets).
abstract final class ClayColors {
  static const Color terracotta = Color(0xFFE07A5F);
  static const Color ochre = Color(0xFFF2C57C);
  static const Color lavender = Color(0xFFB9A7E0);
  static const Color sage = Color(0xFF8FBF9F);
  static const Color rose = Color(0xFFE9A1A7);
  static const Color butter = Color(0xFFF4E3A1);
  static const Color shadow = Color(0x73061626); // #061626 @ 45%
  static const Color highlight = Color(0x59FFFFFF); // white @ 35%

  /// The 6 planet base colors. PlanetParams picks one by index (from the SHA-256 seed),
  /// so never reorder this list: it would change every planet's identity.
  static const List<Color> planetPalette = [
    terracotta,
    ochre,
    lavender,
    sage,
    rose,
    butter,
  ];
}

/// Review status colors. A status is ALWAYS shown with an icon + a French label too,
/// never by color alone (accessibility rule).
abstract final class StatusColors {
  static const Color due = Color(0xFFFFB547); // « À revoir »: amber halo + schedule icon
  static const Color fragile = Color(0xFFFF8A7A); // « Fragile »: dashed coral ring + warning_amber icon
  static const Color stable = BlueprintColors.cyan; // « Stable »: thin cyan ring + check_circle icon
  static const Color fresh = ClayColors.ochre; // « Nouveau »: ochre sparkle + auto_awesome icon
}

/// Spacing scale (logical pixels / dp).
abstract final class Spacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Horizontal padding of every screen.
  static const double screen = 20;
}

/// Corner radii.
abstract final class Radii {
  static const double card = 20;
  static const double clayButton = 18;
  static const double chip = 999; // pill
}

/// Fixed sizes from the brief.
abstract final class Sizes {
  static const double gridCell = 24; // background grid cell
  static const int gridMajorEvery = 4; // every 4th grid line is brighter
  static const double hairline = 1; // border width of flat blueprint surfaces
  static const double clayButtonHeight = 56;
  static const double captureButton = 64; // the round « + » button (MVP nav bar)
  static const double clayLip = 4; // darker bottom "lip" of clay surfaces
  static const double clayPressOffset = 3; // how far a clay button moves down when pressed
  static const double minTapTarget = 48; // accessibility minimum
}

/// Depth of clay surfaces: soft outer shadow (blur 14, y 6).
/// Blueprint surfaces are flat and use no shadow at all.
abstract final class ClayDepth {
  static const double shadowBlur = 14;
  static const Offset shadowOffset = Offset(0, 6);

  static const List<BoxShadow> shadow = [
    BoxShadow(
      color: ClayColors.shadow,
      blurRadius: shadowBlur,
      offset: shadowOffset,
    ),
  ];
}

/// Font families (loaded with google_fonts in theme.dart) and type sizes.
abstract final class TypeScale {
  static const String displayFamily = 'Fraunces'; // titles, weight 600
  static const String bodyFamily = 'Atkinson Hyperlegible'; // body text
  static const String monoFamily = 'IBM Plex Mono'; // chart labels, numbers

  static const double displayLarge = 32;
  static const double displayMedium = 24;
  static const double displaySmall = 20;
  static const double body = 16;
  static const double bodySecondary = 14;
  static const double monoLarge = 12;
  static const double monoSmall = 11;
  static const double monoLetterSpacing = 0.6; // mono plate labels are also UPPERCASE
}

/// Motion: short and meaningful. Always check MediaQuery.disableAnimationsOf(context)
/// before animating.
abstract final class Motion {
  static const Duration press = Duration(milliseconds: 90); // clay button press
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration planetDrift = Duration(seconds: 6); // Sky idle drift loop
  static const double planetDriftMax = 2; // dp
  static const Curve curve = Curves.easeOutCubic;
}
