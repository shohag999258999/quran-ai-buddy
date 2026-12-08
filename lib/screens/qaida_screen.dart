import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import '../data/qaida_lessons.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'reader_screen.dart';

// কায়দা শেখা — পাঠের তালিকা। আলিফ-বা থেকে পুরো কুরআন পর্যন্ত
// ধাপে ধাপে শেখার প্রথম ধাপ।
class QaidaScreen extends StatefulWidget {
  const QaidaScreen({super.key});

  @override
  State<QaidaScreen> createState() => _QaidaScreenState();
}

class _QaidaScreenState extends State<QaidaScreen> {
  late Set<int> _done;

  @override
  void initState() {
    super.initState();
    _done = StorageService.qaidaDoneLessons();
  }

  void _refresh() {
    if (mounted) {
      setState(() => _done = StorageService.qaidaDoneLessons());
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = kQaidaLessons.length;
    final doneCount = _done.length;
    return Scaffold(
      appBar: AppBar(title: const Text('কায়দা শেখা')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              color: AppColors.lightGreen,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'আলিফ-বা থেকে পুরো কুরআন পর্যন্ত',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${SabaqService.toBnDigits(doneCount)} / '
                      '${SabaqService.toBnDigits(total)} পাঠ শেষ হয়েছে',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: total == 0 ? 0 : doneCount / total,
                      backgroundColor: Colors.white,
                      color: AppColors.green,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: kQaidaLessons.length,
              itemBuilder: (context, index) {
                final lesson = kQaidaLessons[index];
                final isDone = _done.contains(lesson.number);
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isDone
                          ? AppColors.green
                          : AppColors.lightGreen,
                      child: isDone
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 26,
                            )
                          : Text(
                              SabaqService.toBnDigits(lesson.number),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.green,
                              ),
                            ),
                    ),
                    title: Text(
                      lesson.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      lesson.subtitle,
                      style: const TextStyle(fontSize: 16),
                    ),
                    trailing: const Icon(Icons.chevron_right, size: 30),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              QaidaLessonScreen(lesson: lesson),
                        ),
                      ).then((_) => _refresh());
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

// একটা পাঠের বিস্তারিত: বড় আরবি হরফ, বাংলা নাম ও ব্যাখ্যা,
// নাম শোনার বোতাম, আর পাঠ শেষ করার চিহ্ন।
class QaidaLessonScreen extends StatefulWidget {
  final QaidaLesson lesson;

  const QaidaLessonScreen({super.key, required this.lesson});

  @override
  State<QaidaLessonScreen> createState() => _QaidaLessonScreenState();
}

class _QaidaLessonScreenState extends State<QaidaLessonScreen> {
  final FlutterTts _tts = FlutterTts();
  bool _ttsReady = false;
  late bool _done;

  @override
  void initState() {
    super.initState();
    _done = StorageService.qaidaDoneLessons().contains(widget.lesson.number);
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('bn-BD');
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
      _ttsReady = true;
    } catch (e) {
      // বাংলা কণ্ঠ না থাকলে শোনার বোতাম কাজ করবে না;
      // পড়া তবুও চলবে।
      debugPrint('TTS init failed: $e');
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  // শুধু বাংলা নামটা শোনানো হয় — কুরআনের আয়াত বা আরবি পাঠ
  // কখনো AI কণ্ঠে পড়ানো হয় না; তিলাওয়াত শুধু আসল কারির রেকর্ডিংয়ে।
  Future<void> _speakName(String banglaName) async {
    if (!_ttsReady) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('এই ফোনে বাংলা কণ্ঠ পাওয়া যায়নি।')),
        );
      }
      return;
    }
    await _tts.stop();
    await _tts.speak(banglaName);
  }

  Future<void> _toggleDone() async {
    final next = !_done;
    await StorageService.setQaidaLessonDone(widget.lesson.number, next);
    if (mounted) {
      setState(() => _done = next);
    }
  }

  void _openNextLesson() {
    final nextNumber = widget.lesson.number + 1;
    final next = kQaidaLessons
        .where((l) => l.number == nextNumber)
        .firstOrNull;
    if (next == null) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => QaidaLessonScreen(lesson: next)),
    );
  }

  void _openPracticeSurah(int surahNumber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(surahNumber: surahNumber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final isLast = lesson.number == kQaidaLessons.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'পাঠ ${SabaqService.toBnDigits(lesson.number)}: ${lesson.title}',
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: AppColors.lightGreen,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        lesson.intro,
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...lesson.items.map(
                    (item) => Card(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 84,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.lightGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                item.arabic,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.label,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (item.hint.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      item.hint,
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _speakName(item.label),
                              icon: const Icon(
                                Icons.volume_up,
                                size: 32,
                                color: AppColors.green,
                              ),
                              tooltip: 'নাম শুনুন',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (lesson.tip.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: AppColors.goldLight,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.lightbulb,
                              size: 28,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                lesson.tip,
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (lesson.practiceSurahs.isNotEmpty) ...[
                    const SectionTitle('অনুশীলন — সূরা পড়ুন'),
                    ...lesson.practiceSurahs.map(
                      (s) => Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.lightGreen,
                            child: Text(
                              SabaqService.toBnDigits(s.number),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.green,
                              ),
                            ),
                          ),
                          title: Text(
                            'সূরা ${s.banglaName}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: const Text(
                            'আরবি আয়াত, বাংলা অর্থ ও কারির তিলাওয়াত',
                            style: TextStyle(fontSize: 16),
                          ),
                          trailing: const Icon(
                            Icons.play_arrow,
                            size: 32,
                            color: AppColors.green,
                          ),
                          onTap: () => _openPracticeSurah(s.number),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: _toggleDone,
                  icon: Icon(
                    _done ? Icons.check_circle : Icons.check_circle_outline,
                    size: 26,
                  ),
                  label: Text(
                    _done ? 'এই পাঠ শেষ হয়েছে ✓' : 'এই পাঠ শেষ করেছি',
                  ),
                ),
                if (!isLast) ...[
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _openNextLesson,
                    child: const Text('পরের পাঠ →'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
