import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../services/storage_service.dart';

/// লাইভ ক্লাস বুকিং — ফ্রি ট্রায়াল ক্লাসের ফরম।
///
/// কোনো পেমেন্ট/সার্ভার নেই — ফরমের তথ্য ফোনে সেভ থাকে, আর শেয়ার
/// বোতামে শিক্ষকের সাথে যোগাযোগের নির্দেশসহ পাঠানো যায়
/// (Messenger/WhatsApp/imo — About স্ক্রিনে যেভাবে আছে)।
class LiveClassScreen extends StatefulWidget {
  const LiveClassScreen({super.key});

  @override
  State<LiveClassScreen> createState() => _LiveClassScreenState();
}

class _LiveClassScreenState extends State<LiveClassScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  String _goal = 'কায়দা (আলিফ-বা)';
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final raw = StorageService.liveClassBookingJson();
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        _nameCtrl.text = (m['name'] as String?) ?? '';
        _ageCtrl.text = (m['age'] as String?) ?? '';
        _goal = (m['goal'] as String?) ?? _goal;
        _saved = true;
      } catch (_) {
        // খারাপ এন্ট্রি থাকলে নতুন ফরম দেখানো হবে।
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('নাম লিখুন।')),
      );
      return;
    }
    await StorageService.setLiveClassBookingJson(
      jsonEncode({
        'name': name,
        'age': _ageCtrl.text.trim(),
        'goal': _goal,
        'date': DateTime.now().toIso8601String(),
      }),
    );
    setState(() => _saved = true);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ফরমটি ফোনে সংরক্ষণ করা হয়েছে।')),
    );
  }

  String get _shareText {
    final age = _ageCtrl.text.trim();
    return 'আসসালামু আলাইকুম। আমি কুরআন AI Buddy অ্যাপ থেকে ফ্রি ট্রায়াল '
        'ক্লাসের জন্য আবেদন করছি।\n\n'
        'নাম: ${_nameCtrl.text.trim()}\n'
        'বয়স: ${age.isEmpty ? 'লেখা হয়নি' : age}\n'
        'কী শিখতে চাই: $_goal\n\n'
        'সোহাগ শেখ বাংলা কুরআন একাডেমি — প্রথম ট্রায়াল ক্লাস ফ্রি।';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('লাইভ ক্লাস — ফ্রি ট্রায়াল')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'আসল শিক্ষকের সাথে লাইভ ক্লাস — প্রথম ট্রায়াল ক্লাস ফ্রি। '
                'ফরমটি পূরণ করুন, তারপর শেয়ার বোতামে শিক্ষকের সাথে '
                'যোগাযোগ করুন।\n\n'
                'কোনো পেমেন্ট এই অ্যাপে নেওয়া হয় না।',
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
                  TextField(
                    controller: _nameCtrl,
                    style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      labelText: 'নাম',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ageCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      labelText: 'বয়স',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _goal,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'কী শিখতে চান',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      'কায়দা (আলিফ-বা)',
                      'ছোট সূরা মুখস্থ',
                      'তাজউইদসহ কুরআন পড়া',
                      'হিফজ (মুখস্থ করা)',
                      'বাচ্চাদের কুরআন শিক্ষা',
                    ]
                        .map(
                          (g) => DropdownMenuItem(
                            value: g,
                            child: Text(g, style: const TextStyle(fontSize: 18)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _goal = v);
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save),
                    label: const Text('ফরমটি সংরক্ষণ করুন'),
                  ),
                ],
              ),
            ),
          ),
          if (_saved) ...[
            const SizedBox(height: 12),
            Card(
              color: _cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ফরমটি সংরক্ষণ করা হয়েছে। এবার শিক্ষকের সাথে যোগাযোগ '
                      'করুন:',
                      style: TextStyle(fontSize: 18, height: 1.5),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Messenger, WhatsApp বা imo-তে এই লেখাটি পাঠান।',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => SharePlus.instance.share(ShareParams(text: _shareText)),
                      icon: const Icon(Icons.share),
                      label: const Text('শেয়ার করুন — শিক্ষককে পাঠান'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
