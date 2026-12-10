// অ্যাপের ভাষা — বাংলা / ইংরেজি (পরিকল্পনা §৩(ক)-৯)।
//
// কুরআনের আরবি লেখা দুই ভাষাতেই একই থাকে; শুধু বোতাম, শিরোনাম ও
// বোঝানো বদলায়। আয়াতের অর্থ ইংরেজি মোডে Saheeh International
// (AlQuran Cloud edition `en.sahih` — ২০২৬-১২-০৯-এ
// /v1/surah/112/en.sahih ফেচ করে যাচাই: 200, অনুবাদকের নাম
// "Saheeh International") থেকে আসে; বাংলা মোডে আগের মতো
// মুহিউদ্দিন খান (`bn.bengali`)।
//
// সব ইংরেজি লেখা এখানে এক জায়গায় — যাতে অনুবাদে ভুল থাকলে
// এক জায়গাতেই ঠিক করা যায়। কোনো লেখা মেশিন-অনুবাদে বানানো
// হয়নি — সব হাতে লেখা, সহজ ও সঠিক ইংরেজি।
import '../data/surah_list.dart';
import 'storage_service.dart';

enum AppLanguage { bn, en }

/// বর্তমান ভাষা — main()-এ StorageService.init()-এর পরে init() ডাকতে
/// হয়; তারপর সব স্ক্রিন [AppText.t] দিয়ে লেখা নেয়।
class AppLanguageService {
  static AppLanguage _current = AppLanguage.bn;

  static AppLanguage get current => _current;
  static bool get isEnglish => _current == AppLanguage.en;
  static bool get isBangla => _current == AppLanguage.bn;

  static void init() {
    _current = StorageService.appLanguage() == 'en'
        ? AppLanguage.en
        : AppLanguage.bn;
  }

  static Future<void> setLanguage(AppLanguage lang) async {
    _current = lang;
    await StorageService.setAppLanguage(lang == AppLanguage.en ? 'en' : 'bn');
  }

  /// সংখ্যা — বাংলায় বাংলা অঙ্ক, ইংরেজিতে ইংরেজি অঙ্ক।
  static String digits(int n) =>
      isEnglish ? n.toString() : _toBnDigits(n.toString());

  static String digitsStr(String s) =>
      isEnglish ? s : _toBnDigits(s);

  static String _toBnDigits(String s) {
    const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    final out = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final c = s.codeUnitAt(i);
      if (c >= 0x30 && c <= 0x39) {
        out.write(bn[c - 0x30]);
      } else {
        out.write(s[i]);
      }
    }
    return out.toString();
  }

  /// সূরার নাম — ভাষা অনুযায়ী (বাংলা নাম / ইংরেজি নাম)।
  static String surahName(int number) {
    final info = kSurahs.firstWhere(
      (s) => s.number == number,
      orElse: () => kSurahs.first,
    );
    return isEnglish ? info.englishName : info.banglaName;
  }
}

/// সব UI লেখা — চাবি → (বাংলা, ইংরেজি)।
/// নতুন লেখা যোগ করলে দুই ভাষাতেই লিখতে হবে; এক ভাষা খালি
/// রাখা যাবে না (খালি থাকলে বাংলাটাই দেখাবে — ভুল ইংরেজির
/// চেয়ে বাংলা দেখানো ভালো)।
class AppText {
  static const Map<String, (String, String)> _strings = {
    // --- হোম ---
    'app_subtitle': (
      'কুরআন শেখার AI বন্ধু',
      'Quran Learning AI Buddy',
    ),
    'app_tagline': (
      'সহিহ তিলাওয়াত শিখুন, ধাপে ধাপে',
      'Learn correct recitation, step by step',
    ),
    'my_progress': ('আমার অগ্রগতি', 'My Progress'),
    'streak_days': ('টানা দিন', 'Days in a row'),
    'week_ayahs': ('এই সপ্তাহে আয়াত', 'Ayahs this week'),
    'my_level': ('আমার লেভেল', 'My Level'),
    'level': ('লেভেল', 'Level'),
    'next_level': ('পরের লেভেল', 'Next level'),
    'top_level': (
      'সর্বোচ্চ লেভেল — মাশাআল্লাহ!',
      'Highest level — MashaAllah!',
    ),
    'level_path': (
      'হরফ → শব্দ → ছোট সূরা → জুজ → পুরো কুরআন',
      'Letters → Words → Short Surahs → Juz → Whole Quran',
    ),
    'certificate_note': (
      'অভিনন্দন! কায়দা শেষ হয়েছে — সোহাগ শেখ বাংলা কুরআন '
      'একাডেমির সার্টিফিকেটের জন্য শিক্ষকের সাথে কথা বলুন। '
      '(এটি ইজাজা নয়, শুধু একাডেমির সার্টিফিকেট।)',
      'Congratulations! You finished the Qaida — please talk to the '
      'teacher about a certificate from Sohag Sheikh Bangla Quran '
      'Academy. (This is not an ijazah, only an academy certificate.)',
    ),
    'my_path': ('আমার পথ', 'My Path'),
    'open_path': ('পথের প্রথম ধাপ খুলুন', 'Open the first step of my path'),
    'change_path': ('পথ বদলান', 'Change path'),
    'qaida_learn': ('কায়দা শেখা', 'Learn Qaida'),
    'qaida_desc': (
      'আলিফ-বা থেকে কুরআন পর্যন্ত, ধাপে ধাপে',
      'From Alif-Ba to the Quran, step by step',
    ),
    'makhraj_learn': ('মাখরাজ শিখি', 'Learn Makharij'),
    'makhraj_desc': (
      '২৯টি হরফের উচ্চারণ স্থান — শুনুন, দেখুন, অনুশীলন করুন',
      'Articulation points of all 29 letters — listen, watch, practice',
    ),
    'lessons_done': ('পাঠ শেষ', 'lessons done'),
    'call_learn': ('কল করে শিখুন', 'Learn by Calling'),
    'call_desc': (
      'ফোনে কথা বলার মতো করে শিখুন',
      'Learn by talking, like a phone call',
    ),
    'hifz_title': ('হিফজ — সবক • সবকি • মঞ্জিল', 'Hifz — Sabaq • Sabqi • Manzil'),
    'hifz_empty': (
      'আজকের পড়া এখনো যোগ করা হয়নি — হিফজ খুলে সবক যোগ করুন।',
      "Today's lesson is not added yet — open Hifz and add your sabaq.",
    ),
    'hifz_today': ('আজ', 'Today'),
    'hifz_done': ('শেষ', 'done'),
    'salam_title': ('সালাম দিন', 'Say Salam'),
    'salam_send': ('পাঠান', 'Send'),
    'salam_hint': ('আসসালামু আলাইকুম', 'Assalamu Alaikum'),
    'salam_empty': (
      'আসসালামু আলাইকুম লিখে পাঠান।',
      'Please write "Assalamu Alaikum" and send it.',
    ),
    'salam_other': (
      'আসসালামু আলাইকুম বললে আমি সালামের উত্তর দেবো, ইনশাআল্লাহ।',
      'Say "Assalamu Alaikum" and I will answer your salam, inshaAllah.',
    ),
    'today_sabaq': ('আজকের সবক', "Today's Sabaq"),
    'read_sabaq': ('সবক পড়ুন', 'Read the Sabaq'),
    'daily_surahs': ('প্রতিদিনের সূরা', 'Daily Surahs'),
    'last_read': ('শেষ পড়া', 'Last read'),
    'continue_reading': (
      'শেষ পড়া থেকে শুরু করুন',
      'Continue from last read',
    ),
    'learn_section': ('শিখুন', 'Learn'),
    'menu_surah_list': ('সূরার তালিকা', 'Surah List'),
    'menu_hifz': ('হিফজ', 'Hifz'),
    'menu_quiz': ('কুইজ', 'Quiz'),
    'menu_prayer': ('নামাজ ও আযান', 'Prayer & Adhan'),
    'menu_tasbih': ('তাসবিহ', 'Tasbih'),
    'menu_khatma': ('খতম প্ল্যান', 'Khatma Plan'),
    'menu_bookmarks': ('বুকমার্ক', 'Bookmarks'),
    'menu_dua': ('দৈনিক দোয়া', 'Daily Duas'),
    'menu_hadith': ('দৈনিক হাদিস', 'Daily Hadith'),
    'menu_names': ('আল্লাহর নাম', 'Names of Allah'),
    'menu_hijri': ('হিজরি ক্যালেন্ডার', 'Hijri Calendar'),
    'menu_zakat': ('যাকাত হিসাব', 'Zakat Calculator'),
    'menu_search': ('কুরআনে খোঁজা', 'Search the Quran'),
    'menu_mushaf': ('হাফেজি মুসহাফ', 'Mushaf (15-line)'),
    'menu_offline': ('অফলাইন প্যাক', 'Offline Pack'),
    'menu_about': ('আমাদের সম্পর্কে', 'About Us'),
    'menu_settings': ('সেটিংস', 'Settings'),
    'colour_theme': ('রঙের ধরন', 'Colour Theme'),
    'academy_footer': (
      'সোহাগ শেখ বাংলা কুরআন একাডেমি',
      'Sohag Sheikh Bangla Quran Academy',
    ),
    // --- রিডার (মূল লেবেলগুলো) ---
    'ayah': ('আয়াত', 'Ayah'),
    'surah': ('সূরা', 'Surah'),
    'listen': ('শুনুন', 'Listen'),
    'stop': ('থামান', 'Stop'),
    'loading_surah': ('সূরা লোড হচ্ছে…', 'Loading surah…'),
    'auto_scroll': ('অটো স্ক্রল', 'Auto scroll'),
    'running': ('চলছে', 'Running'),
    'off': ('বন্ধ', 'Off'),
    'speed': ('গতি', 'Speed'),
    'repeat': ('রিপিট', 'Repeat'),
    'font_size': ('অক্ষর', 'Font size'),
    'tajwid_colours': ('রঙিন তাজউইদ', 'Colour Tajwid'),
    'show_all': ('সব দেখুন', 'Show all'),
    'hide': ('লুকান', 'Hide'),
    'qari_note': (
      'আসল তিলাওয়াত, AI পড়ে না',
      'Real recitation — AI never recites',
    ),
    'bismillah_translit': (
      'বিসমিল্লাহির রাহমানির রাহিম',
      'Bismillahir Rahmanir Rahim',
    ),
    'bismillah_meaning': (
      'পরম করুণাময় ও দয়ালু আল্লাহর নামে',
      'In the name of Allah, the Most Gracious, the Most Merciful',
    ),
    'makki': ('মক্কী', 'Makki'),
    'madani': ('মাদানী', 'Madani'),
    'ayahs_count': ('আয়াত', 'ayahs'),
    'audio_needs_internet': (
      'অডিও চালাতে ইন্টারনেট লাগবে — অফলাইন প্যাকের অডিও ডাউনলোড করুন।',
      'Audio needs internet — download the audio in the Offline Pack.',
    ),
    'audio_failed': (
      'অডিও চালানো যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।',
      'Audio could not be played. Check your internet and try again.',
    ),
    // --- শব্দে শব্দে অর্থ ---
    'word_meaning_title': ('শব্দে শব্দে অর্থ', 'Word-by-word meaning'),
    'tap_for_words': (
      'শব্দের অর্থ দেখতে আয়াতে ট্যাপ করুন',
      'Tap the ayah to see word-by-word meaning',
    ),
    'words_source': (
      'শব্দের অর্থ: Quran.com',
      'Word meanings: Quran.com',
    ),
    'reciting_now': ('তিলাওয়াত চলছে', 'Reciting now'),
    // --- হাফেজি মুসহাফ ---
    'page': ('পাতা', 'Page'),
    'juz': ('পারা', 'Juz'),
    'jump_to_page': ('পাতায় যান', 'Go to page'),
    'page_number': ('পাতার নম্বর', 'Page number'),
    'go': ('যান', 'Go'),
    'bookmarked_pages': ('বুকমার্ক করা পাতা', 'Bookmarked pages'),
    'no_bookmarks': (
      'এখনো কোনো পাতা বুকমার্ক করা হয়নি।',
      'No pages bookmarked yet.',
    ),
    'show_translation': ('বাংলা অর্থ দেখান', 'Show Bangla meaning'),
    'mushaf_note': (
      'মাদানি মুসহাফের পাতা — এক পাতায় ছাপা মুসহাফের এক পাতার আয়াতই আছে।',
      'Madani mushaf pages — each page holds the same ayahs as the printed mushaf page.',
    ),
    'mushaf_loading': ('পাতা লোড হচ্ছে…', 'Loading page…'),
    'mushaf_load_failed': (
      'পাতা লোড করা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।',
      'Page could not be loaded. Check the internet and try again.',
    ),
    'retry': ('আবার চেষ্টা করুন', 'Try again'),
    'cancel': ('বাতিল', 'Cancel'),
    'page_bookmarked': ('পাতা বুকমার্ক করা হয়েছে।', 'Page bookmarked.'),
    'bookmark_removed': ('বুকমার্ক মোছা হয়েছে।', 'Bookmark removed.'),
    // --- অফলাইন প্যাক ---
    'offline_text_title': (
      'পুরো কুরআনের লেখা',
      'Whole Quran text',
    ),
    'offline_text_desc': (
      'আরবি লেখা + বাংলা অর্থ — ইন্টারনেট ছাড়া পড়া যাবে',
      'Arabic text + Bangla meaning — read without internet',
    ),
    'offline_audio_title': ('জুজ আম্মার অডিও', 'Juz Amma audio'),
    'offline_audio_desc': (
      '৩৭ সূরার তিলাওয়াত — ইন্টারনেট ছাড়া শোনা যাবে',
      'Recitation of 37 surahs — listen without internet',
    ),
    'download': ('ডাউনলোড করুন', 'Download'),
    'downloading': ('ডাউনলোড হচ্ছে…', 'Downloading…'),
    'downloaded': ('ডাউনলোড করা আছে', 'Downloaded'),
    'offline_ready': (
      'অফলাইনে পড়া যাবে — আলহামদুলিল্লাহ',
      'Ready to read offline — Alhamdulillah',
    ),
    'delete': ('মুছে ফেলুন', 'Delete'),
    'delete_confirm': ('মুছে ফেলবেন?', 'Delete it?'),
    'size': ('আকার', 'Size'),
    'qari_label': ('কারি', 'Qari'),
    'full_audio_note': (
      'পুরো কুরআনের অডিও প্যাক (৬,২৩৬ আয়াত, প্রায় ১.৫–২ GB) পরের ধাপে আসবে।',
      'The full-Quran audio pack (6,236 ayahs, about 1.5–2 GB) will come in a later step.',
    ),
    'download_failed': (
      'কিছু ডাউনলোড হয়নি — ইন্টারনেট দেখে আবার চেষ্টা করুন।',
      'Some items failed to download — check your internet and try again.',
    ),
    'delete_text_confirm': (
      'পুরো কুরআনের লেখার প্যাক মুছে ফেলবেন? এরপর পড়তে ইন্টারনেট লাগবে।',
      'Delete the whole-Quran text pack? Reading will need internet again.',
    ),
    'delete_audio_confirm': (
      'জুজ আম্মার অডিও মুছে ফেলবেন? এরপর শুনতে ইন্টারনেট লাগবে।',
      'Delete the Juz Amma audio? Listening will need internet again.',
    ),
    'download_may_take_time': (
      'ডাউনলোডে কয়েক মিনিট লাগতে পারে — স্ক্রিন খোলা রাখুন।',
      'The download may take a few minutes — please keep this screen open.',
    ),
    // --- লেভেলের নাম ---
    'level_0': ('হরফ', 'Letters'),
    'level_1': ('শব্দ', 'Words'),
    'level_2': ('ছোট সূরা', 'Short Surahs'),
    'level_3': ('জুজ', 'Juz'),
    'level_4': ('পুরো কুরআন', 'Whole Quran'),
    // --- শেখার পথের নাম ও বিবরণ ---
    'path_qaida_name': ('কায়দা', 'Qaida'),
    'path_qaida_desc': (
      'আলিফ-বা থেকে শুরু করে ধাপে ধাপে কুরআন পড়া শিখুন।',
      'Learn to read the Quran step by step, starting from Alif-Ba.',
    ),
    'path_short_name': ('ছোট সূরা', 'Short Surahs'),
    'path_short_desc': (
      'জুজ আম্মার ছোট সূরা দিয়ে পড়া শুরু করুন — সাথে বাংলা অর্থ।',
      'Start reading with the short surahs of Juz Amma — with meaning.',
    ),
    'path_hifz_name': ('হিফজ', 'Hifz'),
    'path_hifz_desc': (
      'মুখস্থ করা শুরু করুন — সবক, সবকি ও মঞ্জিল দিয়ে।',
      'Start memorising — with Sabaq, Sabqi and Manzil.',
    ),
  };

  static String t(String key) {
    final pair = _strings[key];
    if (pair == null) return key;
    return AppLanguageService.isEnglish ? pair.$2 : pair.$1;
  }

  /// লেভেলের নাম (0..4) — ভাষা অনুযায়ী।
  static String levelName(int index) => t('level_$index');

  /// শেখার পথের নাম (qaida | short | hifz) — ভাষা অনুযায়ী।
  static String pathName(String path) {
    return switch (path) {
      'short' => t('path_short_name'),
      'hifz' => t('path_hifz_name'),
      _ => t('path_qaida_name'),
    };
  }

  static String pathDesc(String path) {
    return switch (path) {
      'short' => t('path_short_desc'),
      'hifz' => t('path_hifz_desc'),
      _ => t('path_qaida_desc'),
    };
  }
}
