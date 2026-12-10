import 'package:material_ui/material_ui.dart';

import '../data/sunnah_list.dart';
import '../theme.dart';

/// দৈনিক সুন্নাহর আলাদা তালিকা — দৈনিক হাদিস থেকে আলাদা।
/// প্রতিটা আইটেম যাচাই করা (উৎসসহ)।
class SunnahScreen extends StatelessWidget {
  const SunnahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Scaffold(
      appBar: AppBar(title: const Text('দৈনিক সুন্নাহ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'প্রতিদিনের জীবনে নবীজি ﷺ-এর সুন্নাহ — ছোট ছোট আমল, বড় '
                'সওয়াব। প্রতিটার উৎস নিচে লেখা আছে।',
                style: TextStyle(fontSize: 18, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < kSunnahList.length; i++)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: cs.primaryContainer,
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: cs.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            kSunnahList[i].title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      kSunnahList[i].detail,
                      style: const TextStyle(fontSize: 18, height: 1.6),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'উৎস: ${kSunnahList[i].source}',
                      style: TextStyle(
                        fontSize: 16,
                        color: tc.muted,
                      ),
                    ),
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
