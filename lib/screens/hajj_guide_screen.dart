import 'package:material_ui/material_ui.dart';

import '../data/hajj_guide.dart';
import '../theme.dart';

/// হজ্জ গাইড — বিদায় হজের বর্ণনা অনুযায়ী ধাপসমূহ।
///
/// উৎস: সহিহ মুসলিম ১২১৮ক (জাবির ইবনে আবদুল্লাহ রা.-এর বর্ণনা)।
/// এটা শুধু ধাপের সাধারণ তালিকা — বিস্তারিত মাসআলা আলেমের কাছে
/// জিজ্ঞেস করতে হবে।
class HajjGuideScreen extends StatelessWidget {
  const HajjGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Scaffold(
      appBar: AppBar(title: const Text('হজ্জ গাইড')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'নবীজি ﷺ-এর বিদায় হজের বর্ণনা অনুযায়ী হজ্জের ধাপগুলো। '
                'এটা শুধু সাধারণ তালিকা — হজ্জের বিস্তারিত নিয়ম ও '
                'মাসআলা জানতে আলেমের সাথে কথা বলুন।',
                style: TextStyle(fontSize: 18, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final step in kHajjSteps)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: cs.primary,
                          child: Text(
                            '${step.number}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (step.when.isNotEmpty)
                                Text(
                                  step.when,
                                  style: TextStyle(
                                    fontSize: 17,
                                    color: cs.tertiary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      step.detail,
                      style: const TextStyle(fontSize: 18, height: 1.6),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'উৎস: সহিহ মুসলিম ১২১৮ক — জাবির ইবনে আবদুল্লাহ (রা.)-এর '
                'বিদায় হজের বিস্তারিত বর্ণনা।',
                style: TextStyle(fontSize: 17, height: 1.6),
              ),
            ),
          ),
          Card(
            color: tc.accentLight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'শিক্ষক যাচাই করবেন: $kHajjPending',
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
