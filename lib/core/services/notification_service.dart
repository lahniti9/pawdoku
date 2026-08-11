import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Daily streak reminder around 19:00 local time.
abstract final class NotificationService {
  static const _channelId = 'pawdoku_streak';
  static const _notificationId = 1900;

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      _configureLocalTimezone();

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
      );
      _initialized = true;
    } catch (e, st) {
      debugPrint('NotificationService.init failed: $e\n$st');
    }
  }

  /// Approx local zone from device offset (Etc/GMT signs are inverted).
  static void _configureLocalTimezone() {
    final hours = DateTime.now().timeZoneOffset.inHours;
    final name = hours == 0
        ? 'UTC'
        : 'Etc/GMT${hours > 0 ? '-' : '+'}${hours.abs()}';
    try {
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      // Keep package default if the Etc/GMT name is unavailable.
    }
  }

  static Future<bool> requestPermission() async {
    await init();
    try {
      if (Platform.isIOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        return await ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      if (Platform.isAndroid) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await android?.requestNotificationsPermission() ?? true;
      }
      return true;
    } catch (e, st) {
      debugPrint('NotificationService.requestPermission failed: $e\n$st');
      return false;
    }
  }

  static Future<void> scheduleDailyStreakReminder({
    required String title,
    required String body,
    String channelName = 'Streak reminders',
  }) async {
    await init();
    try {
      final granted = await requestPermission();
      if (!granted) return;

      await cancelDailyStreakReminder();

      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        19,
      );
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      await _plugin.zonedSchedule(
        _notificationId,
        title,
        body,
        scheduled,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            channelName,
            channelDescription: channelName,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e, st) {
      debugPrint('NotificationService.scheduleDailyStreakReminder failed: $e\n$st');
    }
  }

  static Future<void> cancelDailyStreakReminder() async {
    await init();
    try {
      await _plugin.cancel(_notificationId);
    } catch (e, st) {
      debugPrint('NotificationService.cancelDailyStreakReminder failed: $e\n$st');
    }
  }
}
