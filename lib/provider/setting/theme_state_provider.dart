import 'package:flutter/widgets.dart';
import 'package:restogo/service/shared_preferences_service.dart';
import 'package:restogo/static/app_theme_state.dart';

class ThemeStateProvider extends ChangeNotifier {
  final SharedPreferencesService _prefs;

  ThemeStateProvider(this._prefs) {
    _loadTheme();
  }

  AppThemeState _appThemeMode = AppThemeState.light;
  AppThemeState get appThemeMode => _appThemeMode;

  set themeState(AppThemeState value) {
    _appThemeMode = value;
    notifyListeners();
  }

  void _loadTheme() {
    final setting = _prefs.getSettingValue();
    _appThemeMode = setting.isDarkMode.toTheme;
    notifyListeners();
  }
}
