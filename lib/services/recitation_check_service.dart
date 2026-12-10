// তিলাওয়াত যাচাই — শব্দে শব্দে মেলানো (voice_check.py-এর পদ্ধতি)।
//
// ব্যবহারকারী তিলাওয়াত করলে ফোনের শোনা (আরবি locale) লেখায়
// রূপান্তর করে, সঠিক আয়াতের সাথে শব্দে শব্দে মেলানো হয়। প্রথম
// ভুল শব্দটাই ধরা হয় — একবারে একটা ভুল, প্রশংসা আগে, তারপর সংশোধন,
// তারপর সঠিক কারির অডিও।
//
// সৎ সীমা:
// - ফোনের শোনা আরবি হরফ মিলিয়ে ফেলতে পারে (যেমন হা/হা, ক্বফ/কাফ,
//   সীন/সোয়াদ) — তাই যাচাই সহায়ক মাত্র, শিক্ষকের যাচাই চূড়ান্ত।
// - মদ্দের দৈর্ঘ্য বা গুন্নাহর সময় মাপা যায় না — শুধু শব্দ মেলানো হয়।
// - শান্ত জায়গায় ধীরে, পরিষ্কার করে পড়লে সবচেয়ে ভালো মেলে।

/// যাচাইয়ের ফল — প্রথম ভুল শব্দটি।
class RecitationCheck {
  /// সব শব্দ মিলেছে কি না।
  final bool correct;

  /// ভুল শব্দের নম্বর (০ থেকে গোনা)। সঠিক হলে null।
  final int? wrongIndex;

  /// সঠিক শব্দ (আরবি লেখা)। সঠিক হলে null।
  final String? correctWord;

  /// শোনা শব্দ (আরবি লেখা)। বাদ পড়লে null।
  final String? heardWord;

  /// 'none' | 'different' | 'missing' | 'extra'।
  final String kind;

  const RecitationCheck({
    required this.correct,
    this.wrongIndex,
    this.correctWord,
    this.heardWord,
    required this.kind,
  });
}

/// মুখে বলার ও পর্দায় দেখানোর লেখা — আলাদা, কারণ মুখে বলার
/// লেখায় আরবি শব্দ থাকলে বাংলা কণ্ঠ তা পড়তে পারে না।
class RecitationFeedback {
  /// মুখে বলা হবে (শুধু বাংলা, আরবি শব্দ নেই)।
  final String spoken;

  /// পর্দায় দেখানো হবে (সঠিক ও শোনা আরবি শব্দসহ)।
  final String shown;

  const RecitationFeedback({required this.spoken, required this.shown});
}

/// আরবি লেখা স্বাভাবিক করা: হরকত (তাশকিল) ও টানা চিহ্ন তুলে ফেলা,
/// আলিফের রূপগুলো এক করা, তে-মারবুতা/ইয়া-মাকসুরা মেলানো।
/// শোনা লেখায় হরকত থাকে না, তাই সঠিক আয়াত থেকেও হরকত সরিয়ে
/// মেলাতে হয় — নাহলে একই শব্দও মিলবে না।
String normalizeArabic(String text) {
  var s = text;
  // হরকত: U+064B–U+0652, সুকুনের উপরের চিহ্ন U+0670, টানা চিহ্ন U+0640।
  s = s.replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '');
  // আলিফের সব রূপ -> আলিফ।
  s = s.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
  s = s.replaceAll('ة', 'ه');
  s = s.replaceAll('ى', 'ي');
  s = s.replaceAll('ؤ', 'و');
  s = s.replaceAll('ئ', 'ي');
  // আরবি হরফ ও ফাঁকা ছাড়া বাকি সব (বিরামচিহ্ন, সংখ্যা) ফাঁকা করা।
  s = s.replaceAll(RegExp(r'[^\u0621-\u064A\s]'), ' ');
  s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
  return s;
}

/// শোনা তিলাওয়াতকে সঠিক আয়াতের সাথে শব্দে শব্দে মেলানো।
/// প্রথম ভুল শব্দটাই ফেরানো হয় — একবারে একটা ভুল শেখানো হয়।
RecitationCheck checkRecitation({
  required String heard,
  required String correct,
}) {
  final correctWords = normalizeArabic(
    correct,
  ).split(' ').where((w) => w.isNotEmpty).toList();
  final heardWords = normalizeArabic(
    heard,
  ).split(' ').where((w) => w.isNotEmpty).toList();

  final shared = correctWords.length < heardWords.length
      ? correctWords.length
      : heardWords.length;
  for (var i = 0; i < shared; i++) {
    if (correctWords[i] != heardWords[i]) {
      return RecitationCheck(
        correct: false,
        wrongIndex: i,
        correctWord: correctWords[i],
        heardWord: heardWords[i],
        kind: 'different',
      );
    }
  }
  if (heardWords.length < correctWords.length) {
    return RecitationCheck(
      correct: false,
      wrongIndex: heardWords.length,
      correctWord: correctWords[heardWords.length],
      heardWord: null,
      kind: 'missing',
    );
  }
  if (heardWords.length > correctWords.length) {
    return RecitationCheck(
      correct: false,
      wrongIndex: correctWords.length,
      correctWord: null,
      heardWord: heardWords[correctWords.length],
      kind: 'extra',
    );
  }
  return const RecitationCheck(correct: true, kind: 'none');
}

String _bnDigits(int n) {
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  return n
      .toString()
      .split('')
      .map((d) => bn[int.parse(d)])
      .join();
}

/// আরবি হরফের বাংলা নাম — কায়দার পাঠ ১-এর নামের সাথে মিলিয়ে।
/// ভুলের কারণ (কেন) বোঝাতে ব্যবহার হয়।
const Map<String, String> _letterNamesBn = {
  'ا': 'আলিফ',
  'ب': 'বা',
  'ت': 'তা',
  'ث': 'ছা',
  'ج': 'জীম',
  'ح': 'হা',
  'خ': 'খা',
  'د': 'দাল',
  'ذ': 'যাল',
  'ر': 'রা',
  'ز': 'যা',
  'س': 'সীন',
  'ش': 'শীন',
  'ص': 'সোয়াদ',
  'ض': 'দ্বোয়াদ',
  'ط': 'তোয়া',
  'ظ': 'যোয়া',
  'ع': 'আইন',
  'غ': 'গইন',
  'ف': 'ফা',
  'ق': 'ক্বফ',
  'ك': 'কাফ',
  'ل': 'লাম',
  'م': 'মীম',
  'ن': 'নূন',
  'ه': 'হা',
  'و': 'ওয়াও',
  'ي': 'ইয়া',
};

/// সঠিক ও শোনা শব্দের প্রথম আলাদা হরফ জোড়া — কেন ভুল হলো বোঝাতে।
/// spoken-এ শুধু বাংলা (কণ্ঠে বলার জন্য), shown-এ আরবি হরফসহ।
/// হরফ না মিললে বা নাম না থাকলে null (তখন সাধারণ ব্যাখ্যা চলে)।
({String spoken, String shown})? _letterDiffWhy(
  String correct,
  String heard,
) {
  final c = correct.split('');
  final h = heard.split('');
  final n = c.length < h.length ? c.length : h.length;
  for (var i = 0; i < n; i++) {
    if (c[i] != h[i]) {
      final cName = _letterNamesBn[c[i]];
      final hName = _letterNamesBn[h[i]];
      if (cName == null || hName == null) return null;
      final shown =
          'সঠিক হরফ: ${c[i]} ($cName), শোনা হরফ: ${h[i]} ($hName)';
      if (cName == hName) {
        // ح/ه — দুটোর নামই "হা"; মাখরাজ দিয়ে আলাদা করা হয়
        // (কায়দার পাঠ ১: ح গলার মাঝখান থেকে, ه গলার নিচ থেকে)।
        final cPlace = c[i] == 'ح' ? 'গলার মাঝখানের' : 'গলার নিচের';
        final hPlace = h[i] == 'ح' ? 'গলার মাঝখানের' : 'গলার নিচের';
        return (
          spoken: '$cPlace হা আর $hPlace হা মিলে গেছে',
          shown: shown,
        );
      }
      return (spoken: '$cName আর $hName মিলে গেছে', shown: shown);
    }
  }
  return null;
}

/// ভুলের ব্যাখ্যা বাংলায়: কোথায় ভুল, কেন হলো, কীভাবে ঠিক করবে —
/// প্রশংসা আগে, তারপর একটা ভুল। মুখে বলার লেখায় আরবি শব্দ নেই।
RecitationFeedback recitationFeedback(RecitationCheck check) {
  const praise = 'মাশাআল্লাহ, খুব সুন্দর চেষ্টা করেছেন। ';
  if (check.correct) {
    return const RecitationFeedback(
      spoken: '$praiseআয়াতটি একদম সঠিক হয়েছে, আলহামদুলিল্লাহ।',
      shown: '$praiseআয়াতটি একদম সঠিক হয়েছে, আলহামদুলিল্লাহ।',
    );
  }
  final n = _bnDigits((check.wrongIndex ?? 0) + 1);
  switch (check.kind) {
    case 'different':
      // কেন: আসলেই কোন দুটো হরফ মিলে গেছে তা বের করা হয় — শুধু
      // "হরফটা মিলে গেছে" বলা হয় না। ফোনের শোনা ভুলও হতে পারে,
      // তাই "মনে হচ্ছে" বলে নম্রভাবে বলা হয়।
      final why =
          check.correctWord != null && check.heardWord != null
              ? _letterDiffWhy(check.correctWord!, check.heardWord!)
              : null;
      final whySpoken =
          why == null ? 'হয়তো হরফটা মিলে গেছে।' : 'মনে হচ্ছে ${why.spoken}।';
      final whyShown = why == null ? '' : '\n${why.shown}\n';
      return RecitationFeedback(
        spoken:
            '$praiseতবে $n নম্বর শব্দে একটু ভুল হয়েছে। $whySpoken '
            'সঠিক তিলাওয়াতটা শুনে আবার বলুন।',
        shown:
            '$praiseতবে $n নম্বর শব্দে একটু ভুল হয়েছে।\n'
            'সঠিক শব্দ: ${check.correctWord}\n'
            'আপনি বলেছেন: ${check.heardWord}\n'
            '$whyShown'
            'এবার সঠিক তিলাওয়াতটা শুনুন, তারপর আবার বলুন।',
      );
    case 'missing':
      return RecitationFeedback(
        spoken:
            '$praiseতবে $n নম্বর জায়গায় একটি শব্দ বাদ পড়েছে। শব্দটা '
            'যোগ করে আবার বলুন। এবার সঠিক তিলাওয়াতটা শুনুন।',
        shown:
            '$praiseতবে $n নম্বর জায়গায় একটি শব্দ বাদ পড়েছে।\n'
            'সঠিক শব্দ: ${check.correctWord}\n'
            'শব্দটা যোগ করে আবার বলুন। এবার সঠিক তিলাওয়াতটা শুনুন।',
      );
    default: // 'extra'
      return RecitationFeedback(
        spoken:
            '$praiseতবে $n নম্বর জায়গায় একটি বাড়তি শব্দ এসেছে। '
            'শব্দটা বাদ দিয়ে আবার বলুন। এবার সঠিক তিলাওয়াতটা শুনুন।',
        shown:
            '$praiseতবে $n নম্বর জায়গায় একটি বাড়তি শব্দ এসেছে।\n'
            'বাড়তি শব্দ: ${check.heardWord}\n'
            'শব্দটা বাদ দিয়ে আবার বলুন। এবার সঠিক তিলাওয়াতটা শুনুন।',
      );
  }
}
