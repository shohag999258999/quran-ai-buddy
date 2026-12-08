// নূরানী কায়দার পাঠ — আলিফ-বা থেকে পুরো কুরআন পর্যন্ত ধাপে ধাপে।
// সব আরবি হরফ ও উদাহরণ মানসম্মত নূরানী কায়দার ক্রম অনুযায়ী।
// হরফের ক্রম: ا ب ت ث ج ح خ د ذ ر ز س ش ص ض ط ظ ع غ ف ق ك ل م ن هـ و ي

// কায়দার একটা আইটেম: একটা আরবি হরফ/শব্দ, তার বাংলা নাম ও সহজ ব্যাখ্যা।
class QaidaItem {
  final String arabic;
  final String label;
  final String hint;

  const QaidaItem({
    required this.arabic,
    required this.label,
    this.hint = '',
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
