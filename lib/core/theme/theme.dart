// The app's ThemeData for the two appearances (Plan, Galaxie), built only from
// tokens.dart and palette.dart.
//
// Fonts: Instrument Serif (titles, concept names) and Nunito (text, buttons) are
// bundled in assets/fonts/ (named the way google_fonts expects, e.g.
// Nunito-ExtraBold.ttf) and runtime fetching is turned off: the app never needs
// the internet, and widget tests can use this real theme.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'palette.dart';
import 'tokens.dart';

ThemeData buildConstellateTheme({Appearance appearance = Appearance.plan}) {
  // Never download fonts: they are all in assets/fonts/.
  GoogleFonts.config.allowRuntimeFetching = false;
  final p = ConstellatePalette.of(appearance);
  final sheetColor = p.isGalaxie ? const Color(0xFF16183A) : const Color(0xFF0E4396);

  final colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Brand.soleil,
    onPrimary: Brand.navy,
    secondary: Brand.ciel,
    onSecondary: Brand.navy,
    surface: sheetColor,
    onSurface: p.text,
    onSurfaceVariant: p.textMuted,
    surfaceContainerHighest: p.surfaceStrong,
    outline: p.surfaceBorder,
    error: Brand.roseOubli,
    onError: Brand.navy,
  );

  final text = _textTheme(p);
  final pill = const StadiumBorder();

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    extensions: [p],
    scaffoldBackgroundColor: p.background[1],
    textTheme: text,
    focusColor: Brand.ciel,
    dividerColor: p.surfaceBorder,
    iconTheme: IconThemeData(color: p.text),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: p.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(Radii.card)),
        side: BorderSide(color: p.surfaceBorder),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: sheetColor,
      dragHandleColor: p.textMuted,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.navBar)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: sheetColor,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.card)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.text,
      textColor: p.text,
      minVerticalPadding: Spacing.md,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      labelStyle: text.bodyMedium?.copyWith(color: p.textMuted),
      hintStyle: text.bodyMedium?.copyWith(color: p.textMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.surfaceBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.surfaceBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Brand.ciel, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: pill,
      side: BorderSide(color: p.surfaceBorder),
      backgroundColor: p.surface,
      selectedColor: Brand.white,
      checkmarkColor: Brand.navy,
      labelStyle: text.labelMedium?.copyWith(color: p.text),
      // Selected chips are white: their text (ChoiceChip) and icons turn navy.
      secondaryLabelStyle: text.labelMedium?.copyWith(color: Brand.navy),
      deleteIconColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Brand.navy : p.text,
      ),
      iconTheme: IconThemeData(color: p.text, size: 16),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Brand.white : p.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Brand.navy : p.text,
        ),
        side: WidgetStatePropertyAll(BorderSide(color: p.surfaceBorder)),
        textStyle: WidgetStatePropertyAll(text.labelMedium),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Brand.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Brand.soleil : p.surfaceStrong,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Brand.ciel, textStyle: text.labelMedium),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Brand.white,
      contentTextStyle: text.bodyMedium?.copyWith(color: Brand.navy),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Brand.soleil),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: Brand.soleil),
    popupMenuTheme: PopupMenuThemeData(
      color: sheetColor,
      textStyle: text.bodyMedium,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
    ),
  );
}

/// Instrument Serif titles, Nunito for everything else. `labelSmall` /
/// `labelMedium` are the small captions (« Lundi 23 novembre »).
TextTheme _textTheme(ConstellatePalette p) => TextTheme(
      displayLarge: _serif(TypeScale.title, p.text),
      displayMedium: _serif(TypeScale.headline, p.text),
      displaySmall: _serif(TypeScale.cardTitle, p.text),
      headlineLarge: _serif(TypeScale.title, p.text),
      headlineMedium: _serif(TypeScale.headline, p.text),
      headlineSmall: _serif(TypeScale.cardTitle, p.text),
      titleLarge: _serif(TypeScale.cardTitle, p.text),
      titleMedium: _sans(16, FontWeight.w700, p.text),
      titleSmall: _sans(14, FontWeight.w700, p.text),
      bodyLarge: _sans(TypeScale.body, FontWeight.w400, p.text),
      bodyMedium: _sans(14, FontWeight.w400, p.text),
      bodySmall: _sans(TypeScale.small, FontWeight.w400, p.textMuted),
      labelLarge: _sans(16, FontWeight.w800, p.text), // buttons
      labelMedium: _sans(TypeScale.small, FontWeight.w600, p.text),
      labelSmall: _sans(TypeScale.caption, FontWeight.w600, p.textMuted),
    );

TextStyle _serif(double size, Color color) =>
    GoogleFonts.instrumentSerif(fontSize: size, color: color, height: 1.15);

TextStyle _sans(double size, FontWeight weight, Color color) =>
    GoogleFonts.nunito(fontSize: size, fontWeight: weight, color: color);

/// The italic accent of the mockups (« Ton premier *cours* »): the real
/// Instrument Serif Italic file, not a slanted regular.
TextStyle serifItalic(TextStyle? base) =>
    GoogleFonts.instrumentSerif(textStyle: base, fontStyle: FontStyle.italic);

/// Adds the SIL Open Font License of each bundled font to Flutter's licence page
/// (Réglages → À propos → Licences).
void registerFontLicenses() {
  const fonts = {
    'Instrument Serif': 'assets/fonts/OFL-InstrumentSerif.txt',
    'Nunito': 'assets/fonts/OFL-Nunito.txt',
  };
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: font, value: path) in fonts.entries) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString(path));
    }
  });
}
