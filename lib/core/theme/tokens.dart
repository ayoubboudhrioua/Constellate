// Design tokens for Constellate, from the « Charte graphique » of the design deck
// (desired_screenshots/5.jpg) and docs/design-brief.md.
//
// Rule: widgets never hardcode a hex color, size or duration. They read it from
// here, or from the current theme's palette: `context.palette` (Plan or Galaxie).
// Colors with an opacity are written as ARGB hex: the first two digits are the
// alpha (for example 0xBD = 189 = 74 % of 255).

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// The 6 colors of the charte graphique, plus the dark text used on light surfaces.
abstract final class Brand {
  static const Color bleuNuit = Color(0xFF0B3E8E); // the Plan background
  static const Color soleil = Color(0xFFFFD46B); // main buttons, the « + », course stars
  static const Color soleilLip = Color(0xFFE2AE3C); // darker bottom lip of yellow buttons
  static const Color ciel = Color(0xFF73B8EE); // links, selected things
  static const Color roseOubli = Color(0xFFF7B6D2); // « À revoir » pills
  static const Color glace = Color(0xFF9CE0FF); // « Stable » pills, « Facile »
  static const Color galaxie = Color(0xFF05060F); // the Galaxie background
  static const Color navy = Color(0xFF0A2A63); // dark text on yellow / white / pastel
  static const Color white = Color(0xFFFFFFFF);
}

/// The pastel clay colors of planets. PlanetParams picks one by index (from the
/// SHA-256 seed), so never reorder this list: it would change every planet.
abstract final class PlanetColors {
  static const Color lavender = Color(0xFFB8B2EC);
  static const Color rose = Color(0xFFF4B3CE);
  static const Color mint = Color(0xFF9FDCC9);
  static const Color sky = Color(0xFF8EC9F2);
  static const Color butter = Color(0xFFF6D98E);
  static const Color peach = Color(0xFFF5BFA0);

  static const List<Color> palette = [lavender, rose, mint, sky, butter, peach];

  /// A planet that is due looks dry: its color fades toward this pale stone.
  static const Color dry = Color(0xFFD8D5E3);
  static const Color shadow = Color(0x59061633); // #061633 @ 35 %
  static const Color highlight = Color(0xB3FFFFFF); // white @ 70 %: glossy reflection
}

/// Pill colors of the review states. A state is ALWAYS shown with a word too
/// (and an icon in chips), never by color alone (accessibility rule).
abstract final class StatusColors {
  static const Color due = Brand.roseOubli; // « À revoir »
  static const Color fragile = Color(0xFFFFE3A0); // « Fragile »
  static const Color stable = Brand.glace; // « Stable »
  static const Color fresh = Color(0xFFCDE6FB); // « Nouveau »
  static const Color none = Color(0xFFE6EEF9); // « À jour »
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

/// Corner radii: everything is rounded (charte: « coins arrondis »).
abstract final class Radii {
  static const double card = 22;
  static const double button = 18;
  static const double chip = 999; // pill
  static const double navBar = 26;
}

/// Fixed sizes.
abstract final class Sizes {
  static const double gridCell = 28; // Plan theme grid
  static const double hairline = 1;
  static const double buttonHeight = 52;
  static const double captureButton = 60; // the yellow « + »
  static const double buttonLip = 4; // darker bottom lip of thick buttons
  static const double pressOffset = 3; // how far a button sinks when pressed
  static const double minTapTarget = 48; // accessibility minimum
}

/// The drop shadow of thick buttons and planets (charte: « ombre portée »).
abstract final class Depth {
  static const List<BoxShadow> button = [
    BoxShadow(color: Color(0x40061633), blurRadius: 12, offset: Offset(0, 6)),
  ];
}

/// Font families (bundled in assets/fonts, loaded with google_fonts) and sizes.
abstract final class TypeScale {
  static const String serif = 'Instrument Serif'; // titles, concept names, italic accents
  static const String sans = 'Nunito'; // text and buttons

  static const double title = 34; // screen titles (« Aujourd'hui »)
  static const double headline = 28;
  static const double cardTitle = 22; // « 4 planètes à revoir », « Modèle OSI »
  static const double body = 15;
  static const double small = 13;
  static const double caption = 11; // « Lundi 23 novembre », « Étoile · cours »
}

/// Motion: short and meaningful. Always check MediaQuery.disableAnimationsOf(context)
/// before animating.
abstract final class Motion {
  static const Duration press = Duration(milliseconds: 90);
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration planetDrift = Duration(seconds: 6);
  static const double planetDriftMax = 2; // dp
  static const Curve curve = Curves.easeOutCubic;
}
