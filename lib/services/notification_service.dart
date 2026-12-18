import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/laundry_bag.dart';
import '../models/laundry_status.dart';

/// Abstraction for local pickup reminder notifications.
abstract interface class PickupReminderService {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> scheduleForBag(
    LaundryBag bag, {
    required bool globalEnabled,
    DateTime? now,
  });
  Future<void> cancelForBag(int bagId);
  Future<void> cancelAll();
  Future<void> showTestNotification();
}

/// Safe no-op reminder service used in tests and unsupported platforms.
class NoopReminderService implements PickupReminderService {
  const NoopReminderService();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleForBag(
    LaundryBag bag, {
    required bool globalEnabled,
    DateTime? now,
  }) async {}

  @override
  Future<void> cancelForBag(int bagId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> showTestNotification() async {}
}

/// Android/iOS implementation powered by `flutter_local_notifications`.
class LocalNotificationService implements PickupReminderService {
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'laundrylog_reminders';
  static const String channelName = 'Pickup Reminders';
  static const String channelDescription =
      'Notifications reminding you when hostel laundry bags are due for pickup.';
  static const int testNotificationId = 999900;

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static int notificationIdForBag(int bagId) => 10000 + bagId;

  @override
  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(
          android: androidSettings,
          iOS: darwinSettings,
          macOS: darwinSettings,
        ),
      );
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: Importance.high,
        ),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('LaundryLog notification init skipped: $e');
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    try {
      await initialize();
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        final granted = await androidPlugin.requestNotificationsPermission();
        return granted ?? true;
      }
      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      if (iosPlugin != null) {
        final granted = await iosPlugin.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
      return false;
    }
  }

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      );

  @override
  Future<void> scheduleForBag(
    LaundryBag bag, {
    required bool globalEnabled,
    DateTime? now,
  }) async {
    final id = bag.id;
    if (id == null) return;
    if (!globalEnabled ||
        !bag.reminderEnabled ||
        bag.status == LaundryStatus.collected ||
        bag.reminderTime == null) {
      await cancelForBag(id);
      return;
    }

    final current = now ?? DateTime.now();
    if (!bag.reminderTime!.isAfter(current)) {
      await cancelForBag(id);
      return;
    }

    try {
      await initialize();
      if (!_initialized) return;
      final scheduled = tz.TZDateTime.from(bag.reminderTime!, tz.local);
      await _plugin.zonedSchedule(
        notificationIdForBag(id),
        'Laundry pickup reminder: ${bag.title}',
        '${bag.bagCode} (${bag.totalItemCount} items) is expected back today.',
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Failed to schedule reminder for bag #$id: $e');
    }
  }

  @override
  Future<void> cancelForBag(int bagId) async {
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.cancel(notificationIdForBag(bagId));
    } catch (e) {
      debugPrint('Failed to cancel reminder for bag #$bagId: $e');
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('Failed to cancel all reminders: $e');
    }
  }

  @override
  Future<void> showTestNotification() async {
    if (kIsWeb) return;
    try {
      await initialize();
      if (!_initialized) return;
      await _plugin.show(
        testNotificationId,
        'LaundryLog reminders active',
        'You will get a gentle alert when a laundry bag is due for pickup.',
        _details,
      );
    } catch (e) {
      debugPrint('Failed to show test notification: $e');
    }
  }
}
