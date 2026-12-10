import 'storage_service.dart';

/// স্পেসড রিভিশন — সবক/সবকি/মঞ্জিলের সাথে সময়ের হিসাব।
///
/// নিয়ম (পরিকল্পনা §৩(খ)-২): একটা পড়া যোগ করার দিন, তার ১ দিন পর,
/// ৩ দিন পর ও ৭ দিন পর রিভিশন দরকার। ৭ দিনের পরেও ৭ দিন পরপর রিভিশন
/// চলতে থাকে (মঞ্জিল ভুলে না যাওয়ার জন্য)। টিক দিলে সেই দিনের
/// রিভিশন শেষ ধরা হয় — সব ফোনে সেভ থাকে।
class RevisionItem {
  /// হিফজের ক্যাটাগরি: 'sabaq' | 'sabqi' | 'manzil'।
  final String category;

  /// হিফজ আইটেমের চাবি "surah:from:to"।
  final String key;

  /// যোগ করার তারিখ।
  final DateTime added;

  /// আজ থেকে কত দিন আগে যোগ করা হয়েছে।
  final int daysSinceAdded;

  /// নির্ধারিত রিভিশনের দিন কি না (০/১/৩/৭-এর নিয়মে)।
  final bool scheduledToday;

  /// দেরি হয়ে গেছে কি না (নির্ধারিত দিন পেরিয়ে গেছে)।
  final bool overdue;

  const RevisionItem({
    required this.category,
    required this.key,
    required this.added,
    required this.daysSinceAdded,
    required this.scheduledToday,
    required this.overdue,
  });
}

class RevisionService {
  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// কোনো আইটেম আজ রিভিশনের দরকার কি না।
  static RevisionItem? dueFor(String category, String key) {
    final addedStr = StorageService.hifzAddedDate(category, key);
    if (addedStr == null) return null;
    final added = DateTime.tryParse(addedStr);
    if (added == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final addedDay = DateTime(added.year, added.month, added.day);
    final days = today.difference(addedDay).inDays;
    if (days < 0) return null;
    if (StorageService.hifzRevisedToday(key)) return null;

    // নির্ধারিত দিন: যোগের দিন (০), ১, ৩, ৭ — তারপর প্রতি ৭ দিনে।
    var scheduled = false;
    var overdue = false;
    if (days == 0 || days == 1 || days == 3 || days == 7) {
      scheduled = true;
    } else if (days > 7 && days % 7 == 0) {
      scheduled = true;
    }
    // দেরি: নির্ধারিত দিন পেরিয়ে গেছে, কিন্তু সেই দিনের পর থেকে
    // আর রিভিশন হয়নি।
    final revisions = StorageService.hifzRevisionDates(key);
    DateTime? lastRevision;
    for (final r in revisions) {
      final d = DateTime.tryParse(r);
      if (d != null && (lastRevision == null || d.isAfter(lastRevision))) {
        lastRevision = d;
      }
    }
    final dueDays = <int>[
      0,
      1,
      3,
      7,
      for (var d = 14; d <= days; d += 7) d,
    ];
    for (final dd in dueDays) {
      final dueDate = addedDay.add(Duration(days: dd));
      if (dueDate.isBefore(today) &&
          (lastRevision == null || lastRevision.isBefore(dueDate))) {
        overdue = true;
        break;
      }
    }
    if (!scheduled && !overdue) return null;
    return RevisionItem(
      category: category,
      key: key,
      added: addedDay,
      daysSinceAdded: days,
      scheduledToday: scheduled,
      overdue: overdue,
    );
  }

  /// আজ রিভিশন দরকার এমন সব আইটেম (দেরি হওয়াগুলো আগে)।
  static List<RevisionItem> dueToday() {
    final out = <RevisionItem>[];
    for (final cat in ['sabaq', 'sabqi', 'manzil']) {
      for (final key in StorageService.hifzItems(cat)) {
        final item = dueFor(cat, key);
        if (item != null) out.add(item);
      }
    }
    out.sort((a, b) {
      if (a.overdue != b.overdue) return a.overdue ? -1 : 1;
      return a.daysSinceAdded.compareTo(b.daysSinceAdded);
    });
    return out;
  }

  /// আজ রিভিশন দরকার — এমন আইটেমের সংখ্যা।
  static int dueCount() => dueToday().length;

  /// আজকের রিভিশন শেষ — টিক দেওয়া।
  static Future<void> markRevised(String key) async {
    await StorageService.addHifzRevisionDate(key, _dateKey(DateTime.now()));
  }

  /// টিক তুলে নেওয়া (ভুলে টিক দিলে)।
  static Future<void> unmarkRevised(String key) async {
    await StorageService.removeHifzRevisionDate(
      key,
      _dateKey(DateTime.now()),
    );
  }
}
