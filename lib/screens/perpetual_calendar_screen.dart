import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../data/bangla_calendar.dart';
import '../data/important_days.dart';
import '../data/islamic_topics.dart';
import '../services/prayer_api.dart';
import '../services/prayer_cache.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// চিরস্থায়ী ক্যালেন্ডার — মাসের গ্রিড, যেকোনো তারিখের
/// হিজরি/বাংলা/ইংরেজি রূপান্তর, হিজরি সমন্বয়, গুরুত্বপূর্ণ দিন।
class PerpetualCalendarScreen extends StatefulWidget {
  const PerpetualCalendarScreen({super.key});

  @override
  State<PerpetualCalendarScreen> createState() =>
      _PerpetualCalendarScreenState();
}

class _PerpetualCalendarScreenState extends State<PerpetualCalendarScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  HijriDate? _selectedHijri;
  bool _hijriLoading = false;
  int _hijriAdj = 0;

  /// গ্রেগরিয়ান দিন -> ওই দিনের হিজরি (মাসের গ্রিডে ছোট করে দেখাতে)।
  Map<String, HijriDate> _monthHijri = {};
  bool _monthLoading = false;

  List<({ImportantDay day, DateTime gregorian})> _upcoming = [];
  bool _importantLoading = true;

  @override
  void initState() {
    super.initState();
    _hijriAdj = StorageService.hijriAdjustment();
    _loadSelectedHijri();
    _loadMonthHijri();
    _loadImportantDays();
  }

  String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  Future<void> _loadSelectedHijri() async {
    setState(() => _hijriLoading = true);
    try {
      final h = await PrayerApi.fetchHijriDate(
        _selectedDay,
        adjustment: _hijriAdj,
      );
      if (!mounted) return;
      setState(() {
        _selectedHijri = h;
        _hijriLoading = false;
      });
    } on PrayerApiException {
      if (!mounted) return;
      setState(() => _hijriLoading = false);
    }
  }

  Future<void> _loadMonthHijri() async {
    setState(() => _monthLoading = true);
    try {
      final place = PrayerPlace.current();
      List<PrayerDay>? days;
      try {
        days = await PrayerApi.fetchMonthForPlace(
          place,
          _focusedDay.year,
          _focusedDay.month,
          method: StorageService.calcMethodId(),
          school: StorageService.asrSchool(),
        );
        await PrayerMonthCache.saveMonth(
          place.cacheKey,
          _focusedDay.year,
          _focusedDay.month,
          days,
        );
      } on PrayerApiException {
        days = await PrayerMonthCache.loadMonth(
          place.cacheKey,
          _focusedDay.year,
          _focusedDay.month,
        );
      }
      if (!mounted) return;
      final map = <String, HijriDate>{};
      if (days != null) {
        for (final d in days) {
          if (d.hijri != null) map[_dateKey(d.date)] = d.hijri!;
        }
      }
      setState(() {
        _monthHijri = map;
        _monthLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _monthLoading = false);
    }
  }

  Future<void> _loadImportantDays() async {
    setState(() => _importantLoading = true);
    try {
      final today = DateTime.now();
      final todayHijri = await PrayerApi.fetchHijriDate(
        today,
        adjustment: _hijriAdj,
      );
      final found = <({ImportantDay day, DateTime gregorian})>[];
      for (final d in kImportantDays) {
        for (final year in [todayHijri.year, todayHijri.year + 1]) {
          try {
            final g = await PrayerApi.fetchGregorianFromHijri(
              day: d.hijriDay,
              month: d.hijriMonth,
              year: year,
            );
            final gd = DateTime(g.year, g.month, g.day);
            if (!gd.isBefore(DateTime(today.year, today.month, today.day))) {
              found.add((day: d, gregorian: gd));
              break;
            }
          } on PrayerApiException {
            // এই দিনটি আনা যায়নি — বাদ দেওয়া হয়, বাকিগুলো দেখাবে।
          }
        }
      }
      found.sort((a, b) => a.gregorian.compareTo(b.gregorian));
      if (!mounted) return;
      setState(() {
        _upcoming = found;
        _importantLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _importantLoading = false);
    }
  }

  Future<void> _changeHijriAdj(int v) async {
    final next = v.clamp(-1, 1);
    await StorageService.setHijriAdjustment(next);
    setState(() => _hijriAdj = next);
    await _loadSelectedHijri();
    await _loadImportantDays();
  }

  @override
  Widget build(BuildContext context) {
    final bangla = banglaDateFromGregorian(_selectedDay);
    return Scaffold(
      appBar: AppBar(title: const Text('চিরস্থায়ী ক্যালেন্ডার')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TableCalendar(
            firstDay: DateTime(2026, 1, 1),
            lastDay: DateTime(2032, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
              _loadSelectedHijri();
            },
            onPageChanged: (focused) {
              setState(() => _focusedDay = focused);
              _loadMonthHijri();
            },
            calendarStyle: CalendarStyle(
              selectedDecoration: BoxDecoration(
                color: _cs.primary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: _cs.secondary,
                shape: BoxShape.circle,
              ),
            ),
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                final h = _monthHijri[_dateKey(day)];
                return _dayCell(day, h, false);
              },
              selectedBuilder: (context, day, focusedDay) {
                final h = _monthHijri[_dateKey(day)];
                return _dayCell(day, h, true);
              },
              todayBuilder: (context, day, focusedDay) {
                final h = _monthHijri[_dateKey(day)];
                return _dayCell(day, h, false, isToday: true);
              },
            ),
          ),
          if (_monthLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(child: CircularProgressIndicator()),
            ),
          const SizedBox(height: 12),
          Card(
            color: _cs.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    SabaqService.dateBn(_selectedDay),
                    style: const TextStyle(fontSize: 20, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  if (_hijriLoading)
                    const CircularProgressIndicator(color: Colors.white)
                  else if (_selectedHijri != null)
                    Text(
                      '${SabaqService.toBnDigits(_selectedHijri!.day)} '
                      '${kHijriMonths[_selectedHijri!.month - 1].banglaName} '
                      '${SabaqService.toBnDigits(_selectedHijri!.year)} হিজরি (আনুমানিক)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )
                  else
                    const Text(
                      'হিজরি তারিখ আনা যায়নি — ইন্টারনেট দেখুন।',
                      style: TextStyle(fontSize: 17, color: Colors.white),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    '${SabaqService.toBnDigits(bangla.day)} ${bangla.monthBn} '
                    '${SabaqService.toBnDigits(bangla.year)} বঙ্গাব্দ • '
                    '${kBanglaSeasons[bangla.month - 1]}কাল',
                    style: const TextStyle(fontSize: 17, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'হিজরি তারিখ সমন্বয় (চাঁদ দেখা অনুযায়ী)',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove),
                    tooltip: 'এক দিন কমান',
                    onPressed: () => _changeHijriAdj(_hijriAdj - 1),
                  ),
                  Text(
                    _hijriAdj == 0
                        ? '±০'
                        : _hijriAdj > 0
                            ? '+$_hijriAdj দিন'
                            : '$_hijriAdj দিন',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: 'এক দিন বাড়ান',
                    onPressed: () => _changeHijriAdj(_hijriAdj + 1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            color: _tc.accentLight,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'সব হিজরি তারিখ আনুমানিক — হিজরি মাস চাঁদ দেখার উপর '
                'নির্ভরশীল। বাংলাদেশের জন্য ইসলামিক ফাউন্ডেশনের '
                'ঘোষণাই চূড়ান্ত। (সহিহ আল-বুখারি ১৯০৯)',
                style: TextStyle(fontSize: 17, height: 1.5),
              ),
            ),
          ),
          const SectionTitle('গুরুত্বপূর্ণ দিন (আসন্ন)'),
          if (_importantLoading)
            const Center(child: CircularProgressIndicator())
          else if (_upcoming.isEmpty)
            const Text(
              'গুরুত্বপূর্ণ দিনের তালিকা আনা যায়নি — ইন্টারনেট দেখে আবার চেষ্টা করুন।',
              style: TextStyle(fontSize: 17),
            )
          else
            for (final item in _upcoming)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    item.day.nameBn,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${item.day.noteBn} (আনুমানিক)',
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: Text(
                    SabaqService.dateBn(item.gregorian),
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _dayCell(
    DateTime day,
    HijriDate? hijri,
    bool selected, {
    bool isToday = false,
  }) {
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: selected
            ? _cs.primary
            : isToday
                ? _tc.accentLight
                : null,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              SabaqService.toBnDigits(day.day),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : null,
              ),
            ),
            if (hijri != null)
              Text(
                SabaqService.toBnDigits(hijri.day),
                style: TextStyle(
                  fontSize: 13,
                  color: selected ? Colors.white70 : _tc.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
