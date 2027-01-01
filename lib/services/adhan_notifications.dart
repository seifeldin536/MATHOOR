import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'app_state.dart';
import 'prayer_service.dart';

class AdhanNotifications {
  AdhanNotifications._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static Future<void>? _ready;
  static Future<void> _queue = Future.value();
  static AppLifecycleListener? _lifecycle;

  static AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  static Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  /// يعيد الجدولة عند تغيير المدينة أو طريقة الحساب وعند الرجوع للتطبيق.
  static void attach(AppState state) {
    String key() =>
        '${state.adhanEnabled}|${state.adhanSound}|${state.selectedCity.id}|${state.calcMethod.name}';
    var last = key();
    state.addListener(() {
      if (key() == last) return;
      last = key();
      _reschedule(state);
    });
    _lifecycle = AppLifecycleListener(onResume: () => _reschedule(state));
    _reschedule(state);
  }

  static Future<bool> requestPermissions() async {
    await _init();
    final android = _android;
    if (android != null) {
      final granted = await android.requestNotificationsPermission() ?? false;
      if (granted && await android.canScheduleExactNotifications() == false) {
        await android.requestExactAlarmsPermission();
      }
      return granted;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  static void _reschedule(AppState state) {
    _queue = _queue
        .then((_) => _scheduleWeek(state))
        .catchError((Object e) => debugPrint('Adhan scheduling failed: $e'));
  }

  static Future<void> _scheduleWeek(AppState state) async {
    await _init();
    await _plugin.cancelAll();
    if (!state.adhanEnabled) return;

    final exact = await _android?.canScheduleExactNotifications() ?? true;
    // صوت القناة في أندرويد ثابت بعد إنشائها، فلكل وضع قناة
    final sound = state.adhanSound;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        sound ? 'adhan_sound_v1' : 'adhan_silent_v1',
        sound ? 'الأذان بالصوت' : 'الأذان بدون صوت',
        channelDescription: 'تنبيهات مواقيت الصلاة',
        importance: Importance.max,
        priority: Priority.high,
        playSound: sound,
        sound: sound
            ? const RawResourceAndroidNotificationSound('adhan')
            : null,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
      iOS: DarwinNotificationDetails(presentSound: sound),
    );

    final now = DateTime.now().toUtc();
    var id = 0;
    for (var i = -1; i < 7; i++) {
      final times = PrayerService.utcTimes(
        city: state.selectedCity,
        method: state.calcMethod,
        day: now.add(Duration(days: i)),
      );
      for (final prayer in times.entries) {
        id++;
        if (!prayer.value.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          id: id,
          title: 'حان الآن موعد أذان ${prayer.key}',
          body: state.selectedCity.name,
          scheduledDate: tz.TZDateTime.from(prayer.value, tz.UTC),
          notificationDetails: details,
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }
}
