import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

/// কাছের মসজিদ খোঁজা — ফ্রি API, কোনো চাবি/টাকা লাগে না।
///
/// মূল (primary): QuranGallery `mosques/nearby` — OpenStreetMap-এর তথ্য,
/// ২০২৬-১২-০৮-এ যাচাই (ঢাকায় ১২টি, শফিপুরে ২৪টি) ও ২০২৬-১২-০৯-এ
/// আবার যাচাই (ঢাকা ও শফিপুর — HTTP 200)। সীমা: ৩০ request/মিনিট/IP।
/// ব্যাকআপ (fallback): Overpass API (overpass-api.de) — OSM-এর তথ্য;
/// ২০২৬-১২-০৯-এ এই পরিবেশের IP থেকে overpass-api.de "permanently
/// banned" বলেছে, kumi.systems/private.coffee-তে runtime error — তাই
/// ফোনে (আসল IP-তে) কাজ করলেও এই পরিবেশে যাচাই করা যায়নি।
/// Google Places API ব্যবহার করা হয়নি (টাকা লাগে, কার্ড লাগে)।
///
/// তথ্যের উৎস OpenStreetMap — তাই কোনো মসজিদ বাদ পড়তে পারে বা নাম
/// ভুল থাকতে পারে; স্ক্রিনে "© OpenStreetMap contributors" লেখা থাকে।
class NearbyMosque {
  /// OSM-এর নম্বর (QuranGallery-র id)।
  final int id;

  /// মসজিদের নাম (OSM-এ যা আছে)।
  final String name;

  /// ঠিকানা (থাকলে)।
  final String address;

  final double latitude;
  final double longitude;

  /// মিটার দূরত্ব (আপনার অবস্থান থেকে)।
  final double distanceMeters;

  const NearbyMosque({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
  });

  /// কিলোমিটারে দূরত্ব (বাংলা লেখার জন্য)।
  String distanceText() {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} মিটার';
    }
    final km = distanceMeters / 1000;
    return '${km.toStringAsFixed(1)} কিমি';
  }

  /// আপনার অবস্থান থেকে দিক (উত্তর/দক্ষিণ/পূর্ব/পশ্চিম)।
  String directionText(double fromLat, double fromLon) {
    final bearing = bearingBetween(fromLat, fromLon, latitude, longitude);
    return bearingText(bearing);
  }
}

/// দুই বিন্দুর মধ্যে দিক (ডিগ্রি, উত্তর থেকে ঘড়ির কাঁটার দিকে)।
double bearingBetween(
  double lat1,
  double lon1,
  double lat2,
  double lon2,
) {
  final phi1 = lat1 * math.pi / 180;
  final phi2 = lat2 * math.pi / 180;
  final dLon = (lon2 - lon1) * math.pi / 180;
  final y = math.sin(dLon) * math.cos(phi2);
  final x = math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(dLon);
  var deg = math.atan2(y, x) * 180 / math.pi;
  if (deg < 0) deg += 360;
  return deg;
}

/// ডিগ্রি থেকে বাংলায় দিকের নাম।
String bearingText(double degrees) {
  const names = [
    'উত্তর',
    'উত্তর-পূর্ব',
    'পূর্ব',
    'দক্ষিণ-পূর্ব',
    'দক্ষিণ',
    'দক্ষিণ-পশ্চিম',
    'পশ্চিম',
    'উত্তর-পশ্চিম',
  ];
  final i = ((degrees + 22.5) / 45).floor() % 8;
  return names[i];
}

/// দুই বিন্দুর মধ্যে দূরত্ব (মিটার, haversine)।
double distanceMetersBetween(
  double lat1,
  double lon1,
  double lat2,
  double lon2,
) {
  const r = 6371000.0;
  final phi1 = lat1 * math.pi / 180;
  final phi2 = lat2 * math.pi / 180;
  final dPhi = (lat2 - lat1) * math.pi / 180;
  final dLam = (lon2 - lon1) * math.pi / 180;
  final a = math.sin(dPhi / 2) * math.sin(dPhi / 2) +
      math.cos(phi1) *
          math.cos(phi2) *
          math.sin(dLam / 2) *
          math.sin(dLam / 2);
  return 2 * r * math.asin(math.sqrt(a));
}

class MosqueService {
  static const _quranGalleryBase =
      'https://qurangallery.com/prayer/api/mosques/nearby';
  static const _overpassBase = 'https://overpass-api.de/api/interpreter';

  /// কাছের মসজিদ (দূরত্ব অনুযায়ী সাজানো)। প্রথমে QuranGallery,
  /// না পেলে Overpass। দুটোই না পেলে খালি তালিকা + ভুলের বার্তা।
  static Future<({List<NearbyMosque> mosques, String? error})> nearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 5000,
  }) async {
    try {
      final uri = Uri.parse(
        '$_quranGalleryBase?lat=$latitude&lng=$longitude'
        '&radius=$radiusMeters',
      );
      final res = await http
          .get(uri)
          .timeout(const Duration(seconds: 25));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List<dynamic>;
        final list = <NearbyMosque>[];
        for (final item in data) {
          try {
            final m = item as Map<String, dynamic>;
            final lat = (m['lat'] as num).toDouble();
            final lng = (m['lng'] as num).toDouble();
            final dist = m['distance'] == null
                ? distanceMetersBetween(latitude, longitude, lat, lng)
                : (m['distance'] as num).toDouble();
            list.add(
              NearbyMosque(
                id: (m['id'] as num?)?.toInt() ?? 0,
                name: (m['name'] as String? ?? 'মসজিদ').trim().isEmpty
                    ? 'মসজিদ'
                    : (m['name'] as String).trim(),
                address: (m['address'] as String?) ?? '',
                latitude: lat,
                longitude: lng,
                distanceMeters: dist,
              ),
            );
          } catch (_) {
            // একটা খারাপ এন্ট্রি বাকিগুলোকে নষ্ট করবে না।
          }
        }
        list.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
        return (mosques: list, error: null);
      }
    } catch (_) {
      // নিচে Overpass ব্যাকআপ চেষ্টা করা হবে।
    }
    // --- ব্যাকআপ: Overpass API (OSM) ---
    try {
      final query =
          '[out:json][timeout:20];'
          'node[amenity=place_of_worship][religion=muslim]'
          '(around:$radiusMeters,$latitude,$longitude);'
          'out tags 100;';
      final res = await http
          .post(
            Uri.parse(_overpassBase),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: 'data=${Uri.encodeComponent(query)}',
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final elements = (data['elements'] as List<dynamic>?) ?? [];
        final list = <NearbyMosque>[];
        for (final el in elements) {
          try {
            final m = el as Map<String, dynamic>;
            final lat = (m['lat'] as num).toDouble();
            final lng = (m['lon'] as num).toDouble();
            final tags = (m['tags'] as Map<String, dynamic>?) ?? {};
            final name = (tags['name'] as String?)?.trim();
            list.add(
              NearbyMosque(
                id: (m['id'] as num).toInt(),
                name: name == null || name.isEmpty ? 'মসজিদ' : name,
                address: '',
                latitude: lat,
                longitude: lng,
                distanceMeters: distanceMetersBetween(
                  latitude,
                  longitude,
                  lat,
                  lng,
                ),
              ),
            );
          } catch (_) {
            // খারাপ এন্ট্রি বাদ।
          }
        }
        list.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
        return (mosques: list, error: null);
      }
      return (
        mosques: <NearbyMosque>[],
        error: 'মসজিদের তালিকা আনা যায়নি (সার্ভার ${res.statusCode})। '
            'ইন্টারনেট দেখে আবার চেষ্টা করুন।',
      );
    } catch (_) {
      return (
        mosques: <NearbyMosque>[],
        error: 'মসজিদের তালিকা আনা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।',
      );
    }
  }
}
