import 'storage_service.dart';

/// মুহাসাবাহ — দৈনিক আমলের হিসাব (নিজের জন্য, ফোনেই থাকে)।
///
/// প্রতিদিনের চেকলিস্ট: ৫ ওয়াক্ত নামাজ, কুরআন পড়া, দোয়া/আযকার,
/// তাসবিহ, হাদিস/সিরাত পড়া, ভালো কাজ। কোনো ফতোয়া নয় — শুধু নিজের
/// হিসাব রাখা।
class MuhasabahItem {
  /// চাবি (যেমন 'fajr')।
  final String id;

  /// বাংলায় নাম।
  final String nameBn;

  const MuhasabahItem({required this.id, required this.nameBn});
}

const List<MuhasabahItem> kMuhasabahItems = [
  MuhasabahItem(id: 'fajr', nameBn: 'ফজরের নামাজ'),
  MuhasabahItem(id: 'dhuhr', nameBn: 'যোহরের নামাজ'),
  MuhasabahItem(id: 'asr', nameBn: 'আসরের নামাজ'),
  MuhasabahItem(id: 'maghrib', nameBn: 'মাগরিবের নামাজ'),
  MuhasabahItem(id: 'isha', nameBn: 'এশার নামাজ'),
  MuhasabahItem(id: 'quran', nameBn: 'কুরআন পড়া/শোনা'),
  MuhasabahItem(id: 'dua', nameBn: 'দোয়া ও আযকার'),
  MuhasabahItem(id: 'tasbih', nameBn: 'তাসবিহ'),
  MuhasabahItem(id: 'hadith', nameBn: 'হাদিস/সিরাত পড়া'),
  MuhasabahItem(id: 'good', nameBn: 'ভালো কাজ (সাহায্য করা)'),
];

/// ৫ ওয়াক্ত নামাজের চাবিগুলো।
const List<String> kMuhasabahPrayers = [
  'fajr',
  'dhuhr',
  'asr',
  'maghrib',
  'isha',
];

class MuhasabahService {
  static String dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// একদিনে কয়টি আমল হয়েছে (মোট ১০-এর মধ্যে)।
  static (int, int) dayProgress(DateTime date) {
    final done = StorageService.muhasabahDone(dateKey(date));
    final count =
        kMuhasabahItems.where((i) => done.contains(i.id)).length;
    return (count, kMuhasabahItems.length);
  }

  /// গত ৭ দিনে প্রতিটা আমল কতদিন হয়েছে (আইটেমের ক্রমে)।
  static List<int> weekCounts() {
    final counts = List<int>.filled(kMuhasabahItems.length, 0);
    final now = DateTime.now();
    for (var i = 0; i < 7; i++) {
      final done = StorageService.muhasabahDone(
        dateKey(now.subtract(Duration(days: i))),
      );
      for (var j = 0; j < kMuhasabahItems.length; j++) {
        if (done.contains(kMuhasabahItems[j].id)) counts[j]++;
      }
    }
    return counts;
  }

  /// গত ৭ দিনে কতদিন ৫ ওয়াক্ত নামাজই হয়েছে।
  static int fullPrayerDaysLastWeek() {
    var n = 0;
    final now = DateTime.now();
    for (var i = 0; i < 7; i++) {
      final done = StorageService.muhasabahDone(
        dateKey(now.subtract(Duration(days: i))),
      );
      if (kMuhasabahPrayers.every(done.contains)) n++;
    }
    return n;
  }
}
