import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/provider/home/restaurant_list_provider.dart';
import 'package:restogo/static/my_workmanager.dart';
import 'package:restogo/static/restaurant_list_result_state.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, _) async {
    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('app_icon'),
    );
    await flutterLocalNotificationsPlugin.initialize(settings);
    if (task == MyWorkmanager.periodic.taskName) {
      try {
        final apiService = ApiServices();
        final restaurantListProvider = RestaurantListProvider(apiService);
        await restaurantListProvider.fetchRestaurantList();

        if (restaurantListProvider.resultState is RestaurantListLoadedState) {
          final state =
              restaurantListProvider.resultState as RestaurantListLoadedState;
          final restaurants = state.data;

          if (restaurants.isNotEmpty) {
            final randomRestaurant =
                restaurants[Random().nextInt(restaurants.length)];

            await flutterLocalNotificationsPlugin.show(
              0,
              'Restogo Reminder 🍽️',
              'Its time to lunch! Try ${randomRestaurant.name} at ${randomRestaurant.city}',
              const NotificationDetails(
                android: AndroidNotificationDetails(
                  'daily_channel',
                  'Daily Reminder',
                  importance: Importance.max,
                  priority: Priority.high,
                  enableVibration: true,
                  playSound: true,
                ),
              ),
            );
          }
        }
      } catch (e) {
        debugPrint('Error in background task: $e');
      }
    }
    return Future.value(true);
  });
}

class WorkmanagerService {
  final Workmanager _workmanager;

  WorkmanagerService([Workmanager? workmanager])
    : _workmanager = workmanager ??= Workmanager();

  Future<void> init() async {
    await _workmanager.initialize(callbackDispatcher);
  }

  Future<void> scheduleDailyNotification() async {
    final nextElevenAM = _nextInstanceOfElevenAM();
    final now = tz.TZDateTime.now(tz.local);
    final initialDelay = nextElevenAM.difference(now);

    await _workmanager.registerPeriodicTask(
      MyWorkmanager.periodic.uniqueName,
      MyWorkmanager.periodic.taskName,
      frequency: const Duration(days: 1),
      initialDelay: initialDelay,
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: false,
        requiresCharging: false,
      ),
    );
  }

  Future<void> cancelAllTasks() async {
    await _workmanager.cancelAll();
  }

  tz.TZDateTime _nextInstanceOfElevenAM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      11,
      00,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
