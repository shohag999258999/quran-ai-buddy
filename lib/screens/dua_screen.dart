import 'package:material_ui/material_ui.dart';

import '../data/islamic_topics.dart';
import '../theme.dart';
import 'reader_screen.dart';

/// দৈনিক দোয়া — যাচাই করা ৯টি দোয়া + সকাল-সন্ধ্যার আযকার।
///
/// প্রতিটি দোয়ার কার্ডে: নামের চিপ → মূল আরবি পাঠ (তাশকীলসহ) →
/// বাংলা উচ্চারণ → বাংলা অর্থ → উৎস। পূর্ণ পাঠ দেওয়া আছে;
/// আরবি/অর্থ যাচাই না হলে "শিক্ষক যাচাই করবেন" দেখানো হয়।
class DuaScreen extends StatelessWidget {
  const DuaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = context.themeColors;
    return Scaffold(
      appBar: AppBar(title: const Text('দৈনিক দোয়া')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'প্রতিদিনের দোয়া — মূল বই: হিসনুল মুসলিম',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          for (final dua in kDailyDuas) _DuaCard(dua: dua),
          const SectionTitle('সকাল-সন্ধ্যার আযকার'),
          for (final dhikr in kMorningEveningDhikr)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dhikr.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dhikr.detail,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'উৎস: ${dhikr.source}',
                      style: TextStyle(
                        fontSize: 16,
                        color: tc.muted,
                      ),
                    ),
                    if (dhikr.surahNumber != null) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReaderScreen(
                                  surahNumber: dhikr.surahNumber!,
                                  initialAyah: dhikr.fromAyah,
                                ),
                              ),
                            );
                          },
                          child: const Text('কুরআন থেকে পড়ুন'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  final DailyDua dua;

  const _DuaCard({required this.dua});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                dua.when,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: cs.primary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (dua.arabic.isNotEmpty) ...[
              Text(
                dua.arabic,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 24,
                  height: 1.9,
                  fontFamily: 'AmiriQuran',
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
                  style: TextStyle(fontSize: 15, color: cs.tertiary),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              dua.text,
              style: const TextStyle(fontSize: 21, height: 1.6),
            ),
            const SizedBox(height: 10),
            if (dua.meaning.isNotEmpty) ...[
              Text(
                'অর্থ: ${dua.meaning}',
                style: const TextStyle(fontSize: 18, height: 1.55),
              ),
              const SizedBox(height: 8),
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
                  'অর্থ: শিক্ষক যাচাই করবেন',
                  style: TextStyle(fontSize: 15, color: cs.tertiary),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              'উৎস: ${dua.source}',
              style: TextStyle(fontSize: 16, color: tc.muted),
            ),
          ],
        ),
      ),
    );
  }
}
