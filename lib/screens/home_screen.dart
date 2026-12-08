import 'package:material_ui/material_ui.dart';

import '../data/qaida_lessons.dart';
import '../data/surah_list.dart';
import '../models/surah.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'bookmarks_screen.dart';
import 'hifz_screen.dart';
import 'khatma_screen.dart';
import 'prayer_screen.dart';
import 'qaida_screen.dart';
import 'quiz_screen.dart';
import 'reader_screen.dart';
import 'surah_list_screen.dart';
import 'tasbih_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _salamController = TextEditingController();
  String? _salamReply;
  String? _lastRead;
  int _qaidaDoneCount = 0;
  int _hifzDone = 0;
  int _hifzTotal = 0;
  late final SurahInfo _sabaq;

  @override
  void initState() {
    super.initState();
    _sabaq = SabaqService.todaySabaq();
    _lastRead = StorageService.lastRead();
    _qaidaDoneCount = StorageService.qaidaDoneLessons().length;
    final (done, total) = StorageService.hifzProgressAll();
    _hifzDone = done;
    _hifzTotal = total;
  }

  @override
  void dispose() {
    _salamController.dispose();
    super.dispose();
  }

  void _answerSalam() {
    final text = _salamController.text.trim();
    setState(() {
      if (text.contains('সালাম') || text.contains('আসসালামু')) {
        _salamReply =
            'ওয়ালাইকুমুস সালাম ওয়া রাহমাতুল্লাহি ওয়া বারাকাতুহ\nআজ কী শিখতে চান?';
      } else if (text.isEmpty) {
        _salamReply = 'আসসালামু আলাইকুম লিখে পাঠান।';
      } else {
        _salamReply =
            'আসসালামু আলাইকুম বললে আমি সালামের উত্তর দেবো, ইনশাআল্লাহ।';
      }
    });
  }

  void _refreshLastRead() {
    if (mounted) {
      setState(() {
        _lastRead = StorageService.lastRead();
        _qaidaDoneCount = StorageService.qaidaDoneLessons().length;
        final (done, total) = StorageService.hifzProgressAll();
        _hifzDone = done;
        _hifzTotal = total;
      });
    }
  }

  void _openReader(int surahNumber, {int? ayah}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ReaderScreen(surahNumber: surahNumber, initialAyah: ayah),
      ),
    ).then((_) => _refreshLastRead());
  }

  void _open(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    ).then((_) => _refreshLastRead());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('কুরআন AI Buddy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, color: Colors.white),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'কুরআন শেখার AI বন্ধু',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'সহিহ তিলাওয়াত শিখুন, ধাপে ধাপে',
                    style: TextStyle(fontSize: 17, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Qaida — first step: Alif-Ba to the whole Quran
            const SizedBox(height: 16),
            Card(
              color: AppColors.green,
              child: InkWell(
                onTap: () => _open(const QaidaScreen()),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.school,
                        size: 44,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'কায়দা শেখা',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Text(
                              'আলিফ-বা থেকে কুরআন পর্যন্ত, ধাপে ধাপে',
                              style: TextStyle(
                                fontSize: 17,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${SabaqService.toBnDigits(_qaidaDoneCount)} / '
                              '${SabaqService.toBnDigits(kQaidaLessons.length)} পাঠ শেষ',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.goldLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 34,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Hifz — Sabaq / Sabqi / Manzil progress today
            const SizedBox(height: 16),
            Card(
              child: InkWell(
                onTap: () => _open(const HifzScreen()),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.psychology,
                            size: 36,
                            color: AppColors.green,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'হিফজ — সবক • সবকি • মঞ্জিল',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            size: 30,
                            color: AppColors.muted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _hifzTotal == 0
                            ? 'আজকের পড়া এখনো যোগ করা হয়নি — হিফজ খুলে সবক যোগ করুন।'
                            : 'আজ: ${SabaqService.toBnDigits(_hifzDone)} / '
                                '${SabaqService.toBnDigits(_hifzTotal)} শেষ',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (_hifzTotal > 0) ...[
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: _hifzDone / _hifzTotal,
                          minHeight: 10,
                          backgroundColor: AppColors.goldLight,
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Salam
            const SectionTitle('সালাম দিন'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _salamController,
                            style: const TextStyle(fontSize: 20),
                            decoration: const InputDecoration(
                              hintText: 'আসসালামু আলাইকুম',
                              border: OutlineInputBorder(),
                            ),
                            onSubmitted: (_) => _answerSalam(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton.filled(
                          onPressed: _answerSalam,
                          icon: const Icon(Icons.send, size: 28),
                          tooltip: 'পাঠান',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () {
                        _salamController.text = 'আসসালামু আলাইকুম';
                        _answerSalam();
                      },
                      child: const Text('আসসালামু আলাইকুম'),
                    ),
                    if (_salamReply != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _salamReply!,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Today's sabaq
            const SectionTitle('আজকের সবক'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      SabaqService.dateBn(DateTime.now()),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'সূরা ${_sabaq.banglaName}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '${_sabaq.englishName} • ${_sabaq.ayahCount} আয়াত',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _openReader(_sabaq.number),
                        child: const Text('সবক পড়ুন'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Daily deeds surahs — one tap to open
            const SectionTitle('প্রতিদিনের সূরা'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _QuickSurahChip(
                  label: 'সূরা ইয়াসিন',
                  onTap: () => _openReader(36),
                ),
                _QuickSurahChip(
                  label: 'আয়াতুল কুরসি',
                  onTap: () => _openReader(2, ayah: 255),
                ),
                _QuickSurahChip(
                  label: 'সূরা কাহফ',
                  onTap: () => _openReader(18),
                ),
                _QuickSurahChip(
                  label: 'সূরা আর-রহমান',
                  onTap: () => _openReader(55),
                ),
                _QuickSurahChip(
                  label: 'সূরা ওয়াকিয়া',
                  onTap: () => _openReader(56),
                ),
                _QuickSurahChip(
                  label: 'সূরা মুলক',
                  onTap: () => _openReader(67),
                ),
                _QuickSurahChip(
                  label: 'সূরা নাবা',
                  onTap: () => _openReader(78),
                ),
              ],
            ),

            // Continue reading
            if (_lastRead != null) ...[
              const SizedBox(height: 12),
              Card(
                color: AppColors.goldLight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'শেষ পড়া: সূরা ${surahBanglaName(int.parse(_lastRead!.split(':')[0]))} '
                        '— আয়াত ${SabaqService.toBnDigits(int.parse(_lastRead!.split(':')[1]))}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          final parts = _lastRead!.split(':');
                          _openReader(
                            int.parse(parts[0]),
                            ayah: int.parse(parts[1]),
                          );
                        },
                        child: const Text('শেষ পড়া থেকে শুরু করুন'),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // Menu
            const SectionTitle('শিখুন'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _MenuButton(
                  icon: Icons.menu_book,
                  label: 'সূরার তালিকা',
                  onTap: () => _open(const SurahListScreen()),
                ),
                _MenuButton(
                  icon: Icons.psychology,
                  label: 'হিফজ',
                  onTap: () => _open(const HifzScreen()),
                ),
                _MenuButton(
                  icon: Icons.quiz,
                  label: 'কুইজ',
                  onTap: () => _open(const QuizScreen()),
                ),
                _MenuButton(
                  icon: Icons.mosque,
                  label: 'নামাজ ও আযান',
                  onTap: () => _open(const PrayerScreen()),
                ),
                _MenuButton(
                  icon: Icons.fingerprint,
                  label: 'তাসবিহ',
                  onTap: () => _open(const TasbihScreen()),
                ),
                _MenuButton(
                  icon: Icons.calendar_month,
                  label: 'খতম প্ল্যান',
                  onTap: () => _open(const KhatmaScreen()),
                ),
                _MenuButton(
                  icon: Icons.bookmark,
                  label: 'বুকমার্ক',
                  onTap: () => _open(const BookmarksScreen()),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionTitle('রঙের ধরন'),
            ValueListenableBuilder<AppPaletteId>(
              valueListenable: AppThemeController.palette,
              builder: (context, current, _) {
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final entry in kAppPalettes.entries)
                      ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: entry.value.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: entry.value.accent,
                                  width: 2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(entry.value.banglaName),
                          ],
                        ),
                        selected: current == entry.key,
                        onSelected: (_) async {
                          await AppThemeController.setPalette(entry.key);
                          if (mounted) setState(() {});
                        },
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'সোহাগ শেখ বাংলা কুরআন একাডেমি',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.muted),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _QuickSurahChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickSurahChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      avatar: const Icon(Icons.menu_book, size: 22, color: AppColors.green),
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: AppColors.green),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
