import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/adhan_voices.dart';
import '../services/audio_service.dart';
import '../services/home_widget_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_api.dart';
import '../services/praytimes.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'adhan_schedule_screen.dart';
import 'perpetual_calendar_screen.dart';
import 'prayer_settings_screen.dart';
import 'prayer_table_screen.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  late PrayerPlace _place;
  PrayerDay? _day; // কাঁচা (API/অফলাইন) সময়
  PrayerDay? _displayDay; // হাতে সমন্বয় প্রয়োগ করা সময়
  String? _error;
  bool _loading = true;
  bool _offline = false;
  bool _tomorrowApproximate = false;
  final Map<String, bool> _adhanOn = {};
  final Map<String, bool> _reminderOn = {};
  Timer? _timer;
  String _countdown = '';
  String _nextPrayer = '';
  String _endCountdown = '';
  String _endLabel = '';
  String _jamaatCountdown = '';
  DateTime? _tomorrowFajr;
  String _hijriText = '';
  double? _qiblaDegrees;
  bool _qiblaIsLive = false;
  String? _qiblaError;
  bool _qiblaLoading = false;

  @override
  void initState() {
    super.initState();
    _place = PrayerPlace.current();
    for (final k in kPrayerKeys) {
      _adhanOn[k] = StorageService.adhanOn(k);
      _reminderOn[k] = StorageService.reminderOn(k);
    }
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateCountdown(),
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _method => StorageService.calcMethodId();
  int get _school => StorageService.asrSchool();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _offline = false;
    });
    _place = PrayerPlace.current();
    PrayerDay? day;
    try {
      day = await PrayerApi.fetchDayForPlace(
        _place,
        DateTime.now(),
        method: _method,
        school: _school,
      );
    } on PrayerApiException {
      // ইন্টারনেট নেই — অফলাইন হিসাব (আনুমানিক)।
      try {
        final (lat, lon) = _place.coords;
        final tz = DateTime.now().timeZoneOffset.inMinutes / 60;
        final t = PrayTimes.compute(
          date: DateTime.now(),
          latitude: lat,
          longitude: lon,
          timeZone: tz,
          method: _method,
          asrFactor: _school == 1 ? 2 : 1,
        );
        day = PrayerDay.fromOffline(DateTime.now(), t);
        _offline = true;
      } on Exception catch (_) {
        if (!mounted) return;
        setState(() {
          _error = 'নামাজের সময় আনা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';
          _loading = false;
        });
        return;
      }
    }
    if (!mounted) return;
    final display = day.adjusted(StorageService.allTimeAdjustments());
    String hijriText = day.hijriDate;
    if (hijriText.isEmpty) {
      try {
        final h = await PrayerApi.fetchHijriDate(
          DateTime.now(),
          adjustment: StorageService.hijriAdjustment(),
        );
        hijriText = '${h.day}-${h.month}-${h.year}';
      } catch (_) {
        hijriText = '';
      }
    }
    setState(() {
      _day = day;
      _displayDay = display;
      _hijriText = hijriText;
      _loading = false;
    });
    _updateCountdown();
    await NotificationService.instance.schedulePrayerDay(
      day,
      _place,
      _adhanOn,
      _reminderOn,
    );
    unawaited(_loadTomorrowFajr());
    unawaited(_updateHomeWidget());
  }

  /// আগামীকালের ফজরের সঠিক সময় API থেকে আনা (আনুমানিক +২৪ ঘণ্টা নয়)।
  Future<void> _loadTomorrowFajr() async {
    final today = _day;
    if (today == null) return;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    try {
      final day = await PrayerApi.fetchDayForPlace(
        _place,
        tomorrow,
        method: _method,
        school: _school,
      );
      if (!mounted) return;
      setState(() {
        _tomorrowFajr = day.times['Fajr']!.add(
          Duration(minutes: StorageService.timeAdjustment('Fajr')),
        );
        _tomorrowApproximate = false;
      });
      _updateCountdown();
    } catch (_) {
      // API না পেলে আগের আনুমানিক নিয়ম (+২৪ ঘণ্টা) — স্ক্রিনে জানানো হয়।
      if (!mounted) return;
      setState(() {
        _tomorrowFajr = today.times['Fajr']!.add(const Duration(days: 1));
        _tomorrowApproximate = true;
      });
    }
  }

  Future<void> _updateHomeWidget() async {
    final display = _displayDay;
    if (display == null) return;
    final now = DateTime.now();
    // আজকের সবক — উইজেটে পরের নামাজের সাথে দেখানো হয় (ধাপ ২ ব্যাচ ২)।
    final sabaq = SabaqService.todaySabaq();
    final sabaqBn =
        'আজকের সবক: সূরা ${sabaq.banglaName}';
    for (final key in kPrayerKeys) {
      final t = display.times[key]!;
      if (t.isAfter(now)) {
        await HomeWidgetService.update(
          nextPrayerBn: kPrayerNamesBn[key]!,
          nextTimeBn: SabaqService.timeBn(t),
          countdownBn: _countdown,
          cityBn: _place.displayNameBn,
          sabaqBn: sabaqBn,
          nextPrayerEpochMillis: t.millisecondsSinceEpoch,
        );
        return;
      }
    }
    if (_tomorrowFajr != null) {
      await HomeWidgetService.update(
        nextPrayerBn: 'ফজর (আগামীকাল)',
        nextTimeBn: SabaqService.timeBn(_tomorrowFajr!),
        countdownBn: _countdown,
        cityBn: _place.displayNameBn,
        sabaqBn: sabaqBn,
        nextPrayerEpochMillis: _tomorrowFajr!.millisecondsSinceEpoch,
      );
    }
  }

  void _updateCountdown() {
    final day = _displayDay;
    if (day == null || !mounted) return;
    final now = DateTime.now();
    DateTime? nextTime;
    String? nextKey;
    String? currentKey;
    for (final key in kPrayerKeys) {
      final t = day.times[key]!;
      if (t.isAfter(now)) {
        nextTime = t;
        nextKey = key;
        break;
      }
      currentKey = key;
    }
    String countdown;
    String nextName;
    if (nextTime != null) {
      countdown = _formatDuration(nextTime.difference(now));
      nextName = kPrayerNamesBn[nextKey]!;
    } else if (_tomorrowFajr != null) {
      countdown = _formatDuration(_tomorrowFajr!.difference(now));
      nextName = _tomorrowApproximate
          ? 'ফজর (আগামীকাল, আনুমানিক)'
          : 'ফজর (আগামীকাল)';
    } else {
      countdown = '';
      nextName = '';
    }
    // এই ওয়াক্ত শেষ হতে বাকি।
    String endCountdown = '';
    String endLabel = '';
    if (currentKey != null) {
      final end = day.endOf(currentKey);
      if (end.isAfter(now)) {
        endCountdown = _formatDuration(end.difference(now));
        endLabel = '${kPrayerNamesBn[currentKey]} শেষ হতে বাকি';
      }
    }
    // জামাতের কাউন্টডাউন (বসানো থাকলে, আজকের জামাত এখনো বাকি থাকলে)।
    String jamaatCountdown = '';
    if (nextKey != null) {
      final jamaat = StorageService.jamaatTime(nextKey);
      if (jamaat.isNotEmpty) {
        final parts = jamaat.split(':');
        final jt = DateTime(
          now.year,
          now.month,
          now.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );
        if (jt.isAfter(now)) {
          jamaatCountdown =
              '${kPrayerNamesBn[nextKey]} জামাত পর্যন্ত বাকি: '
              '${_formatDuration(jt.difference(now))}';
        }
      }
    }
    setState(() {
      _countdown = countdown;
      _nextPrayer = nextName;
      _endCountdown = endCountdown;
      _endLabel = endLabel;
      _jamaatCountdown = jamaatCountdown;
    });
  }

  String _formatDuration(Duration d) {
    final hh = d.inHours.toString().padLeft(2, '0');
    final mm = (d.inMinutes % 60).toString().padLeft(2, '0');
    final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '${SabaqService.toBnDigitsStr(hh)}:'
        '${SabaqService.toBnDigitsStr(mm)}:'
        '${SabaqService.toBnDigitsStr(ss)}';
  }

  Future<void> _toggleAdhan(String key, bool value) async {
    await StorageService.setAdhanOn(key, value);
    setState(() => _adhanOn[key] = value);
    if (_day != null) {
      await NotificationService.instance.schedulePrayerDay(
        _day!,
        _place,
        _adhanOn,
        _reminderOn,
      );
    }
  }

  Future<void> _toggleReminder(String key, bool value) async {
    await StorageService.setReminderOn(key, value);
    setState(() => _reminderOn[key] = value);
    if (_day != null) {
      await NotificationService.instance.schedulePrayerDay(
        _day!,
        _place,
        _adhanOn,
        _reminderOn,
      );
    }
  }

  Future<void> _findQibla() async {
    setState(() {
      _qiblaLoading = true;
      _qiblaDegrees = null;
      _qiblaError = null;
      _qiblaIsLive = false;
    });
    final pos = await LocationService.currentPosition();
    if (pos == null) {
      if (!mounted) return;
      setState(() {
        _qiblaLoading = false;
        _qiblaDegrees = LocationService.dhakaQiblaDegrees;
        _qiblaIsLive = false;
        _qiblaError = 'অবস্থানের অনুমতি পাওয়া যায়নি — ঢাকার দিক দেখানো হচ্ছে।';
      });
      return;
    }
    try {
      final dir = await PrayerApi.fetchQiblaDirection(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
      if (!mounted) return;
      setState(() {
        _qiblaLoading = false;
        _qiblaDegrees = dir;
        _qiblaIsLive = true;
      });
    } on PrayerApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _qiblaLoading = false;
        _qiblaError = e.message;
      });
    }
  }

  void _open(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('নামাজের সময় ও আযান'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'নামাজের সেটিংস',
            onPressed: () => _open(const PrayerSettingsScreen()),
          ),
        ],
      ),
      body: _loading
          ? const LoadingView(message: 'নামাজের সময় আনা হচ্ছে…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _buildBody(),
    );
  }

  Widget _buildBody() {
    final day = _displayDay!;
    final raw = _day!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // স্থান + পদ্ধতি
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.place, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _place.displayNameBn,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _place.mode == 'gps'
                              ? 'GPS অবস্থান অনুযায়ী'
                              : _place.mode == 'district'
                                  ? 'জেলা অনুযায়ী'
                                  : 'শহর অনুযায়ী',
                          style: TextStyle(
                            fontSize: 16,
                            color: _tc.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _open(const PrayerSettingsScreen()),
                    child: const Text('বদলান', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_hijriText.isNotEmpty)
            Text(
              'হিজরি: $_hijriText (আনুমানিক)',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          if (_offline) ...[
            const SizedBox(height: 8),
            Card(
              color: _tc.accentLight,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'অফলাইন হিসাব (আনুমানিক) — ইন্টারনেট নেই, তাই ফোনের '
                  'ভেতরে হিসাব করা সময় দেখানো হচ্ছে। ইন্টারনেট ফিরলে '
                  'সঠিক সময় দেখাবে।',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Countdown
          Card(
            color: _cs.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'পরের নামাজ: $_nextPrayer',
                    style: const TextStyle(fontSize: 21, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _countdown,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (_endCountdown.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '$_endLabel: $_endCountdown',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                  if (_jamaatCountdown.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _jamaatCountdown,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SectionTitle('আজকের নামাজের সময়'),
          ...kPrayerKeys.map((key) {
            final time = day.times[key]!;
            final end = day.endOf(key);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          kPrayerNamesBn[key]!,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          SabaqService.timeBnWithPeriod(time),
                          style: const TextStyle(fontSize: 20),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'শেষ: ${SabaqService.timeBnWithPeriod(end)}',
                          style: TextStyle(
                            fontSize: 16,
                            color: _tc.muted,
                          ),
                        ),
                        if (StorageService.jamaatTime(key).isNotEmpty)
                          Text(
                            'জামাত ${StorageService.jamaatTime(key)}',
                            style: TextStyle(
                              fontSize: 16,
                              color: _tc.muted,
                            ),
                          ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('আযান', style: TextStyle(fontSize: 18)),
                        Switch(
                          value: _adhanOn[key] ?? false,
                          onChanged: (v) => _toggleAdhan(key, v),
                        ),
                        const Text('রিমাইন্ডার', style: TextStyle(fontSize: 18)),
                        Switch(
                          value: _reminderOn[key] ?? false,
                          onChanged: (v) => _toggleReminder(key, v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

          // শুরু ও শেষ সময় (§২.৩)
          const SectionTitle('শুরু ও শেষ সময়'),
          _infoRow('সূর্যোদয়', raw.extra['Sunrise']),
          _infoRow('সূর্যাস্ত', raw.extra['Sunset']),
          _infoRow('ইমসাক (সেহরির শেষ)', raw.extra['Imsak']),
          _infoRow('মধ্যরাত', raw.extra['Midnight']),
          _infoRow('রাতের প্রথম তৃতীয়াংশ', raw.extra['Firstthird']),
          _infoRow('রাতের শেষ তৃতীয়াংশ', raw.extra['Lastthird']),
          _infoRow('ইশরাক', raw.ishraq,
              note: 'সূর্যোদয়ের ১৫ মিনিট পর থেকে'),
          _infoRow('তাহাজ্জুদ শেষ', raw.tahajjudEnd,
              note: 'ফজর শুরু হলে তাহাজ্জুদের সময় শেষ'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'চাশত: ইশরাকের পর থেকে দ্বিপ্রহরের ৫ মিনিট আগ পর্যন্ত।\n'
                'আউয়াবীন: মাগরিবের পর থেকে এশা পর্যন্ত।\n'
                'যাওয়াল (দ্বিপ্রহর): যোহরের প্রায় ৫ মিনিট আগে।',
                style: TextStyle(fontSize: 17, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            color: const Color(0xFFFDECEA),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'নিষিদ্ধ তিন সময় — এই সময়ে নামাজ পড়া যায় না',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _cs.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _forbiddenRow('সূর্যোদয়ের সময়', raw.extra['Sunrise']),
                  _forbiddenRow(
                    'দ্বিপ্রহর (যাওয়াল)',
                    day.times['Dhuhr']!
                        .subtract(const Duration(minutes: 5)),
                  ),
                  _forbiddenRow('সূর্যাস্তের সময়', raw.extra['Sunset']),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // অন্য স্ক্রিনের বোতাম
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _open(const PrayerTableScreen()),
                  child: const Text('সময়সূচি'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _open(const AdhanScheduleScreen()),
                  child: const Text('আজানের সময়সূচি'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _open(const PerpetualCalendarScreen()),
                  child: const Text('ক্যালেন্ডার'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () async {
              final ok = await AudioService.instance.playAdhan();
              if (!ok && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'এই আজানের অডিও এখনো যোগ করা হয়নি — সেটিংস '
                      'থেকে অন্য কণ্ঠ বেছে নিন।',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.volume_up),
            label: const Text('আযান শুনুন'),
          ),
          const SizedBox(height: 4),
          Text(
            'বর্তমান কণ্ঠ: '
            '${AdhanVoices.byId(StorageService.adhanVoiceId())?.banglaName ?? 'বর্তমান আজান (ডিফল্ট)'}'
            ' — সেটিংস থেকে বদলাতে পারেন।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 8),
          Text(
            'সময় আনুমানিক। জামাতের সময় আপনার মসজিদেরটা মানুন। '
            'আযান ও রিমাইন্ডার চালু করলে সময় হলে নোটিফিকেশন আসবে।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),

          // Qibla
          const SectionTitle('কিবলার দিক'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton(
                    onPressed: _qiblaLoading ? null : _findQibla,
                    child: const Text('আমার অবস্থান থেকে কিবলা দেখুন'),
                  ),
                  if (_qiblaLoading) ...[
                    const SizedBox(height: 12),
                    const Center(child: CircularProgressIndicator()),
                  ],
                  if (_qiblaDegrees != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'কাবা আপনার থেকে উত্তর দিক থেকে ঘড়ির কাঁটার দিকে '
                      '${_qiblaDegrees!.toStringAsFixed(1)}° কোণে।',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (!_qiblaIsLive)
                      Text(
                        '(ঢাকার দিক — আপনার অবস্থান জানা যায়নি)',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: _tc.muted),
                      ),
                  ],
                  if (_qiblaError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _qiblaError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _infoRow(String label, DateTime? time, {String? note}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 19)),
                  if (note != null)
                    Text(
                      note,
                      style: TextStyle(
                        fontSize: 15,
                        color: _tc.muted,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              time == null ? '—' : SabaqService.timeBnWithPeriod(time),
              style: const TextStyle(fontSize: 19),
            ),
          ],
        ),
      ),
    );
  }

  Widget _forbiddenRow(String label, DateTime? time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 18,
              color: _cs.error,
            ),
          ),
          Text(
            time == null ? '—' : SabaqService.timeBnWithPeriod(time),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _cs.error,
            ),
          ),
        ],
      ),
    );
  }
}
