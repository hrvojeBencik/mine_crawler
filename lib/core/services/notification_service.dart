import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../constants/app_constants.dart';

/// Local push notification service for daily challenge reminders.
///
/// Stores preferences in Hive (settings box):
///   - `notification_enabled` : bool
///   - `notification_hour`    : int (0-23)
///   - `notification_minute`  : int (0-59)
///   - `notification_prompt_shown` : bool
@lazySingleton
class NotificationService {
  static const _notificationId = 1001;
  static const _channelId = 'daily_reminder';
  static const _channelName = 'Daily Challenge Reminder';
  static const _channelDesc =
      'Reminds you to play your daily challenge and keep your streak alive';

  // Hive keys
  static const _keyEnabled = 'notification_enabled';
  static const _keyHour = 'notification_hour';
  static const _keyMinute = 'notification_minute';
  static const _keyPromptShown = 'notification_prompt_shown';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  // ─── Initialisation ──────────────────────────────────────────

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);

    // Re-schedule if enabled (handles app restart / reboot)
    if (isEnabled) {
      await scheduleDailyReminder(hour: reminderHour, minute: reminderMinute);
    }
  }

  // ─── Permission ──────────────────────────────────────────────

  Future<bool> requestPermission() async {
    if (Platform.isIOS) {
      final result = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return result ?? false;
    }

    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? false;
    }

    return false;
  }

  // ─── Scheduling ──────────────────────────────────────────────

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    int? streak,
  }) async {
    await _plugin.cancel(_notificationId);

    final effectiveStreak = streak ?? _lastKnownStreak;

    final String body;
    if (effectiveStreak >= 7) {
      body = '$effectiveStreak days strong — don\'t break it now! Play today\'s challenge.';
    } else if (effectiveStreak >= 3) {
      body = 'Don\'t lose your $effectiveStreak-day streak! Today\'s challenge is waiting.';
    } else if (effectiveStreak > 0) {
      body = 'Your daily challenge is waiting! Keep your $effectiveStreak-day streak alive!';
    } else {
      body = 'Your daily challenge is waiting! Start a new streak today!';
    }

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF4CAF50),
      styleInformation: BigTextStyleInformation(body),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _notificationId,
      'Mine Crawler Daily Challenge',
      body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    debugPrint(
      'Notification scheduled: ${scheduled.toIso8601String()} '
      '(streak: $effectiveStreak)',
    );
  }

  /// Fire a test notification after [delay] for development purposes.
  ///
  /// Uses [Future.delayed] + [show] instead of [zonedSchedule] because
  /// inexact alarms on Android can silently defer short-delay notifications.
  Future<void> scheduleTestNotification({
    Duration delay = const Duration(seconds: 10),
  }) async {
    final effectiveStreak = _lastKnownStreak;

    final body = effectiveStreak > 0
        ? 'Your daily challenge is waiting! Keep your $effectiveStreak-day streak alive!'
        : 'Your daily challenge is waiting! Start a new streak today!';

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF4CAF50),
      styleInformation: BigTextStyleInformation(body),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    debugPrint('Test notification will fire in ${delay.inSeconds}s');

    Future.delayed(delay, () {
      _plugin.show(
        9999,
        'Mine Crawler Daily Challenge',
        body,
        details,
      );
      debugPrint('Test notification fired');
    });
  }

  Future<void> cancelDailyReminder() async {
    await _plugin.cancel(_notificationId);
    debugPrint('Daily reminder cancelled');
  }

  // ─── Streak Update ───────────────────────────────────────────

  /// Call after daily challenge completion to update the notification body
  /// with the latest streak count.
  Future<void> updateStreakText(int streak) async {
    _box.put('notification_last_streak', streak);
    if (isEnabled) {
      await scheduleDailyReminder(
        hour: reminderHour,
        minute: reminderMinute,
        streak: streak,
      );
    }
  }

  int get _lastKnownStreak =>
      _box.get('notification_last_streak', defaultValue: 0) as int;

  // ─── Settings ────────────────────────────────────────────────

  bool get isEnabled =>
      _box.get(_keyEnabled, defaultValue: false) as bool;

  Future<void> setEnabled(bool value) async {
    await _box.put(_keyEnabled, value);
    if (value) {
      await scheduleDailyReminder(hour: reminderHour, minute: reminderMinute);
    } else {
      await cancelDailyReminder();
    }
  }

  int get reminderHour => _box.get(_keyHour, defaultValue: 9) as int;

  int get reminderMinute => _box.get(_keyMinute, defaultValue: 0) as int;

  Future<void> setReminderTime(int hour, int minute) async {
    await _box.put(_keyHour, hour);
    await _box.put(_keyMinute, minute);
    if (isEnabled) {
      await scheduleDailyReminder(hour: hour, minute: minute);
    }
  }

  // ─── One-time Prompt ─────────────────────────────────────────

  bool get hasShownPrompt =>
      _box.get(_keyPromptShown, defaultValue: false) as bool;

  Future<void> markPromptShown() async {
    await _box.put(_keyPromptShown, true);
  }
}
