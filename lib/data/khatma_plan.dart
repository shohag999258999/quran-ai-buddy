/// 30-day khatma plan: one juz (para) per day.
/// Ranges are the standard juz boundaries (surah:ayah to surah:ayah),
/// e.g. Juz 1 = Al-Fatiha 1 to Al-Baqarah 141, Juz 30 = An-Naba 1 to An-Nas 6.
class KhatmaDay {
  final int day;
  final int startSurah;
  final int startAyah;
  final int endSurah;
  final int endAyah;

  const KhatmaDay({
    required this.day,
    required this.startSurah,
    required this.startAyah,
    required this.endSurah,
    required this.endAyah,
  });
}

const List<KhatmaDay> kKhatmaPlan = [
  KhatmaDay(day: 1, startSurah: 1, startAyah: 1, endSurah: 2, endAyah: 141),
  KhatmaDay(day: 2, startSurah: 2, startAyah: 142, endSurah: 2, endAyah: 252),
  KhatmaDay(day: 3, startSurah: 2, startAyah: 253, endSurah: 3, endAyah: 92),
  KhatmaDay(day: 4, startSurah: 3, startAyah: 93, endSurah: 4, endAyah: 23),
  KhatmaDay(day: 5, startSurah: 4, startAyah: 24, endSurah: 4, endAyah: 147),
  KhatmaDay(day: 6, startSurah: 4, startAyah: 148, endSurah: 5, endAyah: 81),
  KhatmaDay(day: 7, startSurah: 5, startAyah: 82, endSurah: 6, endAyah: 110),
  KhatmaDay(day: 8, startSurah: 6, startAyah: 111, endSurah: 7, endAyah: 87),
  KhatmaDay(day: 9, startSurah: 7, startAyah: 88, endSurah: 8, endAyah: 40),
  KhatmaDay(day: 10, startSurah: 8, startAyah: 41, endSurah: 9, endAyah: 92),
  KhatmaDay(day: 11, startSurah: 9, startAyah: 93, endSurah: 11, endAyah: 5),
  KhatmaDay(day: 12, startSurah: 11, startAyah: 6, endSurah: 12, endAyah: 52),
  KhatmaDay(day: 13, startSurah: 12, startAyah: 53, endSurah: 14, endAyah: 52),
  KhatmaDay(day: 14, startSurah: 15, startAyah: 1, endSurah: 16, endAyah: 128),
  KhatmaDay(day: 15, startSurah: 17, startAyah: 1, endSurah: 18, endAyah: 74),
  KhatmaDay(day: 16, startSurah: 18, startAyah: 75, endSurah: 20, endAyah: 135),
  KhatmaDay(day: 17, startSurah: 21, startAyah: 1, endSurah: 22, endAyah: 78),
  KhatmaDay(day: 18, startSurah: 23, startAyah: 1, endSurah: 25, endAyah: 20),
  KhatmaDay(day: 19, startSurah: 25, startAyah: 21, endSurah: 27, endAyah: 55),
  KhatmaDay(day: 20, startSurah: 27, startAyah: 56, endSurah: 29, endAyah: 45),
  KhatmaDay(day: 21, startSurah: 29, startAyah: 46, endSurah: 33, endAyah: 30),
  KhatmaDay(day: 22, startSurah: 33, startAyah: 31, endSurah: 36, endAyah: 27),
  KhatmaDay(day: 23, startSurah: 36, startAyah: 28, endSurah: 39, endAyah: 31),
  KhatmaDay(day: 24, startSurah: 39, startAyah: 32, endSurah: 41, endAyah: 46),
  KhatmaDay(day: 25, startSurah: 41, startAyah: 47, endSurah: 45, endAyah: 37),
  KhatmaDay(day: 26, startSurah: 46, startAyah: 1, endSurah: 51, endAyah: 30),
  KhatmaDay(day: 27, startSurah: 51, startAyah: 31, endSurah: 57, endAyah: 29),
  KhatmaDay(day: 28, startSurah: 58, startAyah: 1, endSurah: 66, endAyah: 12),
  KhatmaDay(day: 29, startSurah: 67, startAyah: 1, endSurah: 77, endAyah: 50),
  KhatmaDay(day: 30, startSurah: 78, startAyah: 1, endSurah: 114, endAyah: 6),
];
