// হাফেজি মুসহাফ — মাদানি পাতা ধরে পড়া (পরিকল্পনা §৩(খ)-১)।
//
// এক পাতা = ছাপা মাদানি মুসহাফের এক পাতা (একই আয়াত —
// AlQuran Cloud-এর page ডেটা, ২০২৬-১২-০৯ যাচাই)। পাতা সোয়াইপ
// করে বদলানো যায়; পারা/পৃষ্ঠা ধরে খোঁজা যায়; বুকমার্ক করা
// যায়; শেষ পড়া পাতা মনে থাকে (আবার খুললে সেই পাতাই খোলে)।
import 'package:material_ui/material_ui.dart';

import '../services/app_language.dart';
import '../services/mushaf_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/reader_decoration.dart';

class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  late final PageController _pageController;
  int _currentPage = 1;
  final Map<int, MushafPage> _pages = {};
  final Set<int> _loadingPages = {};
  // লোডে ব্যর্থ পাতা — আবার চেষ্টা না করে এরর দেখানো হবে (অসীম রিট্রাই বন্ধ)।
  final Set<int> _failedPages = {};
  bool _showTranslation = true;
  Set<int> _bookmarks = {};

  @override
  void initState() {
    super.initState();
    _currentPage = StorageService.mushafLastPage();
    _bookmarks = StorageService.mushafBookmarks().toSet();
    _pageController = PageController(initialPage: _currentPage - 1);
    _loadPage(_currentPage);
    // পাশের পাতা আগে থেকে এনে রাখা — সোয়াইপ মসৃণ থাকে।
    _loadPage(_currentPage + 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadPage(int page) async {
    if (page < 1 || page > MushafService.totalPages) return;
    if (_pages.containsKey(page) ||
        _loadingPages.contains(page) ||
        _failedPages.contains(page)) {
      return;
    }
    _loadingPages.add(page);
    final data = await MushafService.fetchPage(page);
    if (!mounted) return;
    _loadingPages.remove(page);
    if (data != null) {
      setState(() => _pages[page] = data);
      _loadPage(page + 1);
    } else {
      // ব্যর্থ পাতা চিহ্নিত — নিজে থেকে আর চেষ্টা নয়, পর্দায় এরর দেখাবে।
      setState(() => _failedPages.add(page));
    }
  }

  void _jumpToPage(int page) {
    final p = page.clamp(1, MushafService.totalPages);
    _pageController.jumpToPage(p - 1);
  }

  Future<void> _showJuzPicker() async {
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppText.t('juz')),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.count(
            crossAxisCount: 5,
            shrinkWrap: true,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (var j = 1; j <= 30; j++)
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, j),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text(
                    AppLanguageService.digits(j),
                    style: const TextStyle(fontSize: 19),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _jumpToPage(MushafService.juzStartPages[picked] ?? 1);
  }

  Future<void> _showPageJump() async {
    final ctrl = TextEditingController();
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppText.t('jump_to_page')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 20),
          decoration: InputDecoration(
            labelText: AppText.t('page_number'),
            hintText: '1–604',
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (v) =>
              Navigator.pop(context, int.tryParse(v.trim())),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppText.t('cancel')),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(ctrl.text.trim())),
            child: Text(AppText.t('go')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (picked == null || !mounted) return;
    _jumpToPage(picked);
  }

  Future<void> _showBookmarks() async {
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppText.t('bookmarked_pages')),
        content: _bookmarks.isEmpty
            ? Text(AppText.t('no_bookmarks'))
            : SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final p in _bookmarks)
                      ListTile(
                        leading: const Icon(Icons.bookmark, size: 28),
                        title: Text(
                          '${AppText.t('page')} '
                          '${AppLanguageService.digits(p)}',
                          style: const TextStyle(fontSize: 19),
                        ),
                        subtitle: Text(
                          '${AppText.t('juz')} '
                          '${AppLanguageService.digits(MushafService.juzOfPage(p))}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        onTap: () => Navigator.pop(context, p),
                      ),
                  ],
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppText.t('cancel')),
          ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    _jumpToPage(picked);
  }

  Future<void> _toggleBookmark() async {
    final nowOn =
        await StorageService.toggleMushafBookmark(_currentPage);
    if (!mounted) return;
    setState(() {
      if (nowOn) {
        _bookmarks.add(_currentPage);
      } else {
        _bookmarks.remove(_currentPage);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nowOn
              ? AppText.t('page_bookmarked')
              : AppText.t('bookmark_removed'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookmarked = _bookmarks.contains(_currentPage);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.t('menu_mushaf')),
        actions: [
          IconButton(
            icon: Icon(
              bookmarked ? Icons.bookmark : Icons.bookmark_border,
              size: 28,
            ),
            tooltip: AppText.t('bookmarked_pages'),
            onPressed: _toggleBookmark,
          ),
          IconButton(
            icon: const Icon(Icons.auto_stories, size: 28),
            tooltip: AppText.t('juz'),
            onPressed: _showJuzPicker,
          ),
          IconButton(
            icon: const Icon(Icons.find_in_page, size: 28),
            tooltip: AppText.t('jump_to_page'),
            onPressed: _showPageJump,
          ),
          IconButton(
            icon: const Icon(Icons.bookmarks, size: 28),
            tooltip: AppText.t('bookmarked_pages'),
            onPressed: _showBookmarks,
          ),
          IconButton(
            icon: Icon(
              _showTranslation ? Icons.translate : Icons.translate_outlined,
              size: 28,
            ),
            tooltip: AppText.t('show_translation'),
            onPressed: () =>
                setState(() => _showTranslation = !_showTranslation),
          ),
        ],
      ),
      body: Column(
        children: [
          // পাতার তথ্য: পাতা X / ৬০৪ • পারা Y
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: _tc.accentLight,
            child: Text(
              '${AppText.t('page')} '
              '${AppLanguageService.digits(_currentPage)} / 604 • '
              '${AppText.t('juz')} '
              '${AppLanguageService.digits(MushafService.juzOfPage(_currentPage))}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: MushafService.totalPages,
              onPageChanged: (index) {
                final page = index + 1;
                setState(() => _currentPage = page);
                _loadPage(page);
                _loadPage(page + 1);
                _loadPage(page - 1);
                StorageService.setMushafLastPage(page);
              },
              itemBuilder: (context, index) {
                final page = index + 1;
                final data = _pages[page];
                if (data == null) {
                  if (_failedPages.contains(page)) {
                    // লোড ব্যর্থ — এরর কার্ড + হাতে আবার চেষ্টার বোতাম।
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_off,
                              size: 48,
                              color: _tc.muted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              AppText.t('mushaf_load_failed'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 18, height: 1.6),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                setState(() => _failedPages.remove(page));
                                _loadPage(page);
                              },
                              icon: const Icon(Icons.refresh),
                              label: Text(AppText.t('retry')),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (!_loadingPages.contains(page)) _loadPage(page);
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(AppText.t('mushaf_loading')),
                      ],
                    ),
                  );
                }
                return _buildPage(data);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              AppText.t('mushaf_note'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: _tc.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(MushafPage data) {
    // এক পাতায় একাধিক সূরা থাকতে পারে — সূরা বদলালে হেডার দেখানো হয়।
    final children = <Widget>[];
    var lastSurah = 0;
    for (final ayah in data.ayahs) {
      if (ayah.surah != lastSurah) {
        lastSurah = ayah.surah;
        final arabicName = data.surahArabicNames[ayah.surah] ?? '';
        final isMeccan =
            (data.surahRevelation[ayah.surah] ?? '').toLowerCase() ==
            'meccan';
        children.add(
          // সূরার শিরোনাম — শেয়ার্ড SurahHeaderCard (রিডারেও একই)।
          SurahHeaderCard(
            arabicName: arabicName,
            titleLine:
                '${AppText.t('surah')} '
                '${AppLanguageService.surahName(ayah.surah)}'
                '${data.surahRevelation[ayah.surah]?.isNotEmpty == true ? ' • ${isMeccan ? AppText.t('makki') : AppText.t('madani')}' : ''}',
            arabicFontSize: 26,
            titleFontSize: 18,
          ),
        );
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: ayah.arabic,
                        style: const TextStyle(
                          fontSize: 26,
                          height: 1.9,
                          fontFamily: 'AmiriQuran',
                        ),
                      ),
                      TextSpan(
                        text:
                            '  ۝${_arabicIndicDigits(ayah.numberInSurah)}',
                        style: TextStyle(
                          fontSize: 26,
                          height: 1.9,
                          fontFamily: 'AmiriQuran',
                          color: _cs.tertiary,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              if (_showTranslation) ...[
                const SizedBox(height: 4),
                Text(
                  ayah.bangla,
                  style: const TextStyle(fontSize: 17, height: 1.6),
                ),
              ],
            ],
          ),
        ),
      );
    }
    // ছাপা মুসহাফের পাতা — শেয়ার্ড MushafFrame (রিডারেও একই মান)।
    return MushafFrame(
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: children,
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
