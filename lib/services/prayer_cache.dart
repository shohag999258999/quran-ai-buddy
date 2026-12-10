import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'prayer_api.dart';

/// মাসের নামাজের সময়সূচির ক্যাশ (ফোনের স্টোরেজে)।
///
/// ইন্টারনেট না থাকলে শেষ আনা মাসের সময়সূচি এই ক্যাশ থেকে দেখানো
/// হয়; স্ক্রিনে তখন "অফলাইন — শেষ আনা তথ্য" লেখা থাকে।
/// একসাথে সর্বোচ্চ ৬ মাসের ক্যাশ রাখা হয়।
class PrayerMonthCache {
  static const String _prefix = 'prayer_month_v1_';

  static String _key(String placeKey, int year, int month) =>
      '$_prefix${placeKey}_${year}_$month';

  static Future<void> saveMonth(
    String placeKey,
    int year,
    int month,
    List<PrayerDay> days,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(days.map((d) => d.toJson()).toList());
    await prefs.setString(_key(placeKey, year, month), json);
    await _prune(prefs);
  }

  static Future<List<PrayerDay>?> loadMonth(
    String placeKey,
    int year,
    int month,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(placeKey, year, month));
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => PrayerDay.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  static Future<void> _prune(SharedPreferences prefs) async {
    final keys = prefs
        .getKeys()
        .where((k) => k.startsWith(_prefix))
        .toList()
      ..sort();
    // সবচেয়ে পুরনো ক্যাশ মুছে ৬টার বেশি রাখা হয় না।
    while (keys.length > 6) {
      await prefs.remove(keys.removeAt(0));
    }
  }
}
