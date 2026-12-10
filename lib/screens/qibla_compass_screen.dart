import 'dart:math' as math;

import 'package:flutter_compass/flutter_compass.dart';
import 'package:material_ui/material_ui.dart';

import '../services/location_service.dart';
import '../services/prayer_api.dart';
import '../services/sabaq_service.dart';
import '../theme.dart';

/// কিবলা কম্পাস — আসল কম্পাস (সুই ঘোরে) + কিবলার ডিগ্রি।
///
/// কিবলার দিক: Aladhan `/v1/qibla/{lat}/{lon}` (ফ্রি) — অবস্থান না
/// পেলে ঢাকার যাচাই করা দিক ২৭৭.৫৭° দেখানো হয়।
/// কম্পাস: flutter_compass প্যাকেজ (ফ্রি) — ফোনের সেন্সর।
/// নোট: কম্পাসের নির্ভুলতা ফোনের সেন্সর ও চারপাশের ধাতুর উপর নির্ভর
/// করে — ফোনটি সমতলে ধরে ৮-এর মতো ঘুরিয়ে ক্যালিব্রেট করুন।
class QiblaCompassScreen extends StatefulWidget {
  const QiblaCompassScreen({super.key});

  @override
  State<QiblaCompassScreen> createState() => _QiblaCompassScreenState();
}

class _QiblaCompassScreenState extends State<QiblaCompassScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  double? _qiblaDegrees;
  bool _qiblaLive = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQibla();
  }

  Future<void> _loadQibla() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final pos = await LocationService.currentPosition();
    if (pos == null) {
      if (!mounted) return;
      setState(() {
        _qiblaDegrees = LocationService.dhakaQiblaDegrees;
        _qiblaLive = false;
        _loading = false;
        _error = 'অবস্থানের অনুমতি পাওয়া যায়নি — ঢাকার দিক দেখানো হচ্ছে।';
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
        _qiblaDegrees = dir;
        _qiblaLive = true;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _qiblaDegrees = LocationService.dhakaQiblaDegrees;
        _qiblaLive = false;
        _loading = false;
        _error = 'কিবলার দিক আনা যায়নি — ঢাকার দিক দেখানো হচ্ছে।';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final qibla = _qiblaDegrees ?? LocationService.dhakaQiblaDegrees;
    return Scaffold(
      appBar: AppBar(title: const Text('কিবলা কম্পাস')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: LoadingView(message: 'কিবলার দিক আনছি…'),
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'কিবলার দিক: ${SabaqService.toBnDigits(qibla.round())}° '
                      '(উত্তর থেকে)',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _qiblaLive
                          ? 'আপনার অবস্থান থেকে যাচাই করা'
                          : 'ঢাকার দিক (আপনার অবস্থান পাওয়া যায়নি)',
                      style: TextStyle(
                        fontSize: 17,
                        color: _tc.muted,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: _cs.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // আসল কম্পাস — সুই ঘোরে।
            StreamBuilder<CompassEvent>(
              stream: FlutterCompass.events,
              builder: (context, snapshot) {
                final heading = snapshot.data?.heading;
                if (snapshot.hasError || heading == null) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'এই ফোনে কম্পাস সেন্সর পাওয়া যায়নি। উপরের ডিগ্রি '
                        'দেখে কিবলার দিক বুঝে নিন।',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, height: 1.6),
                      ),
                    ),
                  );
                }
                // কিবলার দিকে সুই দেখাতে: সুইকে (qibla - heading) ঘোরাতে হয়।
                final needleAngle = (qibla - heading) * math.pi / 180;
                final diff = ((qibla - heading + 540) % 360) - 180;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SizedBox(
                          width: 280,
                          height: 280,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 280,
                                height: 280,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _cs.primaryContainer,
                                  border: Border.all(
                                    color: _cs.secondary,
                                    width: 4,
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    for (final deg in [0, 90, 180, 270])
                                      Align(
                                        alignment: _dialAlignment(deg),
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Text(
                                            _dialLabel(deg),
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              // কিবলার সুই (সবুজ, ঘোরে)।
                              Transform.rotate(
                                angle: needleAngle,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.navigation,
                                      size: 90,
                                      color: _cs.primary,
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _cs.primary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'কিবলা',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: _cs.secondary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          diff.abs() < 5
                              ? 'মাশাআল্লাহ! আপনি কিবলার দিকে আছেন।'
                              : 'সবুজ সুইটি কিবলার দিকে দেখাচ্ছে — ফোনটি '
                                  'ঘুরিয়ে সুইটি উপরে আনুন।',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _cs.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ফোনের দিক: ${SabaqService.toBnDigits(heading.round())}°',
                          style: TextStyle(
                            fontSize: 17,
                            color: _tc.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'কম্পাসের নির্ভুলতা ফোনের সেন্সর ও চারপাশের ধাতুর উপর নির্ভর '
            'করে। ফোনটি সমতলে ধরে ৮-এর মতো ঘুরিয়ে নিলে ভালো কাজ করে।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  static Alignment _dialAlignment(int degrees) {
    switch (degrees) {
      case 0:
        return Alignment.topCenter;
      case 90:
        return Alignment.centerRight;
      case 180:
        return Alignment.bottomCenter;
      default:
        return Alignment.centerLeft;
    }
  }

  static String _dialLabel(int degrees) {
    switch (degrees) {
      case 0:
        return 'উ';
      case 90:
        return 'পূ';
      case 180:
        return 'দ';
      default:
        return 'প';
    }
  }
}
