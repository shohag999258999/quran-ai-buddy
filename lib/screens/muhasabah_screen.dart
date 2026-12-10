import 'package:material_ui/material_ui.dart';

import '../services/muhasabah_service.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// মুহাসাবাহ — দৈনিক আমলের চেকলিস্ট (নিজের হিসাব, ফোনেই থাকে)।
///
/// আগের/পরের দিন দেখা যায়; গত ৭ দিনের সারাংশ নিচে থাকে।
/// কোনো ফতোয়া নয় — শুধু নিজের আমলের হিসাব রাখা।
class MuhasabahScreen extends StatefulWidget {
  const MuhasabahScreen({super.key});

  @override
  State<MuhasabahScreen> createState() => _MuhasabahScreenState();
}

class _MuhasabahScreenState extends State<MuhasabahScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  DateTime _date = DateTime.now();

  bool get _isToday {
    final now = DateTime.now();
    return _date.year == now.year &&
        _date.month == now.month &&
        _date.day == now.day;
  }

  Set<String> get _done =>
      StorageService.muhasabahDone(MuhasabahService.dateKey(_date));

  Future<void> _toggle(String id, bool value) async {
    await StorageService.setMuhasabahDone(
      MuhasabahService.dateKey(_date),
      id,
      value,
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final (doneCount, total) = MuhasabahService.dayProgress(_date);
    final weekCounts = MuhasabahService.weekCounts();
    final fullDays = MuhasabahService.fullPrayerDaysLastWeek();
    return Scaffold(
      appBar: AppBar(title: const Text('মুহাসাবাহ — দৈনিক আমল')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => setState(
                          () => _date = _date.subtract(
                            const Duration(days: 1),
                          ),
                        ),
                        icon: const Icon(Icons.chevron_left, size: 32),
                        tooltip: 'আগের দিন',
                      ),
                      Expanded(
                        child: Text(
                          SabaqService.dateBn(_date),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _isToday
                            ? null
                            : () => setState(
                                  () => _date = _date.add(
                                    const Duration(days: 1),
                                  ),
                                ),
                        icon: const Icon(Icons.chevron_right, size: 32),
                        tooltip: 'পরের দিন',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'আজ: ${SabaqService.toBnDigits(doneCount)} / '
                    '${SabaqService.toBnDigits(total)} আমল হয়েছে',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _cs.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : doneCount / total,
                    minHeight: 10,
                    backgroundColor: _tc.accentLight,
                    color: _cs.secondary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final item in kMuhasabahItems)
            Card(
              child: CheckboxListTile(
                value: _done.contains(item.id),
                title: Text(
                  item.nameBn,
                  style: const TextStyle(fontSize: 19),
                ),
                onChanged: (v) => _toggle(item.id, v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
          const SectionTitle('গত ৭ দিনের সারাংশ'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '৫ ওয়াক্ত নামাজই হয়েছে: ${SabaqService.toBnDigits(fullDays)} দিন',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _cs.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < kMuhasabahItems.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              kMuhasabahItems[i].nameBn,
                              style: const TextStyle(fontSize: 17),
                            ),
                          ),
                          Text(
                            '${SabaqService.toBnDigits(weekCounts[i])} / ৭ দিন',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'এটা শুধু নিজের হিসাব — কেউ দেখতে পায় না, কোথাও পাঠানো হয় না।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
