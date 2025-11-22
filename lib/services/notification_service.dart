import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  late FlutterLocalNotificationsPlugin _notificationsPlugin;

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  Future<void> initialize() async {
    _notificationsPlugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(initSettings);
  }

  Future<void> showDailyBillingReminder({
    required String vendorName,
    required double amount,
    required double liters,
  }) async {
    await _notificationsPlugin.show(
      1,
      'Daily Billing Reminder',
      '$vendorName: $liters L @ $amount',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'billing_channel',
          'Billing Reminders',
          channelDescription: 'Reminders for daily billing entries',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  Future<void> scheduleDailyBillingReminder({
    required String vendorName,
    required double amount,
    required double liters,
    required Time time,
  }) async {
    await _notificationsPlugin.zonedSchedule(
      2,
      'Daily Billing Reminder',
      '$vendorName: $liters L @ $amount',
      _scheduleDaily(time),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'billing_channel',
          'Billing Reminders',
          channelDescription: 'Reminders for daily billing entries',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidAllowWhileIdle: true,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> showMissedEntryReminder({
    required String vendorName,
  }) async {
    await _notificationsPlugin.show(
      3,
      'Missed Entry Reminder',
      'No entry recorded for $vendorName today',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'missed_entry_channel',
          'Missed Entries',
          channelDescription: 'Reminders for missed entry recordings',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  Future<void> showSyncNotification({
    required String title,
    required String message,
  }) async {
    await _notificationsPlugin.show(
      4,
      title,
      message,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'sync_channel',
          'Sync Notifications',
          channelDescription: 'Notifications for sync operations',
          importance: Importance.low,
          priority: Priority.low,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: false,
        ),
      ),
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  tz.TZDateTime _scheduleDaily(Time time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}

class Time {
  final int hour;
  final int minute;

  Time(this.hour, this.minute);
}
