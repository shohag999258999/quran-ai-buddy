// ব্যাকগ্রাউন্ডে তিলাওয়াতের নোটিফিকেশন (পরিকল্পনা §৩(ক)-১২)।
//
// আয়াত চলার সময় লক স্ক্রিনে (ও নোটিফিকেশন প্যানেলে) একটি
// স্থায়ী নোটিফিকেশন দেখায় — কারির নাম ও কোন সূরার কোন আয়াত
// চলছে। আয়াত বদলালে লেখা বদলায়; থামলে/শেষ হলে নোটিফিকেশন
// সরে যায়। ট্যাপ করলে অ্যাপ খোলে।
//
// কোড-স্তরে যাচাই (২০২৬-১২-০৯, আসল ফোনে পরীক্ষা বাকি):
// - audioplayers (Android, MediaPlayerWrapper.kt): stayAwake=true
//   হলে PARTIAL_WAKE_LOCK ধরে — স্ক্রিন বন্ধ হলেও CPU ঘুমায় না,
//   অডিও চলতে থাকে। AudioService-এ AudioContext-এ stayAwake
//   চালু করা হয়েছে; WAKE_LOCK অনুমতি ম্যানিফেস্টে যোগ করা হয়েছে
//   (প্লাগইনের নিজের ম্যানিফেস্টে নেই — ২০২৬-১২-০৯ যাচাই)।
// - MediaPlayer অ্যাপের প্রসেসে চলে — অ্যাপ ছোট (minimize) করলে
//   বা লক করলে অডিও চলতে থাকে (Android-এ ব্যাকগ্রাউন্ড অডিও
//   এভাবেই চলে)। নোটিফিকেশনটি লক স্ক্রিনে দেখায় (Android-এর
//   ডিফল্ট আচরণ — ব্যবহারকারী নোটিফিকেশন বন্ধ করলে দেখাবে না)।
// - সৎ সীমা: ব্যবহারকারী অ্যাপটি recent থেকে সরিয়ে (swipe away)
//   দিলে Android প্রসেস মেরে ফেলে — তখন তিলাওয়াত থেমে যাবে।
//   পুরোপুরি মিডিয়া-সেশন ফোরগ্রাউন্ড সার্ভিস (audio_service
//   প্যাকেজ) এই ব্যাচে যোগ করা হয়নি — ভয়েস চ্যাটের নিজের
//   ফোরগ্রাউন্ড সার্ভিসের সাথে সংঘাত এড়াতে। আসল ফোনে পরীক্ষা
//   করে এই সীমা মিলিয়ে নিতে হবে।
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class RecitationNotificationService {
  RecitationNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const int _notificationId = 777;
  static const String _channelId = 'tilawat_playback';
  static const String _channelName = 'তিলাওয়াত';

  static Future<void> init() async {
    if (_ready) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
    );
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'তিলাওয়াত চলার সময় লক স্ক্রিনে কারি ও আয়াত দেখায়।',
      importance: Importance.low,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    _ready = true;
  }

  /// তিলাওয়াত চলছে — নোটিফিকেশন দেখান/হালনাগাদ করুন।
  /// [title]/[body] ডাকার জায়গায় ভাষা অনুযায়ী বানানো হয়
  /// (বাংলায় "তিলাওয়াত চলছে — কারি", ইংরেজিতে "Reciting — Qari")।
  static Future<void> show({
    required String title,
    required String body,
  }) async {
    await init();
    await _plugin.show(
      id: _notificationId,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          ongoing: true,
          autoCancel: false,
          showWhen: false,
          importance: Importance.low,
          priority: Priority.low,
        ),
      ),
    );
  }

  /// তিলাওয়াত থেমেছে/শেষ — নোটিফিকেশন সরান।
  static Future<void> hide() async {
    if (!_ready) return;
    await _plugin.cancel(id: _notificationId);
  }
}
