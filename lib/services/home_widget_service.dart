import 'package:flutter/services.dart';

/// হোম-স্ক্রিন উইজেট (Android App Widget) — পরের নামাজের নাম, সময়,
/// বাকি সময় ও আজকের সবক ফোনের হোম স্ক্রিনে দেখায়।
///
/// বাস্তবায়ন: কোনো প্লাগইন নয় — Dart থেকে MethodChannel দিয়ে
/// MainActivity-তে লেখা পাঠানো হয়, আর PrayerWidgetProvider
/// (অ্যান্ড্রয়েডের নিজের AppWidget API) সেখান থেকে পড়ে দেখায়।
/// কারণ: home_widget প্লাগইন WorkManager + Glance চায়, যা এই
/// পরিবেশে ডাউনলোড হয় না (egress প্রক্সি Gradle-এর সংযোগ রিসেট
/// করে দেয়) — প্লাগিন বসালে রিলিজ বিল্ড ভেঙে যেত।
///
/// ব্যাকগ্রাউন্ডে তাজা করা (ধাপ ২ ব্যাচ ২): WorkManager-এর জন্য
/// androidx.work:work-runtime আর্টিফ্যাক্ট ও তার নির্ভরতাগুলো
/// (room, sqlite ইত্যাদি) এই পরিবেশের ক্যাশে নেই — সেগুলো আনতে
/// গেলে বিল্ড ভেঙে যাওয়ার ঝুঁকি। তাই এর বদলে অ্যান্ড্রয়েডের নিজের
/// AlarmManager ব্যবহার করা হয়েছে (কোনো নতুন আর্টিফ্যাক্ট লাগে
/// না): MainActivity উইজেট আপডেটের সময় ১৫ মিনিট পরপর অ্যালার্ম
/// বসায়; WidgetRefreshReceiver অ্যালার্মে কাউন্টডাউন তাজা করে।
/// সীমা: কাউন্টডাউন সর্বোচ্চ ১৫ মিনিট পুরনো হতে পারে; নামাজের সময়
/// পেরিয়ে গেলে পরের নামাজ দেখতে অ্যাপ একবার খুলতে হয়।
class HomeWidgetService {
  static const MethodChannel _channel = MethodChannel(
    'com.quranbuddy.app/widget',
  );

  /// উইজেটে পরের নামাজের তথ্য + আজকের সবক লেখা। ব্যর্থ হলে চুপচাপ
  /// ছেড়ে দেওয়া হয় — উইজেট ঐচ্ছিক, অ্যাপ চলতেই থাকবে।
  static Future<void> update({
    required String nextPrayerBn,
    required String nextTimeBn,
    required String countdownBn,
    required String cityBn,
    String? sabaqBn,
    int? nextPrayerEpochMillis,
  }) async {
    try {
      await _channel.invokeMethod('updateWidget', {
        'next_prayer': nextPrayerBn,
        'next_time': nextTimeBn,
        'countdown': countdownBn,
        'city': cityBn,
        'sabaq': sabaqBn,
        'next_prayer_epoch': nextPrayerEpochMillis,
      });
    } catch (_) {
      // উইজেট না থাকলে/সাপোর্ট না করলে কিছু করার নেই।
    }
  }
}
