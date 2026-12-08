import 'package:shared_preferences/shared_preferences.dart';

/// All persistent user data lives here (phone storage only, no account,
/// no server). Call [init] once in main() before using anything else.
class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get _p {
    final p = _prefs;
    if (p == null) {
      throw StateError('StorageService.init() আগে ডাকতে হবে।');
    }
    return p;
  }

  // --- Keys ---------------------------------------------------------------
  static const String _kCityEn = 'city_en';
  static const String _kQariId = 'qari_id';
  static const String _kBookmarks = 'bookmarks'; // entries "surah:ayah"
  static const String _kLastRead = 'last_read'; // "surah:ayah"
  static const String _kKhatmaDone = 'khatma_done'; // day numbers as strings
  static const String _kBestQuiz = 'quiz_best_score';
  static const String _kTasbihDate = 'tasbih_date'; // yyyy-MM-dd
  static const String _kTasbihTarget = 'tasbih_target';
  static const String _kAdhanPrefix = 'adhan_'; // + Fajr/Dhuhr/Asr/Maghrib/Isha
  static const String _kReminderPrefix = 'reminder_';
  static const String _kPalette = 'palette'; // emerald | teal | navy
  static const String _kReaderFontSize = 'reader_font_size';
  static const String _kReaderPageMode = 'reader_page_mode';
  static const String _kHifzItemsPrefix = 'hifz_items_'; // + sabaq/sabqi/manzil
  static const String _kHifzDonePrefix = 'hifz_done_'; // + yyyy-MM-dd_cat

  // --- City & qari --------------------------------------------------------
  static String cityEn() => _p.getString(_kCityEn) ?? 'Dhaka';
  static Future<void> setCityEn(String value) =>
      _p.setString(_kCityEn, value);

  static String qariId() => _p.getString(_kQariId) ?? 'ar.alafasy';
  static Future<void> setQariId(String value) =>
      _p.setString(_kQariId, value);

  // --- Bookmarks ----------------------------------------------------------
  static List<String> bookmarks() => _p.getStringList(_kBookmarks) ?? [];

  static bool isBookmarked(String key) => bookmarks().contains(key);

  /// Toggles a bookmark. Returns true if it is now bookmarked.
  static Future<bool> toggleBookmark(String key) async {
    final list = bookmarks();
    final nowBookmarked = !list.contains(key);
    if (nowBookmarked) {
      list.add(key);
    } else {
      list.remove(key);
    }
    await _p.setStringList(_kBookmarks, list);
    return nowBookmarked;
  }

  static Future<void> removeBookmark(String key) async {
    final list = bookmarks()..remove(key);
    await _p.setStringList(_kBookmarks, list);
  }

  // --- Last read ----------------------------------------------------------
  static String? lastRead() => _p.getString(_kLastRead);
  static Future<void> setLastRead(String key) =>
      _p.setString(_kLastRead, key);

  // --- Khatma plan --------------------------------------------------------
  static Set<int> khatmaDoneDays() =>
      (_p.getStringList(_kKhatmaDone) ?? [])
          .map(int.parse)
          .toSet();

  static Future<void> setKhatmaDayDone(int day, bool done) async {
    final days = khatmaDoneDays();
    if (done) {
      days.add(day);
    } else {
      days.remove(day);
    }
    await _p.setStringList(
      _kKhatmaDone,
      days.map((d) => d.toString()).toList(),
    );
  }

  // --- Qaida lessons ------------------------------------------------------
  static const String _kQaidaDone = 'qaida_done'; // lesson numbers as strings

  static Set<int> qaidaDoneLessons() =>
      (_p.getStringList(_kQaidaDone) ?? []).map(int.parse).toSet();

  static Future<void> setQaidaLessonDone(int lesson, bool done) async {
    final lessons = qaidaDoneLessons();
    if (done) {
      lessons.add(lesson);
    } else {
      lessons.remove(lesson);
    }
    await _p.setStringList(
      _kQaidaDone,
      lessons.map((l) => l.toString()).toList(),
    );
  }

  // --- Quiz best score ----------------------------------------------------
  static int bestQuizScore() => _p.getInt(_kBestQuiz) ?? 0;
  static Future<void> setBestQuizScore(int value) =>
      _p.setInt(_kBestQuiz, value);

  // --- Tasbih -------------------------------------------------------------
  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  static int tasbihTarget() => _p.getInt(_kTasbihTarget) ?? 100;
  static Future<void> setTasbihTarget(int value) =>
      _p.setInt(_kTasbihTarget, value);

  /// Today's count for dhikr [index] (0..3). Counts reset every new day.
  static int tasbihCount(int index) {
    if (_p.getString(_kTasbihDate) != _todayKey()) return 0;
    return _p.getInt('tasbih_$index') ?? 0;
  }

  static Future<void> setTasbihCount(int index, int value) async {
    await _p.setString(_kTasbihDate, _todayKey());
    await _p.setInt('tasbih_$index', value);
  }

  // --- Adhan & reminders --------------------------------------------------
  /// Adhan is OFF by default for every prayer; the user turns on
  /// only the prayers they want, as instructed.
  static bool adhanOn(String prayerKey) =>
      _p.getBool('$_kAdhanPrefix$prayerKey') ?? false;
  static Future<void> setAdhanOn(String prayerKey, bool value) =>
      _p.setBool('$_kAdhanPrefix$prayerKey', value);

  static bool reminderOn(String prayerKey) =>
      _p.getBool('$_kReminderPrefix$prayerKey') ?? false;
  static Future<void> setReminderOn(String prayerKey, bool value) =>
      _p.setBool('$_kReminderPrefix$prayerKey', value);

  // --- Colour palette -----------------------------------------------------
  static String paletteId() => _p.getString(_kPalette) ?? 'emerald';
  static Future<void> setPaletteId(String value) =>
      _p.setString(_kPalette, value);

  // --- Reader preferences -------------------------------------------------
  static double readerFontSize() => _p.getDouble(_kReaderFontSize) ?? 27.0;
  static Future<void> setReaderFontSize(double value) =>
      _p.setDouble(_kReaderFontSize, value);

  /// true = one ayah per page (swipe), false = vertical list.
  static bool readerPageMode() => _p.getBool(_kReaderPageMode) ?? false;
  static Future<void> setReaderPageMode(bool value) =>
      _p.setBool(_kReaderPageMode, value);

  // --- Hifz tracker: Sabaq / Sabqi / Manzil ------------------------------
  /// Items are stored as "surah:fromAyah:toAyah", e.g. "36:1:10".
  /// [category] is 'sabaq', 'sabqi' or 'manzil'.
  static List<String> hifzItems(String category) =>
      _p.getStringList('$_kHifzItemsPrefix$category') ?? [];

  static Future<void> addHifzItem(
    String category,
    int surah,
    int fromAyah,
    int toAyah,
  ) async {
    final items = hifzItems(category);
    final key = '$surah:$fromAyah:$toAyah';
    if (!items.contains(key)) {
      items.add(key);
      await _p.setStringList('$_kHifzItemsPrefix$category', items);
    }
  }

  static Future<void> removeHifzItem(String category, String key) async {
    final items = hifzItems(category)..remove(key);
    await _p.setStringList('$_kHifzItemsPrefix$category', items);
    final done = hifzDoneToday(category)..remove(key);
    await _p.setStringList(_hifzDoneKey(category), done.toList());
  }

  static String _hifzDoneKey(String category) =>
      '$_kHifzDonePrefix${_todayKey()}_$category';

  /// Items ticked off today, for [category].
  static Set<String> hifzDoneToday(String category) =>
      (_p.getStringList(_hifzDoneKey(category)) ?? []).toSet();

  static Future<void> setHifzItemDone(
    String category,
    String key,
    bool done,
  ) async {
    final doneSet = hifzDoneToday(category);
    if (done) {
      doneSet.add(key);
    } else {
      doneSet.remove(key);
    }
    await _p.setStringList(_hifzDoneKey(category), doneSet.toList());
  }

  /// (done, total) for today's [category].
  static (int, int) hifzProgress(String category) {
    final items = hifzItems(category);
    final done = hifzDoneToday(category);
    final doneCount = items.where(done.contains).length;
    return (doneCount, items.length);
  }

  /// (done, total) across all three categories today.
  static (int, int) hifzProgressAll() {
    var done = 0;
    var total = 0;
    for (final cat in ['sabaq', 'sabqi', 'manzil']) {
      final (d, t) = hifzProgress(cat);
      done += d;
      total += t;
    }
    return (done, total);
  }
}
