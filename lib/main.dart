import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/theme.dart';

/// Starts the app: prepares French dates, loads the settings, then shows ConstellateApp.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'fr_FR';
  await initializeDateFormatting('fr_FR');

  // TODO(mvp): open the Drift database and use its settings table (Phase B).
  final settings = await AppSettings.load(InMemorySettingsStore());

  runApp(ConstellateApp(theme: buildConstellateTheme(), settings: settings));
}
