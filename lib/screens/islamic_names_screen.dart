import 'package:material_ui/material_ui.dart';

import '../data/islamic_names.dart';
import '../theme.dart';

/// ইসলামিক নাম — যাচাই করা নামের তালিকা, অর্থসহ।
///
/// অর্থ যাচাইয়ের ভিত্তি স্ক্রিনের নিচে লেখা আছে। যেখানে অর্থ নিয়ে
/// মতভেদ আছে, সেখানে সেটা লেখা আছে। বাকি নাম শিক্ষকের যাচাই
/// সাপেক্ষে আসবে।
class IslamicNamesScreen extends StatefulWidget {
  const IslamicNamesScreen({super.key});

  @override
  State<IslamicNamesScreen> createState() => _IslamicNamesScreenState();
}

class _IslamicNamesScreenState extends State<IslamicNamesScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  bool _boys = true;

  @override
  Widget build(BuildContext context) {
    final names = _boys ? kBoyNames : kGirlNames;
    return Scaffold(
      appBar: AppBar(title: const Text('ইসলামিক নাম')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('ছেলেদের নাম')),
              ButtonSegment(value: false, label: Text('মেয়েদের নাম')),
            ],
            selected: {_boys},
            onSelectionChanged: (v) => setState(() => _boys = v.first),
          ),
          const SizedBox(height: 12),
          for (final n in names)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.nameBn,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            n.arabic,
                            style: TextStyle(
                              fontSize: 24,
                              color: _cs.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'অর্থ: ${n.meaningBn}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.noteBn,
                      style: TextStyle(
                        fontSize: 17,
                        color: _tc.muted,
                      ),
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
                'অর্থ যাচাই: "আবদুল + আল্লাহর নাম" — আল্লাহর নামের অর্থ '
                'অ্যাপের যাচাই করা ৯৯ নামের তালিকা থেকে নেওয়া। প্রথম ১০টি '
                'নাম কুরআন ৫৯:২২–২৩-এ আছে; পুরো ৯৯টির তালিকা জামি '
                'আত-তিরমিজি ৩৫০৭ থেকে। মেয়েদের নামের অর্থ একাধিক স্বতন্ত্র সূত্রে '
                'মিলিয়ে যাচাই করা। যেখানে অর্থ নিয়ে মতভেদ আছে, সেখানে '
                'তা লেখা আছে। আরও নাম শিক্ষকের যাচাইয়ের পর যোগ করা হবে, '
                'ইনশাআল্লাহ।',
                style: TextStyle(fontSize: 17, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
