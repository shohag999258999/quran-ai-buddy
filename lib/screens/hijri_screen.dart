import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/islamic_topics.dart';
import '../services/prayer_api.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'perpetual_calendar_screen.dart';

/// হিজরি ক্যালেন্ডার — আজকের হিজরি তারিখ (Aladhan API, আনুমানিক)
/// + ১২ মাসের নাম ও গুরুত্বপূর্ণ দিন।
class HijriScreen extends StatefulWidget {
  const HijriScreen({super.key});

  @override
  State<HijriScreen> createState() => _HijriScreenState();
}

class _HijriScreenState extends State<HijriScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  HijriDate? _today;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final date = await PrayerApi.fetchHijriDate(
        DateTime.now(),
        adjustment: StorageService.hijriAdjustment(),
      );
      if (!mounted) return;
      setState(() {
        _today = date;
        _loading = false;
      });
    } on PrayerApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('হিজরি ক্যালেন্ডার')),
      body: _loading
          ? const LoadingView(message: 'হিজরি তারিখ আনা হচ্ছে…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: _cs.primary,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Text(
                              'আজকের হিজরি তারিখ',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _today == null
                                  ? ''
                                  : '${SabaqService.toBnDigits(_today!.day)} '
                                      '${kHijriMonths[_today!.month - 1].banglaName} '
                                      '${SabaqService.toBnDigits(_today!.year)} হিজরি',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _today == null
                                  ? ''
                                  : '${SabaqService.dateBn(DateTime.now())} '
                                      '• ${_today!.monthEn} ${_today!.year} AH',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                const PerpetualCalendarScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: const Text('চিরস্থায়ী ক্যালেন্ডার দেখুন'),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      color: _tc.accentLight,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'আনুমানিক — হিজরি মাস চাঁদ দেখার উপর নির্ভরশীল, তাই তারিখ এক দিন '
                          'এদিক-সেদিক হতে পারে। রোজা/ঈদের সঠিক তারিখ স্থানীয় ঘোষণা দেখে নিন। '
                          '(সহিহ আল-বুখারি ১৯০৯)',
                          style: TextStyle(fontSize: 17, height: 1.5),
                        ),
                      ),
                    ),
                    const SectionTitle('১২ মাস'),
                    for (final month in kHijriMonths)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: _cs.primaryContainer,
                                child: Text(
                                  SabaqService.toBnDigits(month.number),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: _cs.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      month.banglaName,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (month.importantDay != null)
                                      Text(
                                        '${month.importantDay} (আনুমানিক)',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: _tc.muted,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      'ভিত্তি: কুরআন ৯:৩৬ — "আল্লাহর কাছে মাসের সংখ্যা বারোটি।" '
                      'প্রতিটা মাস ২৯ বা ৩০ দিনের হয়; হিজরি বছর প্রায় ৩৫৪ দিন।',
                      style: TextStyle(fontSize: 16, color: _tc.muted),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
    );
  }
}
