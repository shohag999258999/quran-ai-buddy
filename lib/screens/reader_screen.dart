import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../data/juz_boundaries.dart';
import '../data/mutashabihat.dart';
import '../data/qaris.dart';
import '../models/surah.dart';
import '../services/audio_service.dart';
import '../services/quran_api.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// One surah: Arabic text + Bangla translation + real qari audio.
/// The AI never recites — every audio URL is a real qari recording
/// from AlQuran Cloud.
///
/// Extras: Juz (পারা) jump, vertical-list / page-swipe reading modes,
/// Arabic font-size slider + pinch zoom, and mutashabihat warnings
/// on ayahs that students often mix up.
class ReaderScreen extends StatefulWidget {
  final int surahNumber;

  /// Jump to this ayah after loading (from bookmarks / continue reading).
  final int? initialAyah;

  const ReaderScreen({super.key, required this.surahNumber, this.initialAyah});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  SurahDetail? _detail;
  String? _error;
  bool _loading = true;
  String _qariId = 'ar.alafasy';
  double _speed = 1.0;
  int _repeat = 1;
  int? _playingAyah;
  Set<String> _bookmarks = {};
  StreamSubscription<PlayerState>? _stateSub;
  final Map<int, GlobalKey> _ayahKeys = {};
  bool _pageMode = false;
  double _fontSize = 27;
  PageController? _pageController;
  int _currentAyah = 1;

  @override
  void initState() {
    super.initState();
    _qariId = StorageService.qariId();
    _bookmarks = StorageService.bookmarks().toSet();
    _pageMode = StorageService.readerPageMode();
    _fontSize = StorageService.readerFontSize();
    _currentAyah = widget.initialAyah ?? 1;
    _stateSub = AudioService.instance.stateStream.listen((state) {
      if (!mounted) return;
      if (state == PlayerState.completed || state == PlayerState.stopped) {
        setState(() => _playingAyah = null);
      }
    });
    unawaited(_load());
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _pageController?.dispose();
    unawaited(AudioService.instance.stop());
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail =
          await QuranApi.fetchSurah(widget.surahNumber, qariId: _qariId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
      if (widget.initialAyah != null) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollToAyah(widget.initialAyah!),
        );
      }
    } on QuranApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _scrollToAyah(int ayahNumber) {
    setState(() => _currentAyah = ayahNumber);
    if (_pageMode) {
      final detail = _detail;
      if (detail == null) return;
      final showBismillah =
          detail.info.number != 1 && detail.info.number != 9;
      final page = ayahNumber - 1 + (showBismillah ? 1 : 0);
      _pageController?.jumpToPage(page);
      return;
    }
    final context = _ayahKeys[ayahNumber]?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        alignment: 0.1,
      );
    }
  }

  Future<void> _playAyah(Ayah ayah) async {
    if (_playingAyah == ayah.numberInSurah) {
      await AudioService.instance.stop();
      if (mounted) setState(() => _playingAyah = null);
      return;
    }
    await StorageService.setLastRead(
      '${widget.surahNumber}:${ayah.numberInSurah}',
    );
    setState(() => _currentAyah = ayah.numberInSurah);
    try {
      await AudioService.instance.playAyah(
        ayah.audioUrl,
        speed: _speed,
        repeat: _repeat,
      );
      if (mounted) setState(() => _playingAyah = ayah.numberInSurah);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('অডিও চালানো যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।'),
        ),
      );
    }
  }

  Future<void> _toggleBookmark(Ayah ayah) async {
    final key = '${widget.surahNumber}:${ayah.numberInSurah}';
    final nowOn = await StorageService.toggleBookmark(key);
    if (!mounted) return;
    setState(() {
      if (nowOn) {
        _bookmarks.add(key);
      } else {
        _bookmarks.remove(key);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(nowOn ? 'বুকমার্ক করা হয়েছে।' : 'বুকমার্ক মোছা হয়েছে।'),
      ),
    );
  }

  Future<void> _togglePageMode() async {
    final next = !_pageMode;
    await StorageService.setReaderPageMode(next);
    final ayah = _currentAyah;
    setState(() => _pageMode = next);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToAyah(ayah),
    );
  }

  Future<void> _showJuzPicker() async {
    final picked = await showDialog<JuzStart>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('পারা বেছে নিন'),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.count(
            crossAxisCount: 5,
            shrinkWrap: true,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (final j in kJuzStarts)
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, j),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text(
                    SabaqService.toBnDigits(j.juz),
                    style: const TextStyle(fontSize: 19),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    if (picked.surah == widget.surahNumber) {
      _scrollToAyah(picked.ayah);
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          surahNumber: picked.surah,
          initialAyah: picked.ayah,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          detail == null
              ? 'সূরা পড়ুন'
              : 'সূরা ${detail.info.banglaName}',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_stories, size: 28),
            tooltip: 'পারা বেছে নিন',
            onPressed: _showJuzPicker,
          ),
          IconButton(
            icon: Icon(
              _pageMode ? Icons.view_list : Icons.view_carousel,
              size: 28,
            ),
            tooltip: _pageMode ? 'তালিকা ভাবে পড়ুন' : 'পৃষ্ঠা ভাবে পড়ুন',
            onPressed: _togglePageMode,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.record_voice_over, size: 28),
            tooltip: 'কারি বদলান',
            onSelected: (value) async {
              if (value == _qariId) return;
              await StorageService.setQariId(value);
              setState(() => _qariId = value);
              await _load();
            },
            itemBuilder: (context) => kQaris
                .map(
                  (q) => PopupMenuItem<String>(
                    value: q.id,
                    child: Text(
                      '${q.nameBn}${q.id == _qariId ? ' ✓' : ''}',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      body: _loading
          ? const LoadingView(message: 'সূরা লোড হচ্ছে…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _buildReader(detail!),
    );
  }

  Widget _buildReader(SurahDetail detail) {
    final showBismillah = detail.info.number != 1 && detail.info.number != 9;
    final itemCount = detail.ayahs.length + (showBismillah ? 1 : 0);
    return Column(
      children: [
        Expanded(
          child: _pageMode
              ? _buildPageReader(detail, showBismillah, itemCount)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: itemCount,
                  itemBuilder: (context, index) {
                    if (showBismillah && index == 0) {
                      return const Card(
                        color: AppColors.goldLight,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 26),
                          ),
                        ),
                      );
                    }
                    final ayah =
                        detail.ayahs[index - (showBismillah ? 1 : 0)];
                    return _AyahCard(
                      key: _ayahKeys.putIfAbsent(
                        ayah.numberInSurah,
                        () => GlobalKey(),
                      ),
                      ayah: ayah,
                      surahNumber: widget.surahNumber,
                      fontSize: _fontSize,
                      isPlaying: _playingAyah == ayah.numberInSurah,
                      isBookmarked: _bookmarks.contains(
                        '${widget.surahNumber}:${ayah.numberInSurah}',
                      ),
                      onPlay: () => _playAyah(ayah),
                      onBookmark: () => _toggleBookmark(ayah),
                    );
                  },
                ),
        ),
        _buildControls(),
      ],
    );
  }

  Widget _buildPageReader(
    SurahDetail detail,
    bool showBismillah,
    int itemCount,
  ) {
    _pageController ??= PageController(
      initialPage: _currentAyah - 1 + (showBismillah ? 1 : 0),
    );
    return PageView.builder(
      controller: _pageController,
      itemCount: itemCount,
      onPageChanged: (index) {
        final ayahIndex = index - (showBismillah ? 1 : 0);
        if (ayahIndex >= 0 && ayahIndex < detail.ayahs.length) {
          final ayah = detail.ayahs[ayahIndex];
          setState(() => _currentAyah = ayah.numberInSurah);
          unawaited(
            StorageService.setLastRead(
              '${widget.surahNumber}:${ayah.numberInSurah}',
            ),
          );
        }
      },
      itemBuilder: (context, index) {
        if (showBismillah && index == 0) {
          return const Center(
            child: Card(
              color: AppColors.goldLight,
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 30),
                ),
              ),
            ),
          );
        }
        final ayah = detail.ayahs[index - (showBismillah ? 1 : 0)];
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _AyahCard(
            ayah: ayah,
            surahNumber: widget.surahNumber,
            fontSize: _fontSize,
            isPlaying: _playingAyah == ayah.numberInSurah,
            isBookmarked: _bookmarks.contains(
              '${widget.surahNumber}:${ayah.numberInSurah}',
            ),
            onPlay: () => _playAyah(ayah),
            onBookmark: () => _toggleBookmark(ayah),
          ),
        );
      },
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: const Border(top: BorderSide(color: AppColors.gold, width: 2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Text('গতি: ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: SegmentedButton<double>(
                  segments: const [
                    ButtonSegment(value: 0.5, label: Text('০.৫x')),
                    ButtonSegment(value: 0.75, label: Text('০.৭৫x')),
                    ButtonSegment(value: 1.0, label: Text('১x')),
                  ],
                  selected: {_speed},
                  onSelectionChanged: (values) async {
                    final v = values.first;
                    setState(() => _speed = v);
                    await AudioService.instance.setSpeed(v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('রিপিট: ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('১ বার')),
                    ButtonSegment(value: 3, label: Text('৩ বার')),
                    ButtonSegment(value: 5, label: Text('৫ বার')),
                    ButtonSegment(value: 10, label: Text('১০ বার')),
                  ],
                  selected: {_repeat},
                  onSelectionChanged: (values) {
                    setState(() => _repeat = values.first);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text('অক্ষর: ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: Slider(
                  value: _fontSize,
                  min: 18,
                  max: 42,
                  divisions: 12,
                  label: '${_fontSize.round()}',
                  onChanged: (v) => setState(() => _fontSize = v),
                  onChangeEnd: (v) =>
                      unawaited(StorageService.setReaderFontSize(v)),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.zoom_in, size: 28),
                tooltip: 'আরবি লেখায় দুই আঙুলে জুম করা যায়',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'আরবি লেখাটা দুই আঙুল দিয়ে ছড়িয়ে জুম করুন, বা স্লাইডারে বড় করুন।',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          Text(
            'কারি: ${qariById(_qariId).nameBn} — আসল তিলাওয়াত, AI পড়ে না',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  final Ayah ayah;
  final int surahNumber;
  final double fontSize;
  final bool isPlaying;
  final bool isBookmarked;
  final VoidCallback onPlay;
  final VoidCallback onBookmark;

  const _AyahCard({
    super.key,
    required this.ayah,
    required this.surahNumber,
    required this.fontSize,
    required this.isPlaying,
    required this.isBookmarked,
    required this.onPlay,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final mutashabihat = mutashabihatFor(surahNumber, ayah.numberInSurah);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.lightGreen,
                  child: Text(
                    SabaqService.toBnDigits(ayah.numberInSurah),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onBookmark,
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    size: 30,
                    color: isBookmarked ? AppColors.gold : AppColors.muted,
                  ),
                  tooltip: isBookmarked ? 'বুকমার্ক মোছুন' : 'বুকমার্ক করুন',
                ),
              ],
            ),
            const SizedBox(height: 8),
            InteractiveViewer(
              panEnabled: false,
              scaleEnabled: true,
              minScale: 1,
              maxScale: 3,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  ayah.arabicText,
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: fontSize, height: 1.9),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(ayah.banglaText, style: const TextStyle(fontSize: 18)),
            if (mutashabihat != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.goldLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '⚠ মুশাব্বাহ — মিলিয়ে ফেলবেন না',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.goldDeep,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'মিল: ${mutashabihat.sharedWords}',
                      style: const TextStyle(fontSize: 17),
                    ),
                    Text(
                      mutashabihat.warning,
                      style: const TextStyle(fontSize: 17),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onPlay,
                icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
                label: Text(isPlaying ? 'থামান' : 'শুনুন'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
