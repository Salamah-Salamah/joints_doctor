// lib/services/notifications_service.dart
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:joints_doctor/core/models/notification_model.dart';
import 'package:joints_doctor/core/services/storage_service.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationsService {
  final notificationsPlugin = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  // INITIALIZE
  Future<void> initializeNotifications() async {
    if (_isInitialized) return; //! prevent re-initialization

    //* init timezone handling
    tz.initializeTimeZones();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(currentTimeZone));

    //* prepare android init settings
    const initSettingsAndroid =
        AndroidInitializationSettings('notification_icon');

    //* prepare IOS init settings
    const initSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    //* init settings

    const initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettingsIOS,
    );

    //* finally initialize the plugin!
    await notificationsPlugin.initialize(initSettings);

    // mark initialized so we don't re-run time zone setup repeatedly
    _isInitialized = true;
  }

  // NOTIFICATIONS DETAILS SETUP
  NotificationDetails notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_channel_id',
        'Daily_Notifications',
        channelDescription: 'Daily Notifications Channel',
        importance: Importance.max,
        priority: Priority.high,
        icon: 'notification_icon',
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  // SHOW NOTIFICATION
  Future<void> showNotification({
    int id = 0,
    String? title,
    String? body,
  }) async {
    return notificationsPlugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'your_channel_id',
          'your_channel_name',
          channelDescription: 'your_channel_description',
          importance: Importance.max,
          priority: Priority.high,
          icon: 'notification_icon',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> scheduleNotification({
    required BuildContext context,
    int? id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    List<bool>? weekdays,
  }) async {
    await initializeNotifications();

    //* get the current date/time in the device's local timezone
    final now = tz.TZDateTime.now(tz.local);

    //* create datetime for today at the specified hour and minute
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If the scheduled time is in the past, set it for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    // Generate a unique ID if not provided
    final notificationId = id ?? DateTime.now().millisecondsSinceEpoch % 100000;

    final selectedWeekdays = weekdays ?? List.filled(7, false);
    final hasSelectedDays = selectedWeekdays.contains(true);

    // If no specific days are selected, schedule for the calculated date (single)
    if (!hasSelectedDays) {
      await notificationsPlugin.zonedSchedule(
        notificationId,
        title,
        body,
        scheduledDate,
        notificationDetails(),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } else {
      // Schedule for specific days of the week
      for (int i = 0; i < selectedWeekdays.length; i++) {
        if (selectedWeekdays[i]) {
          final dayId = notificationId * 10 + i; // Create unique ID for each day
          await notificationsPlugin.zonedSchedule(
            dayId,
            title,
            body,
            _nextInstanceOfWeekday(i, hour, minute),
            notificationDetails(),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }
      }
    }

    // Save the notification to storage
    final notificationModel = NotificationModel(
      id: notificationId,
      title: title,
      body: body,
      hour: hour,
      minute: minute,
      scheduledDate: scheduledDate,
      weekdays: selectedWeekdays,
    );

    await StorageService.saveNotification(notificationModel);

    debugPrint('notification scheduled with id: $notificationId');
  }

  // Helper method to get the next instance of a specific weekday
  tz.TZDateTime _nextInstanceOfWeekday(int weekday, int hour, int minute) {
    // weekday: 0..6 where 0 = Sunday (your app), 1 = Monday ...
    tz.TZDateTime now = tz.TZDateTime.now(tz.local);

    // Convert our 0..6 (0=Sunday) to Dart weekday (1=Monday ... 7=Sunday)
    // -> if weekday == 0 => Sunday (7), otherwise weekday already equals Dart's value for Mon..Sat
    final int dartWeekday = (weekday == 0) ? DateTime.sunday : weekday;

    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // advance day by day until we hit the desired dartWeekday at a future-or-equal time
    while (scheduledDate.weekday != dartWeekday || scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  //cancel all notifications
  Future<void> cancelAllNotifications() async {
    await notificationsPlugin.cancelAll();
    await StorageService.clearAllNotifications();
  }

  // Cancel a specific notification (and its per-day derived IDs)
  Future<void> cancelNotification(int id) async {
    // cancel main id
    await notificationsPlugin.cancel(id);

    // cancel the derived per-day IDs used for weekly scheduling (if any)
    for (int i = 0; i < 7; i++) {
      final derivedId = id * 10 + i;
      await notificationsPlugin.cancel(derivedId);
    }

    // remove from storage (stored under base id)
    await StorageService.deleteNotification(id);
  }
}