/// দৈনিক আয়াত কার্ড — দিন ধরে ঘুরে ঘুরে আয়াত দেখানো।
///
/// এখানে শুধু আয়াতের **ঠিকানা** (সূরা:আয়াত) আছে — আরবি লেখা ও বাংলা
/// অর্থ AlQuran Cloud API থেকে আসে (আগের মতোই), কিছু বানানো হয়নি।
/// ফাতিহা এই তালিকায় নেই (অ্যাপে ফাতিহার আয়াতের নম্বর আলাদা
/// করে ভাগ করা আছে বলে)।
library;

/// (সূরা নম্বর, আয়াত নম্বর) জোড়া।
typedef AyahRef = ({int surah, int ayah});

/// প্রসিদ্ধ আয়াতগুলো — দিনের হিসেবে ঘুরে ঘুরে দেখানো হয়।
const List<AyahRef> kDailyAyahs = [
  (surah: 2, ayah: 255), // আয়াতুল কুরসি
  (surah: 2, ayah: 152),
  (surah: 2, ayah: 186),
  (surah: 2, ayah: 153),
  (surah: 3, ayah: 8),
  (surah: 13, ayah: 28),
  (surah: 16, ayah: 97),
  (surah: 94, ayah: 5),
  (surah: 94, ayah: 6),
  (surah: 55, ayah: 13),
  (surah: 112, ayah: 1),
  (surah: 112, ayah: 2),
  (surah: 112, ayah: 3),
  (surah: 112, ayah: 4),
];

/// আজকের আয়াতের ঠিকানা (বছরের দিন দিয়ে ঘোরে)।
AyahRef todayAyahRef({DateTime? date}) {
  final d = date ?? DateTime.now();
  final dayOfYear = d.difference(DateTime(d.year, 1, 1)).inDays;
  return kDailyAyahs[dayOfYear % kDailyAyahs.length];
}
