import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/app.dart';
import 'package:relaxplan/config_error_app.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_config_provider.dart';
import 'package:relaxplan/core/config/app_flavor.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Titik awal bersama untuk semua flavor.
Future<void> bootstrap(AppFlavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id');

  final AppConfig config;
  try {
    config = AppConfig.fromEnvironment(flavor);
  } on AppConfigException catch (e) {
    // Alasan hanya ditampilkan di dev; prod tidak membocorkan detail.
    runApp(ConfigErrorApp(reason: flavor.isDev ? e.reason : null));
    return;
  }

  // Dibaca sekali agar router dapat memutuskan layar Penyiapan serempak.
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const RelaxplanApp(),
    ),
  );
}
