import 'package:aidbridge/app/constants/app_constants.dart';
import 'package:aidbridge/core/services/seed_service.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalBootstrapService {
  static late SharedPreferences preferences;

  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('en_BD', null);
    Intl.defaultLocale = 'en_BD';

    preferences = await SharedPreferences.getInstance();

    // Seed Firestore with initial data if it's the first run or version change
    await SeedService().seedIfNeeded(version: AppConstants.currentSeedVersion);
  }
}
