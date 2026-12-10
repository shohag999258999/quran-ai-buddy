/// বাংলা ক্যালেন্ডার (বঙ্গাব্দ) — বাংলাদেশের সরকারি নিয়ম।
///
/// ভিত্তি: বাংলা একাডেমির ২০১৯ সালের সংশোধিত ক্যালেন্ডার (বাংলাদেশের
/// সরকারি ক্যালেন্ডার; পশ্চিমবঙ্গের প্রথাগত পঞ্জিকা থেকে আলাদা)।
/// যাচাই করা হয়েছে ২০২৬-১২-০৯ (bangladatetoday.com-এর নিয়ম-পাতা ও
/// ১৪৩২ সনের মাসের তালিকা):
/// - নববর্ষ ১৪ এপ্রিল (পহেলা বৈশাখ); সন = ইংরেজি বছর − ৫৯৩
///   (১৪ এপ্রিল থেকে), তার আগে − ৫৯৪।
/// - বৈশাখ–আশ্বিন (১–৬ মাস) ৩১ দিন; কার্তিক, অগ্রহায়ণ, পৌষ, মাঘ
///   ৩০ দিন; ফাল্গুন ২৯ দিন (অধিবর্ষে ৩০); চৈত্র ৩০ দিন।
/// - নিশ্চিত সূত্র: ২১ ফেব্রুয়ারি ২০২৬ = ৮ ফাল্গুন ১৪৩২;
///   ১৬ ডিসেম্বর ২০২৫ = ১ পৌষ ১৪৩২; ২৬ মার্চ = ১২ চৈত্র।
class BanglaDate {
  final int day;
  final int month; // ১..১২ (১ = বৈশাখ)
  final int year;

  const BanglaDate({required this.day, required this.month, required this.year});

  String get monthBn => kBanglaMonths[month - 1];

  String get formatted => '$day $monthBn $year';
}

const List<String> kBanglaMonths = [
  'বৈশাখ',
  'জ্যৈষ্ঠ',
  'আষাঢ়',
  'শ্রাবণ',
  'ভাদ্র',
  'আশ্বিন',
  'কার্তিক',
  'অগ্রহায়ণ',
  'পৌষ',
  'মাঘ',
  'ফাল্গুন',
  'চৈত্র',
];

const List<String> kBanglaSeasons = [
  'গ্রীষ্ম',
  'গ্রীষ্ম',
  'বর্ষা',
  'বর্ষা',
  'শরৎ',
  'শরৎ',
  'হেমন্ত',
  'হেমন্ত',
  'শীত',
  'শীত',
  'বসন্ত',
  'বসন্ত',
];

/// মাসের দিন সংখ্যা (ফাল্গুন অধিবর্ষে ৩০)।
List<int> _monthLengths(bool falgun30) => [
      31, 31, 31, 31, 31, 31, // বৈশাখ–আশ্বিন
      30, 30, 30, 30, // কার্তিক–মাঘ
      falgun30 ? 30 : 29, // ফাল্গুন
      30, // চৈত্র
    ];

bool _isLeapYear(int year) =>
    (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

/// ইংরেজি তারিখ -> বাংলা তারিখ।
BanglaDate banglaDateFromGregorian(DateTime date) {
  final d = DateTime(date.year, date.month, date.day);
  // এই বাংলা সন শুরু হয়েছে কোন ১৪ এপ্রিলে?
  final startYear = d.month > 4 || (d.month == 4 && d.day >= 14)
      ? d.year
      : d.year - 1;
  final anchor = DateTime(startYear, 4, 14);
  final year = startYear - 593;
  // ফাল্গুন পড়ে (startYear+1)-এর ফেব্রুয়ারিতে — ওই বছর অধিবর্ষ কি না।
  final lengths = _monthLengths(_isLeapYear(startYear + 1));
  var remaining = d.difference(anchor).inDays;
  var month = 1;
  for (final len in lengths) {
    if (remaining < len) {
      return BanglaDate(day: remaining + 1, month: month, year: year);
    }
    remaining -= len;
    month++;
  }
  // ১৩ এপ্রিলের পরের দিন — পরের সনের ১ বৈশাখ (হওয়ার কথা নয়)।
  return BanglaDate(day: 1, month: 1, year: year + 1);
}

/// বাংলা তারিখ -> ইংরেজি তারিখ (একই নিয়মে, উল্টো দিকে)।
DateTime gregorianFromBanglaDate(BanglaDate bangla) {
  final startYear = bangla.year + 593;
  final lengths = _monthLengths(_isLeapYear(startYear + 1));
  var days = 0;
  for (var i = 0; i < bangla.month - 1; i++) {
    days += lengths[i];
  }
  days += bangla.day - 1;
  return DateTime(startYear, 4, 14).add(Duration(days: days));
}
