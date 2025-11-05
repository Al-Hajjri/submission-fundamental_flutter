import 'package:flutter/widgets.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/service/local_notification_service.dart';
import 'package:restogo/service/workmanager_service.dart';
import 'package:restogo/static/notification_state.dart';

class NotificationStateProvider extends ChangeNotifier {
  final LocalNotificationService flutterNotificationService;
  final WorkmanagerService workmanagerService;
  final ApiServices apiService;

  NotificationStateProvider(
    this.flutterNotificationService,
    this.workmanagerService,
    this.apiService,
  );

  NotificationState _notificationState = NotificationState.disable;
  NotificationState get notificationState => _notificationState;

  set notificationState(NotificationState value) {
    _notificationState = value;
    notifyListeners();
  }

  bool? _permission = false;
  bool? get permission => _permission;

  Future<void> requestPermissions() async {
    _permission = await flutterNotificationService.requestPermissions();
    notifyListeners();
  }

  Future<void> scheduleDailyElevenAMNotification() async {
    await workmanagerService.scheduleDailyNotification();
  }

  Future<void> cancelAllNotifications() async {
    await workmanagerService.cancelAllTasks();
  }
}
