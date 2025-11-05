import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/data/local/local_database_service.dart';
import 'package:restogo/main.dart';
import 'package:restogo/provider/detail/restaurant_detail_provider.dart';
import 'package:restogo/provider/favorite/local_database_provider.dart';
import 'package:restogo/provider/home/restaurant_list_provider.dart';
import 'package:restogo/provider/main/index_nav_provider.dart';
import 'package:restogo/provider/review/restaurant_add_review_provider.dart';
import 'package:restogo/provider/setting/notification_state_provider.dart';
import 'package:restogo/provider/setting/shared_preferences_provider.dart';
import 'package:restogo/provider/setting/theme_state_provider.dart';
import 'package:restogo/service/local_notification_service.dart';
import 'package:restogo/service/shared_preferences_service.dart';
import 'package:restogo/service/workmanager_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EvaluateRobot {
  final WidgetTester tester;
  const EvaluateRobot(this.tester);

  final searchTextFieldKey = const ValueKey("searchTextFieldKey");
  final darkModeSwitchKey = const ValueKey("darkModeSwitch");
  final notificationSwitchKey = const ValueKey("notificationSwitch");

  Future<void> loadUI(Widget widget) async {
    WidgetsFlutterBinding.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    final prefsService = SharedPreferencesService(prefs);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider(create: (_) => prefsService),
          Provider(create: (context) => WorkmanagerService()..init()),
          ChangeNotifierProvider(
            create: (_) => SharedPreferencesProvider(prefsService),
          ),
          ChangeNotifierProvider(
            create: (_) => ThemeStateProvider(prefsService),
          ),
          Provider(create: (_) => ApiServices()),
          ChangeNotifierProvider(create: (_) => IndexNavProvider()),
          Provider(create: (_) => LocalDatabaseService()),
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
          Provider(
            create: (context) => LocalNotificationService()
              ..init()
              ..configureLocalTimeZone(),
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

    await tester.pumpAndSettle();
  }

  Future<void> enterSearchQuery(String query) async {
    final finder = find.byKey(searchTextFieldKey);
    await tester.enterText(finder, query);
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
  }

  Future<void> expectSearchResultsCount(int expectedCount) async {
    final finder = find.byKey(const ValueKey('searchResultItem'));
    final results = tester.widgetList(finder);
    expect(results.length, expectedCount);
  }

  Future<void> tapBottomNavHome() async => _tapAndPump(find.byIcon(Icons.home));

  Future<void> tapBottomNavFavorite() async =>
      _tapAndPump(find.byIcon(Icons.favorite));

  Future<void> tapBottomNavSettings() async =>
      _tapAndPump(find.byIcon(Icons.settings));

  Future<void> tapDarkModeSwitch() async =>
      _tapAndPump(find.byKey(darkModeSwitchKey));

  Future<void> tapNotificationSwitch() async =>
      _tapAndPump(find.byKey(notificationSwitchKey));

  Future<void> _tapAndPump(Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }
}
