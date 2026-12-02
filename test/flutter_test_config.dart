import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Runs once before the tests of every file (Flutter picks this file up by name).
///
/// It loads the app's bundled fonts first. Otherwise they arrive in the middle
/// of the first test's first frames: text measured with the fallback font is
/// then painted with the real one, and Flutter's debug checks fail.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  // Asking for each style registers it; pendingFonts() waits until all are loaded.
  for (final weight in [FontWeight.w400, FontWeight.w600, FontWeight.w700, FontWeight.w800]) {
    GoogleFonts.nunito(fontWeight: weight);
  }
  GoogleFonts.instrumentSerif();
  GoogleFonts.instrumentSerif(fontStyle: FontStyle.italic);
  await GoogleFonts.pendingFonts();
  await testMain();
}
