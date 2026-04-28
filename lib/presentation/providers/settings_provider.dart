import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettings {
  final int hour;
  final int minute;
  final bool notify3DaysBefore;
  final bool notify1DayBefore;
  final bool notifyOnDay;

  const NotificationSettings({
    this.hour = 7,
    this.minute = 0,
    this.notify3DaysBefore = true,
    this.notify1DayBefore = true,
    this.notifyOnDay = true,
  });

  NotificationSettings copyWith({
    int? hour,
    int? minute,
    bool? notify3DaysBefore,
    bool? notify1DayBefore,
    bool? notifyOnDay,
  }) =>
      NotificationSettings(
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        notify3DaysBefore: notify3DaysBefore ?? this.notify3DaysBefore,
        notify1DayBefore: notify1DayBefore ?? this.notify1DayBefore,
        notifyOnDay: notifyOnDay ?? this.notifyOnDay,
      );
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, NotificationSettings>(
  (_) => SettingsNotifier(),
);

class SettingsNotifier extends StateNotifier<NotificationSettings> {
  SettingsNotifier() : super(const NotificationSettings()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = NotificationSettings(
      hour: prefs.getInt('notification_hour') ?? 7,
      minute: prefs.getInt('notification_minute') ?? 0,
      notify3DaysBefore: prefs.getBool('notify_3_days_before') ?? true,
      notify1DayBefore: prefs.getBool('notify_1_day_before') ?? true,
      notifyOnDay: prefs.getBool('notify_on_day') ?? true,
    );
  }

  Future<void> update(NotificationSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notification_hour', settings.hour);
    await prefs.setInt('notification_minute', settings.minute);
    await prefs.setBool('notify_3_days_before', settings.notify3DaysBefore);
    await prefs.setBool('notify_1_day_before', settings.notify1DayBefore);
    await prefs.setBool('notify_on_day', settings.notifyOnDay);
    state = settings;
  }
}
