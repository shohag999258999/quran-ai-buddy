import 'package:material_ui/material_ui.dart';

import '../data/surah_list.dart';
import '../models/highlight.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'reader_screen.dart';

/// Saved ayah bookmarks ("surah:ayah") + highlights with notes.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List<String> _bookmarks = [];
  List<AyahHighlight> _highlights = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _bookmarks = StorageService.bookmarks();
    _highlights = StorageService.highlights();
  }

  Future<void> _removeBookmark(String key) async {
    await StorageService.removeBookmark(key);
    if (!mounted) return;
    setState(_refresh);
  }

  Future<void> _removeHighlight(AyahHighlight h) async {
    await StorageService.removeHighlight(h.surah, h.ayah);
    if (!mounted) return;
    setState(_refresh);
  }

  void _openAyah(int surahNo, int ayahNo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          surahNumber: surahNo,
          initialAyah: ayahNo,
        ),
      ),
    ).then((_) {
      if (mounted) setState(_refresh);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = _bookmarks.isEmpty && _highlights.isEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('বুকমার্ক ও হাইলাইট')),
      body: isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'এখনো কোনো বুকমার্ক বা হাইলাইট নেই।\n'
                  'সূরা পড়ার সময় আয়াতের পাশের বুকমার্ক বোতাম চাপুন, '
                  'আর আয়াতে লং-প্রেস করলে হাইলাইট ও নোট যোগ করতে পারবেন।',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_bookmarks.isNotEmpty) ...[
                  const SectionTitle('বুকমার্ক'),
                  for (final key in _bookmarks)
                    _BookmarkTile(
                      key: ValueKey(key),
                      bookmarkKey: key,
                      onRemove: () => _removeBookmark(key),
                      onOpen: () {
                        final parts = key.split(':');
                        final s = parts.length == 2
                            ? int.tryParse(parts[0])
                            : null;
                        final a = parts.length == 2
                            ? int.tryParse(parts[1])
                            : null;
                        if (s == null || a == null) return;
                        _openAyah(s, a);
                      },
                    ),
                ],
                if (_highlights.isNotEmpty) ...[
                  const SectionTitle('হাইলাইট ও নোট'),
                  for (final h in _highlights)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: kHighlightColors[h.color]?.withValues(
                        alpha: 0.25,
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: kHighlightColors[h.color],
                            shape: BoxShape.circle,
                          ),
                        ),
                        title: Text(
                          'সূরা ${surahBanglaName(h.surah)}'
                          ' — আয়াত ${SabaqService.toBnDigits(h.ayah)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: h.note.isEmpty
                            ? Text(
                                kHighlightColorNames[h.color] ?? '',
                                style: const TextStyle(fontSize: 17),
                              )
                            : Text(
                                h.note,
                                style: const TextStyle(fontSize: 17),
                              ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, size: 28),
                          tooltip: 'হাইলাইট মোছুন',
                          onPressed: () => _removeHighlight(h),
                        ),
                        onTap: () => _openAyah(h.surah, h.ayah),
                      ),
                    ),
                ],
                const SizedBox(height: 16),
              ],
            ),
    );
  }
}

class _BookmarkTile extends StatelessWidget {
  final String bookmarkKey;
  final VoidCallback onRemove;
  final VoidCallback onOpen;

  const _BookmarkTile({
    super.key,
    required this.bookmarkKey,
    required this.onRemove,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    final parts = bookmarkKey.split(':');
    final surahNo = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final ayahNo = parts.length == 2 ? int.tryParse(parts[1]) : null;
    if (surahNo == null || ayahNo == null) {
      // খারাপ মানের বুকমার্ক — ক্র্যাশ নয়, মুছে ফেলার সুযোগসহ দেখানো।
      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: Icon(Icons.error_outline, color: tc.muted),
          title: const Text('ভুল বুকমার্ক — খোলা যাচ্ছে না'),
          trailing: IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'মুছে ফেলুন',
            onPressed: onRemove,
          ),
        ),
      );
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          Icons.bookmark,
          color: cs.secondary,
          size: 30,
        ),
        title: Text(
          'সূরা ${surahBanglaName(surahNo)}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'আয়াত ${SabaqService.toBnDigits(ayahNo)}',
          style: const TextStyle(fontSize: 17),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, size: 28),
          tooltip: 'বুকমার্ক মোছুন',
          onPressed: onRemove,
        ),
        onTap: onOpen,
      ),
    );
  }
}
