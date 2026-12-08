/// Waqf signs — the stop/pause marks printed in the Mushaf (ওয়াকফের চিহ্ন).
///
/// Standard tajwid knowledge, as taught in Noorani Qaida and Mushaf
/// reading: each sign tells the reader whether to stop, continue, or
/// choose. Kept short and simple, in Bangla. The teacher reviews this
/// list before students rely on it.
class WaqfSign {
  /// The sign as printed in the Mushaf.
  final String sign;

  /// Bangla name of the sign.
  final String name;

  /// What the student should do — one simple Bangla line.
  final String meaning;

  const WaqfSign({
    required this.sign,
    required this.name,
    required this.meaning,
  });
}

const List<WaqfSign> kWaqfSigns = [
  WaqfSign(
    sign: 'م',
    name: 'ওয়াকফে লাযিম',
    meaning: 'এখানে থামতেই হবে — না থামলে অর্থ বদলে যেতে পারে।',
  ),
  WaqfSign(
    sign: 'ط',
    name: 'ওয়াকফে মুতলাক',
    meaning: 'থামা ভালো — থেমে নতুন করে শুরু করুন।',
  ),
  WaqfSign(
    sign: 'ج',
    name: 'ওয়াকফে জায়েয',
    meaning: 'থামতেও পারেন, চালিয়েও যেতে পারেন — দুটোই ঠিক।',
  ),
  WaqfSign(
    sign: 'ز',
    name: 'ওয়াকফে মুজাওয়ায',
    meaning: 'থামা যায়, তবে না থেমে চালিয়ে যাওয়া ভালো।',
  ),
  WaqfSign(
    sign: 'ص',
    name: 'ওয়াকফে মুরাখখাস',
    meaning: 'শুধু নিশ্বাস ফুরিয়ে গেলে থামবেন, নইলে চালিয়ে যান।',
  ),
  WaqfSign(
    sign: 'ق',
    name: 'ক্বিলা আলাইহিল ওয়াকফ',
    meaning: 'কেউ কেউ বলেন এখানে থামা যায় — থামলে ভালো।',
  ),
  WaqfSign(
    sign: 'لا',
    name: 'লা তাকিফ',
    meaning: 'এখানে থামবেন না — থামলে অর্থ অসম্পূর্ণ থাকে।',
  ),
  WaqfSign(
    sign: '∴',
    name: 'ওয়াকফে মুআনাকা',
    meaning: 'দুই জায়গার একটায় থামবেন — দুটোতেই থামবেন না।',
  ),
];
