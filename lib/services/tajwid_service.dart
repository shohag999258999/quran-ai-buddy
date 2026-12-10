import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

// রঙিন তাজউইদ — Quran.com API v4-এর uthmani_tajweed এন্ডপয়েন্ট থেকে
// আনা ট্যাগ-সহ Uthmani লেখাকে রঙিন TextSpan-এ রূপান্তর করে।
//
// উৎস: https://api.quran.com/api/v4/quran/verses/uthmani_tajweed
// (2026-12-08-এ ফেচ করে যাচাই করা: chapter 1, 2, 112, 114)।
// ক্লাসের নাম হুবহু API-এর মতো: "ikhafa" (ইখফা নয়), "slnt" (নীরব)।
// অচেনা ক্লাস এলে রঙ না দিয়ে সাধারণ লেখা দেখানো হয় —
// ভুল রঙ বসানোর চেয়ে রঙ না বসানো ভালো।
// ইন্টারনেট না থাকলে বা API না পেলে null ফেরে — রিডার তখন
// সাধারণ (রঙ ছাড়া) আরবি লেখা দেখায়।
class TajwidService {
  static const String _base = 'https://api.quran.com/api/v4';

  // সূরা নম্বর -> আয়াত নম্বর -> ট্যাগ-সহ লেখা (মেমরি ক্যাশ)।
  static final Map<int, Map<int, String>> _cache = {};

  static Future<Map<int, String>?> fetchSurahTajwid(int surahNumber) async {
    if (_cache.containsKey(surahNumber)) return _cache[surahNumber];
    try {
      final verses = <int, String>{};
      var page = 1;
      while (true) {
        final uri = Uri.parse(
          '$_base/quran/verses/uthmani_tajweed'
          '?chapter_number=$surahNumber&per_page=50&page=$page',
        );
        final res =
            await http.get(uri).timeout(const Duration(seconds: 20));
        if (res.statusCode != 200) return null;
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = (data['verses'] as List?) ?? [];
        if (list.isEmpty) break;
        for (final v in list) {
          final map = v as Map<String, dynamic>;
          final key = (map['verse_key'] as String?) ?? '';
          final text = map['text_uthmani_tajweed'] as String?;
          final parts = key.split(':');
          if (text != null && parts.length == 2) {
            verses[int.tryParse(parts[1]) ?? 0] = text;
          }
        }
        final totalPages =
            (data['pagination'] as Map?)?['total_pages'] as int? ?? 1;
        if (page >= totalPages) break;
        page++;
      }
      if (verses.isEmpty) return null;
      _cache[surahNumber] = verses;
      return verses;
    } catch (_) {
      return null; // ইন্টারনেট না থাকলে সাধারণ লেখাই দেখাবে।
    }
  }

  // একটা ক্লাসের রঙ। অচেনা ক্লাসে null — রঙ বসবে না।
  // madda_* ও idgham_* দিয়ে শুরু হওয়া সব ক্লাস একই রঙ পায়।
  static Color? colorForClass(String cls) {
    if (cls.startsWith('madda_')) {
      return const Color(0xFF1565C0); // মদ — নীল
    }
    if (cls.startsWith('idgham_')) {
      return const Color(0xFFC62828); // ইদগাম — লাল
    }
    switch (cls) {
      case 'ghunnah':
        return const Color(0xFF2E7D32); // গুন্নাহ — সবুজ
      case 'qalaqah':
        return const Color(0xFFEF6C00); // ক্বলক্বলা — কমলা
      case 'ikhafa':
      case 'ikhafa_shafawi':
        return const Color(0xFF7B1FA2); // ইখফা — বেগুনি
      case 'iqlab':
        return const Color(0xFF00897B); // ইক্বলাব — ফিরোজা
      case 'slnt':
        return const Color(0xFF757575); // নীরব হরফ — ধূসর
      default:
        // ham_wasl, laam_shamsiyah ইত্যাদি — রঙ নেই।
        return null;
    }
  }

  /// ফাতিহার ৭ নম্বর আয়াতের তাজউইদ-লেখা দুই ভাগে ভাগ করা — ছাপা
  /// মুসহাফের ৬ ও ৭ নম্বর আয়াতের সীমানায় ("غير" শব্দ থেকে)।
  /// না পারলে null — রিডার তখন ৬ ও ৭-এ সাধারণ লেখা দেখাবে।
  static (String, String)? splitFatihaSeven(String tagged) =>
      splitAtWord(tagged, 'غير');

  /// ট্যাগ-সহ লেখাকে একটি শব্দের শুরুতে দুই ভাগে ভাগ করা।
  ///
  /// [wordSkeleton] — যে শব্দ থেকে দ্বিতীয় অংশ শুরু হবে, কঙ্কাল রূপে
  /// (তাশকীল/চিহ্ন ছাড়া, যেমন 'غير')। ভাগের জায়গায় খোলা ট্যাগ বন্ধ
  /// করে দ্বিতীয় অংশের শুরুতে আবার খোলা হয় — কোনো ট্যাগ ভাঙা হয় না।
  /// `<span class=end>` (আয়াত নম্বর) দ্বিতীয় অংশে থাকে।
  /// শব্দ না পেলে null।
  static (String, String)? splitAtWord(String tagged, String wordSkeleton) {
    final tagRe =
        RegExp(r'<(/?)(tajweed|span)(?:\s+class=([a-zA-Z0-9_]+))?>');
    // রান: ট্যাগের ভেতরের লেখা সেই ট্যাগের (নাম, ক্লাস) পায়।
    final runs = <({String text, String? tag, String? cls})>[];
    final openStack = <({String tag, String cls})>[];
    var pos = 0;
    for (final m in tagRe.allMatches(tagged)) {
      if (m.start > pos) {
        final open = openStack.isEmpty ? null : openStack.last;
        runs.add((
          text: tagged.substring(pos, m.start),
          tag: open?.tag,
          cls: open?.cls,
        ));
      }
      if (m.group(1) == '/') {
        if (openStack.isNotEmpty) openStack.removeLast();
      } else {
        openStack.add((tag: m.group(2)!, cls: m.group(3) ?? ''));
      }
      pos = m.end;
    }
    if (pos < tagged.length) {
      final open = openStack.isEmpty ? null : openStack.last;
      runs.add((text: tagged.substring(pos), tag: open?.tag, cls: open?.cls));
    }
    if (runs.isEmpty) return null;

    // 'end' রান (আয়াত নম্বর) আয়াতের শব্দ নয় — ভাগের হিসাবে বাদ,
    // তবে দ্বিতীয় অংশের শেষে রেখে দেওয়া হয়।
    final wordRuns = <({String text, String? tag, String? cls})>[];
    final endRuns = <({String text, String? tag, String? cls})>[];
    for (final r in runs) {
      if (r.cls == 'end') {
        endRuns.add(r);
      } else {
        wordRuns.add(r);
      }
    }
    if (wordRuns.isEmpty) return null;

    // সাধারণ লেখা + কঙ্কাল (quran_api._skeletonize-এর মতো নিয়ম):
    // শুধু মূল হরফ, তাশকীল/চিহ্ন বাদ।
    final plain = wordRuns.map((r) => r.text).join();
    final skel = StringBuffer();
    final skelIndices = <int>[];
    const variants = {
      'ٱ': 'ا',
      'ی': 'ي',
      'ى': 'ي',
      'آ': 'ا',
      'أ': 'ا',
      'إ': 'ا',
    };
    for (var i = 0; i < plain.length; i++) {
      final ch = variants[plain[i]] ?? plain[i];
      final code = ch.codeUnitAt(0);
      if (code >= 0x0621 && code <= 0x064A && code != 0x0640) {
        skel.write(ch);
        skelIndices.add(i);
      }
    }
    final cutSkel = skel.toString().indexOf(wordSkeleton);
    if (cutSkel < 0 || cutSkel >= skelIndices.length) return null;
    final cutPlain = skelIndices[cutSkel];

    // রানগুলো ভাগের জায়গায় কাটা।
    final part1 = <({String text, String? tag, String? cls})>[];
    final part2 = <({String text, String? tag, String? cls})>[];
    var offset = 0;
    for (final r in wordRuns) {
      final start = offset;
      final end = offset + r.text.length;
      offset = end;
      if (end <= cutPlain) {
        part1.add(r);
      } else if (start >= cutPlain) {
        part2.add(r);
      } else {
        final cut = cutPlain - start;
        part1.add((text: r.text.substring(0, cut), tag: r.tag, cls: r.cls));
        part2.add((text: r.text.substring(cut), tag: r.tag, cls: r.cls));
      }
    }
    part2.addAll(endRuns);
    if (part1.isEmpty || part2.isEmpty) return null;

    // ভাগের দুই পাশের বাড়তি ফাঁকা জায়গা ছাঁটা (রিডারে দেখানো
    // সাধারণ লেখার মতো — আয়াতের শেষে/শুরুতে ফাঁকা থাকে না)।
    final last1 = part1.last;
    part1[part1.length - 1] = (
      text: last1.text.trimRight(),
      tag: last1.tag,
      cls: last1.cls,
    );
    final first2 = part2.first;
    part2[0] = (
      text: first2.text.trimLeft(),
      tag: first2.tag,
      cls: first2.cls,
    );

    String build(List<({String text, String? tag, String? cls})> rs) {
      final out = StringBuffer();
      String? openTag;
      String? openCls;
      for (final r in rs) {
        if (r.text.isEmpty) continue;
        if (r.tag != openTag || r.cls != openCls) {
          if (openTag != null) out.write('</$openTag>');
          openTag = r.tag;
          openCls = r.cls;
          if (openTag != null) out.write('<$openTag class=$openCls>');
        }
        out.write(r.text);
      }
      if (openTag != null) out.write('</$openTag>');
      return out.toString();
    }

    return (build(part1), build(part2));
  }

  /// ট্যাগ-সহ লেখা থেকে TextSpan বানায়। baseStyle-এর ফন্ট/আকার রাখা
  /// হয়; রঙিন অংশে শুধু color বদলায়। <span class=end>…</span>
  /// (আয়াত-শেষের নম্বর) বাদ দেওয়া হয় — নম্বর রিডারে আলাদা দেখানো হয়।
  static TextSpan parseToSpan(String tagged, TextStyle baseStyle) {
    final spans = <TextSpan>[];
    final buffer = StringBuffer();
    Color? currentColor;
    var skippingEnd = false;

    void flush() {
      if (buffer.isEmpty) return;
      final text = buffer.toString();
      buffer.clear();
      if (skippingEnd) return;
      spans.add(
        TextSpan(
          text: text,
          style: currentColor == null
              ? baseStyle
              : baseStyle.copyWith(color: currentColor),
        ),
      );
    }

    final tagRe =
        RegExp(r'<(/?)(tajweed|span)(?:\s+class=([a-zA-Z0-9_]+))?>');
    var pos = 0;
    for (final m in tagRe.allMatches(tagged)) {
      buffer.write(tagged.substring(pos, m.start));
      final closing = m.group(1) == '/';
      final cls = m.group(3) ?? '';
      if (!closing) {
        flush();
        if (cls == 'end') {
          skippingEnd = true;
        } else {
          currentColor = colorForClass(cls);
        }
      } else {
        // Closing tag: closing tags carry no class attribute, so `cls`
        // is always '' here. If we were skipping the verse-number
        // <span class=end>, this close tag ends that span.
        flush();
        if (skippingEnd) {
          skippingEnd = false;
        } else {
          currentColor = null;
        }
      }
      pos = m.end;
    }
    buffer.write(tagged.substring(pos));
    flush();
    return TextSpan(children: spans, style: baseStyle);
  }
}

// রঙের তালিকা — রিডারের কিংবদন্তি (legend) ও কায়দার তাজউইদ পাঠে
// একই রঙ ব্যবহার হয়।
class TajwidLegendItem {
  final String nameBn;
  final Color color;

  const TajwidLegendItem(this.nameBn, this.color);
}

const List<TajwidLegendItem> kTajwidLegend = [
  TajwidLegendItem('গুন্নাহ', Color(0xFF2E7D32)),
  TajwidLegendItem('মদ', Color(0xFF1565C0)),
  TajwidLegendItem('ক্বলক্বলা', Color(0xFFEF6C00)),
  TajwidLegendItem('ইখফা', Color(0xFF7B1FA2)),
  TajwidLegendItem('ইক্বলাব', Color(0xFF00897B)),
  TajwidLegendItem('ইদগাম', Color(0xFFC62828)),
  TajwidLegendItem('নীরব হরফ', Color(0xFF757575)),
];
