import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../services/location_service.dart';
import '../services/mosque_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// কাছের মসজিদ খোঁজা — ফোনের লোকেশন দিয়ে।
///
/// ফ্রি API (QuranGallery, ব্যাকআপ Overpass) — Google Places নয়।
/// তথ্য OpenStreetMap থেকে আসে — কোনো মসজিদ বাদ পড়তে পারে।
class MosqueFinderScreen extends StatefulWidget {
  const MosqueFinderScreen({super.key});

  @override
  State<MosqueFinderScreen> createState() => _MosqueFinderScreenState();
}

class _MosqueFinderScreenState extends State<MosqueFinderScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  bool _loading = false;
  String? _error;
  List<NearbyMosque> _mosques = [];
  double? _lat;
  double? _lon;
  int _radius = 5000;
  Map<String, dynamic>? _myMosque;

  @override
  void initState() {
    super.initState();
    _loadMyMosque();
  }

  void _loadMyMosque() {
    final raw = StorageService.myMosqueJson();
    if (raw != null) {
      try {
        setState(() => _myMosque = jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // খারাপ এন্ট্রি থাকলে চুপচাপ বাদ।
      }
    }
  }

  Future<void> _find() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final pos = await LocationService.currentPosition();
    if (pos == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'অবস্থান পাওয়া যায়নি। ফোনের লোকেশন (GPS) চালু করে '
            'অবস্থানের অনুমতি দিন।';
      });
      return;
    }
    final result = await MosqueService.nearby(
      latitude: pos.latitude,
      longitude: pos.longitude,
      radiusMeters: _radius,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _lat = pos.latitude;
      _lon = pos.longitude;
      _mosques = result.mosques;
      _error = result.error ??
          (result.mosques.isEmpty
              ? 'এই দূরত্বের মধ্যে কোনো মসজিদ পাওয়া যায়নি। দূরত্ব বাড়িয়ে '
                  'আবার চেষ্টা করুন।'
              : null);
    });
  }

  Future<void> _saveMyMosque(NearbyMosque m) async {
    await StorageService.setMyMosqueJson(
      jsonEncode({
        'name': m.name,
        'address': m.address,
        'lat': m.latitude,
        'lon': m.longitude,
      }),
    );
    _loadMyMosque();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${m.name} — আপনার মসজিদ হিসেবে সংরক্ষণ করা হয়েছে।')),
    );
  }

  Future<void> _removeMyMosque() async {
    await StorageService.setMyMosqueJson(null);
    setState(() => _myMosque = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('কাছের মসজিদ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_myMosque != null) _myMosqueCard(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'আপনার অবস্থান থেকে কাছের মসজিদ খুঁজুন।',
                    style: TextStyle(fontSize: 18, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('দূরত্ব: ', style: TextStyle(fontSize: 18)),
                      Expanded(
                        child: SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 2000, label: Text('২ কিমি')),
                            ButtonSegment(value: 5000, label: Text('৫ কিমি')),
                            ButtonSegment(value: 10000, label: Text('১০ কিমি')),
                          ],
                          selected: {_radius},
                          onSelectionChanged: (v) =>
                              setState(() => _radius = v.first),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _loading ? null : _find,
                    icon: const Icon(Icons.location_searching),
                    label: Text(_loading ? 'খুঁজছি…' : 'কাছের মসজিদ খুঁজুন'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: LoadingView(message: 'মসজিদ খুঁজছি…'),
            )
          else if (_error != null)
            ErrorView(message: _error!, onRetry: _find)
          else
            for (final m in _mosques) _mosqueCard(m),
          const SizedBox(height: 8),
          Text(
            'তথ্যের উৎস: © OpenStreetMap contributors (QuranGallery / '
            'Overpass API)। কোনো মসজিদ বাদ পড়লে বা নাম ভুল থাকলে সেটা '
            'OpenStreetMap-এর তথ্যের সীমা — অ্যাপের ভুল নয়।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: _tc.muted),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _myMosqueCard() {
    final m = _myMosque!;
    final name = (m['name'] as String?) ?? 'আমার মসজিদ';
    final address = (m['address'] as String?) ?? '';
    String? distText;
    if (_lat != null && _lon != null) {
      final lat = (m['lat'] as num).toDouble();
      final lon = (m['lon'] as num).toDouble();
      final dist = distanceMetersBetween(_lat!, _lon!, lat, lon);
      final dir = bearingText(
        bearingBetween(_lat!, _lon!, lat, lon),
      );
      distText = dist < 1000
          ? '${dist.round()} মিটার দূরে — $dir দিকে'
          : '${(dist / 1000).toStringAsFixed(1)} কিমি দূরে — $dir দিকে';
    }
    return Card(
      color: _tc.accentLight,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.mosque, color: _cs.primary, size: 30),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'আমার মসজিদ',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: _removeMyMosque,
                  child: const Text('সরান'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            if (address.isNotEmpty)
              Text(address, style: const TextStyle(fontSize: 17)),
            if (distText != null)
              Text(
                distText,
                style: TextStyle(fontSize: 17, color: _cs.primary),
              ),
          ],
        ),
      ),
    );
  }

  Widget _mosqueCard(NearbyMosque m) {
    final direction = _lat != null && _lon != null
        ? m.directionText(_lat!, _lon!)
        : '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.mosque, color: _cs.primary, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    m.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${m.distanceText()}${direction.isEmpty ? '' : ' • $direction দিকে'}',
              style: TextStyle(fontSize: 17, color: _cs.primary),
            ),
            if (m.address.isNotEmpty)
              Text(
                m.address,
                style: const TextStyle(fontSize: 17),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _saveMyMosque(m),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('আমার মসজিদ হিসেবে সংরক্ষণ করুন'),
            ),
          ],
        ),
      ),
    );
  }
}
