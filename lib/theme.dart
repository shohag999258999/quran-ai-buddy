import 'package:material_ui/material_ui.dart';

import 'services/storage_service.dart';

/// Single source of truth for the app's look.
///
/// Design system: 3 colour palettes (emerald, teal, navy), each with a
/// matching light + dark theme. Large text and large touch targets
/// (elderly-friendly). The user picks a palette on the home screen;
/// the choice is saved and applied app-wide.
///
/// [AppColors] keeps the emerald defaults so every existing screen
/// keeps working — new code should prefer the palette-aware theme
/// (Theme.of(context).colorScheme) or [AppSpacing]/[AppRadius].
class AppColors {
  // Primary greens — deep, rich emerald (not flat bright green).
  static const Color green = Color(0xFF0B5D3B);
  static const Color darkGreen = Color(0xFF062E1E);
  static const Color emerald = Color(0xFF127A4C);
  static const Color lightGreen = Color(0xFFE7F3EC);
  // Gold — soft champagne brass, premium rather than yellow.
  static const Color gold = Color(0xFFC6A15B);
  static const Color goldDeep = Color(0xFF9A7B2D);
  static const Color goldLight = Color(0xFFF7ECD2);
  // Neutrals — warm ivory paper, never cold grey.
  static const Color cream = Color(0xFFFAF6EC);
  static const Color surfaceWarm = Color(0xFFF3EDDD);
  static const Color ink = Color(0xFF1B2420);
  static const Color muted = Color(0xFF5E6B63);
  static const Color outlineSoft = Color(0xFFDCD2B4);
  static const Color danger = Color(0xFFB42318);

  // Dark theme colours.
  static const Color darkBackground = Color(0xFF0B1F16);
  static const Color darkSurface = Color(0xFF12291E);
  static const Color darkCard = Color(0xFF162E23);
  static const Color darkEmerald = Color(0xFF2FA36B);
  static const Color darkGold = Color(0xFFD8B45C);
  static const Color darkInk = Color(0xFFF2EFE6);
  static const Color darkMuted = Color(0xFFA8B5AC);
  static const Color darkOutline = Color(0xFF2E4A3A);
}

/// The three colour palettes the user can choose from.
enum AppPaletteId { emerald, teal, navy }

/// All colours of one palette, light + dark.
class AppPalette {
  final String banglaName;
  final Color primary;
  final Color darkPrimary;
  final Color midPrimary;
  final Color lightPrimary;
  final Color accent;
  final Color accentDeep;
  final Color accentLight;
  final Color background;
  final Color surfaceWarm;
  final Color ink;
  final Color muted;
  final Color outline;
  final Color darkBackground;
  final Color darkSurface;
  final Color darkCard;
  final Color darkPrimaryBright;
  final Color darkAccent;
  final Color darkInk;
  final Color darkMuted;
  final Color darkOutline;

  const AppPalette({
    required this.banglaName,
    required this.primary,
    required this.darkPrimary,
    required this.midPrimary,
    required this.lightPrimary,
    required this.accent,
    required this.accentDeep,
    required this.accentLight,
    required this.background,
    required this.surfaceWarm,
    required this.ink,
    required this.muted,
    required this.outline,
    required this.darkBackground,
    required this.darkSurface,
    required this.darkCard,
    required this.darkPrimaryBright,
    required this.darkAccent,
    required this.darkInk,
    required this.darkMuted,
    required this.darkOutline,
  });
}

const Map<AppPaletteId, AppPalette> kAppPalettes = {
  AppPaletteId.emerald: AppPalette(
    banglaName: 'পান্না-সবুজ + সোনালি',
    primary: Color(0xFF0B5D3B),
    darkPrimary: Color(0xFF062E1E),
    midPrimary: Color(0xFF127A4C),
    lightPrimary: Color(0xFFE7F3EC),
    accent: Color(0xFFC6A15B),
    accentDeep: Color(0xFF9A7B2D),
    accentLight: Color(0xFFF7ECD2),
    background: Color(0xFFFAF6EC),
    surfaceWarm: Color(0xFFF3EDDD),
    ink: Color(0xFF1B2420),
    muted: Color(0xFF5E6B63),
    outline: Color(0xFFDCD2B4),
    darkBackground: Color(0xFF0B1F16),
    darkSurface: Color(0xFF12291E),
    darkCard: Color(0xFF162E23),
    darkPrimaryBright: Color(0xFF2FA36B),
    darkAccent: Color(0xFFD8B45C),
    darkInk: Color(0xFFF2EFE6),
    darkMuted: Color(0xFFA8B5AC),
    darkOutline: Color(0xFF2E4A3A),
  ),
  AppPaletteId.teal: AppPalette(
    banglaName: 'টিল + বালি',
    primary: Color(0xFF0F766E),
    darkPrimary: Color(0xFF083E3A),
    midPrimary: Color(0xFF14B8A6),
    lightPrimary: Color(0xFFE6F5F3),
    accent: Color(0xFFD9B36A),
    accentDeep: Color(0xFF8C6D1F),
    accentLight: Color(0xFFF8EDD3),
    background: Color(0xFFF7F5EE),
    surfaceWarm: Color(0xFFEFEAD9),
    ink: Color(0xFF16211F),
    muted: Color(0xFF5B6B66),
    outline: Color(0xFFD8CDB2),
    darkBackground: Color(0xFF0A1F1D),
    darkSurface: Color(0xFF102825),
    darkCard: Color(0xFF142F2B),
    darkPrimaryBright: Color(0xFF2DD4BF),
    darkAccent: Color(0xFFE3C078),
    darkInk: Color(0xFFF0EFE8),
    darkMuted: Color(0xFFA3B3AD),
    darkOutline: Color(0xFF234A44),
  ),
  AppPaletteId.navy: AppPalette(
    banglaName: 'গাঢ় নীল + সোনালি',
    primary: Color(0xFF1E3A5F),
    darkPrimary: Color(0xFF0E1E33),
    midPrimary: Color(0xFF2C5F8A),
    lightPrimary: Color(0xFFE8EEF5),
    accent: Color(0xFFC6A15B),
    accentDeep: Color(0xFF9A7B2D),
    accentLight: Color(0xFFF7ECD2),
    background: Color(0xFFF6F4EC),
    surfaceWarm: Color(0xFFECE7D8),
    ink: Color(0xFF1A2230),
    muted: Color(0xFF5A6675),
    outline: Color(0xFFD3D0C2),
    darkBackground: Color(0xFF0B1526),
    darkSurface: Color(0xFF111E33),
    darkCard: Color(0xFF16263F),
    darkPrimaryBright: Color(0xFF6EA8D8),
    darkAccent: Color(0xFFD8B45C),
    darkInk: Color(0xFFF0EFE8),
    darkMuted: Color(0xFFA8B2C0),
    darkOutline: Color(0xFF24344D),
  ),
};

/// Holds the current palette and rebuilds the app when it changes.
/// Call [init] once in main() after StorageService.init().
class AppThemeController {
  static final ValueNotifier<AppPaletteId> palette =
      ValueNotifier(AppPaletteId.emerald);

  static void init(String savedId) {
    palette.value = AppPaletteId.values.firstWhere(
      (e) => e.name == savedId,
      orElse: () => AppPaletteId.emerald,
    );
  }

  static Future<void> setPalette(AppPaletteId id) async {
    palette.value = id;
    await StorageService.setPaletteId(id.name);
  }
}

/// Spacing scale — every screen uses these steps, never magic numbers.
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

/// Corner radius scale — one family of rounded shapes.
class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 18;
  static const double xl = 24;
}

ThemeData _buildLightTheme(AppPalette p) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: p.primary,
      onPrimary: Colors.white,
      primaryContainer: p.lightPrimary,
      onPrimaryContainer: p.darkPrimary,
      secondary: p.accent,
      onSecondary: p.ink,
      tertiary: p.accentDeep,
      surface: p.background,
      onSurface: p.ink,
      surfaceContainerHighest: p.surfaceWarm,
      outline: p.outline,
      error: AppColors.danger,
    ),
    scaffoldBackgroundColor: p.background,
    appBarTheme: AppBarTheme(
      backgroundColor: p.darkPrimary,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        letterSpacing: 0.2,
      ),
    ),
    textTheme: TextTheme(
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: p.ink,
        height: 1.35,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: p.ink,
        height: 1.35,
      ),
      titleMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: p.ink,
        height: 1.4,
      ),
      bodyLarge: TextStyle(fontSize: 19, color: p.ink, height: 1.5),
      bodyMedium: TextStyle(fontSize: 18, color: p.ink, height: 1.5),
      bodySmall: TextStyle(fontSize: 16, color: p.muted, height: 1.45),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        elevation: 2,
        side: BorderSide(color: p.accent, width: 1),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.primary,
        minimumSize: const Size.fromHeight(56),
        side: BorderSide(color: p.primary, width: 2),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shadowColor: p.darkPrimary.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: p.outline, width: 1),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: p.outline,
      thickness: 1,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.surfaceWarm,
      selectedColor: p.lightPrimary,
      disabledColor: p.surfaceWarm,
      labelStyle: TextStyle(fontSize: 17, color: p.ink),
      secondaryLabelStyle: TextStyle(fontSize: 17, color: p.ink),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.outline),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.primary, width: 2),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.primary),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? p.accent
            : Colors.grey,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? p.primary
            : Colors.grey.shade300,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.darkPrimary,
      contentTextStyle: const TextStyle(fontSize: 17, color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    ),
  );
}

ThemeData _buildDarkTheme(AppPalette p) {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: p.darkPrimaryBright,
      onPrimary: p.darkPrimary,
      primaryContainer: p.darkSurface,
      onPrimaryContainer: p.darkInk,
      secondary: p.darkAccent,
      onSecondary: p.darkPrimary,
      tertiary: p.darkAccent,
      surface: p.darkBackground,
      onSurface: p.darkInk,
      surfaceContainerHighest: p.darkCard,
      outline: p.darkOutline,
      error: const Color(0xFFFF8A80),
    ),
    scaffoldBackgroundColor: p.darkBackground,
    appBarTheme: AppBarTheme(
      backgroundColor: p.darkPrimary,
      foregroundColor: p.darkInk,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: p.darkInk,
        letterSpacing: 0.2,
      ),
    ),
    textTheme: TextTheme(
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: p.darkInk,
        height: 1.35,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: p.darkInk,
        height: 1.35,
      ),
      titleMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: p.darkInk,
        height: 1.4,
      ),
      bodyLarge: TextStyle(fontSize: 19, color: p.darkInk, height: 1.5),
      bodyMedium: TextStyle(fontSize: 18, color: p.darkInk, height: 1.5),
      bodySmall: TextStyle(fontSize: 16, color: p.darkMuted, height: 1.45),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.darkPrimaryBright,
        foregroundColor: p.darkPrimary,
        minimumSize: const Size.fromHeight(56),
        elevation: 2,
        side: BorderSide(color: p.darkAccent, width: 1),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.darkPrimaryBright,
        minimumSize: const Size.fromHeight(56),
        side: BorderSide(color: p.darkPrimaryBright, width: 2),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: p.darkCard,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: p.darkOutline, width: 1),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: p.darkOutline,
      thickness: 1,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.darkCard,
      selectedColor: p.darkSurface,
      disabledColor: p.darkCard,
      labelStyle: TextStyle(fontSize: 17, color: p.darkInk),
      secondaryLabelStyle: TextStyle(fontSize: 17, color: p.darkInk),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.darkOutline),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.darkCard,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.darkOutline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.darkOutline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.darkPrimaryBright, width: 2),
      ),
    ),
    progressIndicatorTheme:
        ProgressIndicatorThemeData(color: p.darkPrimaryBright),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? p.darkAccent
            : Colors.grey,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? p.darkPrimaryBright
            : Colors.grey.shade700,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.darkCard,
      contentTextStyle: TextStyle(fontSize: 17, color: p.darkInk),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    ),
  );
}

/// Light theme for [id] (emerald by default).
ThemeData appThemeFor(AppPaletteId id) =>
    _buildLightTheme(kAppPalettes[id]!);

/// Dark theme for [id] (emerald by default).
ThemeData appDarkThemeFor(AppPaletteId id) =>
    _buildDarkTheme(kAppPalettes[id]!);

/// Default light theme (emerald + gold). Kept for compatibility.
ThemeData appTheme() => appThemeFor(AppPaletteId.emerald);

/// Default dark theme (emerald + gold). Kept for compatibility.
ThemeData appDarkTheme() => appDarkThemeFor(AppPaletteId.emerald);

/// Reusable section heading used across screens.
class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}

/// Full-screen loading state with a Bangla message.
class LoadingView extends StatelessWidget {
  final String message;
  const LoadingView({super.key, this.message = 'লোড হচ্ছে…'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.green),
          const SizedBox(height: 16),
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

/// Full-screen error state with a retry button. Every network screen uses this.
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onRetry,
                child: const Text('আবার চেষ্টা করুন'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
