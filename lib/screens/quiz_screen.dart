import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/surah.dart';
import '../services/quran_api.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// Quiz: "পরের আয়াত কী" — show one ayah, ask which ayah comes next.
/// All ayah texts come from AlQuran Cloud; nothing is invented.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  /// Short surahs that work well for the quiz.
  static const List<int> _quizSurahs = [
    1, 36, 55, 67,
    ...[78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94,
      95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109,
      110, 111, 112, 113, 114],
  ];

  SurahDetail? _detail;
  int _ayahIndex = 0;
  List<String> _options = [];
  String _correctArabic = '';
  int? _selectedIndex;
  int _score = 0;
  int _total = 0;
  int _best = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _best = StorageService.bestQuizScore();
    unawaited(StorageService.recordActiveDay());
    unawaited(_loadQuestion());
  }

  Future<void> _loadQuestion() async {
    setState(() {
      _loading = true;
      _error = null;
      _selectedIndex = null;
    });
    try {
      final rnd = Random();
      final surahNo = _quizSurahs[rnd.nextInt(_quizSurahs.length)];
      final detail = await QuranApi.fetchSurah(surahNo);
      final idx = rnd.nextInt(detail.ayahs.length - 1);
      final current = detail.ayahs[idx];
      final correct = detail.ayahs[idx + 1];

      final pool = detail.ayahs
          .where(
            (a) =>
                a.numberInSurah != correct.numberInSurah &&
                a.numberInSurah != current.numberInSurah,
          )
          .map((a) => a.arabicText)
          .toList();
      // Short surahs (e.g. 3 ayahs) may not have 3 distractors;
      // top the pool up from another random surah.
      while (pool.length < 3) {
        final extraNo = _quizSurahs[rnd.nextInt(_quizSurahs.length)];
        if (extraNo == surahNo) continue;
        final extra = await QuranApi.fetchSurah(extraNo);
        for (final a in extra.ayahs) {
          if (!pool.contains(a.arabicText)) pool.add(a.arabicText);
          if (pool.length >= 3) break;
        }
      }
      pool.shuffle(rnd);
      final options = [...pool.take(3), correct.arabicText]..shuffle(rnd);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _ayahIndex = idx;
        _options = options;
        _correctArabic = correct.arabicText;
        _loading = false;
      });
    } on QuranApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _answer(int index) {
    if (_selectedIndex != null) return;
    final isCorrect = _options[index] == _correctArabic;
    setState(() {
      _selectedIndex = index;
      _total++;
      if (isCorrect) _score++;
      if (_score > _best) {
        _best = _score;
        unawaited(StorageService.setBestQuizScore(_best));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('কুইজ — পরের আয়াত কী')),
      body: _loading
          ? const LoadingView(message: 'প্রশ্ন তৈরি হচ্ছে…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _loadQuestion)
              : _buildQuiz(),
    );
  }

  Widget _buildQuiz() {
    final detail = _detail!;
    final current = detail.ayahs[_ayahIndex];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'স্কোর: ${SabaqService.toBnDigits(_score)}/${SabaqService.toBnDigits(_total)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'সেরা: ${SabaqService.toBnDigits(_best)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'সূরা ${detail.info.banglaName} — আয়াত ${SabaqService.toBnDigits(current.numberInSurah)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      current.arabicText,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 26, height: 1.9),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(current.banglaText, style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 14),
                  const Text(
                    'এই আয়াতের পরের আয়াত কোনটি?',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ..._options.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            Color? bg;
            if (_selectedIndex != null) {
              if (option == _correctArabic) {
                bg = _cs.primary;
              } else if (index == _selectedIndex) {
                bg = _cs.error;
              }
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: bg == null
                      ? null
                      : ElevatedButton.styleFrom(backgroundColor: bg),
                  onPressed: () => _answer(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        option,
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 21, height: 1.8),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          if (_selectedIndex != null) ...[
            const SizedBox(height: 8),
            Text(
              _options[_selectedIndex!] == _correctArabic
                  ? 'মাশাআল্লাহ! সঠিক উত্তর।'
                  : 'সঠিক উত্তরটি সবুজ রঙে দেখানো হয়েছে। আবার চেষ্টা করুন।',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadQuestion,
              child: const Text('পরের প্রশ্ন'),
            ),
          ],
        ],
      ),
    );
  }
}
