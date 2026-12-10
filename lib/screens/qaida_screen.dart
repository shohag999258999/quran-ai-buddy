import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../data/qaida_lessons.dart';
import '../services/digital_voice_service.dart';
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
  late Set<int> _tajwidDone;

  @override
  void initState() {
    super.initState();
    _done = StorageService.qaidaDoneLessons();
    _tajwidDone = StorageService.tajwidDoneLessons();
    unawaited(StorageService.recordActiveDay());
  }

  void _refresh() {
    if (mounted) {
      setState(() {
        _done = StorageService.qaidaDoneLessons();
        _tajwidDone = StorageService.tajwidDoneLessons();
      });
    }
  }

  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc =>
      context.themeColors;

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
              color: _cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'আলিফ-বা থেকে পুরো কুরআন পর্যন্ত',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _cs.onPrimaryContainer,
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
                      color: _cs.primary,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                ...kQaidaLessons.map((lesson) {
                  final isDone = _done.contains(lesson.number);
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isDone
                            ? _cs.primary
                            : _cs.primaryContainer,
                        child: isDone
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 26,
                              )
                            : Text(
                                SabaqService.toBnDigits(lesson.number),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _cs.primary,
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
                }),
                const SizedBox(height: 12),
                // --- তাজউইদ শিখুন (তায়সীরুত তাজউইদ বইয়ের ধারায়) -----------
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    color: _tc.accentLight,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'তাজউইদ শিখুন',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _cs.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${SabaqService.toBnDigits(_tajwidDone.length)} / '
                            '${SabaqService.toBnDigits(kTajwidLessons.length)} পাঠ শেষ হয়েছে',
                            style: const TextStyle(fontSize: 17),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'তায়সীরুত তাজউইদ বইয়ের ধারায় — মানসম্মত হাফস '
                            'তাজউইদ (তুহফাতুল আতফাল ও প্রচলিত তাজউইদ গ্রন্থ; '
                            'Bayyinat ও goIqrah গাইডের সাথে যাচাই করা)। বইয়ের '
                            'হুবহু PDF ফ্রিতে পাওয়া যায়নি — শিক্ষক যাচাই করবেন।',
                            style: TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...kTajwidLessons.map((lesson) {
                  final isDone = _tajwidDone.contains(lesson.number);
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isDone
                            ? _cs.primary
                            : _tc.accentLight,
                        child: isDone
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 26,
                              )
                            : Text(
                                SabaqService.toBnDigits(lesson.number),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _cs.tertiary,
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
                                TajwidLessonScreen(lesson: lesson),
                          ),
                        ).then((_) => _refresh());
                      },
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ],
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
  // হরফের নামের অডিও — অ্যাপের ভেতরে বান্ডল করা আসল মানুষের কণ্ঠ
  // (Ruaa GHAREEB, উইকিমিডিয়া কমন্স, CC BY-SA 4.0), তাই ফোনের TTS-এর
  // উপর নির্ভর করে না।
  // asset না থাকলে অনলাইন Gemini কণ্ঠে বলা হয়; তাও না পারলে
  // স্ক্রিনে বাংলায় জানানো হয় — চুপচাপ কিছু হয় না।
  final AudioPlayer _player = AudioPlayer();
  int _playingIndex = -1;
  late bool _done;

  @override
  void initState() {
    super.initState();
    _done = StorageService.qaidaDoneLessons().contains(widget.lesson.number);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  // শুধু বাংলা নামটা শোনানো হয় — কুরআনের আয়াত বা আরবি পাঠ
  // কখনো AI কণ্ঠে পড়ানো হয় না; তিলাওয়াত শুধু আসল কারির রেকর্ডিংয়ে।
  Future<void> _playItem(int index, String speakText) async {
    final asset =
        'audio/qaida/l${widget.lesson.number}_i${index.toString().padLeft(2, '0')}.mp3';
    setState(() => _playingIndex = index);
    try {
      await _player.stop();
      await _player.play(AssetSource(asset));
      return;
    } catch (_) {
      // asset না পাওয়া গেলে অনলাইন কণ্ঠে চেষ্টা করা হয়।
    }
    final ok = await DigitalVoiceService.instance.speak(speakText);
    if (!mounted) return;
    setState(() => _playingIndex = -1);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            DigitalVoiceService.instance.lastErrorBn ??
                'আওয়াজ বাজানো যায়নি — আবার চেষ্টা করুন।',
          ),
        ),
      );
    }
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

  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc =>
      context.themeColors;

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
                    color: _cs.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        lesson.intro,
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...lesson.items.asMap().entries.map(
                    (entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return Card(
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
                                color: _cs.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                item.arabic,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: _cs.onPrimaryContainer,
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
                              onPressed: () => _playItem(
                                index,
                                item.speakText ?? item.label,
                              ),
                              icon: Icon(
                                _playingIndex == index
                                    ? Icons.volume_up
                                    : Icons.volume_up_outlined,
                                size: 32,
                                color: _cs.primary,
                              ),
                              tooltip: 'নাম শুনুন',
                            ),
                          ],
                        ),
                      ),
                    );
                    },
                  ),
                  if (lesson.tip.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: _tc.accentLight,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lightbulb,
                              size: 28,
                              color: _cs.secondary,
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
                            backgroundColor: _cs.primaryContainer,
                            child: Text(
                              SabaqService.toBnDigits(s.number),
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: _cs.primary,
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
                          trailing: Icon(
                            Icons.play_arrow,
                            size: 32,
                            color: _cs.primary,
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

// তাজউইদ পাঠের বিস্তারিত: প্রতিটি নিয়মে বাংলা শিরোনাম, আরবি নাম,
// সহজ ব্যাখ্যা, রঙিন আরবি উদাহরণ (রিডারের রঙের সাথে মিলিয়ে) ও পড়ার ধরন।
// AI কণ্ঠে কুরআনের আয়াত পড়ানো হয় না — উদাহরণ শুধু দেখার জন্য;
// তিলাওয়াত শুনতে রিডার/হিফয পাতায় আসল কারির রেকর্ডিং আছে।
class TajwidLessonScreen extends StatefulWidget {
  final TajwidLesson lesson;

  const TajwidLessonScreen({super.key, required this.lesson});

  @override
  State<TajwidLessonScreen> createState() => _TajwidLessonScreenState();
}

class _TajwidLessonScreenState extends State<TajwidLessonScreen> {
  late bool _done;

  @override
  void initState() {
    super.initState();
    _done = StorageService.tajwidDoneLessons().contains(widget.lesson.number);
  }

  Future<void> _toggleDone() async {
    final next = !_done;
    await StorageService.setTajwidLessonDone(widget.lesson.number, next);
    if (mounted) {
      setState(() => _done = next);
    }
  }

  void _openNextLesson() {
    final nextNumber = widget.lesson.number + 1;
    final next = kTajwidLessons
        .where((l) => l.number == nextNumber)
        .firstOrNull;
    if (next == null) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => TajwidLessonScreen(lesson: next)),
    );
  }

  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc =>
      context.themeColors;

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final isLast = lesson.number == kTajwidLessons.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'তাজউইদ ${SabaqService.toBnDigits(lesson.number)}: ${lesson.title}',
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
                    color: _cs.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        lesson.intro,
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...lesson.rules.map(
                    (rule) => Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(color: rule.color, width: 6),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    rule.title,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (rule.arabicName.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    rule.arabicName,
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: _tc.muted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _cs.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                rule.example,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontFamily: 'AmiriQuran',
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  color: rule.color,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              rule.explanation,
                              style: const TextStyle(fontSize: 17),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _tc.accentLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'পড়ুন: ${rule.exampleReading}',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: rule.color,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    rule.colorLabel,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (rule.needsTeacherReview)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _cs.tertiary,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      '⚠ শিক্ষক যাচাই করবেন',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (lesson.tip.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: _tc.accentLight,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lightbulb,
                              size: 28,
                              color: _cs.secondary,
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
                  const SizedBox(height: 12),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'উৎস: মানসম্মত হাফস তাজউইদ (তুহফাতুল আতফাল ও প্রচলিত '
                        'তাজউইদ গ্রন্থ; Bayyinat ও goIqrah গাইডের সাথে যাচাই করা)। '
                        '"তাইসিরুল কুরআন কায়দা" বইয়ের হুবহু PDF ফ্রিতে পাওয়া '
                        'যায়নি — কোনো নিয়ম নিয়ে সন্দেহ থাকলে শিক্ষককে জিজ্ঞেস করুন।',
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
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
