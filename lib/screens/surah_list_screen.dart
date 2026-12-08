import 'package:material_ui/material_ui.dart';

import '../data/surah_list.dart';
import '../models/surah.dart';
import '../services/sabaq_service.dart';
import '../theme.dart';
import 'reader_screen.dart';

class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  String _query = '';

  List<SurahInfo> get _filtered {
    final q = _query.trim();
    if (q.isEmpty) return kSurahs;
    final lower = q.toLowerCase();
    return kSurahs.where((s) {
      return s.banglaName.contains(q) ||
          s.englishName.toLowerCase().contains(lower) ||
          s.number.toString() == q;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('সূরার তালিকা')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              style: const TextStyle(fontSize: 20),
              decoration: const InputDecoration(
                hintText: 'সূরা খুঁজুন… (নাম বা নম্বর)',
                prefixIcon: Icon(Icons.search, size: 28),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text(
                      'কোনো সূরা পাওয়া যায়নি।',
                      style: TextStyle(fontSize: 19),
                    ),
                  )
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final surah = list[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.lightGreen,
                            child: Text(
                              SabaqService.toBnDigits(surah.number),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.green,
                              ),
                            ),
                          ),
                          title: Text(
                            surah.banglaName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${surah.englishName} • ${SabaqService.toBnDigits(surah.ayahCount)} আয়াত',
                            style: const TextStyle(fontSize: 16),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            size: 30,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReaderScreen(
                                  surahNumber: surah.number,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
