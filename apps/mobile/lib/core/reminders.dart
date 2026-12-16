import 'i18n.dart';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class Reminder {
  const Reminder(this.id, this.when, this.title, this.body);

  /// [when] is a wall-clock time in India (the cities in the data are all IST).
  final int id;
  final DateTime when;
  final String title, body;
}

abstract class ReminderScheduler {
  /// Current wall-clock time in India.
  DateTime nowIst();

  /// Asks the user for notification permission. False when refused.
  Future<bool> requestPermission();

  /// Replaces every scheduled reminder with [reminders].
  Future<void> replaceAll(List<Reminder> reminders);
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => throw UnimplementedError(),
);

class LocalNotificationsScheduler implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  tz.Location get _india => tz.getLocation('Asia/Kolkata');

  @override
  DateTime nowIst() {
    tzdata.initializeTimeZones();
    final n = tz.TZDateTime.now(_india);
    return DateTime(n.year, n.month, n.day, n.hour, n.minute);
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _init();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    try {
      await _init();
      await _plugin.cancelAll();
      for (final r in reminders) {
        await _plugin.zonedSchedule(
          id: r.id,
          scheduledDate: tz.TZDateTime(
            _india,
            r.when.year,
            r.when.month,
            r.when.day,
            r.when.hour,
            r.when.minute,
          ),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'kalashtami',
              tr('కాలాష్టమి గుర్తుచేత'),
              channelDescription: tr('కాలాష్టమికి ముందు రోజు గుర్తు చేస్తుంది'),
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: r.title,
          body: r.body,
        );
      }
    } on PlatformException {
      // Reminders are a convenience; the dates themselves still show.
    }
  }
}
