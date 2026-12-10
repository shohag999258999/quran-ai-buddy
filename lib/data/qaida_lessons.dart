// নূরানী কায়দার পাঠ — আলিফ-বা থেকে পুরো কুরআন পর্যন্ত ধাপে ধাপে।
// সব আরবি হরফ ও উদাহরণ মানসম্মত নূরানী কায়দার ক্রম অনুযায়ী।
// হরফের ক্রম: ا ب ت ث ج ح خ د ذ ر ز س ش ص ض ط ظ ع غ ف ق ك ل م ن هـ و ي

import 'package:material_ui/material_ui.dart';

// কায়দার একটা আইটেম: একটা আরবি হরফ/শব্দ, তার বাংলা নাম ও সহজ ব্যাখ্যা।
class QaidaItem {
  final String arabic;
  final String label;
  final String hint;

  /// স্পিকার বোতামে যা বলা হবে — না দিলে [label] বলা হয়। [label]
  /// নিজেই কুরআনের বাক্য হলে (যেমন 'বিসমিল্লাহ') এখানে নিরাপদ
  /// বাংলা কথা দিতে হয় — AI কণ্ঠ কখনো কুরআন পড়ে না।
  final String? speakText;

  const QaidaItem({
    required this.arabic,
    required this.label,
    this.hint = '',
    this.speakText,
  });
}

// কায়দার একটা পাঠ।
class QaidaLesson {
  final int number;
  final String title;
  final String subtitle;
  final String intro;
  final List<QaidaItem> items;
  final String tip;

  /// শুধু ৮ নম্বর পাঠে থাকে: অনুশীলনের সূরাগুলো (নম্বর ও বাংলা নাম)।
  final List<QaidaPracticeSurah> practiceSurahs;

  const QaidaLesson({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.intro,
    required this.items,
    this.tip = '',
    this.practiceSurahs = const [],
  });
}

// অনুশীলনের সূরা — পড়ার পাতায় (ReaderScreen) খুলে পড়া যায়।
class QaidaPracticeSurah {
  final int number;
  final String banglaName;

  const QaidaPracticeSurah({required this.number, required this.banglaName});
}

const List<QaidaLesson> kQaidaLessons = [
  QaidaLesson(
    number: 1,
    title: 'হরফ শেখা',
    subtitle: 'আরবির ২৯টি হরফ',
    intro:
        'আরবি হরফ মোট ২৯টি। প্রতিটা হরফে ট্যাপ করলে নামটা শুনতে পারবেন। '
        'নামগুলো মনে রাখুন, তারপর পরের পাঠে যান।',
    items: [
      QaidaItem(arabic: 'ا', label: 'আলিফ', hint: 'মুখ খুলে "আ" বলুন'),
      QaidaItem(arabic: 'ب', label: 'বা', hint: 'ঠোঁট বন্ধ করে "ব"'),
      QaidaItem(arabic: 'ت', label: 'তা', hint: 'জিভের আগা উপরের দাঁতে'),
      QaidaItem(arabic: 'ث', label: 'ছা', hint: 'জিভের আগা দুই দাঁতের মাঝে'),
      QaidaItem(arabic: 'ج', label: 'জীম', hint: 'জিভের মাঝখান উপরে তুলে'),
      QaidaItem(arabic: 'ح', label: 'হা', hint: 'গলার মাঝখান থেকে'),
      QaidaItem(arabic: 'خ', label: 'খা', hint: 'গলার উপর থেকে'),
      QaidaItem(arabic: 'د', label: 'দাল', hint: 'জিভের আগা উপরের দাঁতে'),
      QaidaItem(arabic: 'ذ', label: 'যাল', hint: 'জিভের আগা দুই দাঁতের মাঝে'),
      QaidaItem(arabic: 'ر', label: 'রা', hint: 'জিভের আগা তালুতে'),
      QaidaItem(arabic: 'ز', label: 'যা', hint: 'জিভের আগা নিচের দাঁতে'),
      QaidaItem(arabic: 'س', label: 'সীন', hint: 'জিভের আগা নিচের দাঁতে'),
      QaidaItem(arabic: 'ش', label: 'শীন', hint: 'জিভের মাঝখান উপরে তুলে'),
      QaidaItem(arabic: 'ص', label: 'সোয়াদ', hint: 'মোটা করে "স"'),
      QaidaItem(arabic: 'ض', label: 'দ্বোয়াদ', hint: 'জিভের পাশ দাঁতে লাগিয়ে'),
      QaidaItem(arabic: 'ط', label: 'তোয়া', hint: 'মোটা করে "ত"'),
      QaidaItem(arabic: 'ظ', label: 'যোয়া', hint: 'মোটা করে "য"'),
      QaidaItem(arabic: 'ع', label: 'আইন', hint: 'গলার মাঝখান থেকে'),
      QaidaItem(arabic: 'غ', label: 'গইন', hint: 'গলার উপর থেকে'),
      QaidaItem(arabic: 'ف', label: 'ফা', hint: 'উপরের দাঁত নিচের ঠোঁটে'),
      QaidaItem(arabic: 'ق', label: 'ক্বফ', hint: 'জিভের গোড়া তালুতে'),
      QaidaItem(arabic: 'ك', label: 'কাফ', hint: 'জিভের গোড়া তালুর কাছে'),
      QaidaItem(arabic: 'ل', label: 'লাম', hint: 'জিভের আগা তালুতে'),
      QaidaItem(arabic: 'م', label: 'মীম', hint: 'দুই ঠোঁট বন্ধ করে'),
      QaidaItem(arabic: 'ن', label: 'নূন', hint: 'জিভের আগা তালুতে'),
      QaidaItem(arabic: 'ه', label: 'হা', hint: 'গলার নিচ থেকে হালকা করে'),
      QaidaItem(arabic: 'ء', label: 'হামযা', hint: 'গলার নিচ থেকে শক্ত করে "আ"'),
      QaidaItem(arabic: 'و', label: 'ওয়াও', hint: 'ঠোঁট গোল করে "ও"'),
      QaidaItem(arabic: 'ي', label: 'ইয়া', hint: 'জিভের মাঝখান উপরে তুলে'),
    ],
    tip: 'মনে রাখবেন: ح আর ه দুটোই "হা", কিন্তু ح গলার মাঝখান থেকে আর ه গলার নিচ থেকে।',
  ),
  QaidaLesson(
    number: 2,
    title: 'হরকত',
    subtitle: 'যবর, পেশ, যের',
    intro:
        'হরফের উপরে-নিচে ছোট চিহ্নকে হরকত বলে। হরকত থাকলে হরফের '
        'আওয়াজ বদলে যায়। তিনটা হরকত: যবর, পেশ, যের।',
    items: [
      QaidaItem(arabic: 'بَ', label: 'বা — যবর', hint: 'উপরে দাগ: "আ" আওয়াজ, যেমন বা'),
      QaidaItem(arabic: 'تَ', label: 'তা — যবর', hint: 'উপরে দাগ: "আ" আওয়াজ, যেমন তা'),
      QaidaItem(arabic: 'كَ', label: 'কা — যবর', hint: 'উপরে দাগ: "আ" আওয়াজ, যেমন কা'),
      QaidaItem(arabic: 'بُ', label: 'বু — পেশ', hint: 'উপরে পেশ: "উ" আওয়াজ, যেমন বু'),
      QaidaItem(arabic: 'تُ', label: 'তু — পেশ', hint: 'উপরে পেশ: "উ" আওয়াজ, যেমন তু'),
      QaidaItem(arabic: 'كُ', label: 'কু — পেশ', hint: 'উপরে পেশ: "উ" আওয়াজ, যেমন কু'),
      QaidaItem(arabic: 'بِ', label: 'বি — যের', hint: 'নিচে দাগ: "ই" আওয়াজ, যেমন বি'),
      QaidaItem(arabic: 'تِ', label: 'তি — যের', hint: 'নিচে দাগ: "ই" আওয়াজ, যেমন তি'),
      QaidaItem(arabic: 'كِ', label: 'কি — যের', hint: 'নিচে দাগ: "ই" আওয়াজ, যেমন কি'),
    ],
    tip: 'মনে রাখবেন: যবর = আ, পেশ = উ, যের = ই।',
  ),
  QaidaLesson(
    number: 3,
    title: 'তানবিন',
    subtitle: 'দুই যবর, দুই পেশ, দুই যের',
    intro:
        'একটা হরফে দুইটা হরকত থাকলে তাকে তানবিন বলে। তানবিন থাকলে '
        'শেষে "ন" আওয়াজ আসে।',
    items: [
      QaidaItem(arabic: 'بً', label: 'বান — দুই যবর', hint: 'শেষে "ন": বান'),
      QaidaItem(arabic: 'تً', label: 'তান — দুই যবর', hint: 'শেষে "ন": তান'),
      QaidaItem(arabic: 'كً', label: 'কান — দুই যবর', hint: 'শেষে "ন": কান'),
      QaidaItem(arabic: 'بٌ', label: 'বুন — দুই পেশ', hint: 'শেষে "ন": বুন'),
      QaidaItem(arabic: 'تٌ', label: 'তুন — দুই পেশ', hint: 'শেষে "ন": তুন'),
      QaidaItem(arabic: 'كٌ', label: 'কুন — দুই পেশ', hint: 'শেষে "ন": কুন'),
      QaidaItem(arabic: 'بٍ', label: 'বিন — দুই যের', hint: 'শেষে "ন": বিন'),
      QaidaItem(arabic: 'تٍ', label: 'তিন — দুই যের', hint: 'শেষে "ন": তিন'),
      QaidaItem(arabic: 'كٍ', label: 'কিন — দুই যের', hint: 'শেষে "ন": কিন'),
    ],
    tip: 'মনে রাখবেন: তানবিন মানেই শেষে "ন" আওয়াজ — বান, বুন, বিন।',
  ),
  QaidaLesson(
    number: 4,
    title: 'সুকুন (জযম)',
    subtitle: 'থেমে পড়া',
    intro:
        'হরফের উপরে ছোট গোল চিহ্নকে সুকুন বা জযম বলে। জযম থাকলে '
        'হরফটা থেমে যায় — আগের হরফের সাথে মিলিয়ে একবারে পড়তে হয়।',
    items: [
      QaidaItem(arabic: 'أَبْ', label: 'আব্', hint: 'বা থেমে গেল: আব্'),
      QaidaItem(arabic: 'أَتْ', label: 'আত্', hint: 'তা থেমে গেল: আত্'),
      QaidaItem(arabic: 'أَنْ', label: 'আন্', hint: 'নূন থেমে গেল: আন্'),
      QaidaItem(arabic: 'أَمْ', label: 'আম্', hint: 'মীম থেমে গেল: আম্'),
      QaidaItem(arabic: 'أَكْ', label: 'আক্', hint: 'কাফ থেমে গেল: আক্'),
      QaidaItem(arabic: 'أَسْ', label: 'আস্', hint: 'সীন থেমে গেল: আস্'),
      QaidaItem(arabic: 'مِنْ', label: 'মিন', hint: 'মিন — "থেকে"'),
      QaidaItem(arabic: 'عَنْ', label: 'আন', hint: 'আন — "হতে, থেকে"'),
      QaidaItem(arabic: 'لَمْ', label: 'লাম', hint: 'লাম — "না" (অতীতে)'),
    ],
    tip: 'মনে রাখবেন: জযম মানে থামা — হরফটাকে আগের হরফের সাথে জড়িয়ে পড়ুন।',
  ),
  QaidaLesson(
    number: 5,
    title: 'শাদ্দাহ (তাশদিদ)',
    subtitle: 'দুইবার পড়া',
    intro:
        'হরফের উপরে "w" আকৃতির চিহ্নকে শাদ্দাহ বা তাশদিদ বলে। '
        'তাশদিদ থাকলে হরফটা দুইবার পড়তে হয় — একবার সুকুন দিয়ে, '
        'একবার হরকত দিয়ে।',
    items: [
      QaidaItem(arabic: 'بَّ', label: 'ব্বা', hint: 'বা দুইবার: ব্ + বা'),
      QaidaItem(arabic: 'تَّ', label: 'ত্তা', hint: 'তা দুইবার: ত্ + তা'),
      QaidaItem(arabic: 'مَّ', label: 'ম্মা', hint: 'মীম দুইবার: ম্ + মা'),
      QaidaItem(arabic: 'رَبّ', label: 'রব্ব', hint: 'বা দুইবার: রব্ব'),
      QaidaItem(arabic: 'أَبّ', label: 'আব্ব', hint: 'বা দুইবার: আব্ব'),
      QaidaItem(arabic: 'مُحَمَّد', label: 'মুহাম্মাদ', hint: 'মীম দুইবার: মুহাম্মাদ'),
      QaidaItem(arabic: 'سُكَّر', label: 'সুক্কার', hint: 'কাফ দুইবার: সুক্কার (চিনি)'),
      QaidaItem(arabic: 'عَلَّمَ', label: 'আল্লামা', hint: 'লাম দুইবার: আল্লামা (শেখালেন)'),
      QaidaItem(arabic: 'إِنَّ', label: 'ইন্না', hint: 'নূন দুইবার: ইন্না (নিশ্চয়ই)'),
    ],
    tip: 'মনে রাখবেন: তাশদিদ মানে হরফটা জোর দিয়ে দুইবার — প্রথমটা থেমে, পরেরটা আওয়াজে।',
  ),
  QaidaLesson(
    number: 6,
    title: 'মাদ্দ',
    subtitle: 'লম্বা করে টানা',
    intro:
        'মাদ্দ মানে টেনে পড়া। যবরের পরে আলিফ, পেশের পরে ওয়াও, '
        'আর যেরের পরে ইয়া থাকলে এক আলিফ পরিমাণ (দুই হারকাত) টেনে পড়তে হয়।',
    items: [
      QaidaItem(arabic: 'بَا', label: 'বা— (আলিফ মাদ্দ)', hint: 'যবর + আলিফ: লম্বা করে বা'),
      QaidaItem(arabic: 'تَا', label: 'তা— (আলিফ মাদ্দ)', hint: 'যবর + আলিফ: লম্বা করে তা'),
      QaidaItem(arabic: 'كَا', label: 'কা— (আলিফ মাদ্দ)', hint: 'যবর + আলিফ: লম্বা করে কা'),
      QaidaItem(arabic: 'بُو', label: 'বূ— (ওয়াও মাদ্দ)', hint: 'পেশ + ওয়াও: লম্বা করে বূ'),
      QaidaItem(arabic: 'تُو', label: 'তূ— (ওয়াও মাদ্দ)', hint: 'পেশ + ওয়াও: লম্বা করে তূ'),
      QaidaItem(arabic: 'كُو', label: 'কূ— (ওয়াও মাদ্দ)', hint: 'পেশ + ওয়াও: লম্বা করে কূ'),
      QaidaItem(arabic: 'بِي', label: 'বী— (ইয়া মাদ্দ)', hint: 'যের + ইয়া: লম্বা করে বী'),
      QaidaItem(arabic: 'تِي', label: 'তী— (ইয়া মাদ্দ)', hint: 'যের + ইয়া: লম্বা করে তী'),
      QaidaItem(arabic: 'كِي', label: 'কী— (ইয়া মাদ্দ)', hint: 'যের + ইয়া: লম্বা করে কী'),
    ],
    tip: 'মনে রাখবেন: বা-বূ-বী — মাদ্দ ছাড়া ছোট, মাদ্দ থাকলে লম্বা করে টানুন।',
  ),
  QaidaLesson(
    number: 7,
    title: 'হরফ জোড়া দেওয়া',
    subtitle: 'ছোট ছোট শব্দ পড়া',
    intro:
        'এবার হরফগুলো জোড়া দিয়ে শব্দ বানিয়ে পড়ুন। ডান দিক থেকে '
        'বাম দিকে পড়তে হয়। ধীরে ধীরে প্রতিটা শব্দ পড়ুন।',
    items: [
      QaidaItem(arabic: 'كَتَبَ', label: 'কাতাবা', hint: 'অর্থ: সে লিখল'),
      QaidaItem(arabic: 'قَلَم', label: 'কলম', hint: 'অর্থ: কলম'),
      QaidaItem(arabic: 'كِتَاب', label: 'কিতাব', hint: 'অর্থ: বই'),
      QaidaItem(arabic: 'بَيْت', label: 'বাইত', hint: 'অর্থ: বাড়ি, ঘর'),
      QaidaItem(arabic: 'مَسْجِد', label: 'মাসজিদ', hint: 'অর্থ: মসজিদ'),
      QaidaItem(arabic: 'سَلَام', label: 'সালাম', hint: 'অর্থ: শান্তি'),
      QaidaItem(arabic: 'نُور', label: 'নূর', hint: 'অর্থ: আলো'),
      QaidaItem(arabic: 'حَمْد', label: 'হামদ', hint: 'অর্থ: প্রশংসা'),
      QaidaItem(arabic: 'رَحْمَة', label: 'রহমত', hint: 'অর্থ: দয়া'),
    ],
    tip: 'মনে রাখবেন: আরবি ডান দিক থেকে পড়তে হয় — প্রথম হরফ ডানদিকে।',
  ),
  QaidaLesson(
    number: 8,
    title: 'প্রথম তিলাওয়াত',
    subtitle: 'সূরা পড়া শুরু',
    intro:
        'মাশাআল্লাহ! এবার আপনি আসল সূরা পড়তে পারবেন। নিচের সূরাগুলো '
        'ট্যাপ করলে পড়ার পাতা খুলবে — আরবি আয়াত, বাংলা অর্থ আর আসল '
        'কারির তিলাওয়াত শুনতে পারবেন। ছোট সূরা দিয়ে শুরু করুন।',
    items: [
      QaidaItem(
        arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        label: 'বিসমিল্লাহ',
        hint: 'প্রতিটা কাজ শুরুতে পড়ুন',
        speakText: 'বিসমিল্লাহ শেখা',
      ),
    ],
    tip: 'প্রতিদিন একটু একটু করে পড়ুন — আজ একটা সূরা, কাল আরেকটা। '
        'তিলাওয়াত শুনে শুনে নিজে পড়ার চেষ্টা করুন।',
    practiceSurahs: [
      QaidaPracticeSurah(number: 1, banglaName: 'আল-ফাতিহা'),
      QaidaPracticeSurah(number: 112, banglaName: 'আল-ইখলাস'),
      QaidaPracticeSurah(number: 113, banglaName: 'আল-ফালাক'),
      QaidaPracticeSurah(number: 114, banglaName: 'আন-নাস'),
      QaidaPracticeSurah(number: 108, banglaName: 'আল-কাউসার'),
      QaidaPracticeSurah(number: 109, banglaName: 'আল-কাফিরুন'),
      QaidaPracticeSurah(number: 110, banglaName: 'আন-নাসর'),
      QaidaPracticeSurah(number: 111, banglaName: 'আল-লাহাব'),
    ],
  ),
];

// ---------------------------------------------------------------------------
// তাজউইদ শিখুন — "তাইসিরুল কুরআন কায়দা" / তায়সীরুত তাজউইদ বইয়ের ধারায়।
//
// ক্রম: তাজউইদের পরিচয় → লাহন (ভুল) → ইসতিয়াযা ও বাসমালা → ওয়াকফের
// চিহ্ন → মাখরাজ → সিফাত → নূন সাকিনা ও তানবিনের
// নিয়ম → মীম সাকিনার নিয়ম → মদ → সিজদায়ে তিলাওয়াত (শেষে)।
//
// উৎস: মানসম্মত হাফস ('আন আসিম) তাজউইদ — তুহফাতুল আতফাল ও প্রচলিত
// তাজউইদ গ্রন্থের নিয়ম; 2026-12-08-এ Bayyinat ও goIqrah-এর তাজউইদ
// গাইডের সাথে মিলিয়ে যাচাই করা হয়েছে। "তাইসিরুল কুরআন কায়দা" বইয়ের
// হুবহু PDF ফ্রিতে পাওয়া যায়নি — তাই নিয়মগুলো বইয়ের ধারায় স্ট্যান্ডার্ড
// উৎস থেকে সাজানো হয়েছে; শিক্ষক (ব্যবহারকারী) যাচাই করবেন।
// যে নিয়মে নিশ্চিত নয়, সেখানে needsTeacherReview = true দেওয়া আছে।
//
// রঙ: রিডারের রঙিন তাজউইদের (kTajwidLegend) সাথে একই রঙ —
// গুন্নাহ সবুজ, মদ নীল, ক্বলক্বলা কমলা, ইখফা বেগুনি, ইক্বলাব ফিরোজা,
// ইদগাম লাল, নীরব হরফ ধূসর। যে নিয়মের বিশেষ রঙ নেই (যেমন ইজহার),
// সেখানে গাঢ় সবুজ রঙ ও colorLabel 'রঙ নেই — স্পষ্ট পড়া' লেখা থাকে।
// ---------------------------------------------------------------------------

// রঙিন তাজউইদের রঙ — রিডারের কিংবদন্তির সাথে একই মান।
const Color kTajwidGreen = Color(0xFF2E7D32); // গুন্নাহ
const Color kTajwidBlue = Color(0xFF1565C0); // মদ
const Color kTajwidOrange = Color(0xFFEF6C00); // ক্বলক্বলা
const Color kTajwidPurple = Color(0xFF7B1FA2); // ইখফা
const Color kTajwidTeal = Color(0xFF00897B); // ইক্বলাব
const Color kTajwidRed = Color(0xFFC62828); // ইদগাম
const Color kTajwidGrey = Color(0xFF757575); // নীরব হরফ
const Color kTajwidNeutral = Color(0xFF0B5D3B); // বিশেষ রঙ নেই — মূল নিয়ম

// তাজউইদের একটা নিয়ম।
class TajwidRule {
  /// বাংলা শিরোনাম, যেমন 'ইজহার — স্পষ্ট করে পড়া'।
  final String title;

  /// আরবি নাম, যেমন 'إِظْهَار'।
  final String arabicName;

  /// সহজ বাংলা ব্যাখ্যা।
  final String explanation;

  /// আরবি উদাহরণ (সঠিক হরকতসহ)।
  final String example;

  /// উদাহরণটা বাংলায় কীভাবে পড়তে হয়।
  final String exampleReading;

  /// রঙিন তাজউইদের রঙ (উদাহরণ ও রঙের চিপে ব্যবহার হয়)।
  final Color color;

  /// রঙের বাংলা পরিচয়, যেমন 'সবুজ — গুন্নাহ'।
  final String colorLabel;

  /// true হলে স্ক্রিনে 'শিক্ষক যাচাই করবেন' ট্যাগ দেখাবে।
  final bool needsTeacherReview;

  const TajwidRule({
    required this.title,
    this.arabicName = '',
    required this.explanation,
    required this.example,
    required this.exampleReading,
    this.color = kTajwidNeutral,
    this.colorLabel = 'রঙ নেই — মূল নিয়ম',
    this.needsTeacherReview = false,
  });
}

// তাজউইদের একটা পাঠ (বইয়ের একটা অধ্যায়)।
class TajwidLesson {
  final int number;
  final String title;
  final String subtitle;
  final String intro;
  final List<TajwidRule> rules;
  final String tip;

  const TajwidLesson({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.intro,
    required this.rules,
    this.tip = '',
  });
}

const List<TajwidLesson> kTajwidLessons = [
  TajwidLesson(
    number: 1,
    title: 'তাজউইদ কী?',
    subtitle: 'তাজউইদের পরিচয়',
    intro:
        'তাজউইদ মানে সুন্দর করে পড়া। কুরআন যেভাবে নাজিল হয়েছে, '
        'ঠিক সেভাবে — প্রতিটি হরফ তার সঠিক জায়গা ও গুণ দিয়ে — পড়ার '
        'নিয়মকেই তাজউইদ বলে।',
    rules: [
      TajwidRule(
        title: 'তাজউইদ কী?',
        arabicName: 'تَجْوِيد',
        explanation:
            'তাজউইদ মানে সুন্দর করে পড়া — প্রতিটি হরফ তার সঠিক জায়গা '
            '(মাখরাজ) ও গুণ (সিফাত) দিয়ে পড়া।',
        example: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        exampleReading:
            'বিসমিল্লাহির রহমানির রহিম — প্রতিটা হরফ তার জায়গা থেকে পড়ুন',
      ),
      TajwidRule(
        title: 'ভুল পড়লে অর্থ বদলে যায়',
        explanation:
            'হরফ বদলে গেলে কথার অর্থই বদলে যায়। তাই তাজউইদ শেখা শুধু '
            'সৌন্দর্য নয় — সঠিক পড়ার জন্য জরুরি।',
        example: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
        exampleReading:
            'কুল হুওয়াল্লাহু আহাদ — ক্বফকে কাফ পড়লে "বলুন" হয়ে যায় "খান"',
      ),
      TajwidRule(
        title: 'তাজউইদের চার স্তম্ভ',
        explanation:
            'তাজউইদ মূলত চারটি বিষয়ের উপর দাঁড়িয়ে: ১) মাখরাজ — হরফ '
            'কোথা থেকে বের হয়, ২) সিফাত — হরফের গুণ, ৩) গুন্নাহ — '
            'নাকের আওয়াজ, ৪) মদ — টেনে পড়া।',
        example: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
        exampleReading:
            'আলহামদু লিল্লাহি রব্বিল আলামিন — এই আয়াতে চারটি নিয়মই আছে',
      ),
    ],
    tip: 'মনে রাখবেন: তাজউইদ শেখা একদিনের কাজ নয় — প্রতিদিন একটু '
        'একটু করে শিখুন, আর কারির তিলাওয়াত শুনে শুনে মিলিয়ে পড়ুন।',
  ),
  TajwidLesson(
    number: 2,
    title: 'লাহন (ভুল পড়া)',
    subtitle: 'কোন ভুল কেমন',
    intro:
        'তাজউইদে ভুল পড়াকে লাহন বলে। লাহন দুই রকম — বড় ভুল আর ছোট '
        'ভুল। বড় ভুলে অর্থ বদলে যায়, ছোট ভুলে তিলাওয়াতের সৌন্দর্য কমে।',
    rules: [
      TajwidRule(
        title: 'লাহনে জলি — বড় ভুল',
        arabicName: 'لَحْن جَلِي',
        explanation:
            'হরফ বদলে যাওয়া বা হরকত বদলে যাওয়া — এতে অর্থ বদলে যায়, '
            'পড়া শুদ্ধ হয় না। যেমন ক্বফের জায়গায় কাফ পড়া।',
        example: 'قُلْ',
        exampleReading: 'কুল (বলুন) — কাফ পড়লে হয়ে যায় কুল (খান), অর্থ বদলে গেল',
      ),
      TajwidRule(
        title: 'লাহনে খফি — ছোট ভুল',
        arabicName: 'لَحْن خَفِي',
        explanation:
            'গুন্নাহ বা মদ কম-বেশি করা — অর্থ বদলায় না, তবে তিলাওয়াতের '
            'সৌন্দর্য কমে যায়।',
        example: 'إِنَّ اللَّهَ مَعَ الصَّابِرِينَ',
        exampleReading:
            'ইন্নাল্লাহা মাআস সাবিরিন — গুন্নাহ ছোট করলে অর্থ বদলায় না, '
            'কিন্তু তিলাওয়াত অসম্পূর্ণ থাকে',
      ),
      TajwidRule(
        title: 'ভুল হলে কী করবেন',
        explanation:
            'ভুল হলে লজ্জা পাবেন না — থেমে আবার পড়ুন। শিক্ষককে জিজ্ঞেস '
            'করুন। ভুল ধরা পড়া মানেই আপনি শিখছেন।',
        example: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
        exampleReading:
            'আউযু বিল্লাহি মিনাশ শাইতানির রজিম — ভুল হলে থেমে আবার শুরু করুন',
      ),
    ],
    tip: 'ভুল ধরা পড়লে মন খারাপ করবেন না — ভুল শুধরেই পড়া শুদ্ধ হয়।',
  ),
  TajwidLesson(
    number: 3,
    title: 'ইসতিয়াযা ও বাসমালা',
    subtitle: 'পড়া শুরুর দুআ',
    intro:
        'কুরআন পড়া শুরুর আগে দুটো কথা পড়তে হয় — ইসতিয়াযা (আল্লাহর '
        'আশ্রয় চাওয়া) আর বাসমালা (আল্লাহর নামে শুরু করা)।',
    rules: [
      TajwidRule(
        title: 'ইসতিয়াযা',
        arabicName: 'اِسْتِعَاذَة',
        explanation:
            'পড়া শুরুর আগে পড়তে হয়। অর্থ: আমি বিতাড়িত শয়তান থেকে '
            'আল্লাহর আশ্রয় চাই। (সূরা নাহল ১৬:৯৮)',
        example: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
        exampleReading: 'আউযু বিল্লাহি মিনাশ শাইতানির রজিম',
      ),
      TajwidRule(
        title: 'বাসমালা',
        arabicName: 'بَسْمَلَة',
        explanation:
            'প্রতিটি সূরার শুরুতে পড়তে হয় — সূরা তাওবা (৯ নম্বর সূরা) '
            'ছাড়া। অর্থ: পরম করুণাময়, অসীম দয়ালু আল্লাহর নামে শুরু করছি।',
        example: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        exampleReading: 'বিসমিল্লাহির রহমানির রহিম',
      ),
      TajwidRule(
        title: 'মাঝখান থেকে পড়লে',
        explanation:
            'সূরার মাঝখান থেকে পড়া শুরু করলে শুধু ইসতিয়াযা পড়লেই চলে; '
            'বাসমালা পড়াও যায়। সূরার শুরু থেকে পড়লে দুটোই পড়ুন।',
        example: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
        exampleReading: 'মাঝখান থেকে শুরু করলে শুধু এটুকু পড়ুন',
      ),
    ],
    tip: 'প্রতিবার পড়া শুরুর আগে ইসতিয়াযা পড়ার অভ্যাস করুন।',
  ),
  TajwidLesson(
    number: 4,
    title: 'ওয়াকফের চিহ্ন',
    subtitle: 'কোথায় থামবেন, কোথায় নয়',
    intro:
        'মুসহাফে ছোট ছোট চিহ্ন দিয়ে দেখানো থাকে কোথায় থামা যাবে আর '
        'কোথায় থামা যাবে না। চিহ্নগুলোর অর্থ মানসম্মত (হাফস মুসহাফ '
        'অনুযায়ী)। কোন আয়াতে কোন চিহ্ন আছে, শিক্ষক দেখিয়ে দেবেন।',
    rules: [
      TajwidRule(
        title: 'م — ওয়াকফে লাযিম',
        arabicName: 'وَقْف لَازِم',
        explanation:
            'থামতেই হবে। না থেমে চালিয়ে গেলে অর্থ বদলে যেতে পারে।',
        example: 'م',
        exampleReading: 'এই চিহ্ন দেখলে থামুন',
      ),
      TajwidRule(
        title: 'ط — ওয়াকফে মুতলাক',
        arabicName: 'وَقْف مُطْلَق',
        explanation: 'থামা ভালো। এখানে থামলে পড়া সুন্দর হয়।',
        example: 'ط',
        exampleReading: 'থামা ভালো',
      ),
      TajwidRule(
        title: 'ج — ওয়াকফে জায়েয',
        arabicName: 'وَقْف جَائِز',
        explanation: 'থামা বা না থামা — দুটোই চলে। যেটা সুবিধা সেটা করুন।',
        example: 'ج',
        exampleReading: 'থামতেও পারেন, নাও পারেন',
      ),
      TajwidRule(
        title: 'ز — ওয়াকফে মুজাওয়ায',
        arabicName: 'وَقْف مُجَوَّز',
        explanation: 'থামা যায়, তবে না থেমে চালিয়ে যাওয়া ভালো।',
        example: 'ز',
        exampleReading: 'থামা যায়',
      ),
      TajwidRule(
        title: 'ص (صلى) — ওয়াকফে মুরাখখাস',
        arabicName: 'صِلِي',
        explanation:
            'থামা জায়েয, তবে না থেমে চালিয়ে যাওয়া উত্তম। মুসহাফে صلى লেখা থাকে।',
        example: 'صلى',
        exampleReading: 'চালিয়ে যাওয়াই ভালো',
      ),
      TajwidRule(
        title: 'ق (قلى) — ক্বিলা আলাইহিল ওয়াকফ',
        arabicName: 'قِلِي',
        explanation: 'থামা জায়েয, তবে না থামাই উত্তম। মুসহাফে قلى লেখা থাকে।',
        example: 'قلى',
        exampleReading: 'না থামাই ভালো',
      ),
      TajwidRule(
        title: 'لا — থামবেন না',
        arabicName: 'لَا',
        explanation:
            'এখানে থামবেন না — থামলে অর্থ বদলে যেতে পারে। শ্বাস নিতে '
            'হলে আগের থামার জায়গায় থামুন।',
        example: 'لا',
        exampleReading: 'থামা যাবে না',
      ),
      TajwidRule(
        title: '∴ — তিন নুকতা',
        explanation:
            'দুটো তিন-নুকতার মধ্যে এক জায়গায় থামলে অন্য জায়গায় থামবেন '
            'না — একটাতে থামুন।',
        example: '∴',
        exampleReading: 'দুটোর একটাতে থামুন',
      ),
      TajwidRule(
        title: 'س — সাকতা',
        arabicName: 'سَكْتَة',
        explanation:
            'খুব সামান্য থেমে যান — কিন্তু শ্বাস নেবেন না, তারপর চালিয়ে যান।',
        example: 'س',
        exampleReading: 'সামান্য থেমে শ্বাস ছাড়া চালিয়ে যান',
      ),
    ],
    tip: 'মনে রাখবেন: থামার জায়গা ঠিক না হলে অর্থ বদলে যেতে পারে — '
        'তাই চিহ্নগুলো শিখে নিন।',
  ),
  TajwidLesson(
    number: 5,
    title: 'মাখরাজ',
    subtitle: 'হরফ কোথা থেকে বের হয়',
    intro:
        'হরফ মুখের ঠিক কোন জায়গা থেকে বের হয়, তাকে মাখরাজ বলে। '
        'আরবির ২৯টি হরফ ১৭টি স্থান থেকে উচ্চারিত হয়। ৫টি প্রধান এলাকা: '
        'গলা, জিভ, ঠোঁট, নাক ও মুখগহ্বর।',
    rules: [
      TajwidRule(
        title: 'মাখরাজ কী',
        arabicName: 'مَخْرَج',
        explanation:
            'হরফ মুখের ঠিক কোন জায়গা থেকে বের হয়, তাকে মাখরাজ বলে। '
            'আরবির ২৯টি হরফ ১৭টি স্থান থেকে উচ্চারিত হয়।',
        example: 'ا ب ت ث ج ح خ',
        exampleReading: 'প্রতিটি হরফের নিজের জায়গা আছে',
      ),
      TajwidRule(
        title: 'গলা থেকে ৬টি হরফ',
        explanation:
            'গলার শেষ থেকে: হামযা (ء) ও হা (ه)। মাঝখান থেকে: আইন (ع) '
            'ও হা (ح)। শুরু থেকে: গইন (غ) ও খ (خ)।',
        example: 'أَعُوذُ',
        exampleReading: 'আউযু — আইন গলার মাঝখান থেকে, হামযা গলার শেষ থেকে',
      ),
      TajwidRule(
        title: 'জিভ থেকে ১৮টি হরফ',
        explanation:
            'জিভের গোড়া থেকে ক্বফ (ق) ও কাফ (ك), মাঝখান থেকে জীম (ج), '
            'শীন (ش) ও ইয়া (ي), আগা থেকে লাম (ل), নূন (ن), রা (ر)সহ বাকিগুলো।',
        example: 'قُلْ',
        exampleReading: 'কুল — ক্বফ জিভের গোড়া থেকে; কাফ তার সামান্য সামনে থেকে',
      ),
      TajwidRule(
        title: 'ঠোঁট থেকে ৪টি হরফ',
        explanation:
            'উপরের দাঁত নিচের ঠোঁটে লাগিয়ে: ফা (ف)। দুই ঠোঁট বন্ধ করে: '
            'বা (ب) ও মীম (م)। ঠোঁট গোল করে: ওয়াও (و)।',
        example: 'بِسْمِ',
        exampleReading: 'বিসমি — বা দুই ঠোঁট বন্ধ করে',
      ),
      TajwidRule(
        title: 'নাক ও মুখগহ্বর',
        explanation:
            'গুন্নাহর আওয়াজ আসে নাক থেকে। মদের হরফ (আলিফ, ওয়াও, ইয়া) '
            'বের হয় মুখগহ্বর থেকে।',
        example: 'مِنَ',
        exampleReading: 'মিনা — নূনের গুন্নাহ নাক থেকে আসে',
        color: kTajwidGreen,
        colorLabel: 'সবুজ — গুন্নাহ',
      ),
    ],
    tip: 'মনে রাখবেন: একই রকম শোনালেও জায়গা আলাদা হলে হরফ আলাদা — '
        'যেমন ح আর ه, ق আর ك।',
  ),
  TajwidLesson(
    number: 6,
    title: 'সিফাত',
    subtitle: 'হরফের গুণ',
    intro:
        'সিফাত মানে হরফের গুণ। বইভেদে সিফাতের তালিকা কিছুটা ভিন্ন হয় — '
        'এখানে সবচেয়ে প্রচলিতগুলো দেওয়া হলো। শিক্ষক যাচাই করবেন।',
    rules: [
      TajwidRule(
        title: 'সিফাত কী',
        arabicName: 'صِفَة',
        explanation:
            'প্রতিটি হরফের নিজস্ব গুণ আছে — যেমন ভারী বা হালকা, শক্ত বা '
            'নরম। গুণ ঠিক না হলে হরফের আওয়াজ বদলে যায়।',
        example: 'صِرَاطَ',
        exampleReading: 'স্বিরাত — সোয়াদ ভারী করে পড়ুন',
        needsTeacherReview: true,
      ),
      TajwidRule(
        title: 'ভারী হরফ ৭টি',
        arabicName: 'اِسْتِعْلَاء',
        explanation:
            'খ, সোয়াদ, দ্বোয়াদ, গইন, তোয়া, ক্বফ, যোয়া — এই ৭টি হরফ '
            'মোটা (ভারী) করে পড়তে হয়। মনে রাখার কথা: "খুসসা দ্বগতিন ক্বিয"।',
        example: 'صِرَاطَ الَّذِينَ',
        exampleReading: 'স্বিরাতাল্লাযিনা — সোয়াদ মোটা করে',
      ),
      TajwidRule(
        title: 'ক্বলক্বলা — ঝাঁকি দিয়ে পড়া',
        arabicName: 'قَلْقَلَة',
        explanation:
            'ক্বফ, তোয়া, বা, জীম, দাল — এই ৫টি হরফে সুকুন (জযম) থাকলে '
            'ঝাঁকি দিয়ে পড়তে হয়। মনে রাখার কথা: "কুতুবু জাদিন"।',
        example: 'أَحَدٌ',
        exampleReading: 'আহাদ — দাল থেমে ঝাঁকি দিয়ে পড়ুন',
        color: kTajwidOrange,
        colorLabel: 'কমলা — ক্বলক্বলা',
      ),
      TajwidRule(
        title: 'হামস ও জাহর',
        arabicName: 'هَمْس وَ جَهْر',
        explanation:
            'হামসের ১০টি হরফে (ফা, হা (ح), ছা, হা (ه), শীন, খ, সোয়াদ, সীন, '
            'কাফ, তা) পড়ার সময় শ্বাস বের হয়; বাকি হরফে (জাহর) শ্বাস '
            'আটকে থাকে।',
        example: 'فَحَثَّهُ شَخْصٌ سَكَتْ',
        exampleReading: 'ফাহাস্সাহু শাখসুন সাকাত — হামসের ১০ হরফের কথা',
      ),
      TajwidRule(
        title: 'শিদ্দাহ ও রখাওয়া',
        arabicName: 'شِدَّة وَ رَخَاوَة',
        explanation:
            'শিদ্দাহর ৮টি হরফে (হামযা, জীম, দাল, ক্বফ, তোয়া, বা, কাফ, '
            'তা) আওয়াজ আটকে যায়; রখাওয়ার হরফে আওয়াজ চলতে থাকে।',
        example: 'أَجِدْ قَطٍ بَكَتْ',
        exampleReading: 'আজিদ ক্বাতিম বাকাত — শিদ্দাহর ৮ হরফের কথা',
      ),
    ],
    tip: 'ভারী হরফগুলো মোটা করে আর হালকা হরফগুলো হালকা করে পড়ুন — '
        'তিলাওয়াতের সৌন্দর্য এখানেই।',
  ),
  TajwidLesson(
    number: 7,
    title: 'নূন সাকিনা ও তানবিনের নিয়ম',
    subtitle: '৪টি নিয়ম',
    intro:
        'নূন সাকিনা (نْ) বা তানবিনের (ـً ـٌ ـٍ) পরের হরফ দেখে ৪টি '
        'নিয়মের একটা হয় — ইজহার, ইদগাম, ইক্বলাব, ইখফা।',
    rules: [
      TajwidRule(
        title: 'ইজহার — স্পষ্ট করে পড়া',
        arabicName: 'إِظْهَار',
        explanation:
            'পরের হরফ গলার ৬টির একটা (ء ه ع ح غ خ) হলে নূন একদম স্পষ্ট '
            'করে পড়ুন — গুন্নাহ ছাড়া।',
        example: 'مَنْ آمَنَ',
        exampleReading: 'মান আমানা — নূন স্পষ্ট, গুন্নাহ নেই',
        colorLabel: 'রঙ নেই — স্পষ্ট পড়া',
      ),
      TajwidRule(
        title: 'ইদগাম গুন্নাহসহ — মিলিয়ে পড়া',
        arabicName: 'إِدْغَام',
        explanation:
            'পরের হরফ ي ن م و-এর একটা হলে নূন সেই হরফে মিলে যায় — '
            'গুন্নাহসহ ২ হারকাত ধরে। মনে রাখার কথা: "ইয়ানমু"।',
        example: 'مَنْ يَعْمَلْ',
        exampleReading: 'মাইঁ ইয়া’মাল — নূন মিলে গেল, গুন্নাহ ২ হারকাত',
        color: kTajwidRed,
        colorLabel: 'লাল — ইদগাম',
      ),
      TajwidRule(
        title: 'ইদগাম গুন্নাহ ছাড়া',
        arabicName: 'إِدْغَام',
        explanation:
            'পরের হরফ ل বা ر হলে নূন সেই হরফে মিলে যায় — কিন্তু গুন্নাহ ছাড়া।',
        example: 'هُدًى لِلْمُتَّقِينَ',
        exampleReading: 'হুদাল্লিল মুত্তাকিন — নূন মিলে গেল, গুন্নাহ নেই',
        color: kTajwidRed,
        colorLabel: 'লাল — ইদগাম',
      ),
      TajwidRule(
        title: 'ইক্বলাব — বদলে ফেলা',
        arabicName: 'إِقْلَاب',
        explanation:
            'পরের হরফ ب হলে নূনের আওয়াজ মীম (م) হয়ে যায় — গুন্নাহসহ '
            '২ হারকাত ধরে পড়ুন।',
        example: 'مِنْ بَعْدِ',
        exampleReading: 'মিম বা’দি — নূন মীম হয়ে গেল',
        color: kTajwidTeal,
        colorLabel: 'ফিরোজা — ইক্বলাব',
      ),
      TajwidRule(
        title: 'ইখফা — লুকিয়ে পড়া',
        arabicName: 'إِخْفَاء',
        explanation:
            'পরের হরফ বাকি ১৫টির একটা হলে নূন গোপন করে পড়ুন — পুরো '
            'স্পষ্টও নয়, পুরো মিলিয়েও নয় — গুন্নাহসহ ২ হারকাত।',
        example: 'مِنْ قَبْلِ',
        exampleReading: 'মিং ক্বাবলি — নূন লুকিয়ে, নাকে আওয়াজ',
        color: kTajwidPurple,
        colorLabel: 'বেগুনি — ইখফা',
      ),
    ],
    tip: 'মনে রাখবেন: গলার হরফ দেখলেই ইজহার, يرملون দেখলেই ইদগাম, '
        'বা দেখলেই ইক্বলাব, বাকি সব ইখফা।',
  ),
  TajwidLesson(
    number: 8,
    title: 'মীম সাকিনার নিয়ম',
    subtitle: '৩টি নিয়ম + গুন্নাহ',
    intro:
        'মীম সাকিনা (مْ)-এর পরের হরফ দেখে ৩টি নিয়মের একটা হয় — '
        'ইখফা শাফাবী, ইদগাম শাফাবী, ইজহার শাফাবী। সাথে ওয়াজিব গুন্নাহর নিয়ম।',
    rules: [
      TajwidRule(
        title: 'ইখফা শাফাবী — ঠোঁটের গোপন',
        arabicName: 'إِخْفَاء شَفَوِي',
        explanation:
            'পরের হরফ ب হলে মীম হালকা গুন্নাহসহ গোপন করে পড়ুন — ঠোঁট '
            'সামান্য খোলা থাকে।',
        example: 'تَرْمِيهِمْ بِحِجَارَةٍ',
        exampleReading: 'তারমিহিম বি-হিজারাহ — মীম গোপন, গুন্নাহসহ',
        color: kTajwidPurple,
        colorLabel: 'বেগুনি — ইখফা',
      ),
      TajwidRule(
        title: 'ইদগাম শাফাবী — ঠোঁটের মিলন',
        arabicName: 'إِدْغَام شَفَوِي',
        explanation:
            'পরের হরফ আরেকটি মীম (م) হলে দুটি মীম গুন্নাহসহ ২ হারকাত '
            'ধরে মিলিয়ে পড়ুন।',
        example: 'لَهُمْ مَا',
        exampleReading: 'লাহুম্মা — দুই মীম এক হয়ে গেল',
        color: kTajwidRed,
        colorLabel: 'লাল — ইদগাম',
      ),
      TajwidRule(
        title: 'ইজহার শাফাবী — ঠোঁটের স্পষ্টতা',
        arabicName: 'إِظْهَار شَفَوِي',
        explanation:
            'পরের হরফ মীম বা বা ছাড়া অন্য যেকোনো হরফ হলে মীম স্পষ্ট '
            'করে পড়ুন — বাড়তি গুন্নাহ করবেন না।',
        example: 'عَلَيْهِمْ وَلَا',
        exampleReading: 'আলাইহিম ওয়ালা — মীম স্পষ্ট',
        colorLabel: 'রঙ নেই — স্পষ্ট পড়া',
      ),
      TajwidRule(
        title: 'ওয়াজিব গুন্নাহ',
        arabicName: 'غُنَّة وَاجِبَة',
        explanation:
            'নূন (نّ) বা মীমে (مّ) তাশদিদ থাকলে গুন্নাহ করতেই হবে — '
            '২ হারকাত ধরে। যেখানেই নূন/মীমে তাশদিদ দেখবেন, এই নিয়ম।',
        example: 'إِنَّ',
        exampleReading: 'ইন্না — নূনে তাশদিদ, গুন্নাহ ২ হারকাত',
        color: kTajwidGreen,
        colorLabel: 'সবুজ — গুন্নাহ',
      ),
    ],
    tip: 'মীম সাকিনার নিয়ম নূন সাকিনার মতোই — শুধু হরফগুলো আলাদা।',
  ),
  TajwidLesson(
    number: 9,
    title: 'মদ (টেনে পড়া)',
    subtitle: 'মদের প্রকারভেদ',
    intro:
        'মদ মানে টেনে পড়া। মদের হরফ ৩টি: আলিফ (ا), ওয়াও (و), ইয়া '
        '(ي)। টানার পরিমাণ হারকাত দিয়ে মাপা হয় — ১ হারকাত মানে একবার '
        'আঙুল নাড়ার সময়।',
    rules: [
      TajwidRule(
        title: 'মদ্দে তবয়ী — স্বাভাবিক মদ',
        arabicName: 'مَدّ طَبِيعِي',
        explanation:
            'মদের হরফ থাকলে ২ হারকাত (এক আলিফ) টেনে পড়ুন। এটাই মদের '
            'মূল — বাকি সব মদ এর উপর বাড়তি।',
        example: 'قَالَ',
        exampleReading: 'ক্বালা — আলিফ ২ হারকাত টানা',
        color: kTajwidBlue,
        colorLabel: 'নীল — মদ',
      ),
      TajwidRule(
        title: 'মদ্দে মুত্তাসিল',
        arabicName: 'مَدّ مُتَّصِل',
        explanation:
            'মদের হরফের পর একই শব্দে হামযা (ء) আসলে ৪–৫ হারকাত টেনে পড়ুন।',
        example: 'السَّمَاءِ',
        exampleReading: 'আস-সামা—ই — ৪–৫ হারকাত টানা',
        color: kTajwidBlue,
        colorLabel: 'নীল — মদ',
      ),
      TajwidRule(
        title: 'মদ্দে মুনফাসিল',
        arabicName: 'مَدّ مُنْفَصِل',
        explanation:
            'মদের হরফ এক শব্দের শেষে আর হামযা পরের শব্দের শুরুতে আসলে '
            '৪–৫ হারকাত টেনে পড়ুন।',
        example: 'إِنَّا أَنْزَلْنَاهُ',
        exampleReading: 'ইন্না— আনযালনাহু — ৪–৫ হারকাত',
        color: kTajwidBlue,
        colorLabel: 'নীল — মদ',
      ),
      TajwidRule(
        title: 'মদ্দে আরিদ লিস-সুকুন',
        arabicName: 'مَدّ عَارِض لِلسُّكُون',
        explanation:
            'থামার সময় মদের হরফের পরের হরফে সুকুন হয়ে গেলে ২, ৪ বা '
            '৬ হারকাত টেনে পড়া যায়।',
        example: 'الْعَالَمِينَ',
        exampleReading: 'আলামি—ন — থেমে পড়লে টেনে পড়ুন',
        color: kTajwidBlue,
        colorLabel: 'নীল — মদ',
      ),
      TajwidRule(
        title: 'মদ্দে লীন',
        arabicName: 'مَدّ لِين',
        explanation:
            'ওয়াও বা ইয়া সাকিনের আগে যবর থাকলে তাকে লীন বলে — থামলে '
            '২, ৪ বা ৬ হারকাত টানা যায়।',
        example: 'قُرَيْشٍ',
        exampleReading: 'কুরাইশ — থামলে টানা যায়',
        color: kTajwidBlue,
        colorLabel: 'নীল — মদ',
      ),
      TajwidRule(
        title: 'মদ্দে লাযিম',
        arabicName: 'مَدّ لَازِم',
        explanation:
            'মদের হরফের পর তাশদিদ বা স্থায়ী সুকুন থাকলে ৬ হারকাত টেনে '
            'পড়তেই হয় — এটা সবচেয়ে লম্বা মদ।',
        example: 'الْحَاقَّةُ',
        exampleReading: 'আল-হা—ক্কাহ — ৬ হারকাত টানা',
        color: kTajwidBlue,
        colorLabel: 'নীল — মদ',
      ),
    ],
    tip: 'মনে রাখবেন: মদ্দে তবয়ী ২, মুত্তাসিল/মুনফাসিল ৪–৫, লাযিম ৬ '
        'হারকাত — আরিদ ও লীনে ২/৪/৬ যেকোনো একটা।',
  ),
  TajwidLesson(
    number: 10,
    title: 'সিজদায়ে তিলাওয়াত',
    subtitle: 'পড়ার সিজদা',
    intro:
        'কুরআনের কিছু আয়াত পড়লে বা শুনলে সিজদা করতে হয় — একে সিজদায়ে '
        'তিলাওয়াত বলে। মুসহাফে ۩ চিহ্ন দিয়ে চেনা যায়।',
    rules: [
      TajwidRule(
        title: 'সিজদার আয়াত কয়টি',
        arabicName: 'سَجْدَة التِّلَاوَة',
        explanation:
            'কুরআনে সিজদার আয়াত আছে ১৪টি (হানাফি মতে)। এই আয়াত পড়লে '
            'বা শুনলে সিজদা করতে হয়।',
        example: '۩',
        exampleReading: 'মুসহাফে এই চিহ্ন দেখলেই বুঝবেন এখানে সিজদা আছে',
        needsTeacherReview: true,
      ),
      TajwidRule(
        title: 'কীভাবে সিজদা করবেন',
        explanation:
            'ওযু করে কিবলামুখী হয়ে একটি সিজদা করুন — "সুবহানা রব্বিয়াল '
            'আ’লা" পড়ুন। আপনার মাযহাব অনুযায়ী শিক্ষক যেভাবে শেখান সেভাবে করুন।',
        example: 'سُبْحَانَ رَبِّيَ الْأَعْلَىٰ',
        exampleReading: 'সুবহানা রব্বিয়াল আ’লা',
      ),
      TajwidRule(
        title: 'কোথায় কোথায় আছে',
        explanation:
            'সিজদার আয়াত আছে যেমন সূরা আরাফ, সূরা সাজদাহ, সূরা আলাকসহ '
            'মোট ১৪টি সূরায়। মুসহাফে পাশে "سجدة" লেখা থাকে।',
        example: 'سجدة',
        exampleReading: 'মুসহাফের পাশে এই লেখা দেখুন',
      ),
    ],
    tip: 'সিজদার আয়াত শুনলেও সিজদা করতে হয় — শুধু পড়লেই নয়।',
  ),
];
