import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // tracks notification id to avoid overwriting previous alerts
  static int _notificationId = 0;

  // sets up the notifications plugin
  Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: initSettings);
  }

  // asks the user for notification permission on android 13+
  Future<void> requestPermission() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation
            <AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
  }

  // fires an immediate notification for a new matching food item
  Future<void> showNewItem(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'new_item_channel',
      'New Items',
      channelDescription: 'alerts for new items matching your dietary tags',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(
      id: _notificationId++,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }
}