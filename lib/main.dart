import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/data/local/local_database_service.dart';
import 'package:restogo/provider/detail/restaurant_detail_provider.dart';
import 'package:restogo/provider/favorite/local_database_provider.dart';
import 'package:restogo/provider/home/restaurant_list_provider.dart';
import 'package:restogo/provider/main/index_nav_provider.dart';
import 'package:restogo/provider/review/restaurant_add_review_provider.dart';
import 'package:restogo/provider/setting/notification_state_provider.dart';
import 'package:restogo/provider/setting/shared_preferences_provider.dart';
import 'package:restogo/provider/setting/theme_state_provider.dart';
import 'package:restogo/screens/detail/detail_screen.dart';
import 'package:restogo/screens/main/main_screen.dart';
import 'package:restogo/screens/setting/setting_screen.dart';
import 'package:restogo/service/local_notification_service.dart';
import 'package:restogo/service/shared_preferences_service.dart';
import 'package:restogo/service/workmanager_service.dart';
import 'package:restogo/static/app_theme_state.dart';
import 'package:restogo/static/navigation_route.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'style/theme/restaurant_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final prefsService = SharedPreferencesService(prefs);
  await Workmanager().initialize(callbackDispatcher);
  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => prefsService),
        Provider(create: (_) => ApiServices()),
        Provider(create: (_) => LocalDatabaseService()),
        Provider(create: (_) => WorkmanagerService()..init()),
        Provider(
          create: (context) => LocalNotificationService()
            ..init()
            ..configureLocalTimeZone(),
        ),
        ChangeNotifierProvider(
          create: (_) => SharedPreferencesProvider(prefsService),
        ),
        ChangeNotifierProvider(create: (_) => ThemeStateProvider(prefsService)),
        ChangeNotifierProvider(create: (_) => IndexNavProvider()),
        ChangeNotifierProvider(
          create: (context) =>
              LocalDatabaseProvider(context.read<LocalDatabaseService>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RestaurantListProvider(context.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RestaurantDetailProvider(context.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RestaurantAddReviewProvider(context.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (context) => NotificationStateProvider(
            context.read<LocalNotificationService>(),
            context.read<WorkmanagerService>(),
            context.read<ApiServices>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeStateProvider>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RestoGO',
      theme: RestaurantTheme.lightTheme,
      darkTheme: RestaurantTheme.darkTheme,
      themeMode: themeProvider.appThemeMode == AppThemeState.dark
          ? ThemeMode.dark
          : ThemeMode.light,
      initialRoute: NavigationRoute.mainRoute.name,
      routes: {
        NavigationRoute.mainRoute.name: (context) => const MainScreen(),
        NavigationRoute.detailRoute.name: (context) => DetailScreen(
          id: ModalRoute.of(context)?.settings.arguments as String,
        ),
        NavigationRoute.settingRoute.name: (context) => const SettingScreen(),
      },
    );
  }
}
