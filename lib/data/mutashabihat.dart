/// Mutashabihat — well-known similar verses that hifz students often
/// mix up (মুতাশাবিহাত: একই রকম আয়াত).
///
/// STARTER LIST — teacher to review and expand.
/// Every pair below was verified live against AlQuran Cloud
/// (GET /v1/ayah/{surah}:{ayah}) on 2026-12-08: the shared words shown
/// in [sharedWords] are the real opening/ending words of both ayahs.
/// Nothing here is invented; the list is deliberately small so the
/// teacher can check each pair and add more with confidence.
class MutashabihatPair {
  /// First verse: surah number, ayah number.
  final int surahA;
  final int ayahA;

  /// Second verse: surah number, ayah number.
  final int surahB;
  final int ayahB;

  /// The words both ayahs share (Bangla transliteration, as printed).
  final String sharedWords;

  /// One-line Bangla warning for the student.
  final String warning;

  const MutashabihatPair({
    required this.surahA,
    required this.ayahA,
    required this.surahB,
    required this.ayahB,
    required this.sharedWords,
    required this.warning,
  });

  /// "surah:ayah" keys for quick lookup.
  String get keyA => '$surahA:$ayahA';
  String get keyB => '$surahB:$ayahB';

  bool matches(int surah, int ayah) =>
      (surah == surahA && ayah == ayahA) ||
      (surah == surahB && ayah == ayahB);

  /// The other verse of the pair, for [surah]:[ayah].
  (int, int) other(int surah, int ayah) =>
      (surah == surahA && ayah == ayahA)
          ? (surahB, ayahB)
          : (surahA, ayahA);
}

const List<MutashabihatPair> kMutashabihat = [
  MutashabihatPair(
    surahA: 2,
    ayahA: 47,
    surahB: 2,
    ayahB: 122,
    sharedWords: 'ইয়া বানি ইসরাঈল… (দুই আয়াতের শুরু হুবহু এক)',
    warning: 'একই সূরায় দুই জায়গায় একই আয়াত — পরের অংশটা মিলিয়ে ফেলবেন না।',
  ),
  MutashabihatPair(
    surahA: 2,
    ayahA: 134,
    surahB: 2,
    ayahB: 141,
    sharedWords: 'তিলকা উম্মাতুন কাদ খালাত… (দুই আয়াত হুবহু এক)',
    warning: 'একই সূরায় দুই জায়গায় একই আয়াত — কোনটা কোথায়, মনে রাখুন।',
  ),
  MutashabihatPair(
    surahA: 2,
    ayahA: 2,
    surahB: 32,
    ayahB: 2,
    sharedWords: 'লা রাইবা ফিহি (দুই আয়াতেই আছে)',
    warning: 'শুরুটা আলাদা — একটায় "যালিকাল কিতাব", আরেকটায় "তানযিলুল কিতাব"।',
  ),
  MutashabihatPair(
    surahA: 26,
    ayahA: 108,
    surahB: 26,
    ayahB: 110,
    sharedWords: 'ফাত্তাকুল্লাহা ওয়া আতিউন (দুই আয়াত হুবহু এক)',
    warning: 'সূরা আশ-শুআরায় এই বাক্যটা বারবার আসে — কোন নবির কথায় কোনটা, খেয়াল রাখুন।',
  ),
  MutashabihatPair(
    surahA: 11,
    ayahA: 25,
    surahB: 71,
    ayahB: 1,
    sharedWords: 'আরসালনা নুহান ইলা কাউমিহি (নূহ আ.-এর কাহিনির শুরু)',
    warning: 'শুরুটা প্রায় একই — একটায় "ওয়া লাকাদ", আরেকটায় "ইন্না"।',
  ),
  MutashabihatPair(
    surahA: 2,
    ayahA: 62,
    surahB: 2,
    ayahB: 112,
    sharedWords: 'ওয়ালা খাওফুন আলাইহিম ওয়া লা হুম ইয়াহযানুন (দুই আয়াতের শেষ এক)',
    warning: 'শেষ একই, কিন্তু শুরু আলাদা — শুরুটা মনে রাখলেই ভুল হবে না।',
  ),
  MutashabihatPair(
    surahA: 55,
    ayahA: 13,
    surahB: 55,
    ayahB: 16,
    sharedWords: 'ফাবি আইয়্যি আলা-ই রাব্বিকুমা তুকাযযিবান (একই আয়াত বারবার)',
    warning: 'সূরা আর-রহমানে এই আয়াতটা অনেকবার আসে — কোনটার পর কোনটা, গুনে গুনে পড়ুন।',
  ),
];

/// The mutashabihat note for [surah]:[ayah], or null if this ayah
/// is not in the starter list.
MutashabihatPair? mutashabihatFor(int surah, int ayah) {
  for (final pair in kMutashabihat) {
    if (pair.matches(surah, ayah)) return pair;
  }
  return null;
}
