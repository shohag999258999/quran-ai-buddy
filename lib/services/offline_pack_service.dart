// অফলাইন প্যাক (পরিকল্পনা §৩(ক)-১) — ইন্টারনেট ছাড়া পড়া।
//
// ১. টেক্সট প্যাক: পুরো কুরআনের আরবি লেখা + বাংলা অর্থ
//    (AlQuran Cloud থেকে একবার নিয়ে ফোনে ক্যাশ করা, সূরা ধরে
//    ধরে — SharedPreferences-এ JSON হিসেবে)। ডাউনলোড শেষ হলে
//    রিডার ইন্টারনেট ছাড়াই লেখা দেখায়; অডিও তখনো অনলাইনে
//    আসে (অডিও প্যাক না থাকলে)।
// ২. জুজ আম্মার অডিও: ৩৭ সূরার (৭৮–১১৪) প্রতিটা আয়াতের MP3
//    বর্তমান কারির কণ্ঠে ফোনে ডাউনলোড করা (app documents
//    ফোল্ডারে)। ডাউনলোড শেষ হলে জুজ আম্মা ইন্টারনেট ছাড়াই
//    শোনা যায়।
// ৩. পুরো অডিও প্যাক: এই ব্যাচে নয় — জুজ আম্মার অডিওর কাঠামো
//    একই; পুরো কুরআনের ৬,২৩৬ আয়াতের MP3 প্রায় ১.৫–২ GB হবে,
//    তাই আলাদা ধাপে (ব্যবহারকারীর সিদ্ধান্ত নিয়ে) আসবে।
//
// কোনো লেখা/অর্থ নিজে বানানো হয় না — সব AlQuran Cloud-এর
// যাচাই করা ডেটা (আরবি: quran-uthmani, বাংলা: bn.bengali —
// মুহিউদ্দিন খান)।
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'quran_api.dart';
import 'storage_service.dart';

class OfflinePackService {
  static const int totalSurahs = 114;

  /// জুজ আম্মা: সূরা ৭৮–১১৪, মোট আয়াত ৫৬৪।
  static const int juzAmmaFirstSurah = 78;
  static const int juzAmmaLastSurah = 114;
  static const int juzAmmaAyahCount = 564;

  // --- টেক্সট প্যাক ------------------------------------------------------

  /// ক্যাশ করা সূরার লেখা — (আরবি আয়াত, বাংলা আয়াত)।
  /// QuranApi.fetchSurah এটা দেখে অফলাইনে লেখা দেখায়।
  /// null = এই সূরা ক্যাশে নেই।
  static (
    List<Map<String, dynamic>>,
    List<Map<String, dynamic>>,
  )?
  getSurahText(int number) {
    final raw = StorageService.offlineTextJson(number);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final ar = (data['ar'] as List).cast<String>();
      final bn = (data['bn'] as List).cast<String>();
      final nums = (data['nums'] as List).cast<int>();
      final inSurah = (data['inSurah'] as List).cast<int>();
      if (ar.length != bn.length || ar.length != nums.length) return null;
      List<Map<String, dynamic>> build(List<String> texts) => [
        for (var i = 0; i < texts.length; i++)
          {
            'number': nums[i],
            'numberInSurah': inSurah[i],
            'text': texts[i],
          },
      ];
      return (build(ar), build(bn));
    } catch (_) {
      return null;
    }
  }

  static bool isTextPackComplete() =>
      StorageService.offlineTextDoneSurahs().length >= totalSurahs;

  static int textPackDoneCount() =>
      StorageService.offlineTextDoneSurahs().length;

  static int textPackSizeBytes() => StorageService.offlineTextSizeBytes();

  static int offlineAudioSizeBytes() =>
      StorageService.offlineAudioSizeBytes();

  /// পুরো কুরআনের লেখা ডাউনলোড করা (সূরা ধরে ধরে)।
  /// [onProgress] প্রতি সূরার পর ডাকা হয় (done, total, surahNumber)।
  /// ব্যর্থ সূরাগুলো ফেরত দেওয়া হয় — ডাউনলোড থামে না।
  static Future<List<int>> downloadTextPack(
    void Function(int done, int total, int surah) onProgress,
  ) async {
    final failed = <int>[];
    var done = StorageService.offlineTextDoneSurahs().length;
    var size = StorageService.offlineTextSizeBytes();
    for (var n = 1; n <= totalSurahs; n++) {
      if (StorageService.offlineTextDoneSurahs().contains(n)) {
        onProgress(done, totalSurahs, n);
        continue;
      }
      try {
        final (arabic, bangla) = await QuranApi.fetchSurahTextRaw(n);
        final json = jsonEncode({
          'ar': [for (final a in arabic) a['text'] as String],
          'bn': [for (final a in bangla) a['text'] as String],
          'nums': [for (final a in arabic) a['number'] as int],
          'inSurah': [
            for (final a in arabic) a['numberInSurah'] as int,
          ],
        });
        await StorageService.setOfflineTextJson(n, json);
        await StorageService.setOfflineTextDoneSurah(n, true);
        size += json.length;
        await StorageService.setOfflineTextSizeBytes(size);
        done++;
      } catch (_) {
        failed.add(n);
      }
      onProgress(done, totalSurahs, n);
    }
    return failed;
  }

  static Future<void> deleteTextPack() async {
    for (var n = 1; n <= totalSurahs; n++) {
      await StorageService.removeOfflineTextJson(n);
      await StorageService.setOfflineTextDoneSurah(n, false);
    }
    await StorageService.setOfflineTextSizeBytes(0);
  }

  // --- জুজ আম্মার অডিও ----------------------------------------------------

  static Future<Directory> _audioDir(String qariId) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/offline_audio/$qariId');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static String _audioFileName(int globalAyah) => '$globalAyah.mp3';

  /// ডাউনলোড করা থাকলে ফাইলের পথ, না থাকলে null (sync — রিডার
  /// থেকে প্রতি আয়াতে ডাকা হয়)।
  static String? localAudioPath(String qariId, int globalAyah) {
    // getApplicationDocumentsDirectory() async — তাই পথটি
    // SharedPreferences-এ মনে রাখা হয় (প্রথম ডাউনলোডে সেভ হয়)।
    final base = _audioBasePath;
    if (base == null) return null;
    final file = File('$base/$qariId/${_audioFileName(globalAyah)}');
    return file.existsSync() ? file.path : null;
  }

  static String? _audioBasePath;

  /// অ্যাপ চালু হলে একবার ডাকতে হয় (ডকুমেন্ট ফোল্ডারের পথ মনে
  /// রাখার জন্য)। ব্যর্থ হলে অডিও প্যাক কাজ করবে না, টেক্সট
  /// প্যাক ঠিকই চলবে।
  static Future<void> init() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      _audioBasePath = '${docs.path}/offline_audio';
    } catch (_) {
      _audioBasePath = null;
    }
  }

  /// জুজ আম্মার অডিও ডাউনলোড করা (বর্তমান কারির কণ্ঠে)।
  /// [onProgress] প্রতি আয়াতের পর ডাকা হয় (done, total)।
  /// Returns ব্যর্থ আয়াতের সংখ্যা।
  static Future<int> downloadJuzAmmaAudio(
    String qariId,
    void Function(int done, int total) onProgress,
  ) async {
    final dir = await _audioDir(qariId);
    var done = 0;
    var failed = 0;
    var size = 0;
    // আগে থেকে থাকা ফাইলের আকার গোনা হয় (আবার ডাউনলোড নয়)।
    for (var n = juzAmmaFirstSurah; n <= juzAmmaLastSurah; n++) {
      List<Map<String, dynamic>> audioAyahs;
      try {
        final res = await http
            .get(
              Uri.parse(
                'https://api.alquran.cloud/v1/surah/$n/$qariId',
              ),
            )
            .timeout(const Duration(seconds: 30));
        if (res.statusCode != 200) {
          failed += _ayahCountOf(n);
          onProgress(done, juzAmmaAyahCount);
          continue;
        }
        final data = (jsonDecode(res.body) as Map<String, dynamic>)['data']
            as Map<String, dynamic>;
        audioAyahs =
            (data['ayahs'] as List).cast<Map<String, dynamic>>();
      } catch (_) {
        failed += _ayahCountOf(n);
        onProgress(done, juzAmmaAyahCount);
        continue;
      }
      for (final ayah in audioAyahs) {
        final global = ayah['number'] as int;
        final file = File('${dir.path}/${_audioFileName(global)}');
        if (await file.exists()) {
          size += await file.length();
          done++;
          onProgress(done, juzAmmaAyahCount);
          continue;
        }
        final url = ayah['audio'] as String?;
        if (url == null || url.isEmpty) {
          failed++;
          onProgress(done, juzAmmaAyahCount);
          continue;
        }
        try {
          final res = await http
              .get(Uri.parse(url))
              .timeout(const Duration(seconds: 60));
          if (res.statusCode != 200 || res.bodyBytes.isEmpty) {
            failed++;
          } else {
            await file.writeAsBytes(res.bodyBytes);
            size += res.bodyBytes.length;
            done++;
          }
        } catch (_) {
          failed++;
        }
        onProgress(done, juzAmmaAyahCount);
      }
    }
    await StorageService.setOfflineAudioQari(qariId);
    await StorageService.setOfflineAudioDone(failed == 0 && done > 0);
    await StorageService.setOfflineAudioSizeBytes(size);
    return failed;
  }

  /// এক সূরার আয়াত সংখ্যা (ছাপা মুসহাফের সাথে মিলিয়ে —
  /// AlQuran Cloud-এর numberOfAyahs-এর সাথে একই)।
  static int _ayahCountOf(int surah) => _juzAmmaAyahCounts[surah] ?? 0;

  /// জুজ আম্মার প্রতি সূরার আয়াত সংখ্যা (ছাপা মুসহাফের সাথে
  /// মিলিয়ে — AlQuran Cloud-এর numberOfAyahs-এর সাথে একই)।
  static const Map<int, int> _juzAmmaAyahCounts = {
    78: 40, 79: 46, 80: 42, 81: 29, 82: 19, 83: 36, 84: 25, 85: 22,
    86: 17, 87: 19, 88: 26, 89: 30, 90: 20, 91: 15, 92: 21, 93: 11,
    94: 8, 95: 8, 96: 19, 97: 5, 98: 8, 99: 8, 100: 11, 101: 11,
    102: 8, 103: 3, 104: 9, 105: 5, 106: 4, 107: 7, 108: 3, 109: 6,
    110: 3, 111: 5, 112: 4, 113: 5, 114: 6,
  };

  /// জুজ আম্মার অডিও কতটুকু ডাউনলোড হয়েছে (ফাইল গুনে)।
  static Future<(int, int)> juzAmmaAudioProgress(String qariId) async {
    if (_audioBasePath == null) return (0, juzAmmaAyahCount);
    final dir = Directory('$_audioBasePath/$qariId');
    if (!await dir.exists()) return (0, juzAmmaAyahCount);
    var count = 0;
    await for (final f in dir.list()) {
      if (f is File && f.path.endsWith('.mp3')) count++;
    }
    return (count, juzAmmaAyahCount);
  }

  static Future<void> deleteJuzAmmaAudio(String qariId) async {
    if (_audioBasePath == null) return;
    final dir = Directory('$_audioBasePath/$qariId');
    if (await dir.exists()) await dir.delete(recursive: true);
    await StorageService.setOfflineAudioDone(false);
    await StorageService.setOfflineAudioSizeBytes(0);
  }

  /// বাইটকে পড়ার মতো আকারে (KB/MB) — বাংলা অঙ্কে নয়, সংখ্যা
  /// যেমন আছে তেমন (যেমন "12.4 MB")।
  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
