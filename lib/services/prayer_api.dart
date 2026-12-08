import 'dart:convert';

import 'package:http/http.dart' as http;

/// Aladhan API client (https://api.aladhan.com/v1 — free, no API key).
///
/// Verified live on 2026-12-08:
/// - GET /v1/timingsByCity?city=Dhaka&country=Bangladesh&method=1&school=1
///   -> 200, method "University of Islamic Sciences, Karachi",
///   school "HANAFI", Fajr 05:08, Dhuhr 11:50, Asr 15:36,
///   Maghrib 17:12, Isha 18:32, Hijri 28-06-1448.
///   (The API answers with a 302 redirect first; Dart's http client
///   follows redirects automatically.)
/// - GET /v1/qibla/23.8103/90.4125 -> 200, direction 277.567 (Dhaka).
///
/// method=1 (Karachi, Fajr/Isha 18 deg) + school=1 (Hanafi Asr) is the
/// combination used for Bangladesh. Prayer times are approximate:
/// the app always tells the user to follow their local mosque's jamaat time.
class PrayerApiException implements Exception {
  final String message;
  const PrayerApiException(this.message);

  @override
  String toString() => message;
}

class PrayerDay {
  /// Keys: Fajr, Dhuhr, Asr, Maghrib, Isha. Values: today's local time.
  final Map<String, DateTime> times;

  /// Hijri date string from the API, e.g. "28-06-1448".
  final String hijriDate;

  /// Gregorian date string from the API, e.g. "08-12-2026".
  final String gregorianDate;

  const PrayerDay({
    required this.times,
    required this.hijriDate,
    required this.gregorianDate,
  });
}

class PrayerApi {
  static const String _base = 'https://api.aladhan.com/v1';
  static const Duration _timeout = Duration(seconds: 20);

  static Future<PrayerDay> fetchTimings({
    required String city,
    required String country,
  }) async {
    final uri = Uri.parse(
      '$_base/timingsByCity?city=${Uri.encodeComponent(city)}'
      '&country=${Uri.encodeComponent(country)}&method=1&school=1',
    );
    try {
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw PrayerApiException(
          'নামাজের সময় আনা যায়নি (সার্ভার ${res.statusCode})।',
        );
      }
      final data = (jsonDecode(res.body) as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
      final timings = data['timings'] as Map<String, dynamic>;
      final now = DateTime.now();

      DateTime parse(String key) {
        // Times look like "05:08"; some endpoints append " (+06)".
        final raw = (timings[key] as String).split(' ').first;
        final parts = raw.split(':');
        return DateTime(
          now.year,
          now.month,
          now.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );
      }

      return PrayerDay(
        times: {
          'Fajr': parse('Fajr'),
          'Dhuhr': parse('Dhuhr'),
          'Asr': parse('Asr'),
          'Maghrib': parse('Maghrib'),
          'Isha': parse('Isha'),
        },
        hijriDate: (data['date']['hijri'] as Map<String, dynamic>)['date']
            as String,
        gregorianDate:
            (data['date']['gregorian'] as Map<String, dynamic>)['date']
                as String,
      );
    } on PrayerApiException {
      rethrow;
    } catch (_) {
      throw const PrayerApiException(
        'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।',
      );
    }
  }

  /// Qibla direction in degrees clockwise from true north.
  static Future<double> fetchQiblaDirection({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse('$_base/qibla/$latitude/$longitude');
    try {
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw const PrayerApiException('কিবলার দিক আনা যায়নি।');
      }
      final data = (jsonDecode(res.body) as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
      return (data['direction'] as num).toDouble();
    } on PrayerApiException {
      rethrow;
    } catch (_) {
      throw const PrayerApiException(
        'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না।',
      );
    }
  }
}
