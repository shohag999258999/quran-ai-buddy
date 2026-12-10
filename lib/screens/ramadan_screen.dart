import 'package:material_ui/material_ui.dart';

import '../data/important_days.dart';
import '../services/prayer_api.dart';
import '../services/sabaq_service.dart';
import '../theme.dart';
import 'prayer_table_screen.dart';

/// রমজান মোড — রোজার হিসাব, তারাবি, শেষ ১০ রাত, ঈদের প্রস্তুতি।
///
/// সব তথ্য যাচাই করা (উৎস: `islamic-topics/VERIFIED-CONTENT.md` §৬):
/// - রোজা ফরজ: কুরআন ২:১৮৩–১৮৫, ২:১৮৭।
/// - ইফতারের দোয়া: সুনান আবি দাউদ ২৩৫৭ (হাসান)। "আল্লাহুম্মা লাকা
///   সুমতু" দঈফ (আবু দাউদ ২৩৫৮) — নবীজির দোয়া হিসেবে শেখানো হয় না।
/// - কদর: সহিহ আল-বুখারি ২০১৪, ২০১৭; কদরের দোয়া তিরমিজি ৩৫১৩;
///   সূরা আল-কদর ৯৭:৩। ২৭ তারিখ নিশ্চিত করে বলা হয় না।
/// - তারাবি: কোনো নির্দিষ্ট সূরা তালিকা হাদিসে বাঁধা নেই; রাকাত
///   (৮ বনাম ২০) নিয়ে মতভেদ আছে — এক পক্ষ নেওয়া হয় না।
/// - সব তারিখ "আনুমানিক" — চাঁদ দেখা সাপেক্ষে (বুখারি ১৯০৯)।
class RamadanScreen extends StatefulWidget {
  const RamadanScreen({super.key});

  @override
  State<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends State<RamadanScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  bool _loading = true;
  String? _error;
  HijriDate? _hijri;
  DateTime? _nextRamadanStart;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final hijri = await PrayerApi.fetchHijriDate(
        DateTime.now(),
        adjustment: 0,
      );
      DateTime? nextStart;
      if (hijri.month != 9) {
        // পরের রমজানের ১ তারিখ (আনুমানিক)।
        final year = hijri.month > 9 ? hijri.year + 1 : hijri.year;
        nextStart = await PrayerApi.fetchGregorianFromHijri(
          day: 1,
          month: 9,
          year: year,
        );
      }
      if (!mounted) return;
      setState(() {
        _hijri = hijri;
        _nextRamadanStart = nextStart;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'হিজরি তারিখ আনা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';
        _loading = false;
      });
    }
  }

  bool get _isRamadan => _hijri != null && _hijri!.month == 9;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('রমজান মোড')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: LoadingView(message: 'হিজরি তারিখ আনছি…'),
            )
          else if (_error != null)
            ErrorView(message: _error!, onRetry: _load)
          else if (_isRamadan) ...[
            _ramadanNowCard(),
            const SizedBox(height: 12),
            _taraweehCard(),
            const SizedBox(height: 12),
            _lastTenNightsCard(),
            const SizedBox(height: 12),
            _eidPrepCard(),
          ] else ...[
            _ramadanComingCard(),
            const SizedBox(height: 12),
            _ramadanIntroCard(),
          ],
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'সেহরি ও ইফতারের সময়',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'সেহরি শেষ (ইমসাক) ও ইফতার (মাগরিব) সময়ের মাসিক তালিকা '
                    'নামাজের সময়সূচিতে আছে।',
                    style: TextStyle(fontSize: 17, height: 1.5),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrayerTableScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('সেহরি/ইফতারের মাসিক তালিকা দেখুন'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'সব তারিখ আনুমানিক — হিজরি মাস চাঁদ দেখার উপর নির্ভরশীল। '
            'বাংলাদেশের জন্য ইসলামিক ফাউন্ডেশনের ঘোষণাই চূড়ান্ত। '
            '(সহিহ আল-বুখারি ১৯০৯)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _ramadanNowCard() {
    final day = _hijri!.day;
    return Card(
      color: _cs.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'রমজান চলছে — আলহামদুলিল্লাহ',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'আজ রমজানের ${SabaqService.toBnDigits(day)} তারিখ (আনুমানিক)',
              style: const TextStyle(fontSize: 20, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'রোজা ফরজ করা হয়েছে — কুরআন ২:১৮৩। এই মাসেই কুরআন নাজিল '
              'হয়েছে (২:১৮৫)।',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ramadanComingCard() {
    final nextStart = _nextRamadanStart;
    final days = nextStart?.difference(
      DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
      ),
    ).inDays;
    return Card(
      color: _tc.accentLight,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'রমজান আসছে, ইনশাআল্লাহ',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (days != null && nextStart != null) ...[
              Text(
                'আনুমানিক ${SabaqService.toBnDigits(days)} দিন বাকি',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _cs.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '১ রমজান (আনুমানিক): ${SabaqService.dateBn(nextStart)}',
                style: const TextStyle(fontSize: 17),
              ),
            ],
            const SizedBox(height: 8),
            const Text(
              'রমজানের প্রস্তুতি এখন থেকে নিন — কুরআন পড়া, দোয়া ও '
              'তিলাওয়াতের অভ্যাস করুন।',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ramadanIntroCard() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'রমজান মাসে রোজা ফরজ — কুরআন ২:১৮৩–১৮৫। অসুস্থ ও মুসাফির পরে '
          'কাযা করবে। সুবহে সাদিক পর্যন্ত খাওয়া-পান করা যায়, সূর্যাস্ত '
          'পর্যন্ত রোজা পূর্ণ করতে হয় (কুরআন ২:১৮৭)।',
          style: TextStyle(fontSize: 18, height: 1.6),
        ),
      ),
    );
  }

  Widget _taraweehCard() {
    final day = _hijri!.day;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'তারাবির নামাজ',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'আজ রমজানের ${SabaqService.toBnDigits(day)} তারিখ — খতম '
              'তারাবিতে আজ ${SabaqService.toBnDigits(day)} নম্বর পারা '
              '(জুজ) পড়া হয়।',
              style: const TextStyle(fontSize: 18, height: 1.6),
            ),
            const SizedBox(height: 8),
            const Text(
              'তারাবিতে কোনো নির্দিষ্ট সূরা তালিকা হাদিসে বাঁধা নেই — '
              'যেকোনো সূরা পড়া যায়। সাধারণত ছোট সূরা বা কুরআন খতমের '
              'ধারাবাহিক তিলাওয়াত করা হয়।\n\n'
              'রাকাত নিয়ে মতভেদ আছে (কেউ ৮, কেউ ২০ পড়েন) — এই অ্যাপ এক '
              'পক্ষ নেয় না। আপনার মসজিদ যেভাবে পড়ায়, সেভাবে পড়ুন। '
              'তারাবি নফল/সুন্নত নামাজ, ফরজ নয়।',
              style: TextStyle(fontSize: 17, height: 1.6),
            ),
            const SizedBox(height: 8),
            const Text(
              'ইফতারের দোয়া (প্রথম লোকমার পরে):\n'
              '"যাহাবায যামাউ ওয়াবতাল্লাতিল উরুকু ওয়া সাবাতাল আজরু '
              'ইনশাআল্লাহ" — সুনান আবি দাউদ ২৩৫৭ (হাসান)।',
              style: TextStyle(fontSize: 17, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lastTenNightsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'শেষ ১০ রাতের আমল',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'লাইলাতুল কদর খুঁজতে হবে শেষ ১০ রাতের বেজোড় রাতে — ২১, ২৩, '
              '২৫, ২৭, ২৯। (সহিহ আল-বুখারি ২০১৭)\n\n'
              'কদরের রাত হাজার মাসের চেয়ে উত্তম (সূরা আল-কদর ৯৭:৩)। যে '
              'ঈমান ও সওয়াবের আশায় কদরে নামাজে দাঁড়াবে, তার আগের গুনাহ '
              'মাফ হবে। (সহিহ আল-বুখারি ২০১৪)\n\n'
              '২৭ তারিখকেই নিশ্চিত কদরের রাত বলা যাবে না — বেজোড় রাতগুলোতে '
              'খুঁজতে হবে।',
              style: TextStyle(fontSize: 17, height: 1.6),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _cs.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'কদরের রাতের দোয়া:\n'
                '"আল্লাহুম্মা ইন্নাকা আফুউন তুহিব্বুল আফওয়া ফা\'ফু আন্নি" '
                '— হে আল্লাহ! আপনি ক্ষমাশীল, ক্ষমা করতে ভালোবাসেন, তাই '
                'আমাকে ক্ষমা করুন।\n'
                '(জামি আত-তিরমিজি ৩৫১৩ — হাসান সহিহ)',
                style: TextStyle(
                  fontSize: 17,
                  height: 1.6,
                  color: _cs.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'শেষ ১০ রাতের আমল: বেশি নামাজ, কুরআন তিলাওয়াত, দোয়া। '
              'ইতিকাফের বিস্তারিত নিয়ম জানতে আলেমের সাথে কথা বলুন।',
              style: TextStyle(fontSize: 17, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _eidPrepCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ঈদের প্রস্তুতি',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'ঈদুল ফিতর — ১ শাওয়াল (চাঁদ দেখা সাপেক্ষে, আনুমানিক)।\n\n'
              'রমজানের শেষ দিনগুলোতে ঈদের প্রস্তুতি নিন — নতুন পোশাক, '
              'পরিবারের জন্য ঈদের আনন্দ, আর গরিব-দুঃখীদের কথা ভুলবেন না।',
              style: TextStyle(fontSize: 18, height: 1.6),
            ),
            const SizedBox(height: 8),
            Text(
              'গুরুত্বপূর্ণ দিনের তালিকায় ঈদের তারিখ (আনুমানিক) দেখুন — '
              '${kImportantDays.where((d) => d.nameBn.contains('ঈদ')).map((d) => d.nameBn).join(', ')}।',
              style: const TextStyle(fontSize: 17, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
