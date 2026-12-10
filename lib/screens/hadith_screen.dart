import 'package:material_ui/material_ui.dart';

import '../data/islamic_topics.dart';
import '../theme.dart';

/// দৈনিক ছোট হাদিস — যাচাই করা ৯টি হাদিস।
///
/// প্রতিটি কার্ডে: বিষয়ের চিপ → মূল আরবি পাঠ (তাশকীলসহ) → বাংলা
/// উচ্চারণ → বাংলা অর্থ → উৎস। আরবি যাচাই না হলে "শিক্ষক যাচাই
/// করবেন" দেখানো হয়, ভুল আরবি বসানো হয় না।
class HadithScreen extends StatelessWidget {
  const HadithScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Scaffold(
      appBar: AppBar(title: const Text('দৈনিক হাদিস')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'প্রতিদিন একটি হাদিস — আরবি, উচ্চারণ ও অর্থসহ',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          for (final hadith in kDailyHadiths)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tc.accentLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        hadith.topic,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: cs.tertiary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (hadith.arabic.isNotEmpty) ...[
                      Text(
                        hadith.arabic,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 24,
                          height: 1.9,
                          fontFamily: 'AmiriQuran',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        hadith.transliteration,
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.6,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: tc.accentLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'আরবি পাঠ: শিক্ষক যাচাই করবেন',
                          style: TextStyle(
                            fontSize: 15,
                            color: cs.tertiary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Text(
                      hadith.text,
                      style: const TextStyle(fontSize: 20, height: 1.55),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'উৎস: ${hadith.source}',
                      style: TextStyle(
                        fontSize: 16,
                        color: tc.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Card(
            color: cs.primaryContainer,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'এই হাদিসগুলো সহিহ বই থেকে যাচাই করে নেওয়া হয়েছে। '
                'কোনো হাদিসের নম্বর বা অর্থ নিয়ে সন্দেহ হলে শিক্ষককে জিজ্ঞেস করুন।',
                style: TextStyle(fontSize: 17),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
