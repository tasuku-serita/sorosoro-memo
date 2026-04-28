import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/consumable.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(
          android: androidSettings, iOS: iosSettings),
    );

    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              'sorosoro_channel',
              '交換リマインダー',
              description: '消耗品の交換時期をお知らせします',
              importance: Importance.high,
            ),
          );
    }
  }

  Future<bool> requestPermission() async {
    bool granted = false;
    if (Platform.isIOS) {
      final result = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      granted = result ?? false;
    } else if (Platform.isAndroid) {
      final result = await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      granted = result ?? false;
    }
    return granted;
  }

  Future<void> scheduleForConsumable(Consumable item) async {
    await cancelForConsumable(item.id);

    final prefs = await SharedPreferences.getInstance();
    final hour = prefs.getInt('notification_hour') ?? 7;
    final minute = prefs.getInt('notification_minute') ?? 0;
    final notify3Days = prefs.getBool('notify_3_days_before') ?? true;
    final notify1Day = prefs.getBool('notify_1_day_before') ?? true;
    final notifyOnDay = prefs.getBool('notify_on_day') ?? true;

    final nextDate = item.nextReplacementDate;
    final baseId = item.id.hashCode.abs() % 100000;

    if (notify3Days) {
      await _scheduleOne(
        id: baseId,
        title: '${item.name}の交換まであと3日です',
        body: '${item.name}の準備をしておきましょう',
        date: nextDate.subtract(const Duration(days: 3)),
        hour: hour,
        minute: minute,
      );
    }
    if (notify1Day) {
      await _scheduleOne(
        id: baseId + 1,
        title: '${item.name}の交換まであと1日です',
        body: '明日交換する予定です',
        date: nextDate.subtract(const Duration(days: 1)),
        hour: hour,
        minute: minute,
      );
    }
    if (notifyOnDay) {
      await _scheduleOne(
        id: baseId + 2,
        title: '${item.name}の交換時期です',
        body: '今日が交換日です',
        date: nextDate,
        hour: hour,
        minute: minute,
      );
    }
  }

  Future<void> _scheduleOne({
    required int id,
    required String title,
    required String body,
    required DateTime date,
    required int hour,
    required int minute,
  }) async {
    final target = DateTime(date.year, date.month, date.day, hour, minute);
    if (target.isBefore(DateTime.now())) return;

    final tzTarget = tz.TZDateTime.from(target, tz.local);

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzTarget,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'sorosoro_channel',
            '交換リマインダー',
            channelDescription: '消耗品の交換時期をお知らせします',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  Future<void> cancelForConsumable(String consumableId) async {
    final baseId = consumableId.hashCode.abs() % 100000;
    await _plugin.cancel(baseId);
    await _plugin.cancel(baseId + 1);
    await _plugin.cancel(baseId + 2);
  }

  Future<void> rescheduleAll(List<Consumable> items) async {
    await _plugin.cancelAll();
    final sorted = [...items]
      ..sort((a, b) =>
          a.nextReplacementDate.compareTo(b.nextReplacementDate));
    for (final item in sorted.take(21)) {
      await scheduleForConsumable(item);
    }
  }
}
