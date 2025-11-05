import 'package:shared_preferences/shared_preferences.dart';
import 'package:restogo/data/model/app_setting.dart';

class SharedPreferencesService {
  final SharedPreferences _preferences;
  SharedPreferencesService(this._preferences);

  static const String _keyNotification = "MY_NOTIFICATION";
  static const String _keyIsDarkMode = "MY_THEME";

  Future<void> saveSettingValue(AppSettings setting) async {
    try {
      await _preferences.setBool(
        _keyNotification,
        setting.isNotificationEnabled,
      );
      await _preferences.setBool(_keyIsDarkMode, setting.isDarkMode);
    } catch (e) {
      throw Exception("Shared preferences cannot save the setting value.");
    }
  }

  AppSettings getSettingValue() {
    return AppSettings(
      isNotificationEnabled: _preferences.getBool(_keyNotification) ?? false,
      isDarkMode: (_preferences.getBool(_keyIsDarkMode)) ?? false,
    );
  }
}
