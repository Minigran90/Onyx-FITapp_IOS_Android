import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/app_repository.dart';
import 'data/local_store.dart';
import 'data/rest_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    // Explicitly block landscape.
  ]);
  // Keep the real system status bar (time / notifications / battery) visible
  // and visually unchanged; app content scrolls underneath it.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
  ));

  await RestNotifications.instance.init();
  final prefs = await SharedPreferences.getInstance();
  final store = LocalStore(prefs);
  final repo = AppRepository(store);

  runApp(OnyxFitApp(repository: repo));
}
