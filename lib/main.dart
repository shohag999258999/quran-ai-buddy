import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/app_language.dart';
import 'services/notification_service.dart';
import 'services/offline_pack_service.dart';
import 'services/storage_service.dart';
import 'services/voice_background_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  AppLanguageService.init();
  // অফলাইন অডিওর ফোল্ডারের পথ মনে রাখা (ব্যর্থ হলে টেক্সট
  // প্যাক ঠিকই চলবে, শুধু অডিও প্যাক কাজ করবে না)।
  unawaited(OfflinePackService.init());
  // ব্যাকগ্রাউন্ড ভয়েস সার্ভিসের সাথে কথা বলার পথ (main-এর শুরুতেই)।
  FlutterForegroundTask.initCommunicationPort();
  VoiceBackgroundService.init();
  AppThemeController.init(StorageService.paletteId());
  try {
    await NotificationService.instance.init();
    NotificationService.instance.setLocalTimeZone('Asia/Dhaka');
    // দৈনিক কুইজ ও দোয়ার নোটিফিকেশন (ধাপ ২ ব্যাচ ২) — সেটিংস অনুযায়ী।
    unawaited(
      NotificationService.instance.scheduleDailyNotifications(),
    );
  } catch (e) {
    // Notifications are optional; the app must still open and work
    // even if notification setup fails on a device.
    debugPrint('Notification init failed: $e');
  }
  runApp(const QuranAiBuddyApp());
}

class QuranAiBuddyApp extends StatelessWidget {
  const QuranAiBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppPaletteId>(
      valueListenable: AppThemeController.palette,
      builder: (context, palette, _) {
        return MaterialApp(
          title: 'কুরআন AI Buddy',
          debugShowCheckedModeBanner: false,
          theme: appThemeFor(palette),
          darkTheme: appDarkThemeFor(palette),
          themeMode: ThemeMode.system,
          home: const HomeScreen(),
        );
      },
    );
  }
}
