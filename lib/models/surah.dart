/// Data models for Quran content. The app never invents Quran text:
/// Arabic, Bangla translation and audio URLs all come from AlQuran Cloud
/// (https://api.alquran.cloud/v1) at run time.
library;

class SurahInfo {
  final int number;
  final String banglaName;
  final String englishName;
  final int ayahCount;

  const SurahInfo({
    required this.number,
    required this.banglaName,
    required this.englishName,
    required this.ayahCount,
  });
}

class Ayah {
  /// Global ayah number in the whole Quran (1..6236).
  final int number;
  final int numberInSurah;
  final String arabicText;
  final String banglaText;

  /// Direct MP3 URL of this ayah recited by the chosen real qari.
  final String audioUrl;

  const Ayah({
    required this.number,
    required this.numberInSurah,
    required this.arabicText,
    required this.banglaText,
    required this.audioUrl,
  });
}

class SurahDetail {
  final SurahInfo info;
  final List<Ayah> ayahs;

  /// সূরার আরবি নাম (যেমন سُورَةُ الْفَاتِحَةِ) — AlQuran Cloud থেকে।
  final String arabicName;

  /// অবতীর্ণের স্থান: 'Meccan' বা 'Medinan' — AlQuran Cloud থেকে।
  final String revelationType;

  const SurahDetail({
    required this.info,
    required this.ayahs,
    this.arabicName = '',
    this.revelationType = '',
  });
}
