// The app's dark ThemeData, built only from tokens.dart.
//
// Fonts: the 4 font files are bundled in assets/fonts/ (named the way google_fonts
// expects, e.g. Fraunces-SemiBold.ttf), and runtime fetching is turned off, so
// the app never needs the internet and widget tests can use this real theme.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.dart';

ThemeData buildConstellateTheme() {
  // Never download fonts: they are all in assets/fonts/.
  GoogleFonts.config.allowRuntimeFetching = false;

  const colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: ClayColors.terracotta, // clay = interaction (main buttons)
    onPrimary: BlueprintColors.plateDeep,
    secondary: BlueprintColors.cyan, // links, focus, active nav
    onSecondary: BlueprintColors.plateDeep,
    surface: BlueprintColors.plate,
    onSurface: BlueprintColors.ink,
    onSurfaceVariant: BlueprintColors.inkMuted,
    surfaceContainerHighest: BlueprintColors.plateRaised,
    outline: BlueprintColors.hairline,
    error: StatusColors.fragile,
    onError: BlueprintColors.plateDeep,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: BlueprintColors.plateDeep,
    textTheme: _textTheme(),
    focusColor: BlueprintColors.cyan,
    dividerColor: BlueprintColors.hairline,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: BlueprintColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: _display(TypeScale.displaySmall),
    ),
    // Blueprint surfaces are flat: hairline border, no shadow.
    cardTheme: const CardThemeData(
      color: BlueprintColors.plate,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.card)),
        side: BorderSide(color: BlueprintColors.hairline, width: Sizes.hairline),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: BlueprintColors.plate,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card)),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: BlueprintColors.cyan,
      textColor: BlueprintColors.ink,
      minVerticalPadding: Spacing.md,
    ),
    iconTheme: const IconThemeData(color: BlueprintColors.ink),
  );
}

/// Fraunces 600 for titles (32 / 24 / 20), Atkinson Hyperlegible for body (16 / 14),
/// IBM Plex Mono for labels (12 / 11). Use `labelSmall` / `labelMedium` for plate labels
/// and write their text in UPPERCASE, e.g. « PL. 03 — RÉSEAUX IP ».
TextTheme _textTheme() {
  return TextTheme(
    displayLarge: _display(TypeScale.displayLarge),
    displayMedium: _display(TypeScale.displayMedium),
    displaySmall: _display(TypeScale.displaySmall),
    headlineLarge: _display(TypeScale.displayLarge),
    headlineMedium: _display(TypeScale.displayMedium),
    headlineSmall: _display(TypeScale.displaySmall),
    titleLarge: _display(TypeScale.displaySmall),
    titleMedium: _body(TypeScale.body, weight: FontWeight.w700),
    titleSmall: _body(TypeScale.bodySecondary, weight: FontWeight.w700),
    bodyLarge: _body(TypeScale.body),
    bodyMedium: _body(TypeScale.bodySecondary),
    bodySmall: _body(TypeScale.bodySecondary, color: BlueprintColors.inkMuted),
    labelLarge: _body(TypeScale.body, weight: FontWeight.w700),
    labelMedium: _mono(TypeScale.monoLarge),
    labelSmall: _mono(TypeScale.monoSmall),
  );
}

TextStyle _display(double size) => GoogleFonts.fraunces(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: BlueprintColors.ink,
    );

TextStyle _body(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = BlueprintColors.ink,
}) =>
    GoogleFonts.atkinsonHyperlegible(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );

TextStyle _mono(double size) => GoogleFonts.ibmPlexMono(
      fontSize: size,
      letterSpacing: TypeScale.monoLetterSpacing,
      color: BlueprintColors.inkMuted,
    );

/// Adds the SIL Open Font License of each bundled font to Flutter's licence page
/// (Réglages → À propos → Licences).
void registerFontLicenses() {
  const fonts = {
    'Fraunces': 'assets/fonts/OFL-Fraunces.txt',
    'Atkinson Hyperlegible': 'assets/fonts/OFL-AtkinsonHyperlegible.txt',
    'IBM Plex Mono': 'assets/fonts/OFL-IBMPlexMono.txt',
  };
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: font, value: path) in fonts.entries) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString(path));
    }
  });
}
