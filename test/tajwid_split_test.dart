import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_ai_buddy/services/tajwid_service.dart';

// ফাতিহা ১:৭-এর আসল তাজউইদ মার্কআপ — Quran.com API v4
// (uthmani_tajweed, ২০২৬-১২-০৯-এ ফেচ করে যাচাই করা)।
const String fatihaSeven =
    'صِر<tajweed class=madda_normal>َٲ</tajweed>طَ <tajweed class=ham_wasl>ٱ</tajweed>لَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ <tajweed class=ham_wasl>ٱ</tajweed>لْمَغْضُوبِ عَلَيْهِمْ وَلَا <tajweed class=ham_wasl>ٱ</tajweed><tajweed class=laam_shamsiyah>ل</tajweed>ضّ<tajweed class=madda_necessary>َا</tajweed>ٓلّ<tajweed class=madda_permissible>ِي</tajweed>نَ <span class=end>٧</span>';

String stripTags(String s) => s.replaceAll(RegExp(r'<[^>]+>'), '');

void main() {
  test('ফাতিহা ৭ দুই ভাগে ভাগ হয় — ৬ ও ৭ নম্বর আয়াত', () {
    final split = TajwidService.splitFatihaSeven(fatihaSeven);
    expect(split, isNotNull);
    final (part1, part2) = split!;
    final plain1 = stripTags(part1);
    final plain2 = stripTags(part2);
    // প্রথম অংশ "সিরাতাল্লাযীনা আনআমতা আলাইহিম"-এ শেষ।
    expect(plain1.endsWith('عَلَيْهِمْ'), isTrue);
    expect(plain1.startsWith('صِر'), isTrue);
    // দ্বিতীয় অংশ "গাইরিল মাগদুবি..." থেকে শুরু।
    expect(plain2.startsWith('غَيْرِ'), isTrue);
    expect(plain2.contains('ٱلض'), isTrue); // "ٱلضَّالِّينَ" — ওয়াসলা আলিফ
    // দুই ভাগ জোড়া দিলে আসল লেখাই ফেরে (ভাগের ফাঁকা বাদে)।
    expect('$plain1 $plain2', stripTags(fatihaSeven));
  });

  test('দুই ভাগেই রঙিন তাজউইদ থাকে, ট্যাগ ভারসাম্যপূর্ণ', () {
    final split = TajwidService.splitFatihaSeven(fatihaSeven)!;
    const base = TextStyle(fontSize: 24);
    for (final part in [split.$1, split.$2]) {
      // ট্যাগ খোলা-বন্ধের সংখ্যা সমান — কোনো ট্যাগ ভাঙা নেই।
      final opens =
          RegExp(r'<(tajweed|span)\s+class=').allMatches(part).length;
      final closes = RegExp(r'</(tajweed|span)>').allMatches(part).length;
      expect(opens, closes);
      // parseToSpan ভাঙে না, আর মদের নীল রঙ আসে।
      final span = TajwidService.parseToSpan(part, base);
      final colors = <Color?>[];
      void collect(TextSpan s) {
        colors.add(s.style?.color);
        for (final c in s.children ?? <InlineSpan>[]) {
          if (c is TextSpan) collect(c);
        }
      }

      collect(span);
      expect(colors, contains(const Color(0xFF1565C0))); // মদ — নীল
    }
    // দ্বিতীয় অংশে আয়াত-শেষের নম্বর (end span) আছে।
    expect(split.$2.contains('<span class=end>'), isTrue);
  });

  test('শব্দ না পেলে null', () {
    expect(TajwidService.splitAtWord('بِسْمِ اللَّهِ', 'غير'), isNull);
    expect(TajwidService.splitAtWord('', 'غير'), isNull);
  });
}
