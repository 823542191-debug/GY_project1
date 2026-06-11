import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  static const int _lateNightScheduledReminderId = 4101;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'gy_care_channel',
    '恋爱关怀提醒',
    description: '喝水、生理期、天气和睡眠提醒',
    importance: Importance.high,
  );

  Future<void> initialize({bool requestPermission = true}) async {
    if (_initialized) {
      return;
    }
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
    const androidSettings =
        AndroidInitializationSettings('@drawable/notification_icon');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
    if (requestPermission) {
      await requestPermissions();
    }
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'gy_care_channel',
          '恋爱关怀提醒',
          channelDescription: '喝水、生理期、天气和睡眠提醒',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/notification_icon',
        ),
      ),
    );
  }

  Future<void> showWaterReminder() {
    return show(
      id: 1008,
      title: '喝水提醒',
      body: '宝宝该喝水啦❤️',
    );
  }

  Future<void> scheduleDailyWaterReminders(List<String> times) async {
    await cancelWaterReminders();
    final scheduleMode = await _bestScheduleMode();
    for (var i = 0; i < times.length; i++) {
      final parts = times[i].split(':');
      await _plugin.zonedSchedule(
        id: 1000 + i,
        title: '喝水提醒',
        body: '宝宝该喝水啦❤️',
        scheduledDate: _nextInstanceOfTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
        ),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'gy_care_channel',
            '恋爱关怀提醒',
            channelDescription: '喝水、生理期、天气和睡眠提醒',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@drawable/notification_icon',
          ),
        ),
        androidScheduleMode: scheduleMode,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> cancelWaterReminders() async {
    for (var i = 0; i < 7; i++) {
      await _plugin.cancel(id: 1000 + i);
    }
  }

  Future<void> schedulePeriodReminders(DateTime nextPeriodStart) async {
    await cancelPeriodReminders();
    await _scheduleDateNotification(
      id: 2001,
      title: '生理期提醒',
      body: '生理期快到了，记得准备卫生用品❤️',
      date: nextPeriodStart.subtract(const Duration(days: 3)),
      hour: 9,
      minute: 0,
    );
    await _scheduleDateNotification(
      id: 2002,
      title: '生理期提醒',
      body: '今天可能会不舒服，记得多休息❤️',
      date: nextPeriodStart,
      hour: 9,
      minute: 0,
    );
  }

  Future<void> cancelPeriodReminders() async {
    await _plugin.cancel(id: 2001);
    await _plugin.cancel(id: 2002);
  }

  Future<void> showPeriodComing() {
    return show(
      id: 2001,
      title: '生理期提醒',
      body: '生理期快到了，记得准备卫生用品❤️',
    );
  }

  Future<void> showPeriodToday() {
    return show(
      id: 2002,
      title: '生理期提醒',
      body: '今天可能会不舒服，记得多休息❤️',
    );
  }

  Future<void> showRainReminder() {
    return show(
      id: 3001,
      title: '天气提醒',
      body: '明天可能下雨，记得带伞☔',
    );
  }

  Future<void> showColdReminder() {
    return show(
      id: 3002,
      title: '降温提醒',
      body: '明天气温下降较大，记得添衣❤️',
    );
  }

  Future<void> showLateNightReminder() {
    return show(
      id: 4001,
      title: '早点休息',
      body: '已经很晚啦，早点休息哦❤️',
    );
  }

  Future<void> scheduleLateNightReminder({
    required int hour,
    required int minute,
  }) async {
    await cancelLateNightReminder();
    final scheduleMode = await _bestScheduleMode();
    await _plugin.zonedSchedule(
      id: _lateNightScheduledReminderId,
      title: '早点休息',
      body: '已经很晚啦，早点休息哦❤️',
      scheduledDate: _nextInstanceOfTime(hour, minute),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'gy_care_channel',
          '恋爱关怀提醒',
          channelDescription: '喝水、生理期、天气和睡眠提醒',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/notification_icon',
        ),
      ),
      androidScheduleMode: scheduleMode,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelLateNightReminder() {
    return _plugin.cancel(id: _lateNightScheduledReminderId);
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> _scheduleDateNotification({
    required int id,
    required String title,
    required String body,
    required DateTime date,
    required int hour,
    required int minute,
  }) async {
    final scheduled = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) {
      return;
    }
    final scheduleMode = await _bestScheduleMode();
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'gy_care_channel',
          '恋爱关怀提醒',
          channelDescription: '喝水、生理期、天气和睡眠提醒',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/notification_icon',
        ),
      ),
      androidScheduleMode: scheduleMode,
    );
  }

  Future<AndroidScheduleMode> _bestScheduleMode() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final canScheduleExact = await android?.canScheduleExactNotifications();
    if (canScheduleExact ?? true) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }
}
