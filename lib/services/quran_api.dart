import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/surah_list.dart';
import '../models/surah.dart';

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

class QuranApi {
  static const String _base = 'https://api.alquran.cloud/v1';
  static const Duration _timeout = Duration(seconds: 20);

  /// Fetch one surah: Arabic text + Bangla translation + per-ayah audio
  /// URLs for [qariId]. Throws [QuranApiException] with a Bangla message
  /// on any failure (no network, server error, mismatched data).
  static Future<SurahDetail> fetchSurah(
    int number, {
    String qariId = 'ar.alafasy',
  }) async {
    final SurahInfo info = kSurahs.firstWhere((s) => s.number == number);
    try {
      final responses = await Future.wait([
        http.get(Uri.parse('$_base/surah/$number')).timeout(_timeout),
        http
            .get(Uri.parse('$_base/surah/$number/bn.bengali'))
            .timeout(_timeout),
        http.get(Uri.parse('$_base/surah/$number/$qariId')).timeout(_timeout),
      ]);
      for (final r in responses) {
        if (r.statusCode != 200) {
          throw QuranApiException(
            'সূরার তথ্য আনা যায়নি (সার্ভার ${r.statusCode})। ইন্টারনেট দেখে আবার চেষ্টা করুন।',
          );
        }
      }
      final arabic =
          (jsonDecode(responses[0].body) as Map<String, dynamic>)['data']
              as Map<String, dynamic>;
      final bangla =
          (jsonDecode(responses[1].body) as Map<String, dynamic>)['data']
              as Map<String, dynamic>;
      final audio =
          (jsonDecode(responses[2].body) as Map<String, dynamic>)['data']
              as Map<String, dynamic>;

      final arabicAyahs =
          (arabic['ayahs'] as List).cast<Map<String, dynamic>>();
      final banglaAyahs =
          (bangla['ayahs'] as List).cast<Map<String, dynamic>>();
      final audioAyahs =
          (audio['ayahs'] as List).cast<Map<String, dynamic>>();

      if (arabicAyahs.length != banglaAyahs.length ||
          arabicAyahs.length != audioAyahs.length) {
        throw const QuranApiException(
          'সূরার তথ্য মেলেনি। আবার চেষ্টা করুন।',
        );
      }

      final ayahs = <Ayah>[];
      for (var i = 0; i < arabicAyahs.length; i++) {
        ayahs.add(
          Ayah(
            number: arabicAyahs[i]['number'] as int,
            numberInSurah: arabicAyahs[i]['numberInSurah'] as int,
            arabicText: arabicAyahs[i]['text'] as String,
            banglaText: banglaAyahs[i]['text'] as String,
            audioUrl: audioAyahs[i]['audio'] as String,
          ),
        );
      }
      return SurahDetail(info: info, ayahs: ayahs);
    } on QuranApiException {
      rethrow;
    } catch (_) {
      throw const QuranApiException(
        'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।',
      );
    }
  }
}
