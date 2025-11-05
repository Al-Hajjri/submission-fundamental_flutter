import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restogo/data/model/app_setting.dart';
import 'package:restogo/provider/setting/notification_state_provider.dart';
import 'package:restogo/provider/setting/shared_preferences_provider.dart';
import 'package:restogo/provider/setting/theme_state_provider.dart';
import 'package:restogo/static/notification_state.dart';
import 'package:restogo/static/app_theme_state.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  @override
  void initState() {
    super.initState();
    _requestPermission();
    context.read<NotificationStateProvider>().flutterNotificationService.init();

    final notificationStateProvider = context.read<NotificationStateProvider>();
    final sharedPreferencesProvider = context.read<SharedPreferencesProvider>();
    final themeStateProvider = context.read<ThemeStateProvider>();

    Future.microtask(() async {
      await sharedPreferencesProvider.getSettingValue();
      final setting = sharedPreferencesProvider.setting;

      if (setting != null) {
        notificationStateProvider.notificationState =
            setting.isNotificationEnabled.isEnable;
        themeStateProvider.themeState = setting.isDarkMode.toTheme;
      }
    });
  }

  Future<void> _requestPermission() async {
    await context.read<NotificationStateProvider>().requestPermissions();
  }

  Future<void> _onThemeSwitchChanged(
    bool value,
    AppSettings currentSetting,
  ) async {
    final themeProvider = context.read<ThemeStateProvider>();
    themeProvider.themeState = value ? AppThemeState.dark : AppThemeState.light;

    final newSetting = AppSettings(
      isNotificationEnabled: currentSetting.isNotificationEnabled,
      isDarkMode: value,
    );
    context.read<SharedPreferencesProvider>().saveSettingValue(newSetting);
  }

  Future<void> _onNotificationSwitchChanged(
    bool value,
    AppSettings currentSetting,
  ) async {
    final notifProvider = context.read<NotificationStateProvider>();
    final sharedPrefProv = context.read<SharedPreferencesProvider>();

    notifProvider.notificationState = value
        ? NotificationState.enable
        : NotificationState.disable;

    if (value) {
      _scheduleDailyElevenAMNotification();
    } else {
      _cancelNotification();
    }

    final newSetting = AppSettings(
      isNotificationEnabled: value,
      isDarkMode: currentSetting.isDarkMode,
    );
    sharedPrefProv.saveSettingValue(newSetting);
    await sharedPrefProv.getSettingValue();
  }

  Future<void> _scheduleDailyElevenAMNotification() async {
    context
        .read<NotificationStateProvider>()
        .scheduleDailyElevenAMNotification();
  }

  Future<void> _cancelNotification() async {
    context.read<NotificationStateProvider>().cancelAllNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Setting",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: Consumer<SharedPreferencesProvider>(
        builder: (context, sharedPrefProv, _) {
          if (sharedPrefProv.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final currentSetting =
              sharedPrefProv.setting ??
              AppSettings(isNotificationEnabled: false, isDarkMode: false);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  leading: CircleAvatar(
                    child: Icon(
                      currentSetting.isDarkMode
                          ? Icons.dark_mode
                          : Icons.light_mode,
                      color: currentSetting.isDarkMode
                          ? Colors.amber
                          : Colors.blue,
                    ),
                  ),
                  title: const Text(
                    "Dark Mode",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    currentSetting.isDarkMode
                        ? "Dark mode is enabled"
                        : "Light mode is enabled",
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  trailing: Switch(
                    key: const ValueKey("darkModeSwitch"),
                    value: currentSetting.isDarkMode,
                    onChanged: (value) =>
                        _onThemeSwitchChanged(value, currentSetting),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  leading: CircleAvatar(
                    child: Icon(
                      currentSetting.isNotificationEnabled
                          ? Icons.notifications_active
                          : Icons.notifications_off,
                      color: currentSetting.isNotificationEnabled
                          ? Colors.purple
                          : Colors.grey,
                    ),
                  ),
                  title: const Text(
                    "Daily Reminder",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    currentSetting.isNotificationEnabled
                        ? "Lunch reminder set for 11:00 AM"
                        : "Notifications are disabled",
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  trailing: Switch(
                    key: const ValueKey("notificationSwitch"),
                    value: currentSetting.isNotificationEnabled,
                    onChanged: (value) =>
                        _onNotificationSwitchChanged(value, currentSetting),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
