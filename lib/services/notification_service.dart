import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/cities.dart';
import 'prayer_api.dart';

/// Local notifications for adhan + 10-minute prayer reminders.
///
/// Honest limits (Android rules, not app bugs):
/// - Exact-time delivery needs the "Alarms & reminders" permission;
///   the app asks for it at first start. If the user refuses, Android
///   may deliver the notification a few minutes late.
/// - The notification sound is the adhan MP3 only when
///   android/app/src/main/res/raw/adhan.mp3 exists (see BUILD-GUIDE-BN.md).
///   Without that file the notification still appears, with the default sound.
/// - Notifications are re-scheduled every time the prayer screen loads,
///   so they always follow the current city and toggles.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const Map<String, String> prayerNamesBn = {
    'Fajr': 'ফজর',
    'Dhuhr': 'যোহর',
    'Asr': 'আসর',
    'Maghrib': 'মাগরিব',
    'Isha': 'এশা',
  };

  Future<void> init() async {
    tzdata.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
    );
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();
    _ready = true;
  }

  /// Set the timezone used for scheduling, from the selected city.
  void setLocalTimeZone(String ianaName) {
    try {
      tz.setLocalLocation(tz.getLocation(ianaName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));
    }
  }

  /// Cancel everything and re-schedule for [day] using the current toggles.
  Future<void> schedulePrayerDay(
    PrayerDay day,
    CityInfo city,
    Map<String, bool> adhanOn,
    Map<String, bool> reminderOn,
  ) async {
    if (!_ready) return;
    setLocalTimeZone(city.timeZone);
    await _plugin.cancelAll();
    var id = 0;
    for (final entry in day.times.entries) {
      final key = entry.key;
      final time = entry.value;
      final nameBn = prayerNamesBn[key] ?? key;
      if (adhanOn[key] == true) {
        id++;
        await _schedule(
          id,
          time,
          'নামাজের সময় হয়েছে',
          '$nameBn নামাজের সময় হয়েছে।',
          adhanSound: true,
        );
      }
      if (reminderOn[key] == true) {
        final remindAt = time.subtract(const Duration(minutes: 10));
        if (remindAt.isAfter(DateTime.now())) {
          id++;
          await _schedule(
            id,
            remindAt,
            'নামাজের রিমাইন্ডার',
            '$nameBn নামাজের আর ১০ মিনিট বাকি।',
            adhanSound: false,
          );
        }
      }
    }
  }

  Future<void> _schedule(
    int id,
    DateTime when,
    String title,
    String body, {
    required bool adhanSound,
  }) async {
    if (when.isBefore(DateTime.now())) return;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_times',
        'নামাজের সময়',
        channelDescription: 'নামাজের সময় ও আযানের নোটিফিকেশন',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        // Custom adhan sound; falls back to the default sound if the
        // res/raw/adhan.mp3 file was not bundled (see BUILD-GUIDE-BN.md).
        sound: adhanSound
            ? const RawResourceAndroidNotificationSound('adhan')
            : null,
      ),
      iOS: DarwinNotificationDetails(
        presentSound: true,
        sound: adhanSound ? 'adhan.mp3' : null,
      ),
    );
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}
