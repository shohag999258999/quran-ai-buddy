import 'package:material_ui/material_ui.dart';

import '../data/seerah_stories.dart';
import '../theme.dart';

/// সিরাতের গল্প ও আখলাক — শুধু যাচাই করা কনটেন্ট (উৎসসহ)।
///
/// গল্পে কোনো বানানো সংলাপ নেই। যা যাচাই হয়নি, তা বসানো হয়নি —
/// নিচে সেই সতর্কতাটাও লেখা আছে।
class SeerahScreen extends StatelessWidget {
  const SeerahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Scaffold(
      appBar: AppBar(title: const Text('সিরাতের গল্প ও আখলাক')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('নবীজি ﷺ-এর জীবনের গল্প'),
          for (final story in kSeerahStories)
            Card(
              child: ExpansionTile(
                title: Text(
                  story.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  'শিক্ষা: ${story.lesson}',
                  style: TextStyle(
                    fontSize: 17,
                    color: cs.tertiary,
                  ),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      story.body,
                      style: const TextStyle(fontSize: 18, height: 1.7),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified,
                          size: 20,
                          color: cs.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'উৎস: ${story.source}',
                            style: TextStyle(
                              fontSize: 16,
                              color: tc.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SectionTitle('আখলাক — ভালো ব্যবহার শিখি'),
          for (final lesson in kAkhlaqLessons)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.topic,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      lesson.meaning,
                      style: const TextStyle(fontSize: 18, height: 1.6),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'আমল: ${lesson.practice}',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'উৎস: ${lesson.source}',
                      style: TextStyle(
                        fontSize: 16,
                        color: tc.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            color: tc.accentLight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                kSeerahNotIncluded,
                style: const TextStyle(fontSize: 17, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
