// হাফেজি মুসহাফ (পরিকল্পনা §৩(খ)-১) — মাদানি পাতার লেআউটে পড়া।
//
// উৎস: AlQuran Cloud — GET /v1/page/{1..604}/quran-uthmani (আরবি)
// + GET /v1/page/{n}/bn.bengali (বাংলা অর্থ, মুহিউদ্দিন খান)।
// যাচাই ২০২৬-১২-০৯ (লাইভ ফেচ):
// - পাতা ১: ফাতিহা ১:১–১:৭; পাতা ২২: বাকারা ২:১৪২ থেকে
//   (পারা ২ শুরু); পাতা ৫৮২: সূরা নাবা ৭৮:১ থেকে (পারা ৩০ শুরু);
//   পাতা ৬০৪: ইখলাস–নাস (১১২–১১৪)।
// - ৩০ পারার শুরুর পাতা সব যাচাই করা: ১, ২২, ৪২, ৬২, ৮২, ১০২,
//   ১২১, ১৪২, ১৬২, ১৮২, ২০১, ২২২, ২৪২, ২৬২, ২৮২, ৩০২, ৩২২,
//   ৩৪২, ৩৬২, ৩৮২, ৪০২, ৪২২, ৪৪২, ৪৬২, ৪৮২, ৫০২, ৫২২, ৫৪২,
//   ৫৬২, ৫৮২ — প্রথম আয়াত ছাপা মাদানি মুসহাফের পারা শুরুর
//   সাথে মিলেছে।
//
// সীমা (সৎভাবে): পাতার আয়াতগুলো ছাপা মুসহাফের পাতার সাথে
// হুবহু মেলে (একই আয়াত), কিন্তু লাইনের ভাঙন (১৫ লাইন) প্রবাহমান
// — ছাপা পাতার হুবহু লাইন-ভাঙন নয় (সেটার জন্য প্রতি শব্দের
// line_number লাগে — Quran.com word API দিয়ে পরে করা যাবে)।
// ফাতিহার বিসমিল্লাহ এখানে ১ নম্বর আয়াত হিসেবেই দেখানো হয় —
// মাদানি মুসহাফে তাই আছে (রিডারের মতো আলাদা করা হয়নি)।
import 'dart:convert';

import 'package:http/http.dart' as http;

class MushafAyah {
  final int surah;
  final int numberInSurah;
  final int globalNumber;
  final String arabic;
  final String bangla;

  const MushafAyah({
    required this.surah,
    required this.numberInSurah,
    required this.globalNumber,
    required this.arabic,
    required this.bangla,
  });
}

class MushafPage {
  final int page;
  final List<MushafAyah> ayahs;

  /// সূরা নম্বর -> আরবি নাম (যেমন سُورَةُ الْبَقَرَةِ)।
  final Map<int, String> surahArabicNames;

  /// সূরা নম্বর -> 'Meccan' / 'Medinan'।
  final Map<int, String> surahRevelation;

  const MushafPage({
    required this.page,
    required this.ayahs,
    required this.surahArabicNames,
    required this.surahRevelation,
  });
}

class MushafService {
  static const String _base = 'https://api.alquran.cloud/v1';
  static const int totalPages = 604;

  /// পারা -> শুরুর পাতা (মাদানি মুসহাফ — ২০২৬-১২-০৯-এ ৩০টিই
  /// API দিয়ে যাচাই করা)।
  static const Map<int, int> juzStartPages = {
    1: 1, 2: 22, 3: 42, 4: 62, 5: 82, 6: 102, 7: 121, 8: 142,
    9: 162, 10: 182, 11: 201, 12: 222, 13: 242, 14: 262, 15: 282,
    16: 302, 17: 322, 18: 342, 19: 362, 20: 382, 21: 402, 22: 422,
    23: 442, 24: 462, 25: 482, 26: 502, 27: 522, 28: 542, 29: 562,
    30: 582,
  };

  /// এই পাতাটা কোন পারায় আছে।
  static int juzOfPage(int page) {
    var juz = 1;
    for (final entry in juzStartPages.entries) {
      if (page >= entry.value) juz = entry.key;
    }
    return juz;
  }

  static final Map<int, MushafPage> _cache = {};

  static Future<MushafPage?> fetchPage(int page) async {
    if (page < 1 || page > totalPages) return null;
    if (_cache.containsKey(page)) return _cache[page];
    try {
      final responses = await Future.wait([
        http
            .get(Uri.parse('$_base/page/$page/quran-uthmani'))
            .timeout(const Duration(seconds: 20)),
        http
            .get(Uri.parse('$_base/page/$page/bn.bengali'))
            .timeout(const Duration(seconds: 20)),
      ]);
      for (final r in responses) {
        if (r.statusCode != 200) return null;
      }
      final arabicData =
          (jsonDecode(responses[0].body) as Map<String, dynamic>)['data']
              as Map<String, dynamic>;
      final banglaData =
          (jsonDecode(responses[1].body) as Map<String, dynamic>)['data']
              as Map<String, dynamic>;
      final arabicAyahs =
          (arabicData['ayahs'] as List).cast<Map<String, dynamic>>();
      final banglaAyahs =
          (banglaData['ayahs'] as List).cast<Map<String, dynamic>>();
      if (arabicAyahs.length != banglaAyahs.length) return null;
      final ayahs = <MushafAyah>[];
      final names = <int, String>{};
      final revelation = <int, String>{};
      for (var i = 0; i < arabicAyahs.length; i++) {
        final a = arabicAyahs[i];
        final surah = (a['surah'] as Map<String, dynamic>);
        final surahNo = (surah['number'] as num).toInt();
        names[surahNo] = surah['name'] as String? ?? '';
        revelation[surahNo] =
            surah['revelationType'] as String? ?? '';
        ayahs.add(
          MushafAyah(
            surah: surahNo,
            numberInSurah: (a['numberInSurah'] as num).toInt(),
            globalNumber: (a['number'] as num).toInt(),
            arabic: a['text'] as String,
            bangla: banglaAyahs[i]['text'] as String,
          ),
        );
      }
      final result = MushafPage(
        page: page,
        ayahs: ayahs,
        surahArabicNames: names,
        surahRevelation: revelation,
      );
      _cache[page] = result;
      return result;
    } catch (_) {
      return null;
    }
  }
}
