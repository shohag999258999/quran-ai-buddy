import 'package:material_ui/material_ui.dart';

import '../data/daily_ayahs.dart';
import '../data/makhraj_data.dart';
import '../data/qaida_lessons.dart';
import '../models/surah.dart';
import '../services/app_language.dart';
import '../services/progress_service.dart';
import '../services/quran_api.dart';
import '../services/revision_service.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'about_screen.dart';
import 'bookmarks_screen.dart';
import 'dua_screen.dart';
import 'feedback_screen.dart';
import 'hadith_screen.dart';
import 'hajj_guide_screen.dart';
import 'hifz_screen.dart';
import 'hijri_screen.dart';
import 'islamic_names_screen.dart';
import 'khatma_screen.dart';
import 'kids_mode_screen.dart';
import 'live_class_screen.dart';
import 'makhraj_screen.dart';
import 'mosque_finder_screen.dart';
import 'muhasabah_screen.dart';
import 'mushaf_screen.dart';
import 'notification_settings_screen.dart';
import 'offline_pack_screen.dart';
import 'names_screen.dart';
import 'onboarding_screen.dart';
import 'parent_report_screen.dart';
import 'prayer_learning_screen.dart';
import 'prayer_screen.dart';
import 'qaida_screen.dart';
import 'qibla_compass_screen.dart';
import 'quran_search_screen.dart';
import 'quiz_screen.dart';
import 'ramadan_screen.dart';
import 'reader_screen.dart';
import 'seerah_screen.dart';
import 'settings_screen.dart';
import 'sunnah_screen.dart';
import 'surah_list_screen.dart';
import 'tasbih_screen.dart';
import 'voice_chat_screen.dart';
import 'zakat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _salamController = TextEditingController();
  String? _salamReply;
  String? _lastRead;

  /// শেষ পড়া "সূরা:আয়াত" নিরাপদে পড়া — মান খারাপ হলে null (কার্ড
  /// লুকিয়ে যাবে, হোম ক্র্যাশ করবে না)।
  List<int>? get _lastReadParsed {
    final parts = _lastRead?.split(':');
    if (parts == null || parts.length != 2) return null;
    final s = int.tryParse(parts[0]);
    final a = int.tryParse(parts[1]);
    if (s == null || a == null) return null;
    return [s, a];
  }
  int _qaidaDoneCount = 0;
  int _makhrajDoneCount = 0;
  int _hifzDone = 0;
  int _hifzTotal = 0;
  int _streak = 0;
  int _weekAyahs = 0;
  String _learnPath = 'qaida';
  int _revisionDue = 0;
  AyahRef _dailyAyahRef = const (surah: 2, ayah: 255);
  String? _dailyAyahArabic;
  String? _dailyAyahBangla;
  bool _dailyAyahLoading = true;
  LevelInfo _level = const LevelInfo(
    index: 0,
    name: 'হরফ',
    progress: 0,
    nextName: 'শব্দ',
  );
  late final SurahInfo _sabaq;

  @override
  void initState() {
    super.initState();
    _sabaq = SabaqService.todaySabaq();
    _lastRead = StorageService.lastRead();
    _qaidaDoneCount = StorageService.qaidaDoneLessons().length;
    _loadMakhrajCount();
    final (done, total) = StorageService.hifzProgressAll();
    _hifzDone = done;
    _hifzTotal = total;
    _streak = StorageService.currentStreak();
    _weekAyahs = StorageService.weekAyahsCount();
    _learnPath = StorageService.learnPath();
    _level = ProgressService.currentLevel();
    _revisionDue = RevisionService.dueCount();
    _dailyAyahRef = todayAyahRef();
    _loadDailyAyah();
    // First launch: ask 3 simple questions and set a personal path.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _maybeShowOnboarding(),
    );
  }

  Future<void> _loadDailyAyah() async {
    try {
      final detail = await QuranApi.fetchSurah(_dailyAyahRef.surah);
      final ayah = detail.ayahs.firstWhere(
        (a) => a.numberInSurah == _dailyAyahRef.ayah,
      );
      if (!mounted) return;
      setState(() {
        _dailyAyahArabic = ayah.arabicText;
        _dailyAyahBangla = ayah.banglaText;
        _dailyAyahLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _dailyAyahLoading = false);
    }
  }

  void _maybeShowOnboarding() {
    if (!mounted || StorageService.onboardingDone()) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    ).then((_) => _refreshLastRead());
  }

  void _openPath() {
    final path = StorageService.learnPath();
    if (path == 'hifz') {
      _open(const HifzScreen());
    } else if (path == 'short') {
      _openReader(78);
    } else {
      _open(const QaidaScreen());
    }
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
        _salamReply = AppText.t('salam_empty');
      } else {
        _salamReply = AppText.t('salam_other');
      }
    });
  }

  Future<void> _loadMakhrajCount() async {
    final listened = await StorageService.makhrajListened();
    if (mounted) {
      setState(() => _makhrajDoneCount = listened.length);
    }
  }

  void _refreshLastRead() {
    if (mounted) {
      _loadMakhrajCount();
      setState(() {
        _lastRead = StorageService.lastRead();
        _qaidaDoneCount = StorageService.qaidaDoneLessons().length;
        final (done, total) = StorageService.hifzProgressAll();
        _hifzDone = done;
        _hifzTotal = total;
        _streak = StorageService.currentStreak();
        _weekAyahs = StorageService.weekAyahsCount();
        _learnPath = StorageService.learnPath();
        _level = ProgressService.currentLevel();
        _revisionDue = RevisionService.dueCount();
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
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলগুলোর মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('কুরআন AI Buddy'),
        actions: [
          // ভাষা বদলানোর বোতাম (বাংলা/ইংরেজি) — ধাপ ২ ব্যাচ ১।
          TextButton(
            onPressed: () async {
              await AppLanguageService.setLanguage(
                AppLanguageService.isEnglish
                    ? AppLanguage.bn
                    : AppLanguage.en,
              );
              if (mounted) setState(() {});
            },
            child: Text(
              AppLanguageService.isEnglish ? 'বাংলা' : 'English',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppText.t('app_subtitle'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    AppText.t('app_tagline'),
                    style: const TextStyle(fontSize: 17, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Progress dashboard — streak, weekly ayahs, level path
            const SizedBox(height: 16),
            Card(
              color: tc.accentLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppText.t('my_progress'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _ProgressStat(
                            icon: Icons.local_fire_department,
                            value: AppLanguageService.digits(_streak),
                            label: AppText.t('streak_days'),
                          ),
                        ),
                        Expanded(
                          child: _ProgressStat(
                            icon: Icons.menu_book,
                            value: AppLanguageService.digits(_weekAyahs),
                            label: AppText.t('week_ayahs'),
                          ),
                        ),
                        Expanded(
                          child: _ProgressStat(
                            icon: Icons.trending_up,
                            value: AppText.levelName(_level.index),
                            label: AppText.t('my_level'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${AppText.t('level')}: ${AppText.levelName(_level.index)}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _level.nextName == null
                              ? AppText.t('top_level')
                              : '${AppText.t('next_level')}: '
                                  '${AppText.levelName(_level.index + 1)}',
                          style: TextStyle(
                            fontSize: 16,
                            color: tc.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: _level.progress.clamp(0.0, 1.0),
                      minHeight: 10,
                      backgroundColor: Colors.white,
                      color: cs.secondary,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppText.t('level_path'),
                      style: TextStyle(fontSize: 15, color: tc.muted),
                    ),
                    if (_level.index >= 2) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          AppText.t('certificate_note'),
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // My learning path (from onboarding) + change path
            if (StorageService.onboardingDone()) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.route,
                            size: 32,
                            color: cs.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppText.t('my_path'),
                                  style: TextStyle(
                                    fontSize: 17,
                                    color: tc.muted,
                                  ),
                                ),
                                Text(
                                  AppText.pathName(_learnPath),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppText.pathDesc(_learnPath),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _openPath,
                              child: Text(AppText.t('open_path')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const OnboardingScreen(),
                                ),
                              ).then((_) => _refreshLastRead());
                            },
                            child: Text(AppText.t('change_path')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // Qaida — first step: Alif-Ba to the whole Quran
            const SizedBox(height: 16),
            Card(
              color: cs.primary,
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
                            Text(
                              AppText.t('qaida_learn'),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              AppText.t('qaida_desc'),
                              style: const TextStyle(
                                fontSize: 17,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${AppLanguageService.digits(_qaidaDoneCount)} / '
                              '${AppLanguageService.digits(kQaidaLessons.length)} '
                              '${AppText.t('lessons_done')}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: tc.accentLight,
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

            // Makhraj — all 29 letters, listen / watch / practice
            const SizedBox(height: 16),
            Card(
              color: cs.onPrimaryContainer,
              child: InkWell(
                onTap: () => _open(const MakhrajScreen()),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.record_voice_over,
                        size: 44,
                        color: tc.accentLight,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppText.t('makhraj_learn'),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              AppText.t('makhraj_desc'),
                              style: const TextStyle(
                                fontSize: 17,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${AppLanguageService.digits(_makhrajDoneCount)} / '
                              '${AppLanguageService.digits(kMakhrajLetters.length)} '
                              '${AppText.t('lessons_done')}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: tc.accentLight,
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

            // Voice call — talk like a phone call, learn by listening
            const SizedBox(height: 16),
            Card(
              color: cs.onPrimaryContainer,
              child: InkWell(
                onTap: () => _open(const VoiceChatScreen()),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.call,
                        size: 44,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppText.t('call_learn'),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              AppText.t('call_desc'),
                              style: const TextStyle(
                                fontSize: 17,
                                color: Colors.white70,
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

            // Live class + kids mode (ধাপ ২ ব্যাচ ২)
            const SizedBox(height: 16),
            Card(
              color: tc.accentLight,
              child: InkWell(
                onTap: () => _open(const LiveClassScreen()),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.video_call,
                        size: 44,
                        color: cs.tertiary,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'লাইভ ক্লাস — ফ্রি ট্রায়াল',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'আসল শিক্ষকের সাথে ক্লাস — প্রথম ক্লাস ফ্রি',
                              style: TextStyle(
                                fontSize: 17,
                                color: tc.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 34,
                        color: tc.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: InkWell(
                onTap: () => _open(const KidsModeScreen()),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.child_care,
                        size: 44,
                        color: cs.primary,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'বাচ্চাদের মোড',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'সহজ শব্দ, বড় বাটন, শুধু শুনে শেখা',
                              style: TextStyle(
                                fontSize: 17,
                                color: tc.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 34,
                        color: tc.muted,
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
                          Icon(
                            Icons.psychology,
                            size: 36,
                            color: cs.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              AppText.t('hifz_title'),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 30,
                            color: tc.muted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _hifzTotal == 0
                            ? AppText.t('hifz_empty')
                            : '${AppText.t('hifz_today')}: ${AppLanguageService.digits(_hifzDone)} / '
                                '${AppLanguageService.digits(_hifzTotal)} ${AppText.t('hifz_done')}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (_revisionDue > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          'আজ রিভিশন দরকার: '
                          '${AppLanguageService.digits(_revisionDue)}টি',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: cs.tertiary,
                          ),
                        ),
                      ],
                      if (_hifzTotal > 0) ...[
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: _hifzDone / _hifzTotal,
                          minHeight: 10,
                          backgroundColor: tc.accentLight,
                          color: cs.secondary,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Salam
            SectionTitle(AppText.t('salam_title')),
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
                          tooltip: AppText.t('salam_send'),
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
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _salamReply!,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Today's sabaq
            SectionTitle(AppText.t('today_sabaq')),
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
                      '${AppText.t('surah')} ${AppLanguageService.surahName(_sabaq.number)}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '${_sabaq.englishName} • ${AppLanguageService.digits(_sabaq.ayahCount)} ${AppText.t('ayahs_count')}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _openReader(_sabaq.number),
                        child: Text(AppText.t('read_sabaq')),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Daily ayah card (ধাপ ২ ব্যাচ ২) — দিন ধরে ঘুরে ঘুরে আয়াত।
            if (!_dailyAyahLoading && _dailyAyahArabic != null) ...[
              const SizedBox(height: 16),
              Card(
                color: cs.primaryContainer,
                child: InkWell(
                  onTap: () => _openReader(
                    _dailyAyahRef.surah,
                    ayah: _dailyAyahRef.ayah,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'আজকের আয়াত',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            _dailyAyahArabic!,
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 24, height: 1.8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _dailyAyahBangla ?? '',
                          style: const TextStyle(fontSize: 17, height: 1.5),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'সূরা ${AppLanguageService.surahName(_dailyAyahRef.surah)} — আয়াত ${AppLanguageService.digits(_dailyAyahRef.ayah)} • ট্যাপ করে পড়ুন',
                          style: TextStyle(
                            fontSize: 16,
                            color: tc.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],

            // Daily deeds surahs — one tap to open
            SectionTitle(AppText.t('daily_surahs')),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _QuickSurahChip(
                  label: AppLanguageService.isEnglish
                      ? 'Surah Yaseen'
                      : 'সূরা ইয়াসিন',
                  onTap: () => _openReader(36),
                ),
                _QuickSurahChip(
                  label: AppLanguageService.isEnglish
                      ? 'Ayatul Kursi'
                      : 'আয়াতুল কুরসি',
                  onTap: () => _openReader(2, ayah: 255),
                ),
                _QuickSurahChip(
                  label: AppLanguageService.isEnglish
                      ? 'Surah Kahf'
                      : 'সূরা কাহফ',
                  onTap: () => _openReader(18),
                ),
                _QuickSurahChip(
                  label: AppLanguageService.isEnglish
                      ? 'Surah Ar-Rahman'
                      : 'সূরা আর-রহমান',
                  onTap: () => _openReader(55),
                ),
                _QuickSurahChip(
                  label: AppLanguageService.isEnglish
                      ? 'Surah Waqiah'
                      : 'সূরা ওয়াকিয়া',
                  onTap: () => _openReader(56),
                ),
                _QuickSurahChip(
                  label: AppLanguageService.isEnglish
                      ? 'Surah Mulk'
                      : 'সূরা মুলক',
                  onTap: () => _openReader(67),
                ),
                _QuickSurahChip(
                  label: AppLanguageService.isEnglish
                      ? 'Surah Naba'
                      : 'সূরা নাবা',
                  onTap: () => _openReader(78),
                ),
              ],
            ),

            // Continue reading
            if (_lastReadParsed != null) ...[
              const SizedBox(height: 12),
              Card(
                color: tc.accentLight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${AppText.t('last_read')}: ${AppText.t('surah')} ${AppLanguageService.surahName(_lastReadParsed![0])} '
                        '— ${AppText.t('ayah')} ${AppLanguageService.digits(_lastReadParsed![1])}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          _openReader(
                            _lastReadParsed![0],
                            ayah: _lastReadParsed![1],
                          );
                        },
                        child: Text(AppText.t('continue_reading')),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // Menu
            SectionTitle(AppText.t('learn_section')),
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
                  label: AppText.t('menu_surah_list'),
                  onTap: () => _open(const SurahListScreen()),
                ),
                _MenuButton(
                  icon: Icons.psychology,
                  label: AppText.t('menu_hifz'),
                  onTap: () => _open(const HifzScreen()),
                ),
                _MenuButton(
                  icon: Icons.quiz,
                  label: AppText.t('menu_quiz'),
                  onTap: () => _open(const QuizScreen()),
                ),
                _MenuButton(
                  icon: Icons.mosque,
                  label: AppText.t('menu_prayer'),
                  onTap: () => _open(const PrayerScreen()),
                ),
                _MenuButton(
                  icon: Icons.fingerprint,
                  label: AppText.t('menu_tasbih'),
                  onTap: () => _open(const TasbihScreen()),
                ),
                _MenuButton(
                  icon: Icons.calendar_month,
                  label: AppText.t('menu_khatma'),
                  onTap: () => _open(const KhatmaScreen()),
                ),
                _MenuButton(
                  icon: Icons.bookmark,
                  label: AppText.t('menu_bookmarks'),
                  onTap: () => _open(const BookmarksScreen()),
                ),
                _MenuButton(
                  icon: Icons.volunteer_activism,
                  label: AppText.t('menu_dua'),
                  onTap: () => _open(const DuaScreen()),
                ),
                _MenuButton(
                  icon: Icons.auto_stories,
                  label: AppText.t('menu_hadith'),
                  onTap: () => _open(const HadithScreen()),
                ),
                _MenuButton(
                  icon: Icons.star,
                  label: AppText.t('menu_names'),
                  onTap: () => _open(const NamesScreen()),
                ),
                _MenuButton(
                  icon: Icons.date_range,
                  label: AppText.t('menu_hijri'),
                  onTap: () => _open(const HijriScreen()),
                ),
                _MenuButton(
                  icon: Icons.calculate,
                  label: AppText.t('menu_zakat'),
                  onTap: () => _open(const ZakatScreen()),
                ),
                _MenuButton(
                  icon: Icons.search,
                  label: AppText.t('menu_search'),
                  onTap: () => _open(const QuranSearchScreen()),
                ),
                _MenuButton(
                  icon: Icons.auto_stories,
                  label: AppText.t('menu_mushaf'),
                  onTap: () => _open(const MushafScreen()),
                ),
                _MenuButton(
                  icon: Icons.download_for_offline,
                  label: AppText.t('menu_offline'),
                  onTap: () => _open(const OfflinePackScreen()),
                ),
                _MenuButton(
                  icon: Icons.info,
                  label: AppText.t('menu_about'),
                  onTap: () => _open(const AboutScreen()),
                ),
                _MenuButton(
                  icon: Icons.settings,
                  label: AppText.t('menu_settings'),
                  onTap: () => _open(const SettingsScreen()),
                ),
              ],
            ),

            // আরও শিখুন (ধাপ ২ ব্যাচ ২)
            SectionTitle('আরও শিখুন'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _MenuButton(
                  icon: Icons.mosque,
                  label: 'কাছের মসজিদ',
                  onTap: () => _open(const MosqueFinderScreen()),
                ),
                _MenuButton(
                  icon: Icons.nights_stay,
                  label: 'রমজান মোড',
                  onTap: () => _open(const RamadanScreen()),
                ),
                _MenuButton(
                  icon: Icons.auto_stories,
                  label: 'সিরাতের গল্প',
                  onTap: () => _open(const SeerahScreen()),
                ),
                _MenuButton(
                  icon: Icons.checklist,
                  label: 'মুহাসাবাহ',
                  onTap: () => _open(const MuhasabahScreen()),
                ),
                _MenuButton(
                  icon: Icons.explore,
                  label: 'কিবলা কম্পাস',
                  onTap: () => _open(const QiblaCompassScreen()),
                ),
                _MenuButton(
                  icon: Icons.wb_sunny,
                  label: 'দৈনিক সুন্নাহ',
                  onTap: () => _open(const SunnahScreen()),
                ),
                _MenuButton(
                  icon: Icons.badge,
                  label: 'ইসলামিক নাম',
                  onTap: () => _open(const IslamicNamesScreen()),
                ),
                _MenuButton(
                  icon: Icons.flight_takeoff,
                  label: 'হজ্জ গাইড',
                  onTap: () => _open(const HajjGuideScreen()),
                ),
                _MenuButton(
                  icon: Icons.how_to_reg,
                  label: 'নামাজ শিক্ষা',
                  onTap: () => _open(const PrayerLearningScreen()),
                ),
                _MenuButton(
                  icon: Icons.assessment,
                  label: 'সাপ্তাহিক রিপোর্ট',
                  onTap: () => _open(const ParentReportScreen()),
                ),
                _MenuButton(
                  icon: Icons.notifications_active,
                  label: 'নোটিফিকেশন সেটিংস',
                  onTap: () => _open(const NotificationSettingsScreen()),
                ),
                _MenuButton(
                  icon: Icons.feedback,
                  label: 'মতামত পাঠান',
                  onTap: () => _open(const FeedbackScreen()),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SectionTitle(AppText.t('colour_theme')),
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
            Text(
              AppText.t('academy_footer'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: tc.muted),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _ProgressStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলগুলোর মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Column(
      children: [
        Icon(icon, size: 30, color: cs.tertiary),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: tc.muted),
        ),
      ],
    );
  }
}

class _QuickSurahChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickSurahChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলগুলোর মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    return ActionChip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      avatar: Icon(Icons.menu_book, size: 22, color: cs.primary),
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
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলগুলোর মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    // রং থিম থেকে আসে — ডার্ক মোডে থিম নিজেই হালকা রং দেয়।
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 36,
                color: tc.deepPrimary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
