import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/cities.dart';
import '../data/districts.dart';
import 'praytimes.dart';
import 'storage_service.dart';

/// Aladhan API client (https://api.aladhan.com/v1 — free, no API key).
///
/// যাচাই করা হয়েছে ২০২৬-১২-০৯ (লাইভ ফেচ):
/// - GET /v1/timingsByCity?city=Dhaka&country=Bangladesh&method=1&school=1
///   -> 200 (প্রথমে 302 redirect দেয়; Dart-এর http ক্লায়েন্ট নিজে
///   redirect অনুসরণ করে), method "University of Islamic Sciences,
///   Karachi", school "HANAFI".
/// - GET /v1/timingsByCity/10-12-2026?city=Dhaka&... -> 200
///   (নির্দিষ্ট তারিখের সময় — আগামীকালের ফজরের জন্য)।
/// - GET /v1/timings/09-12-2026?latitude=23.8103&longitude=90.4125
///   &method=1&school=1 -> 200 (GPS অবস্থানের সময়)।
/// - GET /v1/calendarByCity/2026/12?city=Dhaka&... -> 200 (মাসের টেবিল)।
/// - GET /v1/gToH/09-12-2026 -> 200, Hijri 29-06-1448।
/// - GET /v1/hToG/28-06-1448 -> 200, Gregorian 08-12-2026।
/// - GET /v1/qibla/23.8103/90.4125 -> 200, direction 277.567 (Dhaka)।
///
/// সতর্কতা (যাচাইকৃত):
/// - /v1/timingsByCoordinates এই সময়ে 404 দিচ্ছে (আগে 200 দিয়েছিল),
///   তাই GPS-এর সময় /v1/timings/{তারিখ}?latitude&longitude দিয়ে আনা
///   হয় — এটা বারবার 200 দিয়েছে। /v1/calendarByCoordinates-ও 404,
///   তাই GPS মোডে মাসের টেবিল সবচেয়ে কাছের জেলার calendarByCity
///   দিয়ে আনা হয়।
/// - `adjustment` প্যারামিটার gToH/timingsByCity-তে পাঠালেও Aladhan
///   এখন তা উপেক্ষা করছে (যাচাই: -1/0/1 সব একই ফল দেয়)। তাই হিজরি
///   সমন্বয় অ্যাপের ভেতরে করা হয় — সমন্বয়-দিন সরিয়ে gToH ডাকা হয়।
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

const List<String> kPrayerKeys = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

const Map<String, String> kPrayerNamesBn = {
  'Fajr': 'ফজর',
  'Dhuhr': 'যোহর',
  'Asr': 'আসর',
  'Maghrib': 'মাগরিব',
  'Isha': 'এশা',
};

/// নামাজের সময়ের উৎস — শহর, জেলা, না GPS।
class PrayerPlace {
  final String mode; // 'city' | 'district' | 'gps'
  final CityInfo? city;
  final DistrictInfo? district;
  final double? latitude;
  final double? longitude;

  const PrayerPlace({
    required this.mode,
    this.city,
    this.district,
    this.latitude,
    this.longitude,
  });

  factory PrayerPlace.current() {
    final mode = StorageService.locationMode();
    if (mode == 'district') {
      final d = districtByEnglishName(StorageService.districtEn());
      return PrayerPlace(
        mode: 'district',
        district: d ?? districtByEnglishName('Dhaka'),
      );
    }
    if (mode == 'gps') {
      final lat = StorageService.gpsLat();
      final lon = StorageService.gpsLon();
      if (lat != 0 && lon != 0) {
        return PrayerPlace(mode: 'gps', latitude: lat, longitude: lon);
      }
      // GPS বসানো হয়নি — জেলায় ফেরত যাওয়া হয়।
      return PrayerPlace(
        mode: 'district',
        district: districtByEnglishName('Dhaka'),
      );
    }
    return PrayerPlace(
      mode: 'city',
      city: cityByEnglishName(StorageService.cityEn()),
    );
  }

  String get displayNameBn {
    if (mode == 'district') return district?.nameBn ?? 'ঢাকা';
    if (mode == 'gps') {
      if (latitude != null && longitude != null) {
        return 'আমার অবস্থান (${nearestDistrict(latitude!, longitude!).nameBn})';
      }
      return 'আমার অবস্থান';
    }
    return city?.nameBn ?? 'ঢাকা';
  }

  /// ক্যাশের চাবি (স্থান + মাস)।
  String get cacheKey {
    if (mode == 'district') return 'district_${district?.nameEn ?? 'Dhaka'}';
    if (mode == 'gps') {
      return 'gps_${latitude?.toStringAsFixed(2) ?? '0'}_'
          '${longitude?.toStringAsFixed(2) ?? '0'}';
    }
    return 'city_${city?.nameEn ?? 'Dhaka'}';
  }

  /// calendarByCity-এর জন্য শহরের নাম (GPS-এ সবচেয়ে কাছের জেলা)।
  String get calendarCityEn {
    if (mode == 'district') return district?.nameEn ?? 'Dhaka';
    if (mode == 'gps' && latitude != null && longitude != null) {
      return nearestDistrict(latitude!, longitude!).nameEn;
    }
    return city?.nameEn ?? 'Dhaka';
  }

  String get country =>
      mode == 'city' ? (city?.country ?? 'Bangladesh') : 'Bangladesh';

  /// অফলাইন হিসাবের জন্য (অক্ষাংশ, দ্রাঘিমা)।
  (double, double) get coords {
    if (mode == 'district' && district != null) {
      return (district!.latitude, district!.longitude);
    }
    if (mode == 'gps' && latitude != null && longitude != null) {
      return (latitude!, longitude!);
    }
    if (mode == 'city' && city != null) {
      final d = districtByEnglishName(city!.nameEn);
      if (d != null) return (d.latitude, d.longitude);
    }
    return (23.8103, 90.4125); // ঢাকা
  }

  /// নোটিফিকেশন সিডিউলের জন্য IANA টাইমজোন।
  String get timeZone {
    if (mode == 'city') return city?.timeZone ?? 'Asia/Dhaka';
    if (mode == 'district') return 'Asia/Dhaka';
    // GPS: বাংলাদেশের ভেতরে হলে ঢাকা; বাইরে হলে ফোনের অফসেট অনুযায়ী
    // Etc/GMT অঞ্চল (ঘণ্টার অফসেট পূর্ণসংখ্যা হলে ঠিক থাকে)।
    if (latitude != null &&
        latitude! >= 20 &&
        latitude! <= 27 &&
        longitude! >= 88 &&
        longitude! <= 93) {
      return 'Asia/Dhaka';
    }
    final offsetHours = DateTime.now().timeZoneOffset.inHours;
    return 'Etc/GMT${offsetHours <= 0 ? '+' : ''}${-offsetHours}';
  }
}

class PrayerDay {
  /// Keys: Fajr, Dhuhr, Asr, Maghrib, Isha. Values: local time.
  final Map<String, DateTime> times;

  /// Keys: Sunrise, Sunset, Imsak, Midnight, Firstthird, Lastthird.
  final Map<String, DateTime> extra;

  /// Hijri date string from the API, e.g. "29-06-1448".
  final String hijriDate;

  /// Gregorian date string from the API, e.g. "09-12-2026".
  final String gregorianDate;

  /// এই দিনের গ্রেগরিয়ান তারিখ।
  final DateTime date;

  /// হিজরি তারিখের ভাঙা রূপ (মাসের টেবিল/ক্যালেন্ডারের জন্য)।
  final HijriDate? hijri;

  const PrayerDay({
    required this.times,
    required this.extra,
    required this.hijriDate,
    required this.gregorianDate,
    required this.date,
    this.hijri,
  });

  /// হাতে সমন্বয় (প্রতি ওয়াক্তে ± মিনিট) প্রয়োগ করা কপি।
  /// সূর্যোদয়/সূর্যাস্ত জ্যোতির্বিদ্যার সময় — সেগুলো বদলায় না।
  PrayerDay adjusted(Map<String, int> adjustments) {
    final shifted = <String, DateTime>{};
    for (final entry in times.entries) {
      final adj = adjustments[entry.key] ?? 0;
      shifted[entry.key] = entry.value.add(Duration(minutes: adj));
    }
    return PrayerDay(
      times: shifted,
      extra: extra,
      hijriDate: hijriDate,
      gregorianDate: gregorianDate,
      date: date,
      hijri: hijri,
    );
  }

  /// প্রতিটা ওয়াক্তের শেষ সময় (শুরুর সময় থেকে বের করা)।
  /// ফজর শেষ = সূর্যোদয়; যোহর শেষ = আসর শুরু; আসর শেষ = সূর্যাস্ত;
  /// মাগরিব শেষ = এশা শুরু; এশা শেষ = মধ্যরাত।
  DateTime endOf(String prayerKey) {
    switch (prayerKey) {
      case 'Fajr':
        return extra['Sunrise'] ?? times['Fajr']!;
      case 'Dhuhr':
        return times['Asr']!;
      case 'Asr':
        return extra['Sunset'] ?? times['Maghrib']!;
      case 'Maghrib':
        return times['Isha']!;
      case 'Isha':
        return extra['Midnight'] ?? times['Fajr']!.add(const Duration(days: 1));
      default:
        return times[prayerKey]!;
    }
  }

  /// ইশরাক = সূর্যোদয় + ১৫ মিনিট (উৎস: স্ক্রিনে লেখা থাকে)।
  DateTime get ishraq =>
      (extra['Sunrise'] ?? times['Fajr']!).add(const Duration(minutes: 15));

  /// তাহাজ্জুদ শেষ = ফজর শুরু।
  DateTime get tahajjudEnd => times['Fajr']!;

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'times': times.map((k, v) => MapEntry(k, v.toIso8601String())),
        'extra': extra.map((k, v) => MapEntry(k, v.toIso8601String())),
        'hijriDate': hijriDate,
        'gregorianDate': gregorianDate,
        'hijri': hijri == null
            ? null
            : {
                'day': hijri!.day,
                'month': hijri!.month,
                'year': hijri!.year,
                'monthEn': hijri!.monthEn,
              },
      };

  factory PrayerDay.fromJson(Map<String, dynamic> json) {
    DateTime parseDt(String s) => DateTime.parse(s);
    final hijriJson = json['hijri'] as Map<String, dynamic>?;
    return PrayerDay(
      date: parseDt(json['date'] as String),
      times: (json['times'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, parseDt(v as String)),
      ),
      extra: (json['extra'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, parseDt(v as String)),
      ),
      hijriDate: json['hijriDate'] as String,
      gregorianDate: json['gregorianDate'] as String,
      hijri: hijriJson == null
          ? null
          : HijriDate(
              day: hijriJson['day'] as int,
              month: hijriJson['month'] as int,
              year: hijriJson['year'] as int,
              monthEn: hijriJson['monthEn'] as String,
            ),
    );
  }

  /// অফলাইন হিসাব (PrayTimes) থেকে PrayerDay।
  factory PrayerDay.fromOffline(DateTime date, OfflinePrayerTimes t) {
    final times = t.times;
    final sunset = times['Sunset']!;
    final midnight = times['Midnight']!;
    // রাতের প্রথম/শেষ তৃতীয়াংশ: সূর্যাস্ত থেকে মধ্যরাতের দূরত্বের হিসেবে।
    final nightHalf = midnight.difference(sunset);
    final firstThird = sunset.add(
      Duration(minutes: (nightHalf.inMinutes * 2 / 3).round()),
    );
    final lastThird = sunset.add(
      Duration(minutes: (nightHalf.inMinutes * 4 / 3).round()),
    );
    return PrayerDay(
      times: {
        'Fajr': times['Fajr']!,
        'Dhuhr': times['Dhuhr']!,
        'Asr': times['Asr']!,
        'Maghrib': times['Maghrib']!,
        'Isha': times['Isha']!,
      },
      extra: {
        'Sunrise': times['Sunrise']!,
        'Sunset': sunset,
        'Imsak': times['Imsak']!,
        'Midnight': midnight,
        'Firstthird': firstThird,
        'Lastthird': lastThird,
      },
      hijriDate: '',
      gregorianDate:
          '${date.day.toString().padLeft(2, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-${date.year}',
      date: DateTime(date.year, date.month, date.day),
    );
  }
}

/// Today's Hijri date from Aladhan (free, no API key).
/// Verified live on 2026-12-08: GET /v1/gToH/08-12-2026 -> 200,
/// Hijri 28-06-1448 (Jumada al-Akhirah 1448).
class HijriDate {
  /// Hijri day, e.g. 28.
  final int day;

  /// Hijri month number, 1..12.
  final int month;

  /// Hijri year, e.g. 1448.
  final int year;

  /// Month name in English from the API, e.g. "Jumada al-Akhirah".
  final String monthEn;

  const HijriDate({
    required this.day,
    required this.month,
    required this.year,
    required this.monthEn,
  });
}

class PrayerApi {
  static const String _base = 'https://api.aladhan.com/v1';
  static const Duration _timeout = Duration(seconds: 20);

  static String _ddmmyyyy(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-${d.year}';

  static Map<String, dynamic> _decode(String body) =>
      jsonDecode(body) as Map<String, dynamic>;

  /// এক দিনের API উত্তর -> PrayerDay।
  static PrayerDay _parseDay(
    Map<String, dynamic> data,
    DateTime fallbackDate,
  ) {
    final timings = data['timings'] as Map<String, dynamic>;
    final dateBlock = data['date'] as Map<String, dynamic>? ?? {};
    final gregorian =
        dateBlock['gregorian'] as Map<String, dynamic>? ?? {};
    final hijriBlock = dateBlock['hijri'] as Map<String, dynamic>? ?? {};
    final hijriMonth = hijriBlock['month'] as Map<String, dynamic>? ?? {};

    DateTime parse(String key, DateTime base) {
      // Times look like "05:09"; some endpoints append " (+06)".
      // খারাপ মান হলে স্পষ্ট FormatException — কলার ধরে অফলাইন
      // হিসাবে (PrayTimes) ফিরে যায়, ক্র্যাশ হয় না।
      final rawVal = timings[key];
      if (rawVal is! String) {
        throw FormatException('নামাজের সময় পাওয়া যায়নি: $key');
      }
      final raw = rawVal.split(' ').first;
      final parts = raw.split(':');
      final h = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
      final m = parts.length > 1 ? int.tryParse(parts[1]) : null;
      if (h == null || m == null) {
        throw FormatException('নামাজের সময় ভুল ফরম্যাট: $key=$raw');
      }
      return DateTime(base.year, base.month, base.day, h, m);
    }

    final gregDateStr = gregorian['date'] as String?;
    final gp = gregDateStr?.split('-');
    final gd = gp != null && gp.length == 3
        ? [int.tryParse(gp[2]), int.tryParse(gp[1]), int.tryParse(gp[0])]
        : null;
    final base = (gd != null && gd[0] != null && gd[1] != null && gd[2] != null)
        ? DateTime(gd[0]!, gd[1]!, gd[2]!)
        : fallbackDate;
    final baseDay = DateTime(base.year, base.month, base.day);

    HijriDate? hijri;
    if (hijriBlock.isNotEmpty) {
      try {
        hijri = HijriDate(
          day: int.parse(hijriBlock['day'] as String),
          month: (hijriMonth['number'] as num).toInt(),
          year: int.parse(hijriBlock['year'] as String),
          monthEn: hijriMonth['en'] as String? ?? '',
        );
      } catch (_) {
        hijri = null;
      }
    }

    DateTime? tryParse(String key) {
      if (!timings.containsKey(key)) return null;
      try {
        return parse(key, baseDay);
      } catch (_) {
        return null;
      }
    }

    final extra = <String, DateTime>{};
    for (final k in [
      'Sunrise',
      'Sunset',
      'Imsak',
      'Midnight',
      'Firstthird',
      'Lastthird',
    ]) {
      final v = tryParse(k);
      if (v != null) extra[k] = v;
    }

    return PrayerDay(
      times: {
        'Fajr': parse('Fajr', baseDay),
        'Dhuhr': parse('Dhuhr', baseDay),
        'Asr': parse('Asr', baseDay),
        'Maghrib': parse('Maghrib', baseDay),
        'Isha': parse('Isha', baseDay),
      },
      extra: extra,
      hijriDate: (hijriBlock['date'] as String?) ?? '',
      gregorianDate: gregDateStr ?? _ddmmyyyy(baseDay),
      date: baseDay,
      hijri: hijri,
    );
  }

  /// Gregorian date -> Hijri date. The Hijri date is always
  /// approximate (moon sighting): callers must say so.
  ///
  /// [adjustment] -1/0/+1 দিন: Aladhan `adjustment` প্যারামিটার এখন
  /// উপেক্ষা করছে (যাচাই ২০২৬-১২-০৯), তাই সমন্বয় অ্যাপের ভেতরে —
  /// সমন্বয়-দিন সরিয়ে gToH ডাকা হয়।
  static Future<HijriDate> fetchHijriDate(
    DateTime date, {
    int adjustment = 0,
  }) async {
    final shifted = date.add(Duration(days: adjustment));
    final uri = Uri.parse('$_base/gToH/${_ddmmyyyy(shifted)}');
    try {
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw const PrayerApiException('হিজরি তারিখ আনা যায়নি।');
      }
      final hijri =
          ((_decode(res.body)['data'] as Map<String, dynamic>)['hijri']
                  as Map<String, dynamic>);
      final month = hijri['month'] as Map<String, dynamic>;
      return HijriDate(
        day: int.parse(hijri['day'] as String),
        month: (month['number'] as num).toInt(),
        year: int.parse(hijri['year'] as String),
        monthEn: month['en'] as String,
      );
    } on PrayerApiException {
      rethrow;
    } catch (_) {
      throw const PrayerApiException(
        'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।',
      );
    }
  }

  /// Hijri date -> Gregorian date (hToG, free).
  /// Verified live on 2026-12-09: GET /v1/hToG/28-06-1448 -> 200,
  /// Gregorian 08-12-2026.
  static Future<DateTime> fetchGregorianFromHijri({
    required int day,
    required int month,
    required int year,
  }) async {
    final dd = '${day.toString().padLeft(2, '0')}-'
        '${month.toString().padLeft(2, '0')}-$year';
    final uri = Uri.parse('$_base/hToG/$dd');
    try {
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw const PrayerApiException('তারিখ রূপান্তর করা যায়নি।');
      }
      final gregorian =
          ((_decode(res.body)['data'] as Map<String, dynamic>)['gregorian']
                  as Map<String, dynamic>);
      final parts = (gregorian['date'] as String).split('-');
      return DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
      );
    } on PrayerApiException {
      rethrow;
    } catch (_) {
      throw const PrayerApiException(
        'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।',
      );
    }
  }

  static Future<PrayerDay> fetchTimings({
    required String city,
    required String country,
    int method = 1,
    int school = 1,
    DateTime? date,
  }) async {
    final path = date == null
        ? 'timingsByCity'
        : 'timingsByCity/${_ddmmyyyy(date)}';
    final uri = Uri.parse(
      '$_base/$path?city=${Uri.encodeComponent(city)}'
      '&country=${Uri.encodeComponent(country)}&method=$method&school=$school',
    );
    try {
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw PrayerApiException(
          'নামাজের সময় আনা যায়নি (সার্ভার ${res.statusCode})।',
        );
      }
      final data = _decode(res.body)['data'] as Map<String, dynamic>;
      return _parseDay(data, date ?? DateTime.now());
    } on PrayerApiException {
      rethrow;
    } catch (_) {
      throw const PrayerApiException(
        'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।',
      );
    }
  }

  /// GPS অবস্থানের এক দিনের সময় — /v1/timings/{তারিখ} দিয়ে
  /// (timingsByCoordinates এখন 404 দিচ্ছে, যাচাই ২০২৬-১২-০৯)।
  static Future<PrayerDay> fetchTimingsByCoordinates({
    required double latitude,
    required double longitude,
    required DateTime date,
    int method = 1,
    int school = 1,
  }) async {
    final uri = Uri.parse(
      '$_base/timings/${_ddmmyyyy(date)}?latitude=$latitude'
      '&longitude=$longitude&method=$method&school=$school',
    );
    try {
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw PrayerApiException(
          'নামাজের সময় আনা যায়নি (সার্ভার ${res.statusCode})।',
        );
      }
      final data = _decode(res.body)['data'] as Map<String, dynamic>;
      return _parseDay(data, date);
    } on PrayerApiException {
      rethrow;
    } catch (_) {
      throw const PrayerApiException(
        'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।',
      );
    }
  }

  /// বর্তমান স্থান (শহর/জেলা/GPS) অনুযায়ী এক দিনের সময়।
  static Future<PrayerDay> fetchDayForPlace(
    PrayerPlace place,
    DateTime date, {
    int method = 1,
    int school = 1,
  }) {
    if (place.mode == 'gps' &&
        place.latitude != null &&
        place.longitude != null) {
      return fetchTimingsByCoordinates(
        latitude: place.latitude!,
        longitude: place.longitude!,
        date: date,
        method: method,
        school: school,
      );
    }
    return fetchTimings(
      city: place.calendarCityEn,
      country: place.country,
      method: method,
      school: school,
      date: date,
    );
  }

  /// মাসের সময়সূচি — Aladhan calendarByCity (ফ্রি)।
  /// Verified live on 2026-12-09: calendarByCity/2026/12 -> 200.
  /// GPS মোডে সবচেয়ে কাছের জেলার calendarByCity ব্যবহার করা হয়
  /// (calendarByCoordinates এন্ডপয়েন্ট নেই — 404)।
  static Future<List<PrayerDay>> fetchMonthForPlace(
    PrayerPlace place,
    int year,
    int month, {
    int method = 1,
    int school = 1,
  }) async {
    final uri = Uri.parse(
      '$_base/calendarByCity/$year/$month'
      '?city=${Uri.encodeComponent(place.calendarCityEn)}'
      '&country=${Uri.encodeComponent(place.country)}'
      '&method=$method&school=$school',
    );
    try {
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw PrayerApiException(
          'মাসের সময়সূচি আনা যায়নি (সার্ভার ${res.statusCode})।',
        );
      }
      final list = _decode(res.body)['data'] as List<dynamic>;
      return list
          .map(
            (e) => _parseDay(
              e as Map<String, dynamic>,
              DateTime(year, month, 1),
            ),
          )
          .toList();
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
      final data = _decode(res.body)['data'] as Map<String, dynamic>;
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
