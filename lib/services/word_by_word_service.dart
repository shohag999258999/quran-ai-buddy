// শব্দে শব্দে অর্থ (পরিকল্পনা §৩(ক)-২) — আয়াতে ট্যাপ করলে প্রতিটা
// শব্দের নিচে ছোট করে বাংলা অর্থ।
//
// উৎস: Quran.com API v4 — GET /verses/by_chapter/{n}?words=true
// &word_fields=text_uthmani&language=bn
// যাচাই ২০২৬-১২-০৯ (লাইভ ফেচ):
// - 112:1 — قُلْ=বলো, هُوَ=তিনি, ٱللَّهُ=আল্লাহ, أَحَدٌ=এক-অদ্বিতীয়
// - 1:1–1:7 (ফাতিহা পুরো) ও 2:255 (আয়াতুল কুরসি) — সব শব্দে
//   বাংলা অর্থ এসেছে, language_name "bengali"।
// - `language=bn` না দিলে শব্দের অর্থ ইংরেজিতে আসে — তাই এই
//   প্যারামিটার বাধ্যতামূলক।
// - আয়াত-শেষের চিহ্ন (char_type_name "end", যেমন ١) বাদ দেওয়া হয়।
//
// সীমা: শব্দের অর্থ Quran.com-এর word-by-word ডেটাসেট থেকে —
// AlQuran Cloud-এ বাংলা শব্দ-ধরে-ধরে অর্থ নেই (তাদের
// quran-wordbyword সংস্করণ দুটোই ইংরেজি — ২০২৬-১২-০৯ যাচাই)।
// শব্দের আরবি লেখা Quran.com-এর Uthmani — AlQuran Cloud-এর
// লেখার সাথে তাশকীলে সামান্য পার্থক্য থাকতে পারে। শিক্ষক
// মিলিয়ে দেখবেন — সন্দেহজনক অর্থ বসানো হয়নি, API যা দেয়
// তাই দেখানো হয়।
import 'dart:convert';

import 'package:http/http.dart' as http;

class WordMeaning {
  final String arabic;
  final String bangla;

  const WordMeaning({required this.arabic, required this.bangla});
}

class WordByWordService {
  static const String _base = 'https://api.quran.com/api/v4';

  // সূরা নম্বর -> (আয়াত নম্বর -> শব্দের তালিকা)। Quran.com-এর
  // আয়াত নম্বর = ছাপা মুসহাফের নম্বর (ফাতিহায় বিসমিল্লাহ ১)।
  static final Map<int, Map<int, List<WordMeaning>>> _cache = {};

  static Future<Map<int, List<WordMeaning>>?> fetchSurahWords(
    int surahNumber,
  ) async {
    if (_cache.containsKey(surahNumber)) return _cache[surahNumber];
    try {
      final words = <int, List<WordMeaning>>{};
      var page = 1;
      while (true) {
        final uri = Uri.parse(
          '$_base/verses/by_chapter/$surahNumber'
          '?words=true&word_fields=text_uthmani&language=bn'
          '&per_page=50&page=$page',
        );
        final res = await http.get(uri).timeout(const Duration(seconds: 20));
        if (res.statusCode != 200) return null;
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final verses = (data['verses'] as List?) ?? [];
        if (verses.isEmpty) break;
        for (final v in verses) {
          final map = v as Map<String, dynamic>;
          final key = (map['verse_key'] as String?) ?? '';
          final parts = key.split(':');
          if (parts.length != 2) continue;
          final verseNo = int.tryParse(parts[1]) ?? 0;
          final list = <WordMeaning>[];
          for (final w in (map['words'] as List? ?? [])) {
            final wm = w as Map<String, dynamic>;
            // শুধু আসল শব্দ — আয়াত-শেষের নম্বর (end) বাদ।
            if (wm['char_type_name'] != 'word') continue;
            final ar = wm['text_uthmani'] as String?;
            if (ar == null || ar.isEmpty) continue;
            final tr =
                (wm['translation'] as Map?)?['text'] as String?;
            list.add(
              WordMeaning(arabic: ar, bangla: (tr ?? '').trim()),
            );
          }
          if (list.isNotEmpty) words[verseNo] = list;
        }
        final totalPages =
            (data['pagination'] as Map?)?['total_pages'] as int? ?? 1;
        if (page >= totalPages) break;
        page++;
      }
      if (words.isEmpty) return null;
      _cache[surahNumber] = words;
      return words;
    } catch (_) {
      return null; // ইন্টারনেট না থাকলে শব্দের অর্থ দেখাবে না।
    }
  }
}
