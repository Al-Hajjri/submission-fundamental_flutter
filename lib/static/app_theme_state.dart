enum AppThemeState {
  dark,
  light;

  bool get isDark => this == AppThemeState.dark;
}

extension BoolToThemeState on bool {
  AppThemeState get toTheme => this ? AppThemeState.dark : AppThemeState.light;
}
