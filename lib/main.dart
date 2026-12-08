import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  AppThemeController.init(StorageService.paletteId());
  try {
    await NotificationService.instance.init();
    NotificationService.instance.setLocalTimeZone('Asia/Dhaka');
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
