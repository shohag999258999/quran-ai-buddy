// পুরো কুরআন জুড়ে একই ডিজাইন ভাষা — মুসহাফ রিডার, মাখরাজ,
// সব পাতায় একই মানের সাজসজ্জা।
//
// এই উইজেটগুলোই অ্যাপের একমাত্র সাজসজ্জার মান:
// - MushafFrame: ছাপা মুসহাফের পাতা — সোনালি বাইরের বর্ডার,
//   সবুজ ভেতরের বর্ডার, পার্চমেন্ট/গাঢ় সবুজ পাতা।
// - SurahHeaderCard: সূরার শিরোনাম — সবুজ গ্রেডিয়েন্ট + সোনালি বর্ডার।
// - GlassPanel: গ্লাসমরফিজম প্যানেল — পান্না-সবুজ + সোনালি +
//   গাঢ় নীল + নিয়ন সায়ান প্যালেটে, মাখরাজ ও রিডারের ওভারলেতে।
//
// রিডার (reader_screen.dart) ও মুসহাফ (mushaf_screen.dart) —
// দুটোতেই আগে আলাদা আলাদা একই কোড ছিল; এখন দুটোই এই শেয়ার্ড
// উইজেট ব্যবহার করে — তাই কোনো পাতায় ডিজাইনের ঘাটতি নেই।

import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// ছাপা মুসহাফের পাতার ফ্রেম — সব পাতায় একই।
class MushafFrame extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry margin;

  const MushafFrame({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.all(10),
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? cs.onPrimaryContainer
            : cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.secondary, width: 3),
      ),
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.primary, width: 1.5),
        ),
        child: child,
      ),
    );
  }
}

/// সূরার শিরোনাম কার্ড — রিডার ও মুসহাফ, দুটোতেই একই চেহারা।
class SurahHeaderCard extends StatelessWidget {
  final String arabicName;
  final String titleLine;
  final String? subtitleLine;
  final double arabicFontSize;
  final double titleFontSize;

  const SurahHeaderCard({
    super.key,
    required this.arabicName,
    required this.titleLine,
    this.subtitleLine,
    this.arabicFontSize = 30,
    this.titleFontSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primary, cs.onPrimaryContainer],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.secondary, width: 2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (arabicName.isNotEmpty)
            Text(
              arabicName,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: arabicFontSize,
                fontFamily: 'AmiriQuran',
                color: tc.accentLight,
                height: 1.6,
              ),
            ),
          Text(
            titleLine,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (subtitleLine != null && subtitleLine!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitleLine!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: tc.accentLight),
            ),
          ],
        ],
      ),
    );
  }
}

/// গ্লাসমরফিজম প্যানেল — মাখরাজ মডিউল ও রিডারের ওভারলেতে একই মান।
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  final double borderRadius;

  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderColor = const Color(0xFFD4AF37),
    this.borderRadius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xFF0B2E4F).withValues(alpha: 0.72)
                : Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0A1F33).withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// সোনালি রিংয়ের ভেতরে সংখ্যা — সূরার তালিকা ও মাখরাজ গ্রিডে একই মান।
class GoldNumberBadge extends StatelessWidget {
  final String text;
  final double size;
  final Color? background;

  const GoldNumberBadge({
    super.key,
    required this.text,
    this.size = 46,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? cs.primaryContainer,
        shape: BoxShape.circle,
        border: Border.all(color: cs.secondary, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          fontSize: size * 0.38,
          fontWeight: FontWeight.bold,
          color: cs.primary,
        ),
      ),
    );
  }
}
