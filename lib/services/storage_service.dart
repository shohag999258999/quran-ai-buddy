import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/highlight.dart';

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
  static const String _kAutoScrollSpeed = 'auto_scroll_speed';
  static const String _kHifzItemsPrefix = 'hifz_items_'; // + sabaq/sabqi/manzil
  static const String _kHifzDonePrefix = 'hifz_done_'; // + yyyy-MM-dd_cat
  static const String _kVoiceGender = 'voice_gender'; // 'male' | 'female'
  static const String _kVoiceName =
      'voice_name'; // বাছাই করা Gemini কণ্ঠের নাম (যেমন 'Fenrir'); null = লিঙ্গের ডিফল্ট

  static String voiceGender() => _p.getString(_kVoiceGender) ?? 'male';
  static Future<void> setVoiceGender(String value) =>
      _p.setString(_kVoiceGender, value);

  static String? voiceName() => _p.getString(_kVoiceName);
  static Future<void> setVoiceName(String? value) async {
    if (value == null) {
      await _p.remove(_kVoiceName);
    } else {
      await _p.setString(_kVoiceName, value);
    }
  }
  static const String _kUnanswered = 'voice_unanswered'; // questions as strings

  // --- City & qari --------------------------------------------------------
  static String cityEn() => _p.getString(_kCityEn) ?? 'Dhaka';
  static Future<void> setCityEn(String value) => _p.setString(_kCityEn, value);

  // --- Prayer location & calculation settings (ধাপ ১) -------------------
  // অবস্থান: 'city' (ডিফল্ট) | 'district' (৬৪ জেলা) | 'gps'
  static const String _kLocationMode = 'location_mode';
  static const String _kDistrictEn = 'district_en';
  static const String _kGpsLat = 'gps_lat';
  static const String _kGpsLon = 'gps_lon';
  static const String _kCalcMethod = 'calc_method';
  static const String _kAsrSchool = 'asr_school';
  static const String _kHijriAdjustment = 'hijri_adjustment';

  static String locationMode() => _p.getString(_kLocationMode) ?? 'city';
  static Future<void> setLocationMode(String value) =>
      _p.setString(_kLocationMode, value);

  static String districtEn() => _p.getString(_kDistrictEn) ?? 'Dhaka';
  static Future<void> setDistrictEn(String value) =>
      _p.setString(_kDistrictEn, value);

  static double gpsLat() => _p.getDouble(_kGpsLat) ?? 0;
  static double gpsLon() => _p.getDouble(_kGpsLon) ?? 0;
  static Future<void> setGpsPosition(double lat, double lon) async {
    await _p.setDouble(_kGpsLat, lat);
    await _p.setDouble(_kGpsLon, lon);
  }

  /// Aladhan হিসাব পদ্ধতির নম্বর (ডিফল্ট ১ করাচি)।
  static int calcMethodId() => _p.getInt(_kCalcMethod) ?? 1;
  static Future<void> setCalcMethodId(int value) =>
      _p.setInt(_kCalcMethod, value);

  /// আসরের নিয়ম: ১ হানাফি (ডিফল্ট), ০ শাফেয়ী।
  static int asrSchool() => _p.getInt(_kAsrSchool) ?? 1;
  static Future<void> setAsrSchool(int value) =>
      _p.setInt(_kAsrSchool, value);

  /// হাতে সময় সমন্বয়, মিনিটে (-৩০..+৩০) — মসজিদের সময়ের সাথে মেলাতে।
  static int timeAdjustment(String prayerKey) =>
      _p.getInt('time_adj_$prayerKey') ?? 0;
  static Future<void> setTimeAdjustment(String prayerKey, int minutes) =>
      _p.setInt('time_adj_$prayerKey', minutes);

  /// জামাতের সময়, "HH:MM" বা '' (বসানো হয়নি)।
  static String jamaatTime(String prayerKey) =>
      _p.getString('jamaat_$prayerKey') ?? '';
  static Future<void> setJamaatTime(String prayerKey, String hhmm) =>
      _p.setString('jamaat_$prayerKey', hhmm);

  /// অ্যালার্মের সময় সমন্বয়, মিনিটে (-৩০..+৩০; ০ = ঠিক ওয়াক্তে)।
  static int alarmOffset(String prayerKey) =>
      _p.getInt('alarm_offset_$prayerKey') ?? 0;
  static Future<void> setAlarmOffset(String prayerKey, int minutes) =>
      _p.setInt('alarm_offset_$prayerKey', minutes);

  /// হিজরি তারিখ সমন্বয়, দিনে (-১..+১)।
  static int hijriAdjustment() => _p.getInt(_kHijriAdjustment) ?? 0;
  static Future<void> setHijriAdjustment(int days) =>
      _p.setInt(_kHijriAdjustment, days);

  /// সব ওয়াক্তের হাতে সমন্বয়ের ম্যাপ (সময় দেখানো/অ্যালার্মের জন্য)।
  static Map<String, int> allTimeAdjustments() => {
        for (final k in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'])
          k: timeAdjustment(k),
      };

  static Map<String, int> allAlarmOffsets() => {
        for (final k in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'])
          k: alarmOffset(k),
      };

  static String qariId() => _p.getString(_kQariId) ?? 'ar.alafasy';
  static Future<void> setQariId(String value) => _p.setString(_kQariId, value);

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
  static Future<void> setLastRead(String key) => _p.setString(_kLastRead, key);

  // --- Khatma plan --------------------------------------------------------
  static Set<int> khatmaDoneDays() =>
      (_p.getStringList(_kKhatmaDone) ?? []).map(int.parse).toSet();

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

  // --- Makhraj progress ---------------------------------------------------
  static const String _kMakhrajListened = 'makhraj_listened'; // Arabic letters
  static const String _kMakhrajPracticed = 'makhraj_practiced';

  static Future<Set<String>> makhrajListened() async =>
      (_p.getStringList(_kMakhrajListened) ?? []).toSet();

  static Future<Set<String>> makhrajPracticed() async =>
      (_p.getStringList(_kMakhrajPracticed) ?? []).toSet();

  static Future<void> setMakhrajListened(String arabic) async {
    final set = await makhrajListened();
    set.add(arabic);
    await _p.setStringList(_kMakhrajListened, set.toList());
  }

  static Future<void> setMakhrajPracticed(String arabic) async {
    final set = await makhrajPracticed();
    set.add(arabic);
    await _p.setStringList(_kMakhrajPracticed, set.toList());
  }

  // --- রঙিন তাজউইদ (রিডার) -------------------------------------------------
  static const String _kTajwidColors = 'tajwid_colors';

  static bool tajwidColors() => _p.getBool(_kTajwidColors) ?? true;

  static Future<void> setTajwidColors(bool value) =>
      _p.setBool(_kTajwidColors, value);

  // --- কায়দার তাজউইদ পাঠ ---------------------------------------------------
  static const String _kTajwidDone = 'tajwid_done'; // lesson numbers as strings

  static Set<int> tajwidDoneLessons() =>
      (_p.getStringList(_kTajwidDone) ?? []).map(int.parse).toSet();

  static Future<void> setTajwidLessonDone(int lesson, bool done) async {
    final lessons = tajwidDoneLessons();
    if (done) {
      lessons.add(lesson);
    } else {
      lessons.remove(lesson);
    }
    await _p.setStringList(
      _kTajwidDone,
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

  // --- Adhan voice ----------------------------------------------------------
  // একটা সাধারণ কণ্ঠ (সব ওয়াক্তে) + চাইলে প্রতি ওয়াক্তে আলাদা কণ্ঠ।
  // প্রতি ওয়াক্তের মান '' মানে "সাধারণ কণ্ঠ ব্যবহার করুন"।
  static const String _kAdhanVoice = 'adhan_voice';
  static const String _kAdhanVoicePrefix = 'adhan_voice_'; // + prayerKey

  static String adhanVoiceId() => _p.getString(_kAdhanVoice) ?? 'default';
  static Future<void> setAdhanVoiceId(String value) =>
      _p.setString(_kAdhanVoice, value);

  static String adhanVoiceForPrayer(String prayerKey) =>
      _p.getString('$_kAdhanVoicePrefix$prayerKey') ?? '';
  static Future<void> setAdhanVoiceForPrayer(
    String prayerKey,
    String value,
  ) => _p.setString('$_kAdhanVoicePrefix$prayerKey', value);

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

  /// Auto-scroll speed multiplier on the reading page (0.5–2.0).
  /// 1.0 = normal speed. Remembered so it survives closing the app.
  /// Whether auto-scroll is ON is deliberately NOT saved — it always
  /// starts OFF when the reading page opens.
  static double autoScrollSpeed() => _p.getDouble(_kAutoScrollSpeed) ?? 1.0;
  static Future<void> setAutoScrollSpeed(double value) =>
      _p.setDouble(_kAutoScrollSpeed, value);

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
      // যোগের তারিখ মনে রাখা (স্পেসড রিভিশনের জন্য) — ধাপ ২ ব্যাচ ২।
      final addedKey = 'hifz_added_${category}_$key';
      if (!_p.containsKey(addedKey)) {
        await _p.setString(addedKey, _todayKey());
      }
    }
  }

  static Future<void> removeHifzItem(String category, String key) async {
    final items = hifzItems(category)..remove(key);
    await _p.setStringList('$_kHifzItemsPrefix$category', items);
    final done = hifzDoneToday(category)..remove(key);
    await _p.setStringList(_hifzDoneKey(category), done.toList());
    // রিভিশনের হিসাবও মুছে ফেলা (ধাপ ২ ব্যাচ ২)।
    await _p.remove('hifz_added_${category}_$key');
    await _p.remove('hifz_rev_$key');
  }

  // --- স্পেসড রিভিশন (ধাপ ২ ব্যাচ ২) -----------------------------------
  /// হিফজ আইটেম যোগের তারিখ (yyyy-MM-dd) — না থাকলে null (পুরনো আইটেম)।
  static String? hifzAddedDate(String category, String key) =>
      _p.getString('hifz_added_${category}_$key');

  /// এই আইটেমের রিভিশনের তারিখগুলো (yyyy-MM-dd)।
  static List<String> hifzRevisionDates(String key) =>
      _p.getStringList('hifz_rev_$key') ?? [];

  static Future<void> addHifzRevisionDate(String key, String date) async {
    final list = hifzRevisionDates(key);
    if (!list.contains(date)) {
      list.add(date);
      await _p.setStringList('hifz_rev_$key', list);
    }
  }

  static Future<void> removeHifzRevisionDate(String key, String date) async {
    final list = hifzRevisionDates(key)..remove(date);
    await _p.setStringList('hifz_rev_$key', list);
  }

  /// আজ এই আইটেমের রিভিশন টিক দেওয়া হয়েছে কি না।
  static bool hifzRevisedToday(String key) =>
      hifzRevisionDates(key).contains(_todayKey());

  // --- ভুলের ডায়েরি (ধাপ ২ ব্যাচ ২) --------------------------------------
  static const String _kErrorDiary = 'error_diary'; // JSON strings

  static List<String> errorDiaryRaw() =>
      _p.getStringList(_kErrorDiary) ?? [];
  static Future<void> setErrorDiaryRaw(List<String> value) =>
      _p.setStringList(_kErrorDiary, value);

  // --- মুহাসাবাহ (ধাপ ২ ব্যাচ ২) -------------------------------------------
  /// একদিনে (yyyy-MM-dd) করা আমলের চাবিগুলো।
  static Set<String> muhasabahDone(String dateKey) =>
      (_p.getStringList('muhasabah_$dateKey') ?? []).toSet();

  static Future<void> setMuhasabahDone(
    String dateKey,
    String itemId,
    bool done,
  ) async {
    final set = muhasabahDone(dateKey);
    if (done) {
      set.add(itemId);
    } else {
      set.remove(itemId);
    }
    await _p.setStringList('muhasabah_$dateKey', set.toList());
  }

  // --- আমার মসজিদ (ধাপ ২ ব্যাচ ২) ------------------------------------------
  /// নিজের মসজিদ (JSON: name, address, lat, lon) — না থাকলে null।
  static String? myMosqueJson() => _p.getString('my_mosque');
  static Future<void> setMyMosqueJson(String? value) async {
    if (value == null) {
      await _p.remove('my_mosque');
    } else {
      await _p.setString('my_mosque', value);
    }
  }

  // --- লাইভ ক্লাস বুকিং (ধাপ ২ ব্যাচ ২) --------------------------------------
  /// জমা দেওয়া বুকিং ফরম (JSON) — না থাকলে null।
  static String? liveClassBookingJson() => _p.getString('live_class_booking');
  static Future<void> setLiveClassBookingJson(String value) =>
      _p.setString('live_class_booking', value);

  // --- বাচ্চাদের মোড (ধাপ ২ ব্যাচ ২) ------------------------------------------
  static bool kidsMode() => _p.getBool('kids_mode') ?? false;
  static Future<void> setKidsMode(bool value) =>
      _p.setBool('kids_mode', value);

  // --- দৈনিক নোটিফিকেশন সেটিংস (ধাপ ২ ব্যাচ ২) ---------------------------
  static bool quizNotifOn() => _p.getBool('quiz_notif_on') ?? true;
  static Future<void> setQuizNotifOn(bool value) =>
      _p.setBool('quiz_notif_on', value);

  /// "HH:MM" (২৪ ঘণ্টা) — ডিফল্ট রাত ৮টা।
  static String quizNotifTime() => _p.getString('quiz_notif_time') ?? '20:00';
  static Future<void> setQuizNotifTime(String value) =>
      _p.setString('quiz_notif_time', value);

  static bool duaNotifOn() => _p.getBool('dua_notif_on') ?? true;
  static Future<void> setDuaNotifOn(bool value) =>
      _p.setBool('dua_notif_on', value);

  /// "HH:MM" (২৪ ঘণ্টা) — ডিফল্ট সকাল ৭টা।
  static String duaNotifTime() => _p.getString('dua_notif_time') ?? '07:00';
  static Future<void> setDuaNotifTime(String value) =>
      _p.setString('dua_notif_time', value);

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

  // --- Streak & weekly ayahs (progress dashboard) ----------------------
  static const String _kActiveDays = 'active_days'; // yyyy-MM-dd strings
  static const String _kWeekAyahsPrefix = 'week_ayahs_'; // + week-start key

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Mark today as a learning day. Called when the user opens a
  /// learning screen (reader, qaida, hifz, quiz) or taps the tasbih.
  static Future<void> recordActiveDay() async {
    final days = _p.getStringList(_kActiveDays) ?? [];
    final today = _todayKey();
    if (!days.contains(today)) {
      days.add(today);
      if (days.length > 370) days.removeRange(0, days.length - 370);
      await _p.setStringList(_kActiveDays, days);
    }
  }

  /// Consecutive learning days, ending today (or yesterday if the
  /// user has not learned yet today). 0 if the user never learned.
  static int currentStreak() {
    final days = (_p.getStringList(_kActiveDays) ?? []).toSet();
    var streak = 0;
    var d = DateTime.now();
    if (!days.contains(_dateKey(d))) {
      d = d.subtract(const Duration(days: 1));
    }
    while (days.contains(_dateKey(d))) {
      streak++;
      d = d.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Monday of the current week, as a yyyy-MM-dd key.
  static String _weekKey() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return _dateKey(monday);
  }

  /// Record that the user listened to / read one ayah this week.
  /// Stored per week as "surah:ayah" (unique per ayah).
  static Future<void> recordAyahHeard(int surah, int ayah) async {
    final key = '$_kWeekAyahsPrefix${_weekKey()}';
    final list = _p.getStringList(key) ?? [];
    final entry = '$surah:$ayah';
    if (!list.contains(entry)) {
      list.add(entry);
      await _p.setStringList(key, list);
    }
  }

  /// How many different ayahs the user listened to / read this week.
  static int weekAyahsCount() =>
      (_p.getStringList('$_kWeekAyahsPrefix${_weekKey()}') ?? []).length;

  // --- Ayah highlights & notes -------------------------------------------
  static const String _kHighlights = 'ayah_highlights'; // JSON strings

  /// All saved highlights (bad entries are skipped, never crash).
  static List<AyahHighlight> highlights() {
    final list = _p.getStringList(_kHighlights) ?? [];
    final out = <AyahHighlight>[];
    for (final raw in list) {
      try {
        out.add(
          AyahHighlight.fromJson(jsonDecode(raw) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip one bad entry; the rest still load.
      }
    }
    return out;
  }

  static AyahHighlight? highlightFor(int surah, int ayah) {
    for (final h in highlights()) {
      if (h.surah == surah && h.ayah == ayah) return h;
    }
    return null;
  }

  /// Save (or replace) the highlight for one ayah.
  static Future<void> setHighlight(AyahHighlight h) async {
    final list = highlights()
        .where((e) => !(e.surah == h.surah && e.ayah == h.ayah))
        .toList()
      ..add(h);
    await _p.setStringList(
      _kHighlights,
      list.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  static Future<void> removeHighlight(int surah, int ayah) async {
    final list = highlights()
        .where((e) => !(e.surah == surah && e.ayah == ayah))
        .toList();
    await _p.setStringList(
      _kHighlights,
      list.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  // --- Onboarding & learning path -----------------------------------------
  static const String _kOnboardingDone = 'onboarding_done';
  static const String _kLearnPath = 'learn_path'; // qaida | short | hifz
  static const String _kOnboardingAnswers = 'onboarding_answers';

  static bool onboardingDone() => _p.getBool(_kOnboardingDone) ?? false;
  static Future<void> setOnboardingDone(bool value) =>
      _p.setBool(_kOnboardingDone, value);

  /// The user's personal path: 'qaida' (default), 'short' or 'hifz'.
  static String learnPath() => _p.getString(_kLearnPath) ?? 'qaida';
  static Future<void> setLearnPath(String value) =>
      _p.setString(_kLearnPath, value);

  /// Raw answers, e.g. ["read:no", "goal:hifz", "age:adult"].
  static List<String> onboardingAnswers() =>
      _p.getStringList(_kOnboardingAnswers) ?? [];
  static Future<void> setOnboardingAnswers(List<String> value) =>
      _p.setStringList(_kOnboardingAnswers, value);

  // --- অ্যাপের ভাষা (বাংলা/ইংরেজি) — ধাপ ২ ব্যাচ ১ -------------------
  static const String _kAppLanguage = 'app_language'; // 'bn' | 'en'

  static String appLanguage() => _p.getString(_kAppLanguage) ?? 'bn';
  static Future<void> setAppLanguage(String value) =>
      _p.setString(_kAppLanguage, value);

  // --- হাফেজি মুসহাফ (পাতা মোড) — ধাপ ২ ব্যাচ ১ ---------------------
  static const String _kMushafLastPage = 'mushaf_last_page'; // 1..604
  static const String _kMushafBookmarks = 'mushaf_bookmarks'; // page numbers

  static int mushafLastPage() => _p.getInt(_kMushafLastPage) ?? 1;
  static Future<void> setMushafLastPage(int page) =>
      _p.setInt(_kMushafLastPage, page.clamp(1, 604));

  static List<int> mushafBookmarks() {
    final out = <int>[];
    for (final s in _p.getStringList(_kMushafBookmarks) ?? []) {
      final n = int.tryParse(s);
      if (n != null && n >= 1 && n <= 604) out.add(n);
    }
    return out;
  }

  static bool isMushafBookmarked(int page) =>
      mushafBookmarks().contains(page);

  static Future<bool> toggleMushafBookmark(int page) async {
    final list = mushafBookmarks();
    final nowOn = !list.contains(page);
    if (nowOn) {
      list.add(page);
    } else {
      list.remove(page);
    }
    list.sort();
    await _p.setStringList(
      _kMushafBookmarks,
      list.map((n) => n.toString()).toList(),
    );
    return nowOn;
  }

  // --- অফলাইন প্যাক (টেক্সট) — ধাপ ২ ব্যাচ ১ ---------------------------
  static const String _kOfflineTextPrefix = 'offline_surah_'; // + number
  static const String _kOfflineTextDone = 'offline_text_done'; // surah nums
  static const String _kOfflineTextSize = 'offline_text_size'; // bytes
  static const String _kOfflineAudioQari = 'offline_audio_qari';
  static const String _kOfflineAudioDone = 'offline_audio_done'; // bool
  static const String _kOfflineAudioSize = 'offline_audio_size'; // bytes

  /// এই সূরার ক্যাশ করা লেখা (JSON) — না থাকলে null।
  static String? offlineTextJson(int surah) =>
      _p.getString('$_kOfflineTextPrefix$surah');
  static Future<void> setOfflineTextJson(int surah, String json) =>
      _p.setString('$_kOfflineTextPrefix$surah', json);
  static Future<void> removeOfflineTextJson(int surah) =>
      _p.remove('$_kOfflineTextPrefix$surah');

  static Set<int> offlineTextDoneSurahs() =>
      (_p.getStringList(_kOfflineTextDone) ?? []).map(int.parse).toSet();
  static Future<void> setOfflineTextDoneSurah(int surah, bool done) async {
    final set = offlineTextDoneSurahs();
    if (done) {
      set.add(surah);
    } else {
      set.remove(surah);
    }
    await _p.setStringList(
      _kOfflineTextDone,
      set.map((n) => n.toString()).toList(),
    );
  }

  static int offlineTextSizeBytes() => _p.getInt(_kOfflineTextSize) ?? 0;
  static Future<void> setOfflineTextSizeBytes(int bytes) =>
      _p.setInt(_kOfflineTextSize, bytes);

  static String offlineAudioQari() =>
      _p.getString(_kOfflineAudioQari) ?? '';
  static Future<void> setOfflineAudioQari(String qariId) =>
      _p.setString(_kOfflineAudioQari, qariId);

  static bool offlineAudioDone() => _p.getBool(_kOfflineAudioDone) ?? false;
  static Future<void> setOfflineAudioDone(bool value) =>
      _p.setBool(_kOfflineAudioDone, value);

  static int offlineAudioSizeBytes() => _p.getInt(_kOfflineAudioSize) ?? 0;
  static Future<void> setOfflineAudioSizeBytes(int bytes) =>
      _p.setInt(_kOfflineAudioSize, bytes);

  // --- Voice chat ---------------------------------------------------------
  /// 'male' (default) or 'female' — which TTS voice the app speaks in.
  /// (সংজ্ঞা উপরে — কণ্ঠের নামসহ; এখানে ডুপ্লিকেট রাখা হয় না।)

  /// Questions the local knowledge base could not answer, saved for the
  /// teacher to review later. Newest first, at most 50 kept.
  static List<String> unansweredQuestions() =>
      _p.getStringList(_kUnanswered) ?? [];

  static Future<void> addUnansweredQuestion(String question) async {
    final list = unansweredQuestions();
    final q = question.trim();
    if (q.isEmpty || list.contains(q)) return;
    list.insert(0, q);
    if (list.length > 50) list.removeRange(50, list.length);
    await _p.setStringList(_kUnanswered, list);
  }

  static Future<void> clearUnansweredQuestions() async {
    await _p.remove(_kUnanswered);
  }
}
