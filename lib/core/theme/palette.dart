import 'package:flutter/material.dart';

import 'tokens.dart';

/// The two looks of the app (Réglages → Apparence).
enum Appearance {
  /// Blue paper with a fine grid (the cyanotype plate). The default.
  plan,

  /// The night sky: dark violet, with stars.
  galaxie,
}

/// Every color that changes between the Plan and Galaxie themes.
///
/// It is a ThemeExtension: it lives inside ThemeData, so any widget reads it with
/// `context.palette` and redraws itself when the student switches theme.
@immutable
class ConstellatePalette extends ThemeExtension<ConstellatePalette> {
  const ConstellatePalette({
    required this.appearance,
    required this.background,
    required this.gridLine,
    required this.surface,
    required this.surfaceStrong,
    required this.surfaceBorder,
    required this.text,
    required this.textMuted,
    required this.navBar,
    required this.orbit,
  });

  final Appearance appearance;

  /// Top-to-bottom background gradient of every screen.
  final List<Color> background;

  /// Plan: the grid lines; Galaxie: the stars.
  final Color gridLine;

  /// Cards and list rows.
  final Color surface;

  /// The hero card and selected tiles.
  final Color surfaceStrong;
  final Color surfaceBorder;
  final Color text;
  final Color textMuted;
  final Color navBar;

  /// Dashed orbits and relation lines.
  final Color orbit;

  bool get isGalaxie => appearance == Appearance.galaxie;

  static const ConstellatePalette plan = ConstellatePalette(
    appearance: Appearance.plan,
    background: [Color(0xFF124AA0), Brand.bleuNuit, Color(0xFF09357C)],
    gridLine: Color(0x12FFFFFF), // white @ 7 %
    surface: Color(0x17FFFFFF), // white @ 9 %
    surfaceStrong: Color(0x24FFFFFF), // white @ 14 %
    surfaceBorder: Color(0x29FFFFFF), // white @ 16 %
    text: Brand.white,
    textMuted: Color(0xE0FFFFFF), // white @ 88 % (WCAG AA even on the lightest card)
    navBar: Color(0xF00A2F6E),
    orbit: Color(0x47FFFFFF), // white @ 28 %
  );

  static const ConstellatePalette galaxie = ConstellatePalette(
    appearance: Appearance.galaxie,
    background: [Color(0xFF1E1848), Color(0xFF0D0F2B), Brand.galaxie],
    gridLine: Color(0x8CFFFFFF), // stars: white @ 55 %
    surface: Color(0x12FFFFFF), // white @ 7 %
    surfaceStrong: Color(0x1FFFFFFF), // white @ 12 %
    surfaceBorder: Color(0x1FFFFFFF),
    text: Color(0xFFF4F3FF),
    textMuted: Color(0xADFFFFFF), // white @ 68 %
    navBar: Color(0xF2131530),
    orbit: Color(0x38FFFFFF), // white @ 22 %
  );

  static ConstellatePalette of(Appearance appearance) =>
      appearance == Appearance.galaxie ? galaxie : plan;

  @override
  ConstellatePalette copyWith() => this;

  // Switching theme is instant (no colour animation between the two palettes).
  @override
  ConstellatePalette lerp(ConstellatePalette? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

extension PaletteContext on BuildContext {
  /// The current theme's colors (Plan or Galaxie).
  ConstellatePalette get palette =>
      Theme.of(this).extension<ConstellatePalette>() ?? ConstellatePalette.plan;
}
