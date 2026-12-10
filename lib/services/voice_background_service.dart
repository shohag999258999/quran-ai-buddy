// ব্যাকগ্রাউন্ডে ভয়েস চ্যাট চালু রাখা — ফোরগ্রাউন্ড সার্ভিস।
//
// অ্যাপ ছোট (minimize) করলে বা স্ক্রিন বন্ধ করলেও যাতে কথা বলা ও
// শোনা চলতে থাকে, সেজন্য Android ফোরগ্রাউন্ড সার্ভিস চালানো হয়
// (microphone + mediaPlayback ধরন)। নোটিফিকেশনে লেখা থাকে
// "কুরআন AI Buddy — ভয়েসে শেখা চলছে" আর থামানোর বোতাম থাকে।
//
// সৎ সীমা: ব্যাকগ্রাউন্ডে মাইক ধরে রাখা Android সংস্করণ ও ফোনের
// ব্যাটারি সেটিংসের উপর নির্ভর করে। ফোরগ্রাউন্ড সার্ভিস প্রসেসটাকে
// বাঁচিয়ে রাখে, তাই শোনা ও বলা চলার কথা — কিন্তু কোনো আসল ফোনে
// এখনো পরীক্ষা করা হয়নি। নোটিফিকেশনের থামান বোতাম সবসময় কাজ করে।
import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// সার্ভিসের কাজ (আলাদা isolate-এ চলে)।
class _VoiceTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    debugPrint('Voice foreground service started: ${starter.name}');
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // হার্টবিটের দরকার নেই — শোনা/বলা মূল isolate-এ চলে।
  }

  @override
  void onReceiveData(Object data) {
    debugPrint('Voice task received: $data');
  }

  @override
  void onNotificationButtonPressed(String id) {
    if (id == 'stop') {
      FlutterForegroundTask.sendDataToMain({'action': 'stop'});
      FlutterForegroundTask.stopService();
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    debugPrint('Voice foreground service stopped (timeout: $isTimeout)');
  }
}

/// সার্ভিস চালু করার এন্ট্রি পয়েন্ট — top-level হতেই হবে।
@pragma('vm:entry-point')
void voiceServiceCallback() {
  FlutterForegroundTask.setTaskHandler(_VoiceTaskHandler());
}

class VoiceBackgroundService {
  VoiceBackgroundService._();

  static const int _serviceId = 256;

  /// main()-এ একবার ডাকতে হবে (initCommunicationPort-এর পরে)।
  static void init() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'voice_chat_service',
        channelName: 'ভয়েসে শেখা',
        channelDescription:
            'ভয়েসে কথা বলে কুরআন শেখা চলছে — এই নোটিফিকেশন দেখায়।',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(300000),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }

  /// নোটিফিকেশন অনুমতি চাওয়া (Android 13+)। প্রথমবার ভয়েস
  /// চ্যাট খুললে স্ক্রিন থেকে ডাকা হয়।
  static Future<bool> requestNotificationPermission() async {
    final permission =
        await FlutterForegroundTask.checkNotificationPermission();
    if (permission == NotificationPermission.granted) return true;
    final result =
        await FlutterForegroundTask.requestNotificationPermission();
    return result == NotificationPermission.granted;
  }

  static Future<bool> get isRunning async =>
      FlutterForegroundTask.isRunningService;

  /// সার্ভিস চালু করা। ইতিমধ্যে চললে আবার চালু করা হয়।
  static Future<void> start() async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.restartService();
      return;
    }
    await FlutterForegroundTask.startService(
      serviceId: _serviceId,
      serviceTypes: [
        ForegroundServiceTypes.microphone,
        ForegroundServiceTypes.mediaPlayback,
      ],
      notificationTitle: 'কুরআন AI Buddy',
      notificationText: 'ভয়েসে শেখা চলছে — কথা বলুন',
      notificationButtons: const [
        NotificationButton(id: 'stop', text: 'থামান'),
      ],
      notificationInitialRoute: '/',
      callback: voiceServiceCallback,
    );
  }

  static Future<void> stop() async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  }
}
