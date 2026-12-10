import 'package:material_ui/material_ui.dart';

import '../data/adhan_voices.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_api.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// আজানের সময়সূচি — প্রতিটা ওয়াক্তের আজানের সময় (সমন্বয়সহ),
/// জামাতের সময়, ফজরের আলাদা আজান বাছাই।
///
/// নোট: আজান কণ্ঠ বাছাই আগেই আছে (সেটিংসে); এখানে শুধু প্রতিটা
/// ওয়াক্তের কণ্ঠ দেখা ও বদলানো যায় — নতুন করে বানানো হয়নি।
class AdhanScheduleScreen extends StatefulWidget {
  const AdhanScheduleScreen({super.key});

  @override
  State<AdhanScheduleScreen> createState() => _AdhanScheduleScreenState();
}

class _AdhanScheduleScreenState extends State<AdhanScheduleScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  PrayerDay? _day;
  String? _error;
  bool _loading = true;
  late PrayerPlace _place;
  final Map<String, bool> _adhanOn = {};
  final Map<String, String> _voiceFor = {};

  @override
  void initState() {
    super.initState();
    _place = PrayerPlace.current();
    for (final k in kPrayerKeys) {
      _adhanOn[k] = StorageService.adhanOn(k);
      _voiceFor[k] = StorageService.adhanVoiceForPrayer(k);
    }
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final day = await PrayerApi.fetchDayForPlace(
        _place,
        DateTime.now(),
        method: StorageService.calcMethodId(),
        school: StorageService.asrSchool(),
      );
      if (!mounted) return;
      setState(() {
        _day = day;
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

  DateTime _adhanTime(String key) {
    final day = _day!;
    final base = day.times[key]!.add(
      Duration(minutes: StorageService.timeAdjustment(key)),
    );
    return base.add(Duration(minutes: StorageService.alarmOffset(key)));
  }

  String _voiceName(String key) {
    final per = _voiceFor[key] ?? '';
    if (per.isEmpty) {
      return AdhanVoices.byId(StorageService.adhanVoiceId())?.banglaName ??
          'বর্তমান আজান (ডিফল্ট)';
    }
    return AdhanVoices.byId(per)?.banglaName ?? 'বর্তমান আজান (ডিফল্ট)';
  }

  Future<void> _toggleAdhan(String key, bool value) async {
    await StorageService.setAdhanOn(key, value);
    setState(() => _adhanOn[key] = value);
    if (_day != null) {
      final reminderOn = {
        for (final k in kPrayerKeys) k: StorageService.reminderOn(k),
      };
      await NotificationService.instance.schedulePrayerDay(
        _day!,
        _place,
        _adhanOn,
        reminderOn,
      );
    }
  }

  Future<void> _pickVoice(String key) async {
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${kPrayerNamesBn[key]} আজানের কণ্ঠ'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ''),
            child: Text(
              'সাধারণ কণ্ঠ ব্যবহার করুন '
              '(${AdhanVoices.byId(StorageService.adhanVoiceId())?.banglaName ?? 'ডিফল্ট'})',
              style: const TextStyle(fontSize: 18),
            ),
          ),
          for (final v in AdhanVoices.available)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, v.id),
              child: Text(
                '${v.banglaName} (${v.durationBn})',
                style: const TextStyle(fontSize: 18),
              ),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await StorageService.setAdhanVoiceForPrayer(key, picked);
    setState(() => _voiceFor[key] = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('আজানের সময়সূচি')),
      body: _loading
          ? const LoadingView(message: 'আজানের সময়সূচি আনা হচ্ছে…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _buildBody(),
    );
  }

  Widget _buildBody() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'স্থান: ${_place.displayNameBn} • ${SabaqService.dateBn(DateTime.now())}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          color: _tc.accentLight,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'আজানের সময় = নামাজের ওয়াক্তের সময় + আপনার বসানো সমন্বয়। '
              'নোটিফিকেশনের আজানের শব্দ ফোনের ভেতরে বান্ডেল করা আজানই '
              'বাজবে; এখানকার কণ্ঠ অ্যাপ খুলে শোনার জন্য।',
              style: TextStyle(fontSize: 17, height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final key in kPrayerKeys)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                        SabaqService.timeBnWithPeriod(_adhanTime(key)),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ওয়াক্ত ${SabaqService.timeBn(_day!.times[key]!)}'
                    '${StorageService.timeAdjustment(key) != 0 || StorageService.alarmOffset(key) != 0 ? ' • সমন্বয় ${StorageService.timeAdjustment(key) + StorageService.alarmOffset(key)} মি.' : ''}'
                    '${StorageService.jamaatTime(key).isNotEmpty ? ' • জামাত ${StorageService.jamaatTime(key)}' : ''}',
                    style: TextStyle(fontSize: 16, color: _tc.muted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('আযান', style: TextStyle(fontSize: 18)),
                      Switch(
                        value: _adhanOn[key] ?? false,
                        onChanged: (v) => _toggleAdhan(key, v),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickVoice(key),
                          child: Text(
                            'কণ্ঠ: ${_voiceName(key)}',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 16,
                              color: _cs.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () async {
            final ok = await AudioService.instance.playAdhan();
            if (!ok && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('এই আজানের অডিও এখনো যোগ করা হয়নি।'),
                ),
              );
            }
          },
          icon: const Icon(Icons.volume_up),
          label: const Text('আযান শুনুন'),
        ),
        const SizedBox(height: 8),
        Text(
          'ফজরের আজান আলাদা করে বদলাতে চাইলে উপরে ফজরের "কণ্ঠ" লাইনে '
          'ট্যাপ করুন। সময় আনুমানিক — জামাতের সময় আপনার মসজিদেরটা মানুন।',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: _tc.muted),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
