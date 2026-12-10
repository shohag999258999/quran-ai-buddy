import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/surah_list.dart';
import '../models/surah.dart';
import 'app_language.dart';
import 'offline_pack_service.dart';

/// AlQuran Cloud client (https://api.alquran.cloud/v1 — free, no API key).
///
/// Verified live on 2026-12-08:
/// - GET /v1/surah/112 -> 200 (Arabic text)
/// - GET /v1/surah/112/bn.bengali -> 200 (Bangla translation)
/// - GET /v1/surah/112/ar.alafasy -> 200 (audio URLs)
/// NOTE: the edition goes directly in the path (/surah/112/bn.bengali),
/// NOT as /surah/112/edition/bn.bengali (that returns 404).
class QuranApiException implements Exception {
  final String message;
  const QuranApiException(this.message);

  @override
  String toString() => message;
}

/// One search hit: an ayah that contains the searched word.
class SearchResult {
  final int surahNumber;
  final int ayahNumber;
  final String text;

  /// true = Arabic ayah text, false = Bangla translation.
  final bool isArabic;

  const SearchResult({
    required this.surahNumber,
    required this.ayahNumber,
    required this.text,
    required this.isArabic,
  });
}

class QuranApi {
  static const String _base = 'https://api.alquran.cloud/v1';
  static const Duration _timeout = Duration(seconds: 20);

  /// Search the whole Quran for [keyword].
  ///
  /// Verified live on 2026-12-08:
  /// - Arabic word -> GET /v1/search/{word}/all/quran-uthmani -> 200,
  ///   matches with surah.number + numberInSurah + plain ayah text.
  /// - Bangla word -> GET /v1/search/{word}/all/bn.bengali -> 200,
  ///   matches with surah.number + numberInSurah + Bangla translation.
  /// At most 50 results are returned (newest API order kept).
  static Future<List<SearchResult>> search(String keyword) async {
    final q = keyword.trim();
    if (q.isEmpty) return [];
    final isArabic =
        q.runes.any((r) => r >= 0x0600 && r <= 0x06FF);
    final edition = isArabic ? 'all/quran-uthmani' : 'all/bn.bengali';
    final uri = Uri.parse(
      '$_base/search/${Uri.encodeComponent(q)}/$edition',
    );
    try {
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw QuranApiException(_err('fetch', res.statusCode));
      }
      final data = (jsonDecode(res.body) as Map<String, dynamic>)['data'];
      if (data is String) {
        // The API answers 200 with "Nothing matching..." as data.
        return [];
      }
      final matches = (data as Map<String, dynamic>)['matches'] as List;
      final results = <SearchResult>[];
      for (final m in matches.cast<Map<String, dynamic>>()) {
        final surah = m['surah'] as Map<String, dynamic>;
        results.add(
          SearchResult(
            surahNumber: (surah['number'] as num).toInt(),
            ayahNumber: (m['numberInSurah'] as num).toInt(),
            text: m['text'] as String,
            isArabic: isArabic,
          ),
        );
        if (results.length >= 50) break;
      }
      return results;
    } on QuranApiException {
      rethrow;
    } catch (_) {
      throw QuranApiException(_err('network', 0));
    }
  }

  /// Fetch one surah: Arabic text + translation + per-ayah audio
  /// URLs for [qariId]. Throws [QuranApiException] with a Bangla
  /// (or English, in English mode) message on any failure.
  ///
  /// [translationEdition] is 'bn.bengali' (Muhiuddin Khan) by
  /// default, or 'en.sahih' (Saheeh International, verified
  /// 2026-12-09: GET /v1/surah/112/en.sahih -> 200) in English mode.
  ///
  /// Offline: when the offline text pack holds this surah (Bangla
  /// mode only), the Arabic + Bangla text comes from the phone and
  /// only the audio is fetched online. If the audio fetch fails
  /// but the text is available, the ayahs are still returned with
  /// an empty audio URL — the reader then shows the text and says
  /// audio needs internet (instead of failing the whole surah).
  /// In English mode the cached Bangla text is NOT used — the
  /// English translation always comes online (or the surah fails).
  static Future<SurahDetail> fetchSurah(
    int number, {
    String qariId = 'ar.alafasy',
    String translationEdition = 'bn.bengali',
  }) async {
    final SurahInfo info = kSurahs.firstWhere((s) => s.number == number);
    final useCache = translationEdition == 'bn.bengali';
    final cached = useCache ? OfflinePackService.getSurahText(number) : null;

    List<Map<String, dynamic>>? arabicAyahs;
    List<Map<String, dynamic>>? banglaAyahs;
    List<Map<String, dynamic>>? audioAyahs;
    // অনলাইনে আনা হলে সূরার আরবি নাম + ধরন এখানে থাকে;
    // ক্যাশ থেকে পড়লে খালি (রিডার তখন বাংলা নাম দেখায়)।
    var arabicName = '';
    var revelationType = '';

    if (cached != null) {
      arabicAyahs = cached.$1;
      banglaAyahs = cached.$2;
    } else {
      try {
        final responses = await Future.wait([
          http.get(Uri.parse('$_base/surah/$number')).timeout(_timeout),
          http
              .get(Uri.parse('$_base/surah/$number/$translationEdition'))
              .timeout(_timeout),
        ]);
        for (final r in responses) {
          if (r.statusCode != 200) {
            throw QuranApiException(_err('fetch', r.statusCode));
          }
        }
        final arabicData =
            (jsonDecode(responses[0].body) as Map<String, dynamic>)['data']
                as Map<String, dynamic>;
        final banglaData =
            (jsonDecode(responses[1].body) as Map<String, dynamic>)['data']
                as Map<String, dynamic>;
        arabicName = arabicData['name'] as String? ?? '';
        revelationType = arabicData['revelationType'] as String? ?? '';
        arabicAyahs =
            (arabicData['ayahs'] as List).cast<Map<String, dynamic>>();
        banglaAyahs =
            (banglaData['ayahs'] as List).cast<Map<String, dynamic>>();
      } catch (e) {
        if (e is QuranApiException) rethrow;
        throw QuranApiException(_err('network', 0));
      }
    }

    // Audio is fetched separately: its failure must not hide the text.
    try {
      final res = await http
          .get(Uri.parse('$_base/surah/$number/$qariId'))
          .timeout(_timeout);
      if (res.statusCode == 200) {
        audioAyahs =
            ((jsonDecode(res.body) as Map<String, dynamic>)['data']
                    as Map<String, dynamic>)['ayahs']
                .cast<Map<String, dynamic>>();
      }
    } catch (_) {
      audioAyahs = null;
    }

    if (arabicAyahs.length != banglaAyahs.length ||
        (audioAyahs != null &&
            audioAyahs.length != arabicAyahs.length)) {
      throw QuranApiException(_err('mismatch', 0));
    }

    final ayahs = <Ayah>[];
    for (var i = 0; i < arabicAyahs.length; i++) {
      ayahs.add(
        Ayah(
          number: arabicAyahs[i]['number'] as int,
          numberInSurah: arabicAyahs[i]['numberInSurah'] as int,
          arabicText: arabicAyahs[i]['text'] as String,
          banglaText: banglaAyahs[i]['text'] as String,
          audioUrl: audioAyahs == null
              ? ''
              : audioAyahs[i]['audio'] as String? ?? '',
        ),
      );
    }
    // সূরার আরবি নাম ও অবতীর্ণের স্থান — অনলাইনে আনা হলে উপরে
    // ভরা হয়েছে; ক্যাশ থেকে পড়লে খালি (রিডার বাংলা নাম দেখায়)।
    return SurahDetail(
      info: info,
      ayahs: _normalizeAyahs(number, ayahs),
      arabicName: arabicName,
      revelationType: revelationType,
    );
  }

  /// শুধু লেখা আনা (অফলাইন প্যাক ডাউনলোডের জন্য) — অডিও নয়।
  /// Returns raw (arabic, translation) ayah maps, exactly as the
  /// API returns them (normalisation happens at display time).
  static Future<
    (List<Map<String, dynamic>>, List<Map<String, dynamic>>)
  >
  fetchSurahTextRaw(int number) async {
    final responses = await Future.wait([
      http.get(Uri.parse('$_base/surah/$number')).timeout(_timeout),
      http.get(Uri.parse('$_base/surah/$number/bn.bengali')).timeout(_timeout),
    ]);
    for (final r in responses) {
      if (r.statusCode != 200) {
        throw QuranApiException(_err('fetch', r.statusCode));
      }
    }
    final arabic =
        (jsonDecode(responses[0].body) as Map<String, dynamic>)['data']
            as Map<String, dynamic>;
    final bangla =
        (jsonDecode(responses[1].body) as Map<String, dynamic>)['data']
            as Map<String, dynamic>;
    return (
      (arabic['ayahs'] as List).cast<Map<String, dynamic>>(),
      (bangla['ayahs'] as List).cast<Map<String, dynamic>>(),
    );
  }

  /// ভাষা অনুযায়ী ভুলের বার্তা (বাংলা ডিফল্ট, ইংরেজি মোডে ইংরেজি)।
  static String _err(String kind, int code) {
    final en = AppLanguageService.isEnglish;
    switch (kind) {
      case 'fetch':
        return en
            ? 'Surah could not be loaded (server $code). Check your internet and try again.'
            : 'সূরার তথ্য আনা যায়নি (সার্ভার $code)। ইন্টারনেট দেখে আবার চেষ্টা করুন।';
      case 'mismatch':
        return en
            ? 'Surah data did not match. Please try again.'
            : 'সূরার তথ্য মেলেনি। আবার চেষ্টা করুন।';
      default:
        return en
            ? 'No internet connection. Check your connection and try again.'
            : 'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।';
    }
  }

  // --- ছাপা মাদানি মুসহাফের আয়াত-নম্বর মেলানো ---------------------------
  // AlQuran Cloud-এর ডেটায়:
  // - ফাতিহার ১ নম্বর আয়াত হিসেবে বিসমিল্লাহ আছে, আর ৭ নম্বর
  //   আয়াতে ৬+৭ নম্বর আয়াত একসাথে আছে — দুটোই ছাপা মুসহাফের
  //   সাথে মেলে না।
  // - বাকি সূরায় (তাওবা বাদে) আয়াত ১-এর আরবি লেখার শুরুতে
  //   বিসমিল্লাহ জোড়া থাকে।
  // তাই দেখানোর সময়: বিসমিল্লাহ কখনো আয়াত নয় (সূরার উপরে নম্বর
  // ছাড়া হেডার হিসেবে দেখানো হয়), আর ফাতিহার ৭ নম্বর আয়াত
  // দুই ভাগে ভাগ করা হয়। বাংলা অর্থের নম্বরও একইভাবে মেলানো হয়।
  // কিছু না মিললে মূল তালিকাই ফেরানো হয় (ভুল নম্বর দেখানোর চেয়ে
  // আগের অবস্থাই ভালো) — কখনো বানানো লেখা বসানো হয় না।
  static List<Ayah> _normalizeAyahs(int surahNumber, List<Ayah> ayahs) {
    try {
      if (surahNumber == 1) return _normalizeFatiha(ayahs);
      if (surahNumber == 9 || ayahs.isEmpty) return ayahs;
      final first = ayahs.first;
      final stripped = _stripBismillahPrefix(first.arabicText);
      if (stripped == null) return ayahs;
      return [
        Ayah(
          number: first.number,
          numberInSurah: first.numberInSurah,
          arabicText: stripped,
          banglaText: first.banglaText,
          audioUrl: first.audioUrl,
        ),
        ...ayahs.sublist(1),
      ];
    } catch (_) {
      return ayahs;
    }
  }

  /// ফাতিহা: আয়াত ১ (বিসমিল্লাহ) বাদ; ২..৭ → ১..৬; ৭-কে দুই ভাগে ভাগ।
  static List<Ayah> _normalizeFatiha(List<Ayah> ayahs) {
    if (ayahs.length != 7) return ayahs;
    final a2 = ayahs[1];
    final a3 = ayahs[2];
    final a4 = ayahs[3];
    final a5 = ayahs[4];
    final a6 = ayahs[5];
    final a7 = ayahs[6];
    final splitAr = _splitFatihaSevenArabic(a7.arabicText);
    final splitBn = _splitFatihaSevenBangla(a7.banglaText);
    if (splitAr == null || splitBn == null) return ayahs;
    Ayah renumber(Ayah a, int n) => Ayah(
      number: a.number,
      numberInSurah: n,
      arabicText: a.arabicText,
      banglaText: a.banglaText,
      audioUrl: a.audioUrl,
    );
    return [
      renumber(a2, 1),
      renumber(a3, 2),
      renumber(a4, 3),
      renumber(a5, 4),
      renumber(a6, 5),
      Ayah(
        number: a7.number,
        numberInSurah: 6,
        arabicText: splitAr.$1,
        banglaText: splitBn.$1,
        audioUrl: a7.audioUrl,
      ),
      Ayah(
        number: a7.number,
        numberInSurah: 7,
        arabicText: splitAr.$2,
        banglaText: splitBn.$2,
        audioUrl: a7.audioUrl,
      ),
    ];
  }

  /// ফাতিহার ৭ নম্বর আয়াতের আরবি দুই ভাগে ভাগ করা ("غير" শব্দ থেকে)।
  static (String, String)? _splitFatihaSevenArabic(String text) {
    final s = _skeletonize(text);
    final pos = s.skeleton.indexOf('غير');
    if (pos < 0 || pos >= s.indices.length) return null;
    final cut = s.indices[pos];
    final part1 = text.substring(0, cut).trim();
    final part2 = text.substring(cut).trim();
    if (part1.isEmpty || part2.isEmpty) return null;
    return (part1, part2);
  }

  /// ফাতিহার ৭ নম্বর আয়াতের বাংলা অর্থ দুই ভাগে ভাগ করা
  /// (প্রথম "।"-এর পরে)।
  static (String, String)? _splitFatihaSevenBangla(String text) {
    final idx = text.indexOf('।');
    if (idx < 0) return null;
    final part1 = text.substring(0, idx + 1).trim();
    final part2 = text.substring(idx + 1).trim();
    if (part1.isEmpty || part2.isEmpty) return null;
    return (part1, part2);
  }

  /// আয়াতের লেখার শুরুতে বিসমিল্লাহ থাকলে তা কেটে ফেলা হয়;
  /// না থাকলে null।
  static String? _stripBismillahPrefix(String text) {
    final s = _skeletonize(text);
    if (!s.skeleton.startsWith(_bismillahSkeleton)) return null;
    if (s.indices.length <= _bismillahSkeleton.length) return null;
    final cut = s.indices[_bismillahSkeleton.length];
    return text.substring(cut).trim();
  }

  static const String _bismillahSkeleton = 'بسماللهالرحمنالرحيم';

  /// আরবি লেখা থেকে শুধু মূল হরফের কঙ্কাল বানানো (তাশকীল, চিহ্ন,
  /// অদৃশ্য অক্ষর বাদ), সাথে প্রতিটি হরফের মূল লেখায় অবস্থান —
  /// যাতে কঙ্কালে খুঁজে মূল লেখায় সঠিক জায়গায় কাটা যায়।
  /// যাচাই: AlQuran Cloud-এর আসল লেখা দিয়ে পরীক্ষা করা হয়েছে
  /// (ফাতিহা ৭-এর "غير" ভাগ, বাকারা ১-এর বিসমিল্লাহ কাটা)।
  static ({String skeleton, List<int> indices}) _skeletonize(String text) {
    const variants = {
      'ٱ': 'ا',
      'ی': 'ي',
      'ى': 'ي',
      'آ': 'ا',
      'أ': 'ا',
      'إ': 'ا',
    };
    final skeleton = StringBuffer();
    final indices = <int>[];
    for (var i = 0; i < text.length; i++) {
      final ch = variants[text[i]] ?? text[i];
      final code = ch.codeUnitAt(0);
      if (code >= 0x0621 && code <= 0x064A && code != 0x0640) {
        skeleton.write(ch);
        indices.add(i);
      }
    }
    return (skeleton: skeleton.toString(), indices: indices);
  }
}
