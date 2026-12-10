import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../data/juz_boundaries.dart';
import '../data/mutashabihat.dart';
import '../data/qaris.dart';
import '../data/surah_list.dart';
import '../models/highlight.dart';
import '../models/surah.dart';
import '../services/app_language.dart';
import '../services/audio_service.dart';
import '../services/offline_pack_service.dart';
import '../services/quran_api.dart';
import '../services/recitation_notification_service.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../services/tajwid_service.dart';
import '../services/word_by_word_service.dart';
import '../widgets/reader_decoration.dart';
import '../theme.dart';
import 'quran_search_screen.dart';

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
  Map<String, AyahHighlight> _highlights = {};
  StreamSubscription<PlayerState>? _stateSub;
  final Map<int, GlobalKey> _ayahKeys = {};
  bool _pageMode = false;
  double _fontSize = 27;
  PageController? _pageController;
  int _currentAyah = 1;

  // --- Auto-scroll: the reading page scrolls by itself ------------------
  // Default OFF when the page opens; the user turns it on with the
  // "অটো স্ক্রল" switch. Speed is remembered in storage.
  final ScrollController _listController = ScrollController();
  bool _autoScroll = false;
  double _autoScrollSpeed = 1.0;
  Timer? _autoScrollTimer;

  // --- রঙিন তাজউইদ -------------------------------------------------------
  // Quran.com-এর uthmani_tajweed থেকে আনা ট্যাগ-সহ লেখা (আয়াত নম্বর ->
  // লেখা)। null মানে এখনো আসেনি বা ইন্টারনেট নেই — তখন সাধারণ লেখা।
  bool _tajwidColors = true;
  Map<int, String>? _tajwidTexts;

  // --- শব্দে শব্দে অর্থ (ধাপ ২ ব্যাচ ১) -----------------------------------
  // Quran.com-এর আয়াত নম্বর -> শব্দের তালিকা (ছাপা মুসহাফের
  // নম্বর — ফাতিহায় বিসমিল্লাহ ১ নম্বর আয়াত)।
  Map<int, List<WordMeaning>>? _wordMeanings;
  // কোন আয়াতগুলোর শব্দের অর্থ খোলা আছে (দেখানো আয়াত নম্বর দিয়ে)।
  final Set<int> _wordsExpanded = {};

  /// দেখানো আয়াত নম্বর -> Quran.com-এর আয়াত নম্বর।
  /// ফাতিহায় দেখানো ১..৫ = Quran.com-এর ২..৬; দেখানো ৬ ও ৭ =
  /// Quran.com-এর ৭ নম্বর আয়াত (ভাগ করা আয়াত — দুই ভাগেই পুরো
  /// আয়াতের শব্দ দেখানো হয়)। অন্য সূরায় নম্বর একই।
  int _quranVerseNumber(int displayed) {
    if (widget.surahNumber != 1) return displayed;
    if (displayed <= 5) return displayed + 1;
    return 7;
  }

  @override
  void initState() {
    super.initState();
    _qariId = StorageService.qariId();
    _bookmarks = StorageService.bookmarks().toSet();
    _highlights = {
      for (final h in StorageService.highlights())
        '${h.surah}:${h.ayah}': h,
    };
    _pageMode = StorageService.readerPageMode();
    _fontSize = StorageService.readerFontSize();
    _autoScrollSpeed = StorageService.autoScrollSpeed();
    _tajwidColors = StorageService.tajwidColors();
    _currentAyah = widget.initialAyah ?? 1;
    unawaited(StorageService.recordActiveDay());
    _stateSub = AudioService.instance.stateStream.listen((state) {
      if (!mounted) return;
      if (state == PlayerState.completed || state == PlayerState.stopped) {
        setState(() => _playingAyah = null);
        // তিলাওয়াত থেমেছে/শেষ — লক স্ক্রিনের নোটিফিকেশন সরান।
        unawaited(RecitationNotificationService.hide());
      }
    });
    unawaited(_load());
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _listController.dispose();
    _stateSub?.cancel();
    _pageController?.dispose();
    unawaited(AudioService.instance.stop());
    unawaited(RecitationNotificationService.hide());
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await QuranApi.fetchSurah(
        widget.surahNumber,
        qariId: _qariId,
        translationEdition: AppLanguageService.isEnglish
            ? 'en.sahih'
            : 'bn.bengali',
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
      // রঙিন তাজউইদের লেখা আলাদা করে আনা হয় — না পেলে সাধারণ লেখাই
      // থাকবে, মূল পড়া আটকাবে না।
      unawaited(_loadTajwid());
      unawaited(_loadWords());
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

  Future<void> _loadTajwid() async {
    final texts = await TajwidService.fetchSurahTajwid(widget.surahNumber);
    if (!mounted) return;
    if (texts != null) {
      // ফাতিহার তাজউইদ: ছাপা মুসহাফের নম্বরে মেলানো — দেখানো ১..৫
      // নম্বর আয়াত = Quran.com-এর ২..৬ নম্বর আয়াত; ৭ নম্বর আয়াতের
      // তাজউইদ "غير" থেকে দুই ভাগে ভাগ করে দেখানো ৬ ও ৭-এ বসানো হয়
      // (ভাগ না হলে ৬ ও ৭-এ সাধারণ কালো লেখা দেখানো হয়)।
      if (widget.surahNumber == 1) {
        final remapped = <int, String>{};
        for (var i = 2; i <= 6; i++) {
          final t = texts[i];
          if (t != null) remapped[i - 1] = t;
        }
        final seventh = texts[7];
        if (seventh != null) {
          final split = TajwidService.splitFatihaSeven(seventh);
          if (split != null) {
            remapped[6] = split.$1;
            remapped[7] = split.$2;
          }
        }
        setState(() => _tajwidTexts = remapped);
        return;
      }
      setState(() => _tajwidTexts = texts);
    }
  }

  /// শব্দে শব্দে অর্থ আনা — না পেলে আয়াতে ট্যাপ করলে কিছু
  /// দেখাবে না (মূল পড়া আটকাবে না)।
  Future<void> _loadWords() async {
    final words =
        await WordByWordService.fetchSurahWords(widget.surahNumber);
    if (!mounted) return;
    if (words != null) setState(() => _wordMeanings = words);
  }

  void _scrollToAyah(int ayahNumber) {
    setState(() => _currentAyah = ayahNumber);
    if (_pageMode) {
      // পাতা-মোডে পাতা ০ = সূরার হেডার, পাতা ১ = আয়াত ১ —
      // তাই পাতার নম্বর আয়াতের নম্বরের সমান।
      _pageController?.jumpToPage(ayahNumber);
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

  // --- Auto-scroll ------------------------------------------------------
  /// ON/OFF switch handler. In page-swipe mode there is no scrolling
  /// list, so auto-scroll stays off there.
  void _toggleAutoScroll(bool on) {
    if (on && _pageMode) return;
    setState(() => _autoScroll = on);
    if (on) {
      // If a qari is already reciting, bring that ayah into view first
      // so the scrolling starts from the ayah being heard.
      final playing = _playingAyah;
      if (playing != null) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollToAyah(playing),
        );
      }
      _autoScrollTimer?.cancel();
      _autoScrollTimer = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => _autoScrollTick(),
      );
    } else {
      _autoScrollTimer?.cancel();
      _autoScrollTimer = null;
    }
  }

  /// One small step down the page. 1.0x ≈ 40 px/second; the slider
  /// 0.5x–2.0x gives 20–80 px/second. Stops by itself at the end.
  void _autoScrollTick() {
    if (!mounted || !_listController.hasClients) return;
    final pos = _listController.position;
    if (pos.pixels >= pos.maxScrollExtent) {
      _toggleAutoScroll(false);
      return;
    }
    final step = 40.0 * _autoScrollSpeed * 0.05;
    _listController.jumpTo(pos.pixels + step);
  }

  /// Touching the page pauses auto-scroll; the user resumes it
  /// with the "অটো স্ক্রল" switch.
  void _pauseAutoScroll() {
    if (_autoScroll) _toggleAutoScroll(false);
  }

  Future<void> _playAyah(Ayah ayah) async {
    if (_playingAyah == ayah.numberInSurah) {
      await AudioService.instance.stop();
      unawaited(RecitationNotificationService.hide());
      if (mounted) setState(() => _playingAyah = null);
      return;
    }
    // অফলাইন প্যাকের অডিও থাকলে ফাইল থেকে বাজে, না থাকলে URL থেকে।
    // URL-ও খালি থাকলে (ইন্টারনেট নেই, অডিও প্যাকও নেই) লেখা
    // দেখানো হয়েছে — শুধু অডিওর জন্য বার্তা দেখানো হয়।
    final localPath =
        OfflinePackService.localAudioPath(_qariId, ayah.number);
    if (ayah.audioUrl.isEmpty && localPath == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.t('audio_needs_internet'))),
      );
      return;
    }
    await StorageService.setLastRead(
      '${widget.surahNumber}:${ayah.numberInSurah}',
    );
    unawaited(
      StorageService.recordAyahHeard(
        widget.surahNumber,
        ayah.numberInSurah,
      ),
    );
    setState(() => _currentAyah = ayah.numberInSurah);
    try {
      await AudioService.instance.playAyah(
        ayah.audioUrl,
        speed: _speed,
        repeat: _repeat,
        localPath: localPath,
      );
      if (mounted) setState(() => _playingAyah = ayah.numberInSurah);
      // লক স্ক্রিনে কারির নাম ও আয়াত দেখান (ব্যাকগ্রাউন্ড তিলাওয়াত)।
      final qari = qariById(_qariId);
      final qariName =
          AppLanguageService.isEnglish ? qari.nameEn : qari.nameBn;
      unawaited(
        RecitationNotificationService.show(
          title: '${AppText.t('reciting_now')} — $qariName',
          body:
              '${AppText.t('surah')} ${AppLanguageService.surahName(widget.surahNumber)}'
              ' • ${AppText.t('ayah')} ${AppLanguageService.digits(ayah.numberInSurah)}',
        ),
      );
      // If auto-scroll is on, keep the ayah being recited in view.
      if (_autoScroll) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollToAyah(ayah.numberInSurah),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.t('audio_failed'))),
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

  /// Highlight tint for one ayah (null = no highlight).
  Color? _highlightColorFor(Ayah ayah) {
    final h = _highlights['${widget.surahNumber}:${ayah.numberInSurah}'];
    if (h == null) return null;
    return kHighlightColors[h.color];
  }

  /// Copy/share text for one ayah: Arabic + translation + reference.
  String _ayahShareText(Ayah ayah) {
    final name = AppLanguageService.surahName(widget.surahNumber);
    if (AppLanguageService.isEnglish) {
      return '${ayah.arabicText}\n${ayah.banglaText}\n'
          '— Surah $name, Ayah ${ayah.numberInSurah}';
    }
    return '${ayah.arabicText}\n${ayah.banglaText}\n'
        '— সূরা $name, '
        'আয়াত ${ayah.numberInSurah}';
  }

  Future<void> _copyAyah(Ayah ayah) async {
    await Clipboard.setData(ClipboardData(text: _ayahShareText(ayah)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('আয়াত কপি করা হয়েছে।')),
    );
  }

  Future<void> _shareAyah(Ayah ayah) async {
    await SharePlus.instance.share(
      ShareParams(text: _ayahShareText(ayah)),
    );
  }

  /// Long-press an ayah: copy, share, highlight, note.
  Future<void> _showAyahActions(Ayah ayah) async {
    final existing =
        _highlights['${widget.surahNumber}:${ayah.numberInSurah}'];
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy, size: 28),
              title: const Text(
                'আয়াত কপি করুন',
                style: TextStyle(fontSize: 19),
              ),
              onTap: () {
                Navigator.pop(context);
                unawaited(_copyAyah(ayah));
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, size: 28),
              title: const Text(
                'আয়াত শেয়ার করুন',
                style: TextStyle(fontSize: 19),
              ),
              onTap: () {
                Navigator.pop(context);
                unawaited(_shareAyah(ayah));
              },
            ),
            ListTile(
              leading: Icon(
                existing == null
                    ? Icons.highlight
                    : Icons.highlight_remove,
                size: 28,
              ),
              title: Text(
                existing == null
                    ? 'হাইলাইট করুন / নোট লিখুন'
                    : 'হাইলাইট ও নোট বদলান / মোছুন',
                style: const TextStyle(fontSize: 19),
              ),
              onTap: () {
                Navigator.pop(context);
                unawaited(_showHighlightDialog(ayah, existing));
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// Pick a highlight colour and write a short note for one ayah.
  Future<void> _showHighlightDialog(
    Ayah ayah,
    AyahHighlight? existing,
  ) async {
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    var colorId = existing?.color ?? 'yellow';
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'সূরা ${surahBanglaName(widget.surahNumber)}'
            ' — আয়াত ${ayah.numberInSurah}',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'রঙ বেছে নিন:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: [
                    for (final entry in kHighlightColors.entries)
                      GestureDetector(
                        onTap: () =>
                            setDialogState(() => colorId = entry.key),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: entry.value,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorId == entry.key
                                  ? _cs.primary
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: colorId == entry.key
                              ? const Icon(Icons.check, color: Colors.black54)
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  kHighlightColorNames[colorId] ?? '',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: noteCtrl,
                  style: const TextStyle(fontSize: 19),
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'নোট লিখুন (ইচ্ছে হলে)',
                    hintText: 'যেমন: এই আয়াতটা মনে রাখতে হবে',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'হাইলাইট মোছুন',
                  style: TextStyle(color: _cs.error),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text('বাতিল'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('সেভ করুন'),
            ),
          ],
        ),
      ),
    );
    final noteText = noteCtrl.text.trim();
    noteCtrl.dispose();
    if (saved == null || !mounted) return;
    if (saved) {
      final h = AyahHighlight(
        surah: widget.surahNumber,
        ayah: ayah.numberInSurah,
        color: colorId,
        note: noteText,
      );
      await StorageService.setHighlight(h);
    } else {
      await StorageService.removeHighlight(
        widget.surahNumber,
        ayah.numberInSurah,
      );
    }
    if (!mounted) return;
    setState(() {
      _highlights = {
        for (final h in StorageService.highlights())
          '${h.surah}:${h.ayah}': h,
      };
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved ? 'হাইলাইট সেভ হয়েছে।' : 'হাইলাইট মোছা হয়েছে।'),
      ),
    );
  }

  Future<void> _togglePageMode() async {
    // Page-swipe mode has no scrolling list, so auto-scroll stops here.
    if (_autoScroll) _toggleAutoScroll(false);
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

  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          detail == null
              ? AppText.t('surah')
              : '${AppText.t('surah')} '
                    '${AppLanguageService.surahName(detail.info.number)}',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 28),
            tooltip: 'কুরআনে খোঁজা',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const QuranSearchScreen(),
                ),
              );
            },
          ),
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
          ? LoadingView(message: AppText.t('loading_surah'))
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _buildReader(detail!),
    );
  }

  Widget _buildReader(SurahDetail detail) {
    // বিসমিল্লাহ কখনো আয়াত নয় — সব সূরায় (তাওবা বাদে) উপরে
    // নম্বর ছাড়া হেডার হিসেবে দেখানো হয়, ফাতিহাসহ।
    final showBismillah = detail.info.number != 9;
    return Column(
      children: [
        Expanded(
          // ছাপা মুসহাফের পাতা — শেয়ার্ড MushafFrame (সব পাতায় একই মান)।
          child: MushafFrame(
            child: _pageMode
                  ? _buildPageReader(detail, showBismillah)
                  : Listener(
                      // Any touch on the page pauses auto-scroll; the user
                      // resumes it with the "অটো স্ক্রল" switch below.
                      onPointerDown: (_) => _pauseAutoScroll(),
                      child: ListView.builder(
                        controller: _listController,
                        padding: const EdgeInsets.all(10),
                        itemCount:
                            1 +
                            (showBismillah ? 1 : 0) +
                            detail.ayahs.length,
                        itemBuilder: (context, index) {
                          if (index == 0) return _buildSurahHeader(detail);
                          if (showBismillah && index == 1) {
                            return _buildBismillahCard();
                          }
                          final ayah =
                              detail.ayahs[index -
                                  1 -
                                  (showBismillah ? 1 : 0)];
                          return _AyahCard(
                            key: _ayahKeys.putIfAbsent(
                              ayah.numberInSurah,
                              () => GlobalKey(),
                            ),
                            ayah: ayah,
                            surahNumber: widget.surahNumber,
                            fontSize: _fontSize,
                            tajwidText: _tajwidColors
                                ? (_tajwidTexts?[ayah.numberInSurah])
                                : null,
                            words: _wordMeanings?[
                                _quranVerseNumber(ayah.numberInSurah)],
                            showWords: _wordsExpanded.contains(
                              ayah.numberInSurah,
                            ),
                            onTap: () {
                              setState(() {
                                if (_wordsExpanded.contains(
                                  ayah.numberInSurah,
                                )) {
                                  _wordsExpanded.remove(ayah.numberInSurah);
                                } else {
                                  _wordsExpanded.add(ayah.numberInSurah);
                                }
                              });
                            },
                            isPlaying: _playingAyah == ayah.numberInSurah,
                            isBookmarked: _bookmarks.contains(
                              '${widget.surahNumber}:${ayah.numberInSurah}',
                            ),
                            onPlay: () => _playAyah(ayah),
                            onBookmark: () => _toggleBookmark(ayah),
                            onLongPress: () => _showAyahActions(ayah),
                            highlightColor: _highlightColorFor(ayah),
                          );
                        },
                      ),
                    ),
          ),
        ),
        _buildControls(),
      ],
    );
  }

  /// সূরার হেডার: আরবি নাম + বাংলা নাম + মাক্কি/মাদানি + আয়াত সংখ্যা —
  /// ছাপা মুসহাফের সূরার শিরোনামের মতো।
  /// সূরার হেডার: আরবি নাম + বাংলা নাম + মাক্কি/মাদানি + আয়াত সংখ্যা —
  /// ছাপা মুসহাফের সূরার শিরোনামের মতো (শেয়ার্ড SurahHeaderCard)।
  Widget _buildSurahHeader(SurahDetail detail) {
    final isMeccan = detail.revelationType.toLowerCase() == 'meccan';
    final hasRevelation = detail.revelationType.isNotEmpty;
    return SurahHeaderCard(
      arabicName: detail.arabicName,
      titleLine:
          '${AppText.t('surah')} '
          '${AppLanguageService.surahName(detail.info.number)}',
      subtitleLine:
          '${hasRevelation ? '${isMeccan ? AppText.t('makki') : AppText.t('madani')} • ' : ''}'
          '${AppLanguageService.digits(detail.ayahs.length)} '
          '${AppText.t('ayahs_count')}',
    );
  }

  /// বিসমিল্লাহ — আয়াত নয়, সূরার উপরে নম্বর ছাড়া হেডার।
  Widget _buildBismillahCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _tc.accentLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cs.secondary, width: 1.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontFamily: 'AmiriQuran',
              height: 1.8,
            ),
          ),
          SizedBox(height: 4),
          Text(
            AppText.t('bismillah_translit'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            AppText.t('bismillah_meaning'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildPageReader(SurahDetail detail, bool showBismillah) {
    // পাতা ০ = সূরার হেডার (+ বিসমিল্লাহ), পাতা ১ = আয়াত ১ —
    // তাই পাতার নম্বর আয়াতের নম্বরের সমান।
    _pageController ??= PageController(initialPage: _currentAyah);
    return PageView.builder(
      controller: _pageController,
      itemCount: 1 + detail.ayahs.length,
      onPageChanged: (index) {
        if (index == 0) return; // হেডারের পাতা — আয়াত নম্বর বদলায় না।
        final ayah = detail.ayahs[index - 1];
        setState(() => _currentAyah = ayah.numberInSurah);
        unawaited(
          StorageService.setLastRead(
            '${widget.surahNumber}:${ayah.numberInSurah}',
          ),
        );
      },
      itemBuilder: (context, index) {
        if (index == 0) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildSurahHeader(detail),
                if (showBismillah) _buildBismillahCard(),
              ],
            ),
          );
        }
        final ayah = detail.ayahs[index - 1];
        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: _AyahCard(
            ayah: ayah,
            surahNumber: widget.surahNumber,
            fontSize: _fontSize,
            tajwidText: _tajwidColors
                ? (_tajwidTexts?[ayah.numberInSurah])
                : null,
            words: _wordMeanings?[_quranVerseNumber(ayah.numberInSurah)],
            showWords: _wordsExpanded.contains(ayah.numberInSurah),
            onTap: () {
              setState(() {
                if (_wordsExpanded.contains(ayah.numberInSurah)) {
                  _wordsExpanded.remove(ayah.numberInSurah);
                } else {
                  _wordsExpanded.add(ayah.numberInSurah);
                }
              });
            },
            isPlaying: _playingAyah == ayah.numberInSurah,
            isBookmarked: _bookmarks.contains(
              '${widget.surahNumber}:${ayah.numberInSurah}',
            ),
            onPlay: () => _playAyah(ayah),
            onBookmark: () => _toggleBookmark(ayah),
            onLongPress: () => _showAyahActions(ayah),
            highlightColor: _highlightColorFor(ayah),
          ),
        );
      },
    );
  }

  /// নিচের কন্ট্রোল প্যানেল গুটানো আছে কি না (ডিফল্ট গুটানো, যাতে
  /// আয়াত পড়ার জায়গা প্রায় পুরো স্ক্রিন জুড়ে থাকে)।
  bool _controlsExpanded = false;

  /// বর্তমান আয়াত চালান/থামান (নিচের গুটানো সারির ▶ বোতাম)।
  Future<void> _toggleCurrentAyahAudio() async {
    final detail = _detail;
    if (detail == null) return;
    final ayah = detail.ayahs.firstWhere(
      (a) => a.numberInSurah == _currentAyah,
      orElse: () => detail.ayahs.first,
    );
    await _playAyah(ayah);
  }

  Widget _buildControls() {
    final detail = _detail;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: _cs.secondary, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // গুটানো সারি (সবসময় দেখা যায়): বর্তমান আয়াত চালান/
            // থামান + অটো স্ক্রল; ফাঁকা জায়গায় ট্যাপ করলে সব খোলে।
            InkWell(
              onTap: () =>
                  setState(() => _controlsExpanded = !_controlsExpanded),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _toggleCurrentAyahAudio,
                      icon: Icon(
                        _playingAyah != null
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                        size: 36,
                        color: _cs.primary,
                      ),
                      tooltip: _playingAyah != null
                          ? 'থামান'
                          : 'বর্তমান আয়াত শুনুন',
                    ),
                    if (!_pageMode) ...[
                      Text(
                        AppText.t('auto_scroll'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Switch(
                        value: _autoScroll,
                        onChanged: _toggleAutoScroll,
                      ),
                      Text(
                        _autoScroll
                            ? AppText.t('running')
                            : AppText.t('off'),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ] else
                      Text(
                        detail == null
                            ? ''
                            : '${AppText.t('ayah')} ${AppLanguageService.digits(_currentAyah)}'
                                ' / ${AppLanguageService.digits(detail.ayahs.length)}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    const Spacer(),
                    Icon(
                      _controlsExpanded
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_up,
                      size: 28,
                    ),
                    Text(
                      _controlsExpanded
                          ? AppText.t('hide')
                          : AppText.t('show_all'),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            // খোলা অবস্থায় আগের সব কন্ট্রোল দেখা যায়।
            if (_controlsExpanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
          // Auto-scroll: ON/OFF switch + speed slider. Only in the
          // vertical-list mode — page-swipe mode has nothing to scroll.
          if (!_pageMode) ...[
            Row(
              children: [
                Text(
                  '${AppText.t('auto_scroll')}: ',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Switch(
                  value: _autoScroll,
                  onChanged: _toggleAutoScroll,
                ),
                Text(
                  _autoScroll ? AppText.t('running') : AppText.t('off'),
                  style: const TextStyle(fontSize: 18),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    _autoScroll
                        ? 'পাতা ছুঁলে থেমে যাবে'
                        : 'চালু করলে পৃষ্ঠা নিজে নামবে',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Text('স্ক্রলের গতি: ', style: TextStyle(fontSize: 18)),
                Expanded(
                  child: Slider(
                    value: _autoScrollSpeed,
                    min: 0.5,
                    max: 2.0,
                    divisions: 6,
                    label:
                        '${SabaqService.toBnDigitsStr(_autoScrollSpeed.toStringAsFixed(1))}x',
                    onChanged: (v) => setState(() => _autoScrollSpeed = v),
                    onChangeEnd: (v) =>
                        unawaited(StorageService.setAutoScrollSpeed(v)),
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '${SabaqService.toBnDigitsStr(_autoScrollSpeed.toStringAsFixed(1))}x',
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('← ধীরে', style: TextStyle(fontSize: 15)),
                Text('দ্রুত →', style: TextStyle(fontSize: 15)),
              ],
            ),
            const SizedBox(height: 4),
          ],
          Row(
            children: [
              Text('${AppText.t('speed')}: ', style: const TextStyle(fontSize: 18)),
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
              Text('${AppText.t('repeat')}: ', style: const TextStyle(fontSize: 18)),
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
              Text('${AppText.t('font_size')}: ', style: const TextStyle(fontSize: 18)),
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
                tooltip: 'অক্ষর বড় করুন',
                onPressed: () {
                  // জুম বোতাম আসলেই অক্ষর বড় করে (সর্বোচ্চ ৪২) এবং
                  // মনে রাখে — আগের মতো শুধু বার্তা দেখায় না।
                  final next = (_fontSize + 2).clamp(18.0, 42.0);
                  setState(() => _fontSize = next);
                  unawaited(StorageService.setReaderFontSize(next));
                },
              ),
            ],
          ),
          Text(
            '${AppLanguageService.isEnglish ? 'Qari' : 'কারি'}: '
            '${AppLanguageService.isEnglish ? qariById(_qariId).nameEn : qariById(_qariId).nameBn}'
            ' — ${AppText.t('qari_note')}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          // রঙিন তাজউইদ: চালু/বন্ধ + রঙের তালিকা।
          Row(
            children: [
              Text(
                '${AppText.t('tajwid_colours')}: ',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Switch(
                value: _tajwidColors,
                onChanged: (v) async {
                  setState(() => _tajwidColors = v);
                  await StorageService.setTajwidColors(v);
                },
              ),
              Text(
                _tajwidColors ? AppText.t('running') : AppText.t('off'),
                style: const TextStyle(fontSize: 18),
              ),
            ],
          ),
          if (_tajwidColors) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                for (final item in kTajwidLegend)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: item.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.nameBn,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'রঙের তথ্য: Quran.com (Uthmani Tajweed) — ইন্টারনেট থাকলে রঙ দেখাবে।',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// সংখ্যাকে আরবি-ইন্ডিক অঙ্কে (٠١٢٣...) — আয়াতের শেষের ۝ চিহ্নের জন্য।
String _arabicIndicDigits(int n) => n
    .toString()
    .split('')
    .map((d) => String.fromCharCode(0x0660 + int.parse(d)))
    .join();

class _AyahCard extends StatelessWidget {
  final Ayah ayah;
  final int surahNumber;
  final double fontSize;

  /// রঙিন তাজউইদের ট্যাগ-সহ লেখা (null = রঙ নেই, সাধারণ লেখা দেখাবে)।
  final String? tajwidText;

  /// শব্দে শব্দে অর্থ (null = এখনো আসেনি বা ইন্টারনেট নেই)।
  final List<WordMeaning>? words;

  /// শব্দের অর্থ খোলা আছে কি না (আয়াতে ট্যাপ করলে বদলায়)।
  final bool showWords;
  final VoidCallback onTap;
  final bool isPlaying;
  final bool isBookmarked;
  final VoidCallback onPlay;
  final VoidCallback onBookmark;
  final VoidCallback onLongPress;

  /// Highlight tint (null = no highlight).
  final Color? highlightColor;

  const _AyahCard({
    super.key,
    required this.ayah,
    required this.surahNumber,
    required this.fontSize,
    this.tajwidText,
    this.words,
    this.showWords = false,
    required this.onTap,
    required this.isPlaying,
    required this.isBookmarked,
    required this.onPlay,
    required this.onBookmark,
    required this.onLongPress,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলগুলোর মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    final mutashabihat = mutashabihatFor(surahNumber, ayah.numberInSurah);
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Card(
      color: highlightColor?.withValues(alpha: 0.35),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // আয়াতের নম্বর — উপরে ছোট লেখায় (۝ চিহ্নটি আরবি
                // লেখার শেষেও থাকে, ছাপা মুসহাফের মতো)।
                Text(
                  '${AppText.t('ayah')} '
                  '${AppLanguageService.digits(ayah.numberInSurah)}',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
                ),
                IconButton(
                  onPressed: onBookmark,
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    size: 30,
                    color: isBookmarked ? cs.secondary : tc.muted,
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
                // রঙিন তাজউইদ থাকলে Text.rich-এ রঙিন লেখা, না থাকলে
                // সাধারণ লেখা — দুটোতেই Amiri Quran ফন্ট, আর শেষে
                // ছাপা মুসহাফের মতো ۝ চিহ্ন + আয়াত নম্বর (আরবি অঙ্কে)।
                child: Text.rich(
                  TextSpan(
                    children: [
                      tajwidText != null
                          ? TajwidService.parseToSpan(
                              tajwidText!,
                              TextStyle(
                                fontSize: fontSize,
                                height: 1.9,
                                fontFamily: 'AmiriQuran',
                              ),
                            )
                          : TextSpan(
                              text: ayah.arabicText,
                              style: TextStyle(
                                fontSize: fontSize,
                                height: 1.9,
                                fontFamily: 'AmiriQuran',
                              ),
                            ),
                      TextSpan(
                        text:
                            '  ۝${_arabicIndicDigits(ayah.numberInSurah)}',
                        style: TextStyle(
                          fontSize: fontSize,
                          height: 1.9,
                          fontFamily: 'AmiriQuran',
                          color: cs.tertiary,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(ayah.banglaText, style: const TextStyle(fontSize: 18)),
            // শব্দে শব্দে অর্থ — আয়াতে ট্যাপ করলে খোলে।
            if (showWords && words != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppText.t('word_meaning_title'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 10,
                        children: [
                          for (final w in words!)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: cs.secondary,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    w.arabic,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontFamily: 'AmiriQuran',
                                      height: 1.5,
                                    ),
                                  ),
                                  Text(
                                    w.bangla.isEmpty ? '—' : w.bangla,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppText.t('words_source'),
                      style: TextStyle(
                        fontSize: 14,
                        color: tc.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (words != null) ...[
              const SizedBox(height: 8),
              Text(
                AppText.t('tap_for_words'),
                style: TextStyle(
                  fontSize: 15,
                  color: tc.muted,
                ),
              ),
            ],
            if (mutashabihat != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tc.accentLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '⚠ মুতাশাবিহাত — মিলিয়ে ফেলবেন না',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: cs.tertiary,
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
                label: Text(
                  isPlaying ? AppText.t('stop') : AppText.t('listen'),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
