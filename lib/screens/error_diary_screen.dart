import 'package:material_ui/material_ui.dart';

import '../data/surah_list.dart';
import '../services/audio_service.dart';
import '../services/error_diary_service.dart';
import '../services/quran_api.dart';
import '../services/sabaq_service.dart';
import '../theme.dart';

/// ভুলের ডায়েরি + বারবার ভুলের ড্রিল।
///
/// তিলাওয়াত যাচাইয়ের প্রতিটা ভুল এখানে জমা হয় (ফোনেই থাকে)।
/// সবচেয়ে বেশিবার ভুল হওয়া শব্দ আগে দেখায়। শব্দে ট্যাপ করলে
/// ড্রিল খোলে — সঠিক শব্দ, ভুলটা কী ছিল, কারির সঠিক অডিও।
class ErrorDiaryScreen extends StatefulWidget {
  const ErrorDiaryScreen({super.key});

  @override
  State<ErrorDiaryScreen> createState() => _ErrorDiaryScreenState();
}

class _ErrorDiaryScreenState extends State<ErrorDiaryScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;

  List<ErrorGroup> _groups = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() => _groups = ErrorDiaryService.grouped());
  }

  Future<void> _confirmClearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('সব ভুল মুছে ফেলবেন?'),
        content: const Text('ভুলের ডায়েরির সব রেকর্ড মুছে যাবে।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('না'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('হ্যাঁ, মুছুন'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ErrorDiaryService.clearAll();
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('আমার বারবার ভুল')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'তিলাওয়াত যাচাইয়ে যে শব্দগুলো ভুল হয়েছে, সেগুলো এখানে জমা '
                'হয়। সবচেয়ে বেশিবার ভুল হওয়া শব্দ আগে দেখায়। শব্দে ট্যাপ '
                'করে সঠিক তিলাওয়াত শুনে অনুশীলন করুন।\n\n'
                'মনে রাখবেন: যাচাই সহায়ক মাত্র — চূড়ান্ত যাচাই শিক্ষকের।',
                style: TextStyle(fontSize: 18, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_groups.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'এখনো কোনো ভুল জমা হয়নি, আলহামদুলিল্লাহ।\n'
                  'ভয়েস চ্যাটে তিলাওয়াত যাচাই করলে ভুল এখানে জমা হবে।',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, height: 1.6),
                ),
              ),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'মোট ভুল: ${SabaqService.toBnDigits(ErrorDiaryService.totalCount())} '
                  '• এই সপ্তাহে: ${SabaqService.toBnDigits(ErrorDiaryService.weekCount())}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _confirmClearAll,
                  child: const Text('সব মুছুন'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final g in _groups) _buildGroupCard(g),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildGroupCard(ErrorGroup g) {
    final s = g.sample;
    final kindText = switch (s.kind) {
      'missing' => 'শব্দটি বাদ পড়েছিল',
      'extra' => 'বাড়তি শব্দ এসেছিল',
      _ => 'অন্য শব্দ বলা হয়েছিল',
    };
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _DrillScreen(group: g),
            ),
          ).then((_) => _load());
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        s.correctWord,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: _cs.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _tc.accentLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${SabaqService.toBnDigits(g.count)} বার ভুল',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _cs.tertiary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'সূরা ${surahBanglaName(s.surah)} — আয়াত '
                '${SabaqService.toBnDigits(s.ayah)} • $kindText',
                style: const TextStyle(fontSize: 17),
              ),
              if (s.heardWord.isNotEmpty)
                Text(
                  'আপনি বলেছিলেন: ${s.heardWord}',
                  style: TextStyle(
                    fontSize: 17,
                    color: _tc.muted,
                  ),
                ),
              Text(
                'শেষ ভুল: ${s.date}',
                style: TextStyle(fontSize: 16, color: _tc.muted),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.play_circle_fill, color: _cs.primary),
                  SizedBox(width: 6),
                  Text(
                    'ড্রিল খুলুন — সঠিক তিলাওয়াত শুনুন',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: _cs.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// একটা শব্দের ড্রিল — সঠিক অডিও শুনে বারবার অনুশীলন।
class _DrillScreen extends StatefulWidget {
  final ErrorGroup group;

  const _DrillScreen({required this.group});

  @override
  State<_DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<_DrillScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;

  bool _loading = true;
  String? _error;
  String _ayahText = '';
  String _ayahAudioUrl = '';
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _loadAyah();
  }

  Future<void> _loadAyah() async {
    try {
      final detail = await QuranApi.fetchSurah(widget.group.sample.surah);
      final ayah = detail.ayahs.firstWhere(
        (a) => a.numberInSurah == widget.group.sample.ayah,
      );
      if (!mounted) return;
      setState(() {
        _ayahText = ayah.arabicText;
        _ayahAudioUrl = ayah.audioUrl;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'আয়াতটি আনা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';
        _loading = false;
      });
    }
  }

  Future<void> _play() async {
    if (_ayahAudioUrl.isEmpty) return;
    setState(() => _playing = true);
    try {
      await AudioService.instance.playAyah(_ayahAudioUrl);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('অডিও চালানো যায়নি।')),
        );
      }
    } finally {
      if (mounted) setState(() => _playing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.group.sample;
    return Scaffold(
      appBar: AppBar(title: const Text('ড্রিল — শুধু এই শব্দটি')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: _cs.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'সঠিক শব্দ',
                    style: TextStyle(fontSize: 18, color: _tc.muted),
                  ),
                  const SizedBox(height: 6),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      s.correctWord,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        color: _cs.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.kind == 'missing'
                        ? 'এই শব্দটি বাদ পড়েছিল'
                        : s.heardWord.isEmpty
                            ? 'এই শব্দে ভুল হয়েছিল'
                            : 'আপনি বলেছিলেন: ${s.heardWord}',
                    style: const TextStyle(fontSize: 18),
                  ),
                  Text(
                    '${SabaqService.toBnDigits(widget.group.count)} বার ভুল হয়েছে',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: _cs.tertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: LoadingView(message: 'আয়াত আনছি…'),
            )
          else if (_error != null)
            ErrorView(message: _error!, onRetry: _loadAyah)
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'সূরা ${surahBanglaName(s.surah)} — আয়াত '
                      '${SabaqService.toBnDigits(s.ayah)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        _ayahText,
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 26, height: 1.9),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: _playing ? null : _play,
                      icon: const Icon(Icons.volume_up),
                      label: Text(
                        _playing ? 'বাজছে…' : 'সঠিক তিলাওয়াত শুনুন',
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'শুনুন, তারপর নিজে বলুন — শব্দটি ঠিক না হওয়া পর্যন্ত '
                      'বারবার শুনুন। আসল কারির তিলাওয়াত — AI কখনো কুরআন '
                      'পড়ে না।',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: _tc.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () async {
              await ErrorDiaryService.clearWord(widget.group.sample.groupKey);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('মাশাআল্লাহ! শব্দটি শেখা হয়েছে।')),
              );
              Navigator.pop(context);
            },
            icon: const Icon(Icons.check_circle),
            label: const Text('শিখে গেছি — তালিকা থেকে সরান'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
