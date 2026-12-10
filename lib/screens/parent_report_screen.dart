import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../services/error_diary_service.dart';
import '../services/muhasabah_service.dart';
import '../services/progress_service.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// মা-বাবার রিপোর্ট + শিক্ষকের ড্যাশবোর্ড (অ্যাপের ভেতরে)।
///
/// সপ্তাহের রিপোর্ট শুধু আসল অগ্রগতির ডেটা থেকে বানানো হয় —
/// কোনো অনুমান নয়। শেয়ার বোতামে মা-বাবাকে পাঠানো যায়।
/// শিক্ষকের ড্যাশবোর্ড: ছাত্রের অগ্রগতি, ভুলের লগ, জমা হওয়া প্রশ্ন।
class ParentReportScreen extends StatefulWidget {
  const ParentReportScreen({super.key});

  @override
  State<ParentReportScreen> createState() => _ParentReportScreenState();
}

class _ParentReportScreenState extends State<ParentReportScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  @override
  Widget build(BuildContext context) {
    final streak = StorageService.currentStreak();
    final weekAyahs = StorageService.weekAyahsCount();
    final level = ProgressService.currentLevel();
    final (hifzDone, hifzTotal) = StorageService.hifzProgressAll();
    final weekErrors = ErrorDiaryService.weekCount();
    final totalErrors = ErrorDiaryService.totalCount();
    final fullPrayerDays = MuhasabahService.fullPrayerDaysLastWeek();
    final questions = StorageService.unansweredQuestions();
    final topErrors = ErrorDiaryService.grouped().take(3).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('সপ্তাহের রিপোর্ট')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('মা-বাবার জন্য — এই সপ্তাহের রিপোর্ট'),
          Card(
            color: _tc.accentLight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('টানা শেখার দিন', '${SabaqService.toBnDigits(streak)} দিন'),
                  _row('এই সপ্তাহে শোনা/পড়া আয়াত',
                      '${SabaqService.toBnDigits(weekAyahs)}টি'),
                  _row('বর্তমান লেভেল', level.name),
                  _row(
                    'আজকের হিফজ',
                    hifzTotal == 0
                        ? 'এখনো যোগ করা হয়নি'
                        : '${SabaqService.toBnDigits(hifzDone)} / '
                            '${SabaqService.toBnDigits(hifzTotal)}',
                  ),
                  _row(
                    '৫ ওয়াক্ত নামাজই হয়েছে',
                    '${SabaqService.toBnDigits(fullPrayerDays)} দিন (গত ৭ দিনে)',
                  ),
                  _row(
                    'তিলাওয়াত যাচাইয়ে ভুল',
                    'এই সপ্তাহে ${SabaqService.toBnDigits(weekErrors)}টি',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (topErrors.isNotEmpty) ...[
            const SectionTitle('বারবার ভুল হচ্ছে এমন শব্দ'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final g in topErrors)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '• ${g.sample.correctWord} — '
                          '${SabaqService.toBnDigits(g.count)} বার ভুল',
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    Text(
                      'এই শব্দগুলোর ড্রিল "আমার বারবার ভুল" স্ক্রিনে আছে।',
                      style: TextStyle(fontSize: 16, color: _tc.muted),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          ElevatedButton.icon(
            onPressed: () => SharePlus.instance.share(ShareParams(text: _reportText(
              streak: streak,
              weekAyahs: weekAyahs,
              levelName: level.name,
              hifzDone: hifzDone,
              hifzTotal: hifzTotal,
              fullPrayerDays: fullPrayerDays,
              weekErrors: weekErrors,
            ))),
            icon: const Icon(Icons.share),
            label: const Text('রিপোর্ট শেয়ার করুন — মা-বাবাকে পাঠান'),
          ),
          const SectionTitle('শিক্ষকের ড্যাশবোর্ড'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ছাত্রের অগ্রগতি',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'টানা ${SabaqService.toBnDigits(streak)} দিন শিখছে; '
                    'লেভেল: ${level.name}; এই সপ্তাহে '
                    '${SabaqService.toBnDigits(weekAyahs)} আয়াত শুনেছে/পড়েছে।',
                    style: const TextStyle(fontSize: 17, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'ভুলের লগ',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'মোট ভুল: ${SabaqService.toBnDigits(totalErrors)}টি; '
                    'এই সপ্তাহে: ${SabaqService.toBnDigits(weekErrors)}টি। '
                    'বিস্তারিত "আমার বারবার ভুল" স্ক্রিনে আছে।',
                    style: const TextStyle(fontSize: 17, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'জমা হওয়া প্রশ্ন',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (questions.isNotEmpty)
                        TextButton(
                          onPressed: () async {
                            await StorageService.clearUnansweredQuestions();
                            if (mounted) setState(() {});
                          },
                          child: const Text('সব মুছুন'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (questions.isEmpty)
                    const Text(
                      'এখনো কোনো প্রশ্ন জমা হয়নি। ভয়েস চ্যাটে উত্তর না '
                      'পাওয়া প্রশ্নগুলো এখানে জমা হয়।',
                      style: TextStyle(fontSize: 17, height: 1.5),
                    )
                  else
                    for (final q in questions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '• $q',
                          style: const TextStyle(fontSize: 17, height: 1.5),
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'এই রিপোর্ট শুধু এই ফোনের আসল ডেটা থেকে বানানো — কোনো অনুমান '
            'নেই। শেয়ার করলে শুধু এই লেখাটিই যায়।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _cs.primary,
            ),
          ),
        ],
      ),
    );
  }

  static String _reportText({
    required int streak,
    required int weekAyahs,
    required String levelName,
    required int hifzDone,
    required int hifzTotal,
    required int fullPrayerDays,
    required int weekErrors,
  }) {
    return 'আসসালামু আলাইকুম। কুরআন AI Buddy অ্যাপ থেকে এই সপ্তাহের '
        'অগ্রগতির রিপোর্ট:\n\n'
        '• টানা শেখার দিন: $streak দিন\n'
        '• এই সপ্তাহে শোনা/পড়া আয়াত: $weekAyahsটি\n'
        '• বর্তমান লেভেল: $levelName\n'
        '• আজকের হিফজ: $hifzDone / $hifzTotal\n'
        '• ৫ ওয়াক্ত নামাজই হয়েছে: $fullPrayerDays দিন (গত ৭ দিনে)\n'
        '• তিলাওয়াত যাচাইয়ে ভুল (এই সপ্তাহে): $weekErrorsটি\n\n'
        '— সোহাগ শেখ বাংলা কুরআন একাডেমি';
  }
}
