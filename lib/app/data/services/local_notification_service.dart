import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService {
  LocalNotificationService._();
  static final LocalNotificationService instance = LocalNotificationService._();

  static const int _expiryReminderId = 2001;
  static const String _channelId = 'gojatra_subscription_alerts';
  static const String _channelName = 'Captain Pass Alerts';
  static const String _channelDesc =
      'Reminders before your Captain subscription pass expires.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(settings: initSettings);

      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();

      _initialized = true;
    } catch (e) {
      debugPrint('LocalNotificationService init skipped: $e');
    }
  }

  NotificationDetails get _notificationDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

  /// Schedules a local status-bar notification 2 hours before [expiresAtRaw]
  /// (`YYYY-MM-DD HH:MM:SS`). Cancels any existing reminder if invalid or past.
  Future<void> scheduleSubscriptionExpiryReminder(String expiresAtRaw) async {
    if (!_initialized) return;
    final trimmed = expiresAtRaw.trim();
    if (trimmed.isEmpty) {
      await cancelSubscriptionExpiryReminder();
      return;
    }

    final expiresAt = DateTime.tryParse(trimmed.replaceFirst(' ', 'T'));
    if (expiresAt == null || !expiresAt.isAfter(DateTime.now())) {
      await cancelSubscriptionExpiryReminder();
      return;
    }

    await cancelSubscriptionExpiryReminder();

    final remindAt = expiresAt.subtract(const Duration(hours: 2));
    final now = DateTime.now();

    if (!remindAt.isAfter(now)) {
      // Already within the final 2 hours — notify immediately once.
      await showExpiryReminderNow(
        title: 'Captain Pass Expiring Soon',
        body:
            'Less than 2 hours left on your Captain Pass! Renew now to queue your next pass.',
      );
      return;
    }

    try {
      final scheduled = tz.TZDateTime.from(remindAt, tz.local);
      await _plugin.zonedSchedule(
        id: _expiryReminderId,
        title: 'Captain Pass Expiring in 2 Hours',
        body:
            'Your Captain Pass expires soon. Renew now to queue your next pass without losing time.',
        scheduledDate: scheduled,
        notificationDetails: _notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Failed to schedule expiry notification: $e');
    }
  }

  Future<void> showExpiryReminderNow({
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: _expiryReminderId,
        title: title,
        body: body,
        notificationDetails: _notificationDetails,
      );
    } catch (e) {
      debugPrint('Failed to show local notification: $e');
    }
  }

  Future<void> cancelSubscriptionExpiryReminder() async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _expiryReminderId);
    } catch (_) {}
  }
}
