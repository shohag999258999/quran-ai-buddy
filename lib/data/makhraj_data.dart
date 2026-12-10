// মাখরাজ (مخارج الحروف) — হরফ কোথা থেকে বের হয়।
//
// সঠিকতা — সবচেয়ে গুরুত্বপূর্ণ:
// এই ফাইলের প্রতিটা মাখরাজ মানসম্মত হাফস ('আন আসিম) তাজউইদ অনুযায়ী —
// ইমাম ইবনুল জাজারির আল-মুকাদ্দিমা (১৭টি মাখরাজ, ৫টি এলাকা) ও প্রচলিত
// তাজউইদ গ্রন্থ (তুহফাতুল আতফাল) অনুসারে। ২০২৬-১২-০৯-এ তিনটি অনলাইন
// তাজউইদ সূত্রের (Hafiz Academy, QuranCoaching, Huda Quran Academy,
// Buruj Academy) সাথে মিলিয়ে যাচাই করা হয়েছে।
//
// সংশোধন (ব্যবহারকারী = শিক্ষককে জানানো হয়েছে; তার কথাই চূড়ান্ত):
// - ح (হা): গলার মধ্যভাগ (وسط الحلق) — "সবচেয়ে গভীর" নয়; সবচেয়ে
//   গভীর হলো ه (হা) ও ء (হামযা)-র জায়গা।
// - ص (সোয়াদ): জিভের আগা, নিচের সামনের দাঁতের কাছে, ছোট ফাঁক রেখে
//   শিসের মতো আওয়াজ — "জিভের মধ্যভাগ, তালের সাথে" নয়; মধ্যভাগ-তালু
//   হলো ج، ش، ي-র জায়গা।
// - ل (লাম): জিভের সামনের কিনারা, উপরের সামনের দাঁতের মাড়ি — ঠিক আছে।
// - হালক (গলা) গ্রুপে মোট ৬টি হরফ: ء، ه، ع، ح، غ، خ।
// - শিরোনামের বানান: "হালক থেকে উচ্চারিত হরফ" ("আলিক" নয়)।
//
// হরফ মোট ২৯টি (কায়দার ক্রম): ২৮টি হরফ + হামযা (ء)। হামযা আলাদা
// হরফ হিসেবে হালক গ্রুপে আছে — কায়দার পাঠ ১-এর ক্রমেই (l1_i26)।

import 'package:material_ui/material_ui.dart';

/// মুখ-গলার ভেতরে মাখরাজের স্থান — অ্যানাটমি ছবিতে হাইলাইটের
/// জন্য ক্যানভাসের ভগ্নাংশ-স্থানাঙ্ক (0..1)।
enum MakhrajPoint {
  jawf,
  throatDeep,
  throatMid,
  throatNear,
  tongueBackDeep,
  tongueBack,
  tongueMid,
  tongueSide,
  tongueEdgeGums,
  tongueTipGums,
  tongueTip,
  tongueTipUpperRoots,
  tongueTipLower,
  tongueTipEdge,
  lipsTeeth,
  lips,
  nose,
}

/// একটা মাখরাজ-বিন্দুর পরিচয় (আরবি নাম, বাংলা ব্যাখ্যা, ৩ ধাপ)।
class MakhrajPointInfo {
  final MakhrajPoint point;

  /// আরবি নাম, যেমন 'وَسَط الْحَلْق'.
  final String arabicName;

  /// বাংলা নাম, যেমন 'গলার মধ্যভাগ'।
  final String banglaName;

  /// এক লাইনের পরিচয়।
  final String shortBn;

  /// উচ্চারণের ৩ ধাপ (ডিজাইনের "উচ্চারণের ধাপ" কার্ডে দেখায়)।
  final List<String> steps;

  const MakhrajPointInfo({
    required this.point,
    required this.arabicName,
    required this.banglaName,
    required this.shortBn,
    required this.steps,
  });
}

const Map<MakhrajPoint, MakhrajPointInfo> kMakhrajPoints = {
  MakhrajPoint.jawf: MakhrajPointInfo(
    point: MakhrajPoint.jawf,
    arabicName: 'الْجَوْف',
    banglaName: 'মুখগহ্বর',
    shortBn: 'মুখের খালি জায়গা থেকে',
    steps: ['মুখ হালকা খুলুন', 'আওয়াজ মুখগহ্বরে ভরতে দিন', 'লম্বা করে টেনে পড়ুন'],
  ),
  MakhrajPoint.throatDeep: MakhrajPointInfo(
    point: MakhrajPoint.throatDeep,
    arabicName: 'أَقْصَى الْحَلْق',
    banglaName: 'গলার সবচেয়ে গভীর স্থান',
    shortBn: 'গলার সবচেয়ে গভীর স্থান থেকে',
    steps: ['গলা সামান্য খালি করুন', 'হালকা ধ্বনি দিন', 'স্পষ্টভাবে উচ্চারণ করুন'],
  ),
  MakhrajPoint.throatMid: MakhrajPointInfo(
    point: MakhrajPoint.throatMid,
    arabicName: 'وَسَط الْحَلْق',
    banglaName: 'গলার মধ্যভাগ',
    shortBn: 'গলার মধ্যভাগ থেকে',
    steps: ['গলার মাঝখানটা সামান্য সংকুচিত করুন', 'হালকা শ্বাস ছাড়ুন — ঘর্ষণের আওয়াজ আসবে', 'স্পষ্টভাবে উচ্চারণ করুন'],
  ),
  MakhrajPoint.throatNear: MakhrajPointInfo(
    point: MakhrajPoint.throatNear,
    arabicName: 'أَدْنَى الْحَلْق',
    banglaName: 'গলার শুরুর ভাগ',
    shortBn: 'গলার মুখের কাছের অংশ থেকে',
    steps: ['গলা সামান্য খালি করুন', 'হালকা ধ্বনি দিন', 'স্পষ্টভাবে উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueBackDeep: MakhrajPointInfo(
    point: MakhrajPoint.tongueBackDeep,
    arabicName: 'أَقْصَى اللِّسَان',
    banglaName: 'জিভের গোড়া',
    shortBn: 'জিভের গোড়া নরম তালুতে লাগিয়ে',
    steps: ['জিভের গোড়া উপরে তুলুন', 'নরম তালুতে লাগান', 'ভারী করে উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueBack: MakhrajPointInfo(
    point: MakhrajPoint.tongueBack,
    arabicName: 'أَقْصَى اللِّسَان',
    banglaName: 'জিভের গোড়া',
    shortBn: 'জিভের গোড়া, ক্বফের সামান্য সামনে',
    steps: ['জিভের গোড়া উপরে তুলুন', 'নরম ও শক্ত তালুর মাঝে রাখুন', 'হালকা করে উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueMid: MakhrajPointInfo(
    point: MakhrajPoint.tongueMid,
    arabicName: 'وَسَط اللِّسَان',
    banglaName: 'জিভের মাঝখান',
    shortBn: 'জিভের মাঝখান তালুর সাথে লাগিয়ে',
    steps: ['জিভের মাঝখান উপরে তুলুন', 'তালুর সাথে লাগান', 'স্পষ্টভাবে উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueSide: MakhrajPointInfo(
    point: MakhrajPoint.tongueSide,
    arabicName: 'حَافَة اللِّسَان',
    banglaName: 'জিভের পাশ',
    shortBn: 'জিভের এক বা দুই পাশ, উপরের মাড়ির দাঁতে',
    steps: ['জিভের পাশটা উপরে তুলুন', 'উপরের মাড়ির দাঁতে লাগান', 'ভারী করে উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueEdgeGums: MakhrajPointInfo(
    point: MakhrajPoint.tongueEdgeGums,
    arabicName: 'طَرَف اللِّسَان',
    banglaName: 'জিভের সামনের কিনারা',
    shortBn: 'জিভের সামনের কিনারা, উপরের সামনের দাঁতের মাড়িতে',
    steps: ['জিভের সামনের কিনারা উপরে তুলুন', 'উপরের সামনের দাঁতের মাড়িতে লাগান', 'স্পষ্টভাবে উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueTipGums: MakhrajPointInfo(
    point: MakhrajPoint.tongueTipGums,
    arabicName: 'طَرَف اللِّسَان',
    banglaName: 'জিভের আগা',
    shortBn: 'জিভের আগা, লামের জায়গার সামান্য সামনে',
    steps: ['জিভের আগা উপরে তুলুন', 'উপরের সামনের দাঁতের মাড়িতে লাগান', 'নাকের গুন্নাহসহ উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueTip: MakhrajPointInfo(
    point: MakhrajPoint.tongueTip,
    arabicName: 'طَرَف اللِّسَان',
    banglaName: 'জিভের আগা',
    shortBn: 'জিভের আগা, লামের জায়গার সামান্য পেছনে',
    steps: ['জিভের আগা উপরে তুলুন', 'তালুর দিকে সামান্য পেছনে রাখুন', 'হালকা কাঁপুনিসহ উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueTipUpperRoots: MakhrajPointInfo(
    point: MakhrajPoint.tongueTipUpperRoots,
    arabicName: 'طَرَف اللِّسَان',
    banglaName: 'জিভের আগা',
    shortBn: 'জিভের আগা, উপরের সামনের দাঁতের গোড়ায়',
    steps: ['জিভের আগা উপরে তুলুন', 'উপরের সামনের দাঁতের গোড়ায় লাগান', 'স্পষ্টভাবে উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueTipLower: MakhrajPointInfo(
    point: MakhrajPoint.tongueTipLower,
    arabicName: 'طَرَف اللِّسَان',
    banglaName: 'জিভের আগা',
    shortBn: 'জিভের আগা, নিচের সামনের দাঁতের কাছে — শিসের মতো',
    steps: ['জিভের আগা নিচের সামনের দাঁতের কাছে রাখুন', 'ছোট ফাঁক রাখুন', 'শিসের মতো আওয়াজে উচ্চারণ করুন'],
  ),
  MakhrajPoint.tongueTipEdge: MakhrajPointInfo(
    point: MakhrajPoint.tongueTipEdge,
    arabicName: 'طَرَف اللِّسَان',
    banglaName: 'জিভের আগা',
    shortBn: 'জিভের আগা, উপরের সামনের দাঁতের কিনারায়',
    steps: ['জিভের আগা উপরে তুলুন', 'উপরের সামনের দাঁতের কিনারায় লাগান', 'স্পষ্টভাবে উচ্চারণ করুন'],
  ),
  MakhrajPoint.lipsTeeth: MakhrajPointInfo(
    point: MakhrajPoint.lipsTeeth,
    arabicName: 'الشَّفَتَان',
    banglaName: 'ঠোঁট ও দাঁত',
    shortBn: 'নিচের ঠোঁটের ভেতর, উপরের সামনের দাঁতের কিনারায়',
    steps: ['নিচের ঠোঁট উপরে তুলুন', 'উপরের সামনের দাঁতের কিনারায় লাগান', 'হালকা শ্বাসে উচ্চারণ করুন'],
  ),
  MakhrajPoint.lips: MakhrajPointInfo(
    point: MakhrajPoint.lips,
    arabicName: 'الشَّفَتَان',
    banglaName: 'দুই ঠোঁট',
    shortBn: 'দুই ঠোঁট বন্ধ করে',
    steps: ['দুই ঠোঁট বন্ধ করুন', 'হালকা ধ্বনি দিন', 'স্পষ্টভাবে উচ্চারণ করুন'],
  ),
  MakhrajPoint.nose: MakhrajPointInfo(
    point: MakhrajPoint.nose,
    arabicName: 'الْخَيْشُوم',
    banglaName: 'নাক',
    shortBn: 'নাক থেকে গুন্নাহর আওয়াজ',
    steps: ['নাক দিয়ে আওয়াজ তুলুন', '২ হারকাত ধরে রাখুন', 'স্পষ্ট গুন্নাহ শুনুন'],
  ),
};

/// মাখরাজের ৫টি প্রধান এলাকা।
class MakhrajZone {
  final String id;

  /// বাংলা নাম, যেমন 'হালক (গলা)'।
  final String banglaName;

  /// আরবি নাম, যেমন 'الْحَلْق'।
  final String arabicName;

  /// ইংরেজি নাম (ছবির মতো), যেমন 'Throat'।
  final String englishName;

  /// এলাকার পরিচয়।
  final String description;

  /// "বিশেষ তথ্য" কার্ডের লেখা।
  final String specialInfo;

  /// এলাকার উচ্চারণের ধাপ (অঞ্চল-স্ক্রিনে দেখায়)।
  final List<String> steps;

  /// এই এলাকার রঙ (UI অ্যাকসেন্ট)।
  final Color color;

  /// এই এলাকার ডিজাইন ছবি (থাকলে) — যেমন হালকের গ্রুপ ছবি।
  final String? imageAsset;

  const MakhrajZone({
    required this.id,
    required this.banglaName,
    required this.arabicName,
    required this.englishName,
    required this.description,
    required this.specialInfo,
    required this.steps,
    required this.color,
    this.imageAsset,
  });
}

const List<MakhrajZone> kMakhrajZones = [
  MakhrajZone(
    id: 'jawf',
    banglaName: 'মুখগহ্বর',
    arabicName: 'الْجَوْف',
    englishName: 'Mouth Cavity',
    description:
        'মুখের খালি জায়গা — মাদ্দের হরফ (আলিফ, ওয়াও, ইয়া) এখান থেকে '
        'বের হয়। কোনো স্পর্শ ছাড়াই আওয়াজ মুখগহ্বরে ভরে ওঠে।',
    specialInfo: 'মাদ্দের হরফ লম্বা করে টেনে পড়তে হয় — ২ হারকাত।',
    steps: ['মুখ হালকা খুলুন', 'আওয়াজ মুখগহ্বরে ভরতে দিন', 'লম্বা করে টেনে পড়ুন'],
    color: Color(0xFF00B8D4),
  ),
  MakhrajZone(
    id: 'halq',
    banglaName: 'হালক (গলা)',
    arabicName: 'الْحَلْق',
    englishName: 'Throat',
    description:
        'গলা থেকে ৬টি হরফ — গলার সবচেয়ে গভীর স্থান থেকে ء ও ه, '
        'মাঝখান থেকে ع ও ح, মুখের কাছের অংশ থেকে غ ও خ।',
    specialInfo: 'গলার ভেতরের অংশ থেকে এই হরফগুলো উচ্চারিত হয়।',
    steps: ['গলা সামান্য খালি করুন', 'হালকা ধ্বনি দিন', 'স্পষ্টভাবে উচ্চারণ করুন'],
    color: Color(0xFF128A52),
    imageAsset: 'assets/images/makhraj/makhraj_halq_group.jpg',
  ),
  MakhrajZone(
    id: 'lisan',
    banglaName: 'জিভ',
    arabicName: 'اللِّسَان',
    englishName: 'Tongue',
    description:
        'জিভ থেকে ১৮টি হরফ — সবচেয়ে বেশি হরফের জায়গা। জিভের গোড়া, '
        'মাঝখান, পাশ, আগা — প্রতিটা অংশের আলাদা হরফ আছে।',
    specialInfo:
        'জিভের প্রতিটা অংশের আলাদা হরফ — জায়গা একটু সরে গেলেই হরফ বদলে যায়।',
    steps: ['জিভকে সঠিক জায়গায় রাখুন', 'হালকা চাপ দিন', 'স্পষ্টভাবে উচ্চারণ করুন'],
    color: Color(0xFFD4AF37),
  ),
  MakhrajZone(
    id: 'shafatan',
    banglaName: 'দুই ঠোঁট',
    arabicName: 'الشَّفَتَان',
    englishName: 'Lips',
    description:
        'দুই ঠোঁট থেকে ৪টি হরফ — ফা (দাঁত+ঠোঁট), বা ও মীম (দুই ঠোঁট '
        'বন্ধ), ওয়াও (ঠোঁট গোল)।',
    specialInfo: 'ঠোঁটের হরফে জিভের কাজ নেই — শুধু ঠোঁট আর দাঁত।',
    steps: ['ঠোঁট সঠিক ভঙ্গিতে রাখুন', 'হালকা ধ্বনি দিন', 'স্পষ্টভাবে উচ্চারণ করুন'],
    color: Color(0xFF00897B),
  ),
  MakhrajZone(
    id: 'khayshum',
    banglaName: 'নাক',
    arabicName: 'الْخَيْشُوم',
    englishName: 'Nasal Passage',
    description:
        'নাক থেকে গুন্নাহর আওয়াজ আসে — নূন ও মীমের গুন্নাহ, আর '
        'ইখফা-ইদগামের নাকের আওয়াজ।',
    specialInfo: 'গুন্নাহ ছাড়া নূন-মীমের পড়া অসম্পূর্ণ থাকে।',
    steps: ['নাক দিয়ে আওয়াজ তুলুন', '২ হারকাত ধরে রাখুন', 'স্পষ্ট গুন্নাহ শুনুন'],
    color: Color(0xFF2C5F8A),
  ),
];

/// মাখরাজ শেখার একটা হরফ — প্রতিটা হরফের নিজের পূর্ণ পাতা থাকে।
class MakhrajLetter {
  /// আরবি হরফ, যেমন 'ح'।
  final String arabic;

  /// বাংলা নাম, যেমন 'হা'।
  final String banglaName;

  /// কোন এলাকা ('halq', 'lisan', ...)।
  final String zoneId;

  /// মাখরাজের বিন্দু (অ্যানাটমি ছবির হাইলাইটের জন্য)।
  final MakhrajPoint point;

  /// মাখরাজের আরবি নাম, যেমন 'وَسَط الْحَلْق'।
  final String makhrajArabic;

  /// মাখরাজের বাংলা পরিচয় — অ্যাপে দেখানো মূল লেখা (যাচাইকৃত)।
  final String makhrajBn;

  /// সহজ বাংলা ব্যাখ্যা।
  final String description;

  /// শেখার টিপস (এক লাইন)।
  final String tip;

  /// সাধারণ ভুল (এক লাইন) — "এই ভুলটা করবেন না"।
  final String commonMistake;

  /// কায়দার পাঠ ১-এ হরফটির ক্রম (অডিও ফাইলের নামের জন্য:
  /// audio/qaida/l1_i{qaidaIndex:02}.mp3)।
  final int qaidaIndex;

  /// ব্যবহারকারীর ডিজাইন ছবি (থাকলে — একাধিক হতে পারে, যেমন ح-র দুটো ডিজাইন)।
  final List<String> imageAssets;

  const MakhrajLetter({
    required this.arabic,
    required this.banglaName,
    required this.zoneId,
    required this.point,
    required this.makhrajArabic,
    required this.makhrajBn,
    required this.description,
    required this.tip,
    required this.commonMistake,
    required this.qaidaIndex,
    this.imageAssets = const [],
  });

  /// বান্ডল করা হরফের অডিও (কায়দার পাঠ ১)।
  String get audioAsset =>
      'audio/qaida/l1_i${qaidaIndex.toString().padLeft(2, '0')}.mp3';
}

// কায়দার ক্রমে ২৯টি হরফ (২৮টি হরফ + হামযা)।
// হরফের আকৃতি হুবহু ঠিক রাখা হয়েছে — কোনো হরফ বানানো হয়নি।
const List<MakhrajLetter> kMakhrajLetters = [
  MakhrajLetter(
    arabic: 'ا',
    banglaName: 'আলিফ',
    zoneId: 'jawf',
    point: MakhrajPoint.jawf,
    makhrajArabic: 'الْجَوْف',
    makhrajBn: 'মুখগহ্বর থেকে',
    description:
        'মাদ্দের আলিফ মুখগহ্বর থেকে বের হয় — মুখের খালি জায়গায় '
        'আওয়াজ ভরে ওঠে, কোনো জায়গায় স্পর্শ হয় না।',
    tip: 'যবরের পরে আলিফ থাকলে ২ হারকাত টেনে পড়ুন।',
    commonMistake: 'আলিফকে হামযার মতো শক্ত করে পড়বেন না।',
    qaidaIndex: 0,
  ),
  MakhrajLetter(
    arabic: 'ب',
    banglaName: 'বা',
    zoneId: 'shafatan',
    point: MakhrajPoint.lips,
    makhrajArabic: 'الشَّفَتَان',
    makhrajBn: 'দুই ঠোঁট বন্ধ করে',
    description:
        'দুই ঠোঁট বন্ধ করে "ব" উচ্চারণ করুন — ঠোঁট খুলতেই আওয়াজ বের হয়।',
    tip: 'ঠোঁট দুটো হালকা করে বন্ধ করুন, জোরে চাপবেন না।',
    commonMistake: 'বা-কে পা (ইংরেজি P) এর মতো শ্বাস ছেড়ে পড়বেন না।',
    qaidaIndex: 1,
  ),
  MakhrajLetter(
    arabic: 'ت',
    banglaName: 'তা',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipUpperRoots,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, উপরের সামনের দাঁতের গোড়ায়',
    description:
        'জিভের আগা উপরের সামনের দাঁতের গোড়ায় লাগিয়ে "ত" উচ্চারণ করুন।',
    tip: 'জিভের আগাটা দাঁতের গোড়ায় ঠেকান, দাঁতের কিনারায় নয়।',
    commonMistake: 'তা-কে ছা (ث) এর মতো দাঁতের ফাঁকে জিভ রেখে পড়বেন না।',
    qaidaIndex: 2,
    imageAssets: ['assets/images/makhraj/makhraj_taa.jpg'],
  ),
  MakhrajLetter(
    arabic: 'ث',
    banglaName: 'ছা',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipEdge,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, উপরের সামনের দাঁতের কিনারায়',
    description:
        'জিভের আগা উপরের সামনের দাঁতের কিনারায় লাগিয়ে "ছ" উচ্চারণ করুন।',
    tip: 'জিভের আগাটা দুই দাঁতের মাঝে সামান্য বের করুন।',
    commonMistake: 'ছা-কে সা (س) বা তা (ت) পড়বেন না।',
    qaidaIndex: 3,
  ),
  MakhrajLetter(
    arabic: 'ج',
    banglaName: 'জীম',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueMid,
    makhrajArabic: 'وَسَط اللِّسَان',
    makhrajBn: 'জিভের মাঝখান, তালুর সাথে লাগিয়ে',
    description:
        'জিভের মাঝখান তালুর সাথে লাগিয়ে "জ" উচ্চারণ করুন।',
    tip: 'জিভের মাঝখানটা উপরে তুলে তালুতে লাগান।',
    commonMistake: 'জীমকে ইংরেজি J-এর মতো নরম করে পড়বেন না।',
    qaidaIndex: 4,
  ),
  MakhrajLetter(
    arabic: 'ح',
    banglaName: 'হা',
    zoneId: 'halq',
    point: MakhrajPoint.throatMid,
    makhrajArabic: 'وَسَط الْحَلْق',
    makhrajBn: 'গলার মধ্যভাগ থেকে',
    description:
        'হা (ح) গলার মধ্যভাগ থেকে বের হয় — গলার মাঝখানটা সামান্য '
        'সংকুচিত করে ঘর্ষণের আওয়াজে পড়ুন। সবচেয়ে গভীর স্থান থেকে '
        'নয় — ওটা ه (হা)-র জায়গা।',
    tip: 'গলার মাঝখানে হালকা চাপ দিয়ে শ্বাস ছাড়ুন — "হা" আওয়াজ আসবে।',
    commonMistake: 'ح-কে ه-র মতো হালকা করে পড়বেন না — দুটো আলাদা হরফ।',
    qaidaIndex: 5,
    imageAssets: [
      'assets/images/makhraj/makhraj_haa_1.jpg',
      'assets/images/makhraj/makhraj_haa_2.jpg',
    ],
  ),
  MakhrajLetter(
    arabic: 'خ',
    banglaName: 'খা',
    zoneId: 'halq',
    point: MakhrajPoint.throatNear,
    makhrajArabic: 'أَدْنَى الْحَلْق',
    makhrajBn: 'গলার শুরুর ভাগ (মুখের কাছের অংশ) থেকে',
    description:
        'খা (خ) গলার মুখের কাছের অংশ থেকে বের হয় — গলার উপরের দিকে '
        'ঘর্ষণের আওয়াজে পড়ুন।',
    tip: 'গলার উপরের দিকে হালকা ঘড়ঘড়ে আওয়াজ করুন।',
    commonMistake: 'খা-কে বাংলা "খ"-র মতো মুখ দিয়ে পড়বেন না।',
    qaidaIndex: 6,
  ),
  MakhrajLetter(
    arabic: 'د',
    banglaName: 'দাল',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipUpperRoots,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, উপরের সামনের দাঁতের গোড়ায়',
    description:
        'জিভের আগা উপরের সামনের দাঁতের গোড়ায় লাগিয়ে "দ" উচ্চারণ করুন।',
    tip: 'তা-র মতোই জায়গা, শুধু আওয়াজে ভারী ভাব নেই।',
    commonMistake: 'দালকে তোয়া (ط)-র মতো মোটা করে পড়বেন না।',
    qaidaIndex: 7,
  ),
  MakhrajLetter(
    arabic: 'ذ',
    banglaName: 'যাল',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipEdge,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, উপরের সামনের দাঁতের কিনারায়',
    description:
        'জিভের আগা উপরের সামনের দাঁতের কিনারায় লাগিয়ে "য" উচ্চারণ করুন।',
    tip: 'ছা (ث)-র মতোই জায়গা, শুধু আওয়াজে ভিন্নতা।',
    commonMistake: 'যালকে যা (ز) বা যোয়া (ظ) পড়বেন না।',
    qaidaIndex: 8,
  ),
  MakhrajLetter(
    arabic: 'ر',
    banglaName: 'রা',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTip,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, লামের জায়গার সামান্য পেছনে',
    description:
        'জিভের আগা তালুর দিকে সামান্য পেছনে রেখে "র" উচ্চারণ করুন।',
    tip: 'জিভের আগাটা তালুর কাছে রেখে হালকা কাঁপুনি দিন।',
    commonMistake: 'রা-কে অতিরিক্ত গড়গড় করে পড়বেন না।',
    qaidaIndex: 9,
  ),
  MakhrajLetter(
    arabic: 'ز',
    banglaName: 'যা',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipLower,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, নিচের সামনের দাঁতের কাছে — শিসের মতো',
    description:
        'জিভের আগা নিচের সামনের দাঁতের কাছে রেখে ছোট ফাঁক দিয়ে '
        'শিসের মতো আওয়াজে "য" উচ্চারণ করুন।',
    tip: 'জিভ আর দাঁতের মাঝে সামান্য ফাঁক রাখুন — শিসের আওয়াজ আসবে।',
    commonMistake: 'যা-কে যাল (ذ) এর মতো দাঁতের কিনারায় পড়বেন না।',
    qaidaIndex: 10,
  ),
  MakhrajLetter(
    arabic: 'س',
    banglaName: 'সীন',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipLower,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, নিচের সামনের দাঁতের কাছে — শিসের মতো',
    description:
        'জিভের আগা নিচের সামনের দাঁতের কাছে রেখে ছোট ফাঁক দিয়ে '
        'শিসের মতো আওয়াজে "স" উচ্চারণ করুন।',
    tip: 'যা (ز)-র মতোই জায়গা, শুধু আওয়াজে শিস বেশি।',
    commonMistake: 'সীনকে সোয়াদ (ص)-র মতো মোটা করে পড়বেন না।',
    qaidaIndex: 11,
  ),
  MakhrajLetter(
    arabic: 'ش',
    banglaName: 'শীন',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueMid,
    makhrajArabic: 'وَسَط اللِّسَان',
    makhrajBn: 'জিভের মাঝখান, তালুর সাথে লাগিয়ে',
    description:
        'জিভের মাঝখান তালুর সাথে লাগিয়ে "শ" উচ্চারণ করুন।',
    tip: 'জীম (ج)-র মতোই জায়গা, শুধু আওয়াজে শ্বাস বেশি।',
    commonMistake: 'শীনকে বাংলা "শ"-র মতো হালকা করে পড়বেন না।',
    qaidaIndex: 12,
  ),
  MakhrajLetter(
    arabic: 'ص',
    banglaName: 'সোয়াদ',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipLower,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, নিচের সামনের দাঁতের কাছে — শিসের মতো, মোটা করে',
    description:
        'সোয়াদ (ص) জিভের আগা থেকে বের হয় — জিভের আগা নিচের সামনের '
        'দাঁতের কাছে রেখে ছোট ফাঁক দিয়ে শিসের মতো মোটা আওয়াজে পড়ুন। '
        'জিভের মধ্যভাগ তালুর সাথে লাগিয়ে নয় — ওটা ج، ش، ي-র জায়গা।',
    tip: 'সীন (س)-র মতোই জায়গা, শুধু আওয়াজ মোটা করে পড়ুন।',
    commonMistake: 'সোয়াদকে সীন (س)-র মতো হালকা করে পড়বেন না।',
    qaidaIndex: 13,
    imageAssets: ['assets/images/makhraj/makhraj_saad.jpg'],
  ),
  MakhrajLetter(
    arabic: 'ض',
    banglaName: 'দ্বোয়াদ',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueSide,
    makhrajArabic: 'حَافَة اللِّسَان',
    makhrajBn: 'জিভের এক বা দুই পাশ, উপরের মাড়ির দাঁতে লাগিয়ে',
    description:
        'জিভের এক পাশ (বা দুই পাশ) উপরের মাড়ির দাঁতের সাথে লাগিয়ে '
        '"দ্বোয়াদ" উচ্চারণ করুন — আরবির সবচেয়ে কঠিন হরফ।',
    tip: 'জিভের পাশটা উপরের মাড়ির দাঁতের দিকে চাপ দিন।',
    commonMistake: 'দ্বোয়াদকে যোয়া (ظ) বা দাল (د) পড়বেন না।',
    qaidaIndex: 14,
  ),
  MakhrajLetter(
    arabic: 'ط',
    banglaName: 'তোয়া',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipUpperRoots,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, উপরের সামনের দাঁতের গোড়ায় — মোটা করে',
    description:
        'জিভের আগা উপরের সামনের দাঁতের গোড়ায় লাগিয়ে মোটা করে "ত" '
        'উচ্চারণ করুন।',
    tip: 'তা (ت)-র মতোই জায়গা, শুধু আওয়াজ মোটা করে পড়ুন।',
    commonMistake: 'তোয়াকে তা (ت)-র মতো হালকা করে পড়বেন না।',
    qaidaIndex: 15,
  ),
  MakhrajLetter(
    arabic: 'ظ',
    banglaName: 'যোয়া',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipEdge,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, উপরের সামনের দাঁতের কিনারায় — মোটা করে',
    description:
        'জিভের আগা উপরের সামনের দাঁতের কিনারায় লাগিয়ে মোটা করে "য" '
        'উচ্চারণ করুন।',
    tip: 'যাল (ذ)-র মতোই জায়গা, শুধু আওয়াজ মোটা করে পড়ুন।',
    commonMistake: 'যোয়াকে যাল (ذ) বা যা (ز) পড়বেন না।',
    qaidaIndex: 16,
  ),
  MakhrajLetter(
    arabic: 'ع',
    banglaName: 'আইন',
    zoneId: 'halq',
    point: MakhrajPoint.throatMid,
    makhrajArabic: 'وَسَط الْحَلْق',
    makhrajBn: 'গলার মধ্যভাগ থেকে',
    description:
        'আইন (ع) গলার মধ্যভাগ থেকে বের হয় — গলার মাঝখানটা সংকুচিত '
        'করে গভীর আওয়াজে পড়ুন।',
    tip: 'গলার মাঝখানে হালকা চাপ দিয়ে আওয়াজ তুলুন।',
    commonMistake: 'আইনকে আলিফ (ا) বা হামযার মতো পড়বেন না।',
    qaidaIndex: 17,
  ),
  MakhrajLetter(
    arabic: 'غ',
    banglaName: 'গইন',
    zoneId: 'halq',
    point: MakhrajPoint.throatNear,
    makhrajArabic: 'أَدْنَى الْحَلْق',
    makhrajBn: 'গলার শুরুর ভাগ (মুখের কাছের অংশ) থেকে',
    description:
        'গইন (غ) গলার মুখের কাছের অংশ থেকে বের হয় — গলার উপরের দিকে '
        'ঘড়ঘড়ে আওয়াজে পড়ুন।',
    tip: 'গলার উপরের দিকে ঘড়ঘড়ে আওয়াজ করুন।',
    commonMistake: 'গইনকে বাংলা "গ"-র মতো মুখ দিয়ে পড়বেন না।',
    qaidaIndex: 18,
  ),
  MakhrajLetter(
    arabic: 'ف',
    banglaName: 'ফা',
    zoneId: 'shafatan',
    point: MakhrajPoint.lipsTeeth,
    makhrajArabic: 'الشَّفَتَان',
    makhrajBn: 'নিচের ঠোঁটের ভেতর, উপরের সামনের দাঁতের কিনারায়',
    description:
        'নিচের ঠোঁটের ভেতরের অংশ উপরের সামনের দাঁতের কিনারায় লাগিয়ে '
        '"ফ" উচ্চারণ করুন।',
    tip: 'নিচের ঠোঁটটা উপরের দাঁতের নিচে হালকা করে লাগান।',
    commonMistake: 'ফা-কে ইংরেজি F-এর মতো জোরে শ্বাস ছেড়ে পড়বেন না।',
    qaidaIndex: 19,
  ),
  MakhrajLetter(
    arabic: 'ق',
    banglaName: 'ক্বফ',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueBackDeep,
    makhrajArabic: 'أَقْصَى اللِّسَان',
    makhrajBn: 'জিভের গোড়া, নরম তালুর সাথে লাগিয়ে',
    description:
        'জিভের গোড়া নরম তালুর সাথে লাগিয়ে ভারী করে "ক্ব" উচ্চারণ করুন।',
    tip: 'জিভের গোড়াটা উপরে তুলে নরম তালুতে লাগান।',
    commonMistake: 'ক্বফকে কাফ (ك) বা গাফ পড়বেন না।',
    qaidaIndex: 20,
  ),
  MakhrajLetter(
    arabic: 'ك',
    banglaName: 'কাফ',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueBack,
    makhrajArabic: 'أَقْصَى اللِّسَان',
    makhrajBn: 'জিভের গোড়া, ক্বফের সামান্য সামনে',
    description:
        'জিভের গোড়া ক্বফের সামান্য সামনে রেখে "ক" উচ্চারণ করুন — '
        'নরম ও শক্ত তালুর মাঝামাঝি।',
    tip: 'ক্বফের জায়গা থেকে একটু সামনে সরালেই কাফ হয়।',
    commonMistake: 'কাফকে ক্বফ (ق)-র মতো ভারী করে পড়বেন না।',
    qaidaIndex: 21,
  ),
  MakhrajLetter(
    arabic: 'ل',
    banglaName: 'লাম',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueEdgeGums,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের সামনের কিনারা, উপরের সামনের দাঁতের মাড়িতে',
    description:
        'জিভের সামনের কিনারা উপরের সামনের দাঁতের মাড়িতে লাগিয়ে "ল" '
        'উচ্চারণ করুন।',
    tip: 'জিভের কিনারাটা দাঁতের মাড়িতে হালকা করে লাগান।',
    commonMistake: 'লামকে রা (ر) বা নূন (ن) পড়বেন না।',
    qaidaIndex: 22,
    imageAssets: ['assets/images/makhraj/makhraj_lam.jpg'],
  ),
  MakhrajLetter(
    arabic: 'م',
    banglaName: 'মীম',
    zoneId: 'shafatan',
    point: MakhrajPoint.lips,
    makhrajArabic: 'الشَّفَتَان',
    makhrajBn: 'দুই ঠোঁট বন্ধ করে — সাথে নাকের গুন্নাহ',
    description:
        'দুই ঠোঁট বন্ধ করে "ম" উচ্চারণ করুন — সাথে নাক থেকে গুন্নাহর '
        'আওয়াজ আসে।',
    tip: 'ঠোঁট বন্ধ করে নাকের আওয়াজটা শুনুন।',
    commonMistake: 'মীমের গুন্নাহ ছোট করবেন না।',
    qaidaIndex: 23,
  ),
  MakhrajLetter(
    arabic: 'ن',
    banglaName: 'নূন',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueTipGums,
    makhrajArabic: 'طَرَف اللِّسَان',
    makhrajBn: 'জিভের আগা, লামের জায়গার সামান্য সামনে — সাথে নাকের গুন্নাহ',
    description:
        'জিভের আগা উপরের সামনের দাঁতের মাড়িতে লাগিয়ে "ন" উচ্চারণ '
        'করুন — সাথে নাক থেকে গুন্নাহর আওয়াজ আসে।',
    tip: 'লামের জায়গা থেকে একটু সামনে সরালেই নূন হয়।',
    commonMistake: 'নূনের গুন্নাহ ছাড়া পড়বেন না।',
    qaidaIndex: 24,
  ),
  MakhrajLetter(
    arabic: 'ه',
    banglaName: 'হা',
    zoneId: 'halq',
    point: MakhrajPoint.throatDeep,
    makhrajArabic: 'أَقْصَى الْحَلْق',
    makhrajBn: 'গলার সবচেয়ে গভীর স্থান থেকে — হালকা করে',
    description:
        'হা (ه) গলার সবচেয়ে গভীর স্থান থেকে বের হয় — নরম শ্বাসের '
        'মতো হালকা করে পড়ুন। এটাই গলার সবচেয়ে গভীর হরফ।',
    tip: 'গলার নিচ থেকে হালকা শ্বাস ছাড়ুন — দীর্ঘশ্বাসের মতো।',
    commonMistake: 'ه-কে ح-র মতো ঘর্ষণ দিয়ে পড়বেন না — দুটো আলাদা হরফ।',
    qaidaIndex: 25,
  ),
  MakhrajLetter(
    arabic: 'ء',
    banglaName: 'হামযা',
    zoneId: 'halq',
    point: MakhrajPoint.throatDeep,
    makhrajArabic: 'أَقْصَى الْحَلْق',
    makhrajBn: 'গলার সবচেয়ে গভীর স্থান থেকে — শক্ত করে থেমে',
    description:
        'হামযা (ء) গলার সবচেয়ে গভীর স্থান থেকে বের হয় — গলা হঠাৎ '
        'বন্ধ করে থেমে আওয়াজ করুন।',
    tip: 'গলা এক মুহূর্ত বন্ধ করে তারপর ছাড়ুন — থেমে আওয়াজ হবে।',
    commonMistake: 'হামযাকে আলিফ (ا) পড়বেন না — হামযায় থামা আছে।',
    qaidaIndex: 26,
  ),
  MakhrajLetter(
    arabic: 'و',
    banglaName: 'ওয়াও',
    zoneId: 'shafatan',
    point: MakhrajPoint.lips,
    makhrajArabic: 'الشَّفَتَان',
    makhrajBn: 'দুই ঠোঁট গোল করে',
    description:
        'দুই ঠোঁট গোল করে "ও" উচ্চারণ করুন। মাদ্দের ওয়াও হলে মুখগহ্বর '
        'থেকে লম্বা করে টেনে পড়ুন।',
    tip: 'ঠোঁট দুটো ছোট গোল করে রাখুন।',
    commonMistake: 'ওয়াওকে বাংলা "ও"-র মতো সমতল করে পড়বেন না।',
    qaidaIndex: 27,
  ),
  MakhrajLetter(
    arabic: 'ي',
    banglaName: 'ইয়া',
    zoneId: 'lisan',
    point: MakhrajPoint.tongueMid,
    makhrajArabic: 'وَسَط اللِّسَان',
    makhrajBn: 'জিভের মাঝখান, তালুর সাথে লাগিয়ে',
    description:
        'জিভের মাঝখান তালুর সাথে লাগিয়ে "ই" উচ্চারণ করুন। মাদ্দের '
        'ইয়া হলে মুখগহ্বর থেকে লম্বা করে টেনে পড়ুন।',
    tip: 'জীম (ج)-র মতোই জায়গা, শুধু আওয়াজে ভিন্নতা।',
    commonMistake: 'ইয়াকে বাংলা "ই"-র মতো হালকা করে পড়বেন না।',
    qaidaIndex: 28,
  ),
];

/// একটা এলাকার সব হরফ।
List<MakhrajLetter> makhrajLettersOfZone(String zoneId) =>
    kMakhrajLetters.where((l) => l.zoneId == zoneId).toList();

/// হরফ দিয়ে খোঁজা (আরবি হরফ অনুযায়ী)।
MakhrajLetter? makhrajLetterByArabic(String arabic) {
  for (final l in kMakhrajLetters) {
    if (l.arabic == arabic) return l;
  }
  return null;
}

/// এলাকা দিয়ে খোঁজা।
MakhrajZone makhrajZoneById(String id) =>
    kMakhrajZones.firstWhere((z) => z.id == id, orElse: () => kMakhrajZones[1]);
