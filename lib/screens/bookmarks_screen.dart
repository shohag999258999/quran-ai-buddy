import 'package:material_ui/material_ui.dart';

import '../data/surah_list.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'reader_screen.dart';

/// Saved ayah bookmarks ("surah:ayah").
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List<String> _bookmarks = [];

  @override
  void initState() {
    super.initState();
    _bookmarks = StorageService.bookmarks();
  }

  Future<void> _remove(String key) async {
    await StorageService.removeBookmark(key);
    setState(() => _bookmarks = StorageService.bookmarks());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('বুকমার্ক')),
      body: _bookmarks.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'এখনো কোনো বুকমার্ক নেই।\nসূরা পড়ার সময় আয়াতের পাশের বুকমার্ক বোতাম চাপুন।',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _bookmarks.length,
              itemBuilder: (context, index) {
                final key = _bookmarks[index];
                final parts = key.split(':');
                final surahNo = int.parse(parts[0]);
                final ayahNo = int.parse(parts[1]);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(
                      Icons.bookmark,
                      color: AppColors.gold,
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
                      onPressed: () => _remove(key),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReaderScreen(
                            surahNumber: surahNo,
                            initialAyah: ayahNo,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
