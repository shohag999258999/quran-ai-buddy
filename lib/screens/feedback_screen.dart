import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../theme.dart';

/// ফিডব্যাক ফরম — মতামত লিখে শেয়ার করা যায়।
///
/// কোনো সার্ভার নেই — লেখা শেয়ার বোতামে Messenger/WhatsApp/imo-তে
/// শিক্ষকের কাছে পাঠানো যায়।
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  AppThemeColors get _tc => context.themeColors;
  final _ctrl = TextEditingController();
  String _topic = 'অ্যাপের ভুল/সমস্যা';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('মতামত পাঠান')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'অ্যাপে ভুল কিছু চোখে পড়লে, নতুন ফিচার চাইলে, বা কোনো '
                'পরামর্শ থাকলে লিখুন। নিচের বোতামে শেয়ার করে Messenger, '
                'WhatsApp বা imo-তে শিক্ষককে পাঠান — অ্যাপ নিজে কোথাও '
                'পাঠায় না।',
                style: TextStyle(fontSize: 18, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _topic,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'বিষয়',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      'অ্যাপের ভুল/সমস্যা',
                      'কনটেন্টে ভুল দেখেছি',
                      'নতুন ফিচারের অনুরোধ',
                      'ক্লাস সম্পর্কে জানতে চাই',
                      'অন্য কথা',
                    ]
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(t, style: const TextStyle(fontSize: 18)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _topic = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ctrl,
                    maxLines: 6,
                    style: const TextStyle(fontSize: 19),
                    decoration: const InputDecoration(
                      labelText: 'আপনার মতামত লিখুন',
                      hintText: 'এখানে লিখুন…',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      final text = _ctrl.text.trim();
                      if (text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('মতামত লিখুন।')),
                        );
                        return;
                      }
                      SharePlus.instance.share(
                        ShareParams(
                          text: 'কুরআন AI Buddy — মতামত\n'
                              'বিষয়: $_topic\n\n$text',
                        ),
                      );
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('শেয়ার করুন — শিক্ষককে পাঠান'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'যোগাযোগ: শুধু Messenger, WhatsApp বা imo-তে।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
