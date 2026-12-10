import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/surah_list.dart';
import '../services/quran_api.dart';
import '../services/sabaq_service.dart';
import '../theme.dart';
import 'reader_screen.dart';

/// Search the whole Quran — Arabic word or Bangla word.
///
/// Arabic words search the Uthmani text; Bangla words search the
/// Bangla translation (Muhuddin Khan, AlQuran Cloud). Tap a result
/// to open that ayah in the reader.
class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({super.key});

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  final TextEditingController _controller = TextEditingController();
  List<SearchResult> _results = [];
  String? _error;
  bool _loading = false;
  bool _searched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      _searched = true;
    });
    try {
      final results = await QuranApi.search(q);
      if (!mounted) return;
      setState(() {
        _results = results;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('কুরআনে খোঁজা')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: const TextStyle(fontSize: 20),
                        decoration: const InputDecoration(
                          hintText: 'আরবি বা বাংলা শব্দ লিখুন',
                          border: OutlineInputBorder(),
                        ),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _search(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filled(
                      onPressed: _search,
                      icon: const Icon(Icons.search, size: 28),
                      tooltip: 'খুঁজুন',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'যেমন: রহমান, জান্নাত, ধৈর্য — অথবা আরবিতে: الرحمن',
                  style: TextStyle(fontSize: 16, color: _tc.muted),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const LoadingView(message: 'খোঁজা হচ্ছে…')
                : _error != null
                    ? ErrorView(message: _error!, onRetry: _search)
                    : !_searched
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'সারা কুরআনে যেকোনো শব্দ খুঁজুন।\n'
                                'আরবি লিখলে আরবি আয়াত, বাংলা লিখলে বাংলা অনুবাদ খোঁজা হবে।',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 19),
                              ),
                            ),
                          )
                        : _results.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    '"${_controller.text.trim()}" — কিছু পাওয়া যায়নি।\n'
                                    'বানান দেখে আবার চেষ্টা করুন।',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 19),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                itemCount: _results.length,
                                itemBuilder: (context, index) {
                                  final r = _results[index];
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ReaderScreen(
                                              surahNumber: r.surahNumber,
                                              initialAyah: r.ayahNumber,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'সূরা ${surahBanglaName(r.surahNumber)}'
                                              ' — আয়াত ${SabaqService.toBnDigits(r.ayahNumber)}',
                                              style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                                color: _cs.primary,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            if (r.isArabic)
                                              Directionality(
                                                textDirection:
                                                    TextDirection.rtl,
                                                child: Text(
                                                  r.text,
                                                  textAlign: TextAlign.right,
                                                  style: const TextStyle(
                                                    fontSize: 22,
                                                    height: 1.8,
                                                  ),
                                                ),
                                              )
                                            else
                                              Text(
                                                r.text,
                                                style: const TextStyle(
                                                  fontSize: 19,
                                                  height: 1.55,
                                                ),
                                              ),
                                          ],
                                        ),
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
