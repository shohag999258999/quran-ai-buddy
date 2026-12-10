import 'dart:convert';

import 'storage_service.dart';

/// ভুলের ডায়েরি — তিলাওয়াত যাচাইয়ের প্রতিটা ভুল ফোনে জমা হয়।
///
/// ভয়েস চ্যাটের `_checkRecitation` ভুল পেলেই এখানে লগ করে (এক লাইনের
/// জোড়া — ভয়েসের কোড বদলানো হয়নি)। কোনো সার্ভার নেই, সব ফোনে থাকে।
/// একই শব্দ বারবার ভুল হলে গুনে দেখানো হয় ("আমার বারবার ভুল")।
class ErrorDiaryEntry {
  /// সূরার নম্বর।
  final int surah;

  /// আয়াতের নম্বর (সূরার ভেতরে)।
  final int ayah;

  /// সঠিক শব্দ (আরবি)।
  final String correctWord;

  /// শোনা শব্দ (আরবি) — বাদ পড়লে ''।
  final String heardWord;

  /// 'different' | 'missing' | 'extra'।
  final String kind;

  /// যেদিন ভুল হয়েছে (yyyy-MM-dd)।
  final String date;

  const ErrorDiaryEntry({
    required this.surah,
    required this.ayah,
    required this.correctWord,
    required this.heardWord,
    required this.kind,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'surah': surah,
        'ayah': ayah,
        'correct': correctWord,
        'heard': heardWord,
        'kind': kind,
        'date': date,
      };

  static ErrorDiaryEntry? fromJson(Map<String, dynamic> j) {
    try {
      return ErrorDiaryEntry(
        surah: (j['surah'] as num).toInt(),
        ayah: (j['ayah'] as num).toInt(),
        correctWord: j['correct'] as String,
        heardWord: (j['heard'] as String?) ?? '',
        kind: (j['kind'] as String?) ?? 'different',
        date: (j['date'] as String?) ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  /// একই শব্দের ভুল গোনার চাবি।
  String get groupKey => '$surah:$ayah:$correctWord';
}

/// একই শব্দের ভুলের সমষ্টি — ড্রিলের তালিকায় দেখানো হয়।
class ErrorGroup {
  final ErrorDiaryEntry sample;
  final int count;

  /// শেষ ভুলের তারিখ।
  final String lastDate;

  const ErrorGroup({
    required this.sample,
    required this.count,
    required this.lastDate,
  });
}

class ErrorDiaryService {
  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  /// তিলাওয়াত যাচাইয়ের একটা ভুল জমা করা। সঠিক হলে কিছু করে না।
  static Future<void> logCheck({
    required bool correct,
    required int surah,
    required int ayah,
    String? correctWord,
    String? heardWord,
    required String kind,
  }) async {
    if (correct || correctWord == null || correctWord.isEmpty) return;
    final entry = ErrorDiaryEntry(
      surah: surah,
      ayah: ayah,
      correctWord: correctWord,
      heardWord: heardWord ?? '',
      kind: kind,
      date: _todayKey(),
    );
    final list = entries()..add(entry);
    // বেশি জমে গেলে পুরনো ২০০টির বেশি রাখা হয় না।
    final trimmed = list.length > 200
        ? list.sublist(list.length - 200)
        : list;
    await StorageService.setErrorDiaryRaw(
      trimmed.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  /// সব ভুল (খারাপ এন্ট্রি বাদ দিয়ে)।
  static List<ErrorDiaryEntry> entries() {
    final out = <ErrorDiaryEntry>[];
    for (final raw in StorageService.errorDiaryRaw()) {
      try {
        final e = ErrorDiaryEntry.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        if (e != null) out.add(e);
      } catch (_) {
        // একটা খারাপ এন্ট্রি বাকিগুলোকে নষ্ট করবে না।
      }
    }
    return out;
  }

  /// শব্দ ধরে গোষ্ঠী — সবচেয়ে বেশিবার ভুল হওয়া শব্দ আগে।
  static List<ErrorGroup> grouped() {
    final map = <String, List<ErrorDiaryEntry>>{};
    for (final e in entries()) {
      (map[e.groupKey] ??= []).add(e);
    }
    final groups = map.values.map((list) {
      list.sort((a, b) => b.date.compareTo(a.date));
      return ErrorGroup(
        sample: list.first,
        count: list.length,
        lastDate: list.first.date,
      );
    }).toList();
    groups.sort((a, b) => b.count.compareTo(a.count));
    return groups;
  }

  /// মোট ভুলের সংখ্যা (সব এন্ট্রি)।
  static int totalCount() => entries().length;

  /// এই সপ্তাহে (গত ৭ দিনে) কত ভুল হয়েছে।
  static int weekCount() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    var n = 0;
    for (final e in entries()) {
      final d = DateTime.tryParse(e.date);
      if (d != null && !d.isBefore(cutoff)) n++;
    }
    return n;
  }

  /// একটা শব্দের সব ভুল মুছে ফেলা ("শিখে গেছি")।
  static Future<void> clearWord(String groupKey) async {
    final list =
        entries().where((e) => e.groupKey != groupKey).toList();
    await StorageService.setErrorDiaryRaw(
      list.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  /// পুরো ডায়েরি মুছে ফেলা।
  static Future<void> clearAll() async {
    await StorageService.setErrorDiaryRaw([]);
  }
}
