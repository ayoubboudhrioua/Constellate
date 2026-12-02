import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/database/drift_settings_store.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/theme.dart';
import 'providers.dart';

/// Starts the app: prepares French dates, opens the database on the phone,
/// loads the settings, then shows ConstellateApp. Everything is local: no network.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'fr_FR';
  await initializeDateFormatting('fr_FR');
  registerFontLicenses();

  final db = AppDatabase();
  final settings = await AppSettings.load(DriftSettingsStore(db));

  runApp(ConstellateApp(
    theme: buildConstellateTheme(),
    settings: settings,
    providers: buildProviders(db),
  ));
}
