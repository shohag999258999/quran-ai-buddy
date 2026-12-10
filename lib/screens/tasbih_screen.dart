import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class Dhikr {
  final String bangla;
  final String arabic;
  const Dhikr(this.bangla, this.arabic);
}

const List<Dhikr> kDhikrs = [
  Dhikr('সুবহানাল্লাহ', 'سُبْحَانَ اللهِ'),
  Dhikr('আলহামদুলিল্লাহ', 'الْحَمْدُ لِلَّهِ'),
  Dhikr('আল্লাহু আকবার', 'اللهُ أَكْبَرُ'),
  Dhikr('লা ইলাহা ইল্লাল্লাহ', 'لَا إِلَهَ إِلَّا اللهُ'),
];

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  int _selected = 0;
  final List<int> _counts = [0, 0, 0, 0];
  int _target = 100;

  @override
  void initState() {
    super.initState();
    _target = StorageService.tasbihTarget();
    for (var i = 0; i < 4; i++) {
      _counts[i] = StorageService.tasbihCount(i);
    }
  }

  Future<void> _tap() async {
    final next = _counts[_selected] + 1;
    await StorageService.setTasbihCount(_selected, next);
    unawaited(StorageService.recordActiveDay());
    setState(() => _counts[_selected] = next);
    if (next == _target && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'মাশাআল্লাহ! ${kDhikrs[_selected].bangla} '
            '${SabaqService.toBnDigits(_target)} বার সম্পূর্ণ হয়েছে।',
          ),
        ),
      );
    }
  }

  Future<void> _reset() async {
    await StorageService.setTasbihCount(_selected, 0);
    setState(() => _counts[_selected] = 0);
  }

  @override
  Widget build(BuildContext context) {
    final count = _counts[_selected];
    final progress = (count / _target).clamp(0.0, 1.0);
    final totalToday = _counts.fold<int>(0, (a, b) => a + b);
    // One round = one full target (33 / 100 / 500 / 1000) for a dhikr.
    final totalRounds =
        _counts.fold<int>(0, (a, c) => a + c ~/ _target);
    final selectedRounds = count ~/ _target;
    return Scaffold(
      appBar: AppBar(title: const Text('তাসবিহ')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'আজ মোট: ${SabaqService.toBnDigits(totalToday)} বার',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'আজ মোট রাউন্ড: ${SabaqService.toBnDigits(totalRounds)} '
              '(প্রতি ${SabaqService.toBnDigits(_target)} বারে ১ রাউন্ড)',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('সুবহানাল্লাহ')),
                ButtonSegment(value: 1, label: Text('আলহামদুলিল্লাহ')),
                ButtonSegment(value: 2, label: Text('আল্লাহু আকবার')),
                ButtonSegment(value: 3, label: Text('লা ইলাহা…')),
              ],
              selected: {_selected},
              multiSelectionEnabled: false,
              onSelectionChanged: (values) {
                setState(() => _selected = values.first);
              },
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  fixedSize: const Size(220, 220),
                  backgroundColor: _cs.primary,
                ),
                onPressed: _tap,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      kDhikrs[_selected].arabic,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 24, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      kDhikrs[_selected].bangla,
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      SabaqService.toBnDigits(count),
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'লক্ষ্য: ${SabaqService.toBnDigits(count)} / ${SabaqService.toBnDigits(_target)}'
              '  •  এই যিকিরে রাউন্ড: ${SabaqService.toBnDigits(selectedRounds)}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: _tc.accentLight,
              color: _cs.secondary,
              borderRadius: BorderRadius.circular(6),
            ),
            if (count >= _target) ...[
              const SizedBox(height: 12),
              Text(
                'মাশাআল্লাহ! আজকের লক্ষ্য পূরণ হয়েছে।',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _cs.primary,
                ),
              ),
            ],
            const SizedBox(height: 20),
            const Text('প্রতিদিনের লক্ষ্য:', style: TextStyle(fontSize: 19)),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 33, label: Text('৩৩')),
                ButtonSegment(value: 100, label: Text('১০০')),
                ButtonSegment(value: 500, label: Text('৫০০')),
                ButtonSegment(value: 1000, label: Text('১০০০')),
              ],
              selected: {_target},
              onSelectionChanged: (values) async {
                final v = values.first;
                await StorageService.setTasbihTarget(v);
                setState(() => _target = v);
              },
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _reset,
              child: const Text('আবার শুরু করুন (০ করুন)'),
            ),
          ],
        ),
      ),
    );
  }
}
