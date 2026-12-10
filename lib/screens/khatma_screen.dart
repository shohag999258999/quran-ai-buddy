import 'package:material_ui/material_ui.dart';

import '../data/khatma_plan.dart';
import '../data/surah_list.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'reader_screen.dart';

/// 30-day khatma plan: one juz (para) per day, with a tick per day.
class KhatmaScreen extends StatefulWidget {
  const KhatmaScreen({super.key});

  @override
  State<KhatmaScreen> createState() => _KhatmaScreenState();
}

class _KhatmaScreenState extends State<KhatmaScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  Set<int> _done = {};

  @override
  void initState() {
    super.initState();
    _done = StorageService.khatmaDoneDays();
  }

  Future<void> _toggleDay(int day, bool value) async {
    await StorageService.setKhatmaDayDone(day, value);
    setState(() {
      if (value) {
        _done.add(day);
      } else {
        _done.remove(day);
      }
    });
  }

  String _rangeLabel(KhatmaDay d) {
    final startName = surahBanglaName(d.startSurah);
    final endName = surahBanglaName(d.endSurah);
    return '$startName ${SabaqService.toBnDigits(d.startAyah)} – '
        '$endName ${SabaqService.toBnDigits(d.endAyah)}';
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _done.length;
    return Scaffold(
      appBar: AppBar(title: const Text('খতম প্ল্যান — ৩০ দিন')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'অগ্রগতি: ${SabaqService.toBnDigits(doneCount)} / ৩০ দিন',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: doneCount / 30,
                  minHeight: 12,
                  backgroundColor: _tc.accentLight,
                  color: _cs.tertiary,
                  borderRadius: BorderRadius.circular(6),
                ),
                if (doneCount == 30) ...[
                  const SizedBox(height: 12),
                  Text(
                    'মাশাআল্লাহ! পুরো কুরআন খতম সম্পূর্ণ হয়েছে।',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _cs.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: kKhatmaPlan.length,
              itemBuilder: (context, index) {
                final day = kKhatmaPlan[index];
                final isDone = _done.contains(day.day);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Checkbox(
                      value: isDone,
                      onChanged: (v) => _toggleDay(day.day, v ?? false),
                    ),
                    title: Text(
                      'দিন ${SabaqService.toBnDigits(day.day)} — পারা ${SabaqService.toBnDigits(day.day)}',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text(
                      _rangeLabel(day),
                      style: const TextStyle(fontSize: 17),
                    ),
                    trailing: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              surahNumber: day.startSurah,
                              initialAyah: day.startAyah,
                            ),
                          ),
                        );
                      },
                      child: const Text('পড়ুন', style: TextStyle(fontSize: 18)),
                    ),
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
