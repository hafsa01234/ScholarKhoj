import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/scholarship_item.dart';

/// Deadline reminders. Works on the Android app; does nothing in Chrome.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'deadlines',
      'Scholarship deadlines',
      channelDescription: 'Reminders before saved scholarships close',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    if (kIsWeb || _ready) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(const InitializationSettings(android: android));
      // Android 13+ shows a permission popup the first time.
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// Shows a notification right now. Returns false if notifications are unavailable.
  Future<bool> showTest() async {
    if (kIsWeb) return false;
    await init();
    if (!_ready) return false;
    try {
      await _plugin.show(
        0,
        'ScholarKhoj reminders are on',
        'You will be reminded before your saved scholarships close.',
        _details,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Replaces all scheduled reminders with ones for these saved scholarships.
  Future<void> syncReminders(List<ScholarshipItem> saved) async {
    if (kIsWeb) return;
    await init();
    if (!_ready) return;
    try {
      final pending = await _plugin.pendingNotificationRequests();
      for (final p in pending) {
        await _plugin.cancel(p.id);
      }

      final now = DateTime.now();
      var id = 1000;
      for (final s in saved) {
        final d = s.deadline;
        if (d == null) continue;
        for (final days in const [3, 1, 0]) {
          final when = DateTime(d.year, d.month, d.day - days, days == 0 ? 8 : 9);
          if (!when.isAfter(now)) continue;

          final title = days == 0
              ? 'Deadline today'
              : 'Deadline in $days ${days == 1 ? 'day' : 'days'}';
          await _plugin.zonedSchedule(
            id++,
            title,
            '${s.title} closes on ${s.deadlineLong}.',
            tz.TZDateTime.from(when, tz.UTC), // same moment in time, any zone
            _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (_) {
      // Reminders are a bonus; never crash the app because of them.
    }
  }
}