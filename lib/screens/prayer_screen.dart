import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/cities.dart';
import '../services/audio_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_api.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  static const List<String> _prayerKeys = [
    'Fajr',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  ];
  static const Map<String, String> _prayerNamesBn = {
    'Fajr': 'ফজর',
    'Dhuhr': 'যোহর',
    'Asr': 'আসর',
    'Maghrib': 'মাগরিব',
    'Isha': 'এশা',
  };

  late CityInfo _city;
  PrayerDay? _day;
  String? _error;
  bool _loading = true;
  final Map<String, bool> _adhanOn = {};
  final Map<String, bool> _reminderOn = {};
  Timer? _timer;
  String _countdown = '';
  String _nextPrayer = '';
  double? _qiblaDegrees;
  bool _qiblaIsLive = false;
  String? _qiblaError;
  bool _qiblaLoading = false;

  @override
  void initState() {
    super.initState();
    _city = cityByEnglishName(StorageService.cityEn());
    for (final k in _prayerKeys) {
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

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final day = await PrayerApi.fetchTimings(
        city: _city.nameEn,
        country: _city.country,
      );
      if (!mounted) return;
      setState(() {
        _day = day;
        _loading = false;
      });
      _updateCountdown();
      await NotificationService.instance
          .schedulePrayerDay(day, _city, _adhanOn, _reminderOn);
    } on PrayerApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _updateCountdown() {
    final day = _day;
    if (day == null || !mounted) return;
    final now = DateTime.now();
    DateTime? nextTime;
    String? nextKey;
    for (final key in _prayerKeys) {
      final t = day.times[key]!;
      if (t.isAfter(now)) {
        nextTime = t;
        nextKey = key;
        break;
      }
    }
    String countdown;
    String nextName;
    if (nextTime != null) {
      countdown = _formatDuration(nextTime.difference(now));
      nextName = _prayerNamesBn[nextKey]!;
    } else {
      // All of today's prayers have passed: next is tomorrow's Fajr,
      // approximated as today's Fajr + 24 hours (times shift ~1 min/day).
      final tomorrowFajr = day.times['Fajr']!.add(const Duration(days: 1));
      countdown = _formatDuration(tomorrowFajr.difference(now));
      nextName = 'ফজর (আগামীকাল, আনুমানিক)';
    }
    setState(() {
      _countdown = countdown;
      _nextPrayer = nextName;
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

  Future<void> _changeCity(CityInfo city) async {
    await StorageService.setCityEn(city.nameEn);
    setState(() => _city = city);
    await _load();
  }

  Future<void> _toggleAdhan(String key, bool value) async {
    await StorageService.setAdhanOn(key, value);
    setState(() => _adhanOn[key] = value);
    if (_day != null) {
      await NotificationService.instance
          .schedulePrayerDay(_day!, _city, _adhanOn, _reminderOn);
    }
  }

  Future<void> _toggleReminder(String key, bool value) async {
    await StorageService.setReminderOn(key, value);
    setState(() => _reminderOn[key] = value);
    if (_day != null) {
      await NotificationService.instance
          .schedulePrayerDay(_day!, _city, _adhanOn, _reminderOn);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('নামাজের সময় ও আযান')),
      body: _loading
          ? const LoadingView(message: 'নামাজের সময় আনা হচ্ছে…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _buildBody(),
    );
  }

  Widget _buildBody() {
    final day = _day!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // City picker
          DropdownButtonFormField<CityInfo>(
            initialValue: _city,
            decoration: const InputDecoration(
              labelText: 'শহর',
              border: OutlineInputBorder(),
            ),
            items: kCities
                .map(
                  (c) => DropdownMenuItem<CityInfo>(
                    value: c,
                    child: Text(c.nameBn, style: const TextStyle(fontSize: 19)),
                  ),
                )
                .toList(),
            onChanged: (c) {
              if (c != null) _changeCity(c);
            },
          ),
          const SizedBox(height: 12),
          Text(
            'হিজরি: ${day.hijriDate}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),

          // Countdown
          Card(
            color: AppColors.green,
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
                ],
              ),
            ),
          ),
          const SectionTitle('আজকের নামাজের সময়'),
          ..._prayerKeys.map((key) {
            final time = day.times[key]!;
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
                          _prayerNamesBn[key]!,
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
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () async {
              try {
                await AudioService.instance.playAdhan();
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('আযান চালানো যায়নি। ইন্টারনেট দেখুন।'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.volume_up),
            label: const Text('আযান শুনুন'),
          ),
          const SizedBox(height: 8),
          const Text(
            'সময় আনুমানিক। জামাতের সময় আপনার মসজিদেরটা মানুন। '
            'আযান ও রিমাইন্ডার চালু করলে সময় হলে নোটিফিকেশন আসবে।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: AppColors.muted),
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
                      const Text(
                        '(ঢাকার দিক — আপনার অবস্থান জানা যায়নি)',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: AppColors.muted),
                      ),
                  ],
                  if (_qiblaError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _qiblaError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 17),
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
}
