import 'package:material_ui/material_ui.dart';

import '../data/calc_methods.dart';
import '../data/cities.dart';
import '../data/districts.dart';
import '../services/location_service.dart';
import '../services/prayer_api.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// নামাজের সময়ের সেটিংস — অবস্থান, হিসাব পদ্ধতি, হাতে সমন্বয়,
/// জামাতের সময়, অ্যালার্মের সমন্বয়, হিজরি সমন্বয়।
class PrayerSettingsScreen extends StatefulWidget {
  const PrayerSettingsScreen({super.key});

  @override
  State<PrayerSettingsScreen> createState() => _PrayerSettingsScreenState();
}

class _PrayerSettingsScreenState extends State<PrayerSettingsScreen> {
  AppThemeColors get _tc => context.themeColors;
  String _mode = 'city';
  String _cityEn = 'Dhaka';
  String _districtEn = 'Dhaka';
  int _method = 1;
  int _school = 1;
  int _hijriAdj = 0;
  bool _gpsLoading = false;
  String? _gpsNote;
  final Map<String, int> _adjust = {};
  final Map<String, String> _jamaat = {};
  final Map<String, int> _alarmOffset = {};

  @override
  void initState() {
    super.initState();
    _mode = StorageService.locationMode();
    _cityEn = StorageService.cityEn();
    _districtEn = StorageService.districtEn();
    _method = StorageService.calcMethodId();
    _school = StorageService.asrSchool();
    _hijriAdj = StorageService.hijriAdjustment();
    for (final k in kPrayerKeys) {
      _adjust[k] = StorageService.timeAdjustment(k);
      _jamaat[k] = StorageService.jamaatTime(k);
      _alarmOffset[k] = StorageService.alarmOffset(k);
    }
  }

  Future<void> _setMode(String mode) async {
    await StorageService.setLocationMode(mode);
    setState(() => _mode = mode);
  }

  Future<void> _pickGps() async {
    setState(() {
      _gpsLoading = true;
      _gpsNote = null;
    });
    final pos = await LocationService.currentPosition();
    if (!mounted) return;
    setState(() => _gpsLoading = false);
    if (pos == null) {
      setState(() {
        _gpsNote = 'অবস্থান পাওয়া যায়নি — অনুমতি দিন বা জেলা বেছে নিন।';
      });
      return;
    }
    await StorageService.setGpsPosition(pos.latitude, pos.longitude);
    final nearest = nearestDistrict(pos.latitude, pos.longitude);
    setState(() {
      _gpsNote = 'অবস্থান পাওয়া গেছে — সবচেয়ে কাছের জেলা ${nearest.nameBn}।';
    });
    await _setMode('gps');
  }

  Future<void> _pickJamaat(String key) async {
    final now = TimeOfDay.now();
    final current = _jamaat[key]!;
    final initial = current.isEmpty
        ? now
        : TimeOfDay(
            hour: int.parse(current.split(':')[0]),
            minute: int.parse(current.split(':')[1]),
          );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: '${kPrayerNamesBn[key]} জামাতের সময় বেছে নিন',
    );
    if (picked == null) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    await StorageService.setJamaatTime(key, value);
    setState(() => _jamaat[key] = value);
  }

  Future<void> _clearJamaat(String key) async {
    await StorageService.setJamaatTime(key, '');
    setState(() => _jamaat[key] = '');
  }

  Widget _stepperRow({
    required String label,
    required String valueText,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
    String? hint,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 19)),
                  if (hint != null)
                    Text(
                      hint,
                      style: TextStyle(
                        fontSize: 15,
                        color: _tc.muted,
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: onMinus,
              tooltip: 'কমান',
            ),
            Text(
              valueText,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: onPlus,
              tooltip: 'বাড়ান',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('নামাজের সময়ের সেটিংস')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('অবস্থান'),
          Card(
            child: RadioGroup<String>(
              groupValue: _mode,
              onChanged: (v) {
                if (v != null) _setMode(v);
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('শহর বেছে নিন', style: TextStyle(fontSize: 19)),
                    value: 'city',
                  ),
                  RadioListTile<String>(
                    title: const Text('জেলা বেছে নিন (৬৪ জেলা)', style: TextStyle(fontSize: 19)),
                    value: 'district',
                  ),
                  RadioListTile<String>(
                    title: const Text('GPS — আমার অবস্থান', style: TextStyle(fontSize: 19)),
                    value: 'gps',
                  ),
                ],
              ),
            ),
          ),
          if (_mode == 'city')
            DropdownButtonFormField<CityInfo>(
              initialValue: cityByEnglishName(_cityEn),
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
              onChanged: (c) async {
                if (c == null) return;
                await StorageService.setCityEn(c.nameEn);
                setState(() => _cityEn = c.nameEn);
              },
            ),
          if (_mode == 'district')
            DropdownButtonFormField<DistrictInfo>(
              initialValue: districtByEnglishName(_districtEn) ?? kDistricts.first,
              decoration: const InputDecoration(
                labelText: 'জেলা',
                border: OutlineInputBorder(),
              ),
              items: kDistricts
                  .map(
                    (d) => DropdownMenuItem<DistrictInfo>(
                      value: d,
                      child: Text(
                        '${d.nameBn} (${d.divisionBn})',
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (d) async {
                if (d == null) return;
                await StorageService.setDistrictEn(d.nameEn);
                setState(() => _districtEn = d.nameEn);
              },
            ),
          if (_mode == 'gps') ...[
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _gpsLoading ? null : _pickGps,
              icon: const Icon(Icons.my_location),
              label: const Text('আমার অবস্থান ধরুন'),
            ),
            if (_gpsNote != null) ...[
              const SizedBox(height: 8),
              Text(_gpsNote!, style: const TextStyle(fontSize: 17)),
            ],
            if (StorageService.gpsLat() != 0)
              Text(
                'সংরক্ষিত অবস্থান: ${StorageService.gpsLat().toStringAsFixed(4)}, '
                '${StorageService.gpsLon().toStringAsFixed(4)}',
                style: TextStyle(fontSize: 16, color: _tc.muted),
              ),
          ],
          const SizedBox(height: 8),
          const SectionTitle('হিসাব পদ্ধতি'),
          DropdownButtonFormField<CalcMethod>(
            initialValue: calcMethodById(_method),
            decoration: const InputDecoration(
              labelText: 'হিসাব পদ্ধতি',
              border: OutlineInputBorder(),
            ),
            items: kCalcMethods
                .map(
                  (m) => DropdownMenuItem<CalcMethod>(
                    value: m,
                    child: Text(m.nameBn, style: const TextStyle(fontSize: 19)),
                  ),
                )
                .toList(),
            onChanged: (m) async {
              if (m == null) return;
              await StorageService.setCalcMethodId(m.id);
              setState(() => _method = m.id);
            },
          ),
          const SizedBox(height: 8),
          Text(
            calcMethodById(_method).detailBn,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: _school,
            decoration: const InputDecoration(
              labelText: 'আসরের নিয়ম',
              border: OutlineInputBorder(),
            ),
            items: kAsrSchools.entries
                .map(
                  (e) => DropdownMenuItem<int>(
                    value: e.key,
                    child: Text(e.value, style: const TextStyle(fontSize: 19)),
                  ),
                )
                .toList(),
            onChanged: (v) async {
              if (v == null) return;
              await StorageService.setAsrSchool(v);
              setState(() => _school = v);
            },
          ),
          const SizedBox(height: 8),
          const SectionTitle('হাতে সময় সমন্বয়'),
          Text(
            'আপনার মসজিদের সময়ের সাথে মেলাতে প্রতিটা ওয়াক্তে মিনিট '
            'যোগ/বিয়োগ করুন। (−৩০ থেকে +৩০ মিনিট)',
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 8),
          for (final key in kPrayerKeys)
            _stepperRow(
              label: kPrayerNamesBn[key]!,
              valueText: _adjust[key]! == 0
                  ? '±০'
                  : _adjust[key]! > 0
                      ? '+${_adjust[key]} মি.'
                      : '${_adjust[key]} মি.',
              onMinus: () async {
                final v = (_adjust[key]! - 1).clamp(-30, 30);
                await StorageService.setTimeAdjustment(key, v);
                setState(() => _adjust[key] = v);
              },
              onPlus: () async {
                final v = (_adjust[key]! + 1).clamp(-30, 30);
                await StorageService.setTimeAdjustment(key, v);
                setState(() => _adjust[key] = v);
              },
            ),
          const SectionTitle('জামাতের সময়'),
          Text(
            'আপনার মসজিদের জামাতের সময় বসান — নামাজের স্ক্রিনে '
            'জামাত পর্যন্ত কাউন্টডাউন দেখাবে।',
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 8),
          for (final key in kPrayerKeys)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(
                  kPrayerNamesBn[key]!,
                  style: const TextStyle(fontSize: 19),
                ),
                subtitle: Text(
                  _jamaat[key]!.isEmpty
                      ? 'বসানো হয়নি'
                      : 'জামাত ${_jamaat[key]}',
                  style: const TextStyle(fontSize: 16),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_jamaat[key]!.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'মুছুন',
                        onPressed: () => _clearJamaat(key),
                      ),
                    ElevatedButton(
                      onPressed: () => _pickJamaat(key),
                      child: const Text('বসান'),
                    ),
                  ],
                ),
              ),
            ),
          const SectionTitle('অ্যালার্মের সময় সমন্বয়'),
          Text(
            'আজানের অ্যালার্ম ওয়াক্তের সময় থেকে কত মিনিট আগে/পরে '
            'বাজবে। (০ = ঠিক ওয়াক্তের সময়)',
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 8),
          for (final key in kPrayerKeys)
            _stepperRow(
              label: '${kPrayerNamesBn[key]} আজান',
              valueText: _alarmOffset[key]! == 0
                  ? 'সময়মতো'
                  : _alarmOffset[key]! > 0
                      ? '+${_alarmOffset[key]} মি. পরে'
                      : '${_alarmOffset[key]} মি. আগে',
              onMinus: () async {
                final v = (_alarmOffset[key]! - 1).clamp(-30, 30);
                await StorageService.setAlarmOffset(key, v);
                setState(() => _alarmOffset[key] = v);
              },
              onPlus: () async {
                final v = (_alarmOffset[key]! + 1).clamp(-30, 30);
                await StorageService.setAlarmOffset(key, v);
                setState(() => _alarmOffset[key] = v);
              },
            ),
          const SectionTitle('হিজরি তারিখ সমন্বয়'),
          _stepperRow(
            label: 'হিজরি তারিখ',
            valueText: _hijriAdj == 0
                ? 'সমন্বয় নেই'
                : _hijriAdj > 0
                    ? '+$_hijriAdj দিন'
                    : '$_hijriAdj দিন',
            hint: 'চাঁদ দেখা অনুযায়ী তারিখ এক দিন এদিক-সেদিক হলে বদলান।',
            onMinus: () async {
              final v = (_hijriAdj - 1).clamp(-1, 1);
              await StorageService.setHijriAdjustment(v);
              setState(() => _hijriAdj = v);
            },
            onPlus: () async {
              final v = (_hijriAdj + 1).clamp(-1, 1);
              await StorageService.setHijriAdjustment(v);
              setState(() => _hijriAdj = v);
            },
          ),
          const SizedBox(height: 8),
          Text(
            'সেটিংস বদলালে নামাজের স্ক্রিনে ফিরে গেলে নতুন সময় '
            'দেখাবে। সময় আনুমানিক — জামাতের সময় আপনার মসজিদেরটা মানুন।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
