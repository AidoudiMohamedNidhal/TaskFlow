import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class Reminders {
  static final plugin = FlutterLocalNotificationsPlugin();
  static bool available = false;
  static Future<void> initialize() async {
    tzdata.initializeTimeZones();
    try {
      await plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      available = true;
    } catch (_) {
      available = false;
    }
  }

  static int idFor(String id) =>
      id.codeUnits.fold(0, (a, b) => ((a * 31) + b) & 0x7fffffff);
  static Future<bool> schedule(String id, String title, DateTime when) async {
    if (!available) return false;
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission();
    if (granted == false) return false;
    await plugin.zonedSchedule(
      idFor(id),
      'TaskFlow • Rappel',
      title,
      tz.TZDateTime.from(when.toUtc(), tz.UTC),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminders',
          'Rappels de tâches',
          channelDescription: 'Échéances des tâches',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  }

  static Future<void> cancel(String id) async {
    if (available) await plugin.cancel(idFor(id));
  }

  static Future<void> cancelAll() async {
    if (available) await plugin.cancelAll();
  }
}
