import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  static const String _darkModeKey = 'darkMode';

  static Future<bool> loadDarkMode() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_darkModeKey) ?? false;
  }

  static Future<void> saveDarkMode(bool isDarkMode) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_darkModeKey, isDarkMode);
  }
}
