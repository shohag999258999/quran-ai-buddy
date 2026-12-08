import '../data/surah_list.dart';
import '../models/surah.dart';

/// Daily sabaq (today's lesson) + Bangla date helpers.
/// The sabaq cycles through Al-Fatiha and the 37 surahs of Juz Amma
/// (78–114), one per day, so every day brings a short surah.
class SabaqService {
  static final List<int> _sabaqSurahs = [
    1,
    ...List<int>.generate(37, (i) => 78 + i),
  ];

  static SurahInfo todaySabaq({DateTime? date}) {
    final d = date ?? DateTime.now();
    final dayOfYear = d.difference(DateTime(d.year, 1, 1)).inDays;
    final number = _sabaqSurahs[dayOfYear % _sabaqSurahs.length];
    return kSurahs.firstWhere((s) => s.number == number);
  }

  static const List<String> _weekdays = [
    'সোমবার',
    'মঙ্গলবার',
    'বুধবার',
    'বৃহস্পতিবার',
    'শুক্রবার',
    'শনিবার',
    'রবিবার',
  ];

  static const List<String> _months = [
    'জানুয়ারি',
    'ফেব্রুয়ারি',
    'মার্চ',
    'এপ্রিল',
    'মে',
    'জুন',
    'জুলাই',
    'আগস্ট',
    'সেপ্টেম্বর',
    'অক্টোবর',
    'নভেম্বর',
    'ডিসেম্বর',
  ];

  static String weekdayBn(DateTime d) => _weekdays[d.weekday - 1];

  static String dateBn(DateTime d) =>
      '${weekdayBn(d)}, ${toBnDigits(d.day)} '
      '${_months[d.month - 1]} ${toBnDigits(d.year)}';

  /// 5 -> ৫, 2026 -> ২০২৬
  static String toBnDigits(int n) => toBnDigitsStr(n.toString());

  /// "08" -> "০৮" (keeps leading zero, unlike the int version).
  static String toBnDigitsStr(String s) {
    const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    var out = s;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(en[i], bn[i]);
    }
    return out;
  }

  /// "17:12" (24h) -> "০৫:১২" (12h, Bangla digits).
  static String timeBn(DateTime t) {
    var h = t.hour % 12;
    if (h == 0) h = 12;
    final hh = h.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '${toBnDigitsStr(hh)}:${toBnDigitsStr(mm)}';
  }

  /// "17:12" (24h) -> "বিকেল ০৫:১২" style label.
  static String timeBnWithPeriod(DateTime t) {
    final period = t.hour < 12
        ? 'সকাল'
        : t.hour < 16
            ? 'দুপুর'
            : t.hour < 18
                ? 'বিকেল'
                : 'রাত';
    return '$period ${timeBn(t)}';
  }
}
