/// গুরুত্বপূর্ণ ইসলামিক দিন — হিজরি তারিখ দিয়ে চিহ্নিত।
///
/// সব তারিখ **আনুমানিক**: হিজরি মাস চাঁদ দেখার উপর নির্ভরশীল, তাই
/// তারিখ এক দিন এদিক-সেদিক হতে পারে। বাংলাদেশের জন্য ইসলামিক
/// ফাউন্ডেশনের ঘোষণাই চূড়ান্ত — এটা স্ক্রিনে লেখা থাকে।
/// গ্রেগরিয়ান তারিখ Aladhan hToG দিয়ে (ফ্রি) বের করা হয়।
class ImportantDay {
  /// হিজরি দিন (১..৩০)।
  final int hijriDay;

  /// হিজরি মাস (১..১২)।
  final int hijriMonth;

  final String nameBn;
  final String noteBn;

  const ImportantDay({
    required this.hijriDay,
    required this.hijriMonth,
    required this.nameBn,
    required this.noteBn,
  });
}

const List<ImportantDay> kImportantDays = [
  ImportantDay(
    hijriDay: 1,
    hijriMonth: 1,
    nameBn: 'হিজরি নববর্ষ',
    noteBn: '১ মুহাররম — নতুন হিজরি বছরের শুরু',
  ),
  ImportantDay(
    hijriDay: 10,
    hijriMonth: 1,
    nameBn: 'আশুরা',
    noteBn: '১০ মুহাররম — এই দিনে রোজা রাখা সুন্নত',
  ),
  ImportantDay(
    hijriDay: 12,
    hijriMonth: 3,
    nameBn: 'ঈদে মিলাদুন্নবী (সা.)',
    noteBn: '১২ রবিউল আউয়াল',
  ),
  ImportantDay(
    hijriDay: 27,
    hijriMonth: 7,
    nameBn: 'শবে মিরাজ',
    noteBn: '২৭ রজব (আনুমানিক)',
  ),
  ImportantDay(
    hijriDay: 15,
    hijriMonth: 8,
    nameBn: 'শবে বরাত',
    noteBn: '১৫ শাবান — লাইলাতুল নিসফ মিন শাবান',
  ),
  ImportantDay(
    hijriDay: 1,
    hijriMonth: 9,
    nameBn: 'রমজান শুরু',
    noteBn: '১ রমজান — রোজা শুরু (চাঁদ দেখা সাপেক্ষে)',
  ),
  ImportantDay(
    hijriDay: 27,
    hijriMonth: 9,
    nameBn: 'শবে কদর (আনুমানিক)',
    noteBn: '২৭ রমজান — কদর শেষ দশকের বেজোড় রাতগুলোতে তালাশ করা হয়',
  ),
  ImportantDay(
    hijriDay: 1,
    hijriMonth: 10,
    nameBn: 'ঈদুল ফিতর',
    noteBn: '১ শাওয়াল',
  ),
  ImportantDay(
    hijriDay: 9,
    hijriMonth: 12,
    nameBn: 'আরাফার দিন',
    noteBn: '৯ জিলহজ — এই দিনে রোজা রাখা সুন্নত',
  ),
  ImportantDay(
    hijriDay: 10,
    hijriMonth: 12,
    nameBn: 'ঈদুল আজহা',
    noteBn: '১০ জিলহজ — কোরবানির ঈদ',
  ),
];
