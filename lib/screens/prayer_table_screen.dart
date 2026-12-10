import 'package:material_ui/material_ui.dart';

import '../services/prayer_api.dart';
import '../services/prayer_cache.dart';
import '../services/praytimes.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// নামাজের সময়সূচি — তারিখ বাছাই, সপ্তাহের ভিউ, মাসের টেবিল,
/// রমজানে সেহরি/ইফতারের তালিকা। ইন্টারনেট না থাকলে শেষ আনা মাসের
/// ক্যাশ দেখায়, আর তাও না থাকলে অফলাইন হিসাব দেখায়।
class PrayerTableScreen extends StatefulWidget {
  const PrayerTableScreen({super.key});

  @override
  State<PrayerTableScreen> createState() => _PrayerTableScreenState();
}

class _PrayerTableScreenState extends State<PrayerTableScreen>
    with SingleTickerProviderStateMixin {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  late final TabController _tabs;
  late PrayerPlace _place;
  int _method = 1;
  int _school = 1;

  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _pickedDate;
  PrayerDay? _pickedDay;
  List<PrayerDay>? _monthDays;
  String _source = ''; // online | cache | offline
  bool _loading = true;
  String? _error;

  List<PrayerDay>? _ramadanDays;
  bool _ramadanLoading = true;
  String? _ramadanNote;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _place = PrayerPlace.current();
    _method = StorageService.calcMethodId();
    _school = StorageService.asrSchool();
    _loadMonth();
    _loadRamadan();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  /// মাসের দিনগুলো আনা: প্রথমে API, না হলে ক্যাশ, না হলে অফলাইন হিসাব।
  Future<List<PrayerDay>> _monthData(int year, int month) async {
    try {
      final days = await PrayerApi.fetchMonthForPlace(
        _place,
        year,
        month,
        method: _method,
        school: _school,
      );
      await PrayerMonthCache.saveMonth(_place.cacheKey, year, month, days);
      _source = 'online';
      return days;
    } on PrayerApiException {
      final cached = await PrayerMonthCache.loadMonth(
        _place.cacheKey,
        year,
        month,
      );
      if (cached != null) {
        _source = 'cache';
        return cached;
      }
      _source = 'offline';
      return _offlineMonth(year, month);
    }
  }

  List<PrayerDay> _offlineMonth(int year, int month) {
    final (lat, lon) = _place.coords;
    final tz = DateTime.now().timeZoneOffset.inMinutes / 60;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return List.generate(daysInMonth, (i) {
      final date = DateTime(year, month, i + 1);
      final t = PrayTimes.compute(
        date: date,
        latitude: lat,
        longitude: lon,
        timeZone: tz,
        method: _method,
        asrFactor: _school == 1 ? 2 : 1,
      );
      return PrayerDay.fromOffline(date, t);
    });
  }

  Future<void> _loadMonth() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final days = await _monthData(_focusedMonth.year, _focusedMonth.month);
      if (!mounted) return;
      setState(() {
        _monthDays = days;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'সময়সূচি আনা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';
        _loading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _pickedDate ?? DateTime.now(),
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2030, 12, 31),
      helpText: 'তারিখ বেছে নিন',
    );
    if (picked == null) return;
    setState(() {
      _pickedDate = picked;
      _pickedDay = null;
    });
    try {
      final day = await PrayerApi.fetchDayForPlace(
        _place,
        picked,
        method: _method,
        school: _school,
      );
      if (!mounted) return;
      setState(() => _pickedDay = day);
    } on PrayerApiException {
      // অফলাইনে ওই দিনের হিসাব দেখানো হয়।
      final (lat, lon) = _place.coords;
      final tz = DateTime.now().timeZoneOffset.inMinutes / 60;
      final t = PrayTimes.compute(
        date: picked,
        latitude: lat,
        longitude: lon,
        timeZone: tz,
        method: _method,
        asrFactor: _school == 1 ? 2 : 1,
      );
      if (!mounted) return;
      setState(() => _pickedDay = PrayerDay.fromOffline(picked, t));
    }
  }

  Future<void> _loadRamadan() async {
    setState(() {
      _ramadanLoading = true;
      _ramadanNote = null;
    });
    try {
      final hijriAdj = StorageService.hijriAdjustment();
      final todayHijri = await PrayerApi.fetchHijriDate(
        DateTime.now(),
        adjustment: hijriAdj,
      );
      var hijriYear = todayHijri.year;
      // এই বছরের রমজান শেষ হয়ে গেলে আগামী বছরের রমজান দেখানো হয়।
      if (todayHijri.month > 9 ||
          (todayHijri.month == 9 && todayHijri.day > 29)) {
        hijriYear += 1;
      }
      final start = await PrayerApi.fetchGregorianFromHijri(
        day: 1,
        month: 9,
        year: hijriYear,
      );
      final months = <(int, int)>{(start.year, start.month)};
      final endGuess = start.add(const Duration(days: 30));
      months.add((endGuess.year, endGuess.month));
      final all = <PrayerDay>[];
      for (final (y, m) in months) {
        all.addAll(await _monthData(y, m));
      }
      final ramadan = all
          .where((d) => d.hijri?.month == 9 && d.hijri?.year == hijriYear)
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      if (!mounted) return;
      setState(() {
        _ramadanDays = ramadan;
        _ramadanLoading = false;
        _ramadanNote = 'রমজান $hijriYear হিজরি (আনুমানিক — চাঁদ দেখা সাপেক্ষে)';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _ramadanLoading = false;
        _ramadanNote = 'রমজানের তালিকা আনা যায়নি — ইন্টারনেট দেখে আবার চেষ্টা করুন।';
      });
    }
  }

  List<PrayerDay> _weekDays() {
    final days = _monthDays;
    if (days == null) return [];
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    return days
        .where(
          (d) =>
              !d.date.isBefore(start) &&
              d.date.isBefore(start.add(const Duration(days: 7))),
        )
        .toList();
  }

  Widget _sourceNote() {
    if (_source == 'cache') {
      return Card(
        color: _tc.accentLight,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'অফলাইন — শেষ আনা মাসের সময়সূচি দেখানো হচ্ছে।',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }
    if (_source == 'offline') {
      return Card(
        color: _tc.accentLight,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'অফলাইন হিসাব (আনুমানিক) — ইন্টারনেট ফিরলে সঠিক সময় দেখাবে।',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _dayRow(PrayerDay day, {bool highlight = false}) {
    final isToday = day.date.year == DateTime.now().year &&
        day.date.month == DateTime.now().month &&
        day.date.day == DateTime.now().day;
    return Card(
      color: isToday || highlight ? _cs.primaryContainer : null,
      margin: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              SabaqService.dateBn(day.date),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                for (final key in kPrayerKeys)
                  Text(
                    '${kPrayerNamesBn[key]} ${SabaqService.timeBn(day.times[key]!)}',
                    style: const TextStyle(fontSize: 17),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('নামাজের সময়সূচি'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'সপ্তাহ'),
            Tab(text: 'মাস'),
            Tab(text: 'রমজান'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildWeekTab(),
          _buildMonthTab(),
          _buildRamadanTab(),
        ],
      ),
    );
  }

  Widget _buildWeekTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'স্থান: ${_place.displayNameBn}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_today),
          label: const Text('তারিখ বেছে ওই দিনের সময় দেখুন'),
        ),
        if (_pickedDate != null) ...[
          const SizedBox(height: 12),
          if (_pickedDay == null)
            const Center(child: CircularProgressIndicator())
          else
            _dayRow(_pickedDay!, highlight: true),
        ],
        const SizedBox(height: 12),
        const SectionTitle('আগামী ৭ দিন'),
        _sourceNote(),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_error != null)
          ErrorView(message: _error!, onRetry: _loadMonth)
        else
          ..._weekDays().map((d) => _dayRow(d)),
      ],
    );
  }

  Widget _buildMonthTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: 'আগের মাস',
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month - 1,
                    );
                  });
                  _loadMonth();
                },
              ),
              Text(
                '${SabaqService.toBnDigits(_focusedMonth.month)} / '
                '${SabaqService.toBnDigits(_focusedMonth.year)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: 'পরের মাস',
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month + 1,
                    );
                  });
                  _loadMonth();
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _sourceNote(),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? ErrorView(message: _error!, onRetry: _loadMonth)
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        ...?_monthDays?.map((d) => _dayRow(d)),
                      ],
                    ),
        ),
      ],
    );
  }

  Widget _buildRamadanTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: _tc.accentLight,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'সেহরির শেষ সময় = ইমসাক (ফজরের প্রায় ১০ মিনিট আগে)। '
              'সতর্কতামূলক: ফজরের আগেই সেহরি শেষ করুন। '
              'ইফতার = মাগরিবের সময়।',
              style: TextStyle(fontSize: 17, height: 1.5),
            ),
          ),
        ),
        if (_ramadanNote != null) ...[
          const SizedBox(height: 8),
          Text(
            _ramadanNote!,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ],
        const SizedBox(height: 8),
        if (_ramadanLoading)
          const Center(child: CircularProgressIndicator())
        else if (_ramadanDays == null || _ramadanDays!.isEmpty)
          const Text(
            'এই মাসের রমজানের তালিকা পাওয়া যায়নি।',
            style: TextStyle(fontSize: 17),
          )
        else
          for (final d in _ramadanDays!)
            Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            SabaqService.dateBn(d.date),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'রমজান ${SabaqService.toBnDigits(d.hijri?.day ?? 0)}',
                            style: TextStyle(
                              fontSize: 16,
                              color: _tc.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'সেহরি শেষ ${SabaqService.timeBn(d.extra['Imsak'] ?? d.times['Fajr']!)}',
                          style: const TextStyle(fontSize: 17),
                        ),
                        Text(
                          'ইফতার ${SabaqService.timeBn(d.times['Maghrib']!)}',
                          style: const TextStyle(fontSize: 17),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
