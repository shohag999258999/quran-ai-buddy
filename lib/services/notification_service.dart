import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'prayer_api.dart';
import 'storage_service.dart';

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
  ///
  /// [day] is the raw API day: the user's manual time adjustments and
  /// per-prayer alarm offsets (both from settings) are applied here,
  /// so the adhan rings at the time the user actually set.
  /// [place] replaces the old CityInfo parameter (city/district/GPS).
  ///
  /// শুধু নামাজের নোটিফিকেশন (ID 1..20) মোছা হয় — দৈনিক কুইজ/দোয়ার
  /// নোটিফিকেশন (ID 9000+) মোছা হয় না (ধাপ ২ ব্যাচ ২)।
  Future<void> schedulePrayerDay(
    PrayerDay day,
    PrayerPlace place,
    Map<String, bool> adhanOn,
    Map<String, bool> reminderOn, {
    Map<String, int>? alarmOffsets,
  }) async {
    if (!_ready) return;
    setLocalTimeZone(place.timeZone);
    for (var id = 1; id <= 20; id++) {
      await _plugin.cancel(id: id);
    }
    final adjustments = StorageService.allTimeAdjustments();
    final offsets = alarmOffsets ?? StorageService.allAlarmOffsets();
    var id = 0;
    for (final entry in day.times.entries) {
      final key = entry.key;
      final time = entry.value
          .add(Duration(minutes: adjustments[key] ?? 0))
          .add(Duration(minutes: offsets[key] ?? 0));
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

  // --- দৈনিক কুইজ ও দোয়ার নোটিফিকেশন (ধাপ ২ ব্যাচ ২) -------------------
  // ID 9000 = কুইজ, 9001 = দোয়া। প্রতিদিন নির্ধারিত সময়ে বাজে
  // (matchDateTimeComponents: time)। নামাজের নোটিফিকেশন থেকে আলাদা
  // ID ব্যবহার করা হয়, যাতে একটা আরেকটাকে মুছে না ফেলে।
  static const int _kQuizNotifId = 9000;
  static const int _kDuaNotifId = 9001;

  /// সেটিংস অনুযায়ী দৈনিক নোটিফিকেশন চালু/বন্ধ ও সময় ঠিক করা।
  /// অ্যাপ চালুর সময় (main.dart) ও সেটিংস বদলালে ডাকা হয়।
  Future<void> scheduleDailyNotifications() async {
    if (!_ready) return;
    setLocalTimeZone('Asia/Dhaka');
    if (StorageService.quizNotifOn()) {
      await _scheduleDaily(
        _kQuizNotifId,
        StorageService.quizNotifTime(),
        'আজকের কুইজ — খেলবেন?',
        'কুরআনের কুইজ খেলে নিজেকে যাচাই করুন — অ্যাপ খুলুন।',
      );
    } else {
      await _plugin.cancel(id: _kQuizNotifId);
    }
    if (StorageService.duaNotifOn()) {
      await _scheduleDaily(
        _kDuaNotifId,
        StorageService.duaNotifTime(),
        'আজকের দোয়া',
        'আজকের দোয়াটি পড়ুন — অ্যাপ খুলে দেখুন।',
      );
    } else {
      await _plugin.cancel(id: _kDuaNotifId);
    }
  }

  /// প্রতিদিন [hhmm] ("HH:MM") সময়ে বাজে — আজকের সময় পেরিয়ে গেলে
  /// আগামীকাল থেকে শুরু হয়।
  Future<void> _scheduleDaily(
    int id,
    String hhmm,
    String title,
    String body,
  ) async {
    final parts = hhmm.split(':');
    final hour = int.tryParse(parts[0]) ?? 8;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final now = DateTime.now();
    var when = DateTime(now.year, now.month, now.day, hour, minute);
    if (when.isBefore(now)) {
      when = when.add(const Duration(days: 1));
    }
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminders',
        'দৈনিক রিমাইন্ডার',
        channelDescription: 'দৈনিক কুইজ ও দোয়ার নোটিফিকেশন',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(presentSound: true),
    );
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
