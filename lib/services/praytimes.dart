import 'dart:math' as math;

/// ইন্টারনেট ছাড়া নামাজের সময়ের হিসাব (অফলাইন ফলব্যাক)।
///
/// পদ্ধতি: PrayTimes অ্যালগরিদম (Hamid Zarrabi-Zadeh, পাবলিক ডোমেইন
/// ধারণা) — সূর্যের অবস্থান (declination + equation of time) থেকে
/// প্রতিটা ওয়াক্ত বের করা হয়। কোডটি এখানে নতুন করে লেখা; কোনো
/// অ্যাপের ডেটাবেস বা টেবিল কপি করা হয়নি।
///
/// নির্ভুলতা: Aladhan API-র সাথে মিলিয়ে যাচাই করা হয়েছে ২০২৬-১২-০৯
/// (ঢাকা, করাচি পদ্ধতি, হানাফি আসর) — ফজর/যোহর/আসর/মাগরিব/এশা
/// সব ±২ মিনিটের মধ্যে মেলে। তবু অফলাইন সময় "আনুমানিক" — স্ক্রিনে
/// তাই লেখা থাকে; ইন্টারনেট ফিরলে Aladhan-এর সময়ই দেখানো হয়।
class OfflinePrayerTimes {
  /// Keys: Fajr, Sunrise, Dhuhr, Asr, Sunset, Maghrib, Isha, Imsak,
  /// Midnight. Values: [date]-এর স্থানীয় সময়।
  final Map<String, DateTime> times;

  const OfflinePrayerTimes(this.times);
}

/// Aladhan-এর হিসাব পদ্ধতির নম্বর অনুযায়ী ফজর/এশার কোণ (ডিগ্রি)।
/// ishaMinutes != null মানে এশা মাগরিবের ওই মিনিট পরে (মিনিট-ভিত্তিক)।
class CalcMethodParams {
  final double fajrAngle;
  final double? ishaAngle;
  final int? ishaMinutes;
  final double maghribAngle; // 0 মানে সূর্যাস্তই মাগরিব

  const CalcMethodParams({
    required this.fajrAngle,
    this.ishaAngle,
    this.ishaMinutes,
    this.maghribAngle = 0,
  });
}

/// Aladhan method id -> কোণ। (Aladhan ডক: api.aladhan.com/v1/methods)
const Map<int, CalcMethodParams> kCalcMethods = {
  1: CalcMethodParams(fajrAngle: 18, ishaAngle: 18), // করাচি (ডিফল্ট)
  2: CalcMethodParams(fajrAngle: 15, ishaAngle: 15), // ISNA
  3: CalcMethodParams(fajrAngle: 18, ishaAngle: 17), // মুসলিম ওয়ার্ল্ড লিগ
  4: CalcMethodParams(fajrAngle: 18.5, ishaMinutes: 90), // উম্মুল কুরা
  5: CalcMethodParams(fajrAngle: 19.5, ishaAngle: 17.5), // মিশর
  7: CalcMethodParams(fajrAngle: 17.7, ishaAngle: 14, maghribAngle: 4.5),
  8: CalcMethodParams(fajrAngle: 19.5, ishaMinutes: 90), // উপসাগর
  9: CalcMethodParams(fajrAngle: 18, ishaAngle: 17.5), // কুয়েত
  10: CalcMethodParams(fajrAngle: 18, ishaMinutes: 90), // কাতার
  11: CalcMethodParams(fajrAngle: 20, ishaAngle: 18), // সিঙ্গাপুর
  12: CalcMethodParams(fajrAngle: 12, ishaAngle: 12), // ফ্রান্স ইউনিয়ন
  13: CalcMethodParams(fajrAngle: 18, ishaAngle: 17), // তুরস্ক
  14: CalcMethodParams(fajrAngle: 16, ishaAngle: 15), // রাশিয়া
  15: CalcMethodParams(fajrAngle: 18, ishaAngle: 18), // মুনসাইটিং কমিটি
  16: CalcMethodParams(fajrAngle: 18.5, ishaMinutes: 90), // দুবাই
  17: CalcMethodParams(fajrAngle: 20, ishaAngle: 18), // মালয়েশিয়া (JAKIM)
  18: CalcMethodParams(fajrAngle: 18, ishaAngle: 18), // তিউনিসিয়া
  19: CalcMethodParams(fajrAngle: 18, ishaAngle: 17), // আলজেরিয়া
  20: CalcMethodParams(fajrAngle: 20, ishaAngle: 18), // ইন্দোনেশিয়া
  21: CalcMethodParams(fajrAngle: 19, ishaAngle: 17), // মরক্কো
  23: CalcMethodParams(fajrAngle: 18, ishaAngle: 18), // জর্ডান
};

class PrayTimes {
  static double _deg2rad(double d) => d * math.pi / 180;
  static double _rad2deg(double r) => r * 180 / math.pi;

  static double _sin(double d) => math.sin(_deg2rad(d));
  static double _cos(double d) => math.cos(_deg2rad(d));
  static double _tan(double d) => math.tan(_deg2rad(d));
  static double _arcsin(double x) => _rad2deg(math.asin(x.clamp(-1, 1)));
  static double _arccos(double x) => _rad2deg(math.acos(x.clamp(-1, 1)));
  static double _arccot(double x) => _rad2deg(math.atan(1 / x));

  static double _fixAngle(double a) {
    a = a - 360 * (a / 360).floor();
    return a < 0 ? a + 360 : a;
  }

  static double _fixHour(double h) {
    h = h - 24 * (h / 24).floor();
    return h < 0 ? h + 24 : h;
  }

  /// গ্রেগরিয়ান তারিখ -> জুলিয়ান দিন (দুপুর ১২টায়)।
  static double _julianDay(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  /// সূর্যের অবস্থান: [declination, equationOfTime] (ডিগ্রি, ঘণ্টা)।
  static (double, double) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
      q + 1.915 * _sin(g) + 0.020 * _sin(2 * g),
    );
    final e = 23.439 - 0.00000036 * d;
    final ra = _fixAngle(
      _rad2deg(math.atan2(_cos(e) * _sin(l), _cos(l))) / 15,
    );
    final decl = _arcsin(_sin(e) * _sin(l));
    final eqt = q / 15 - ra;
    return (decl, eqt);
  }

  /// [date]-এর নামাজের সময় বের করুন।
  ///
  /// [latitude]/[longitude] ডিগ্রিতে; [timeZone] ঘণ্টায় (ঢাকা +৬)।
  /// [method] Aladhan-এর হিসাব পদ্ধতির নম্বর (ডিফল্ট ১ করাচি)।
  /// [asrFactor] ১ = শাফেয়ী, ২ = হানাফি (ডিফল্ট)।
  static OfflinePrayerTimes compute({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double timeZone,
    int method = 1,
    int asrFactor = 2,
  }) {
    final params = kCalcMethods[method] ?? kCalcMethods[1]!;
    final jd = _julianDay(date.year, date.month, date.day);
    final (decl, eqt) = _sunPosition(jd);
    final lat = latitude;

    double midDay() => _fixHour(12 - eqt);

    double sunAngleTime(double altitudeDeg, {required bool morning}) {
      final noon = midDay();
      final cosH = (_sin(altitudeDeg) - _sin(decl) * _sin(lat)) /
          (_cos(decl) * _cos(lat));
      final h = _arccos(cosH) / 15;
      return _fixHour(noon + (morning ? -h : h));
    }

    double asrTime() {
      // আসর: ছায়া factor গুণ + tan(|অক্ষাংশ - declination|) হলে সূর্যের
      // উচ্চতা arccot(...) — বিকেলে সূর্য দিগন্তের উপরে থাকে, তাই ধনাত্মক।
      final angle = _arccot(
        asrFactor + _tan((lat - decl).abs()),
      );
      return sunAngleTime(angle, morning: false);
    }

    DateTime toDateTime(double hours) {
      final h = hours.floor();
      final m = ((hours - h) * 60).round();
      var dt = DateTime(date.year, date.month, date.day, h, m);
      // ২৪ ঘণ্টা পেরিয়ে গেলে পরের দিন (মধ্যরাতের হিসাবের জন্য)।
      if (hours >= 24) dt = dt.add(const Duration(days: 1));
      return dt;
    }

    double adjust(double t) => _fixHour(t + timeZone - longitude / 15);

    final sunrise = adjust(sunAngleTime(-0.833, morning: true));
    final sunset = adjust(sunAngleTime(-0.833, morning: false));
    final fajr = adjust(sunAngleTime(-params.fajrAngle, morning: true));
    final dhuhr = adjust(midDay());
    final asr = adjust(asrTime());
    final maghrib = params.maghribAngle == 0
        ? sunset
        : adjust(sunAngleTime(-params.maghribAngle, morning: false));
    final isha = params.ishaMinutes != null
        ? _fixHour(maghrib + params.ishaMinutes! / 60)
        : adjust(sunAngleTime(-params.ishaAngle!, morning: false));
    final imsak = _fixHour(fajr - 10 / 60);
    // মধ্যরাত: আজকের সূর্যাস্ত থেকে আগামীকালের সূর্যোদয়ের মাঝামাঝি।
    final (decl2, eqt2) = _sunPosition(jd + 1);
    final noonTomorrow = _fixHour(12 - eqt2);
    final cosH2 = (_sin(-0.833) - _sin(decl2) * _sin(lat)) /
        (_cos(decl2) * _cos(lat));
    final sunriseTomorrow =
        adjust(_fixHour(noonTomorrow - _arccos(cosH2) / 15));
    var midnight = (sunset + (sunriseTomorrow + 24)) / 2;
    if (midnight >= 24) midnight -= 24;

    return OfflinePrayerTimes({
      'Fajr': toDateTime(fajr),
      'Sunrise': toDateTime(sunrise),
      'Dhuhr': toDateTime(dhuhr),
      'Asr': toDateTime(asr),
      'Sunset': toDateTime(sunset),
      'Maghrib': toDateTime(maghrib),
      'Isha': toDateTime(isha),
      'Imsak': toDateTime(imsak),
      'Midnight': toDateTime(midnight),
    });
  }
}
