// আজানের কণ্ঠ — একাধিক পেশাদার কণ্ঠ, প্রিভিউসহ।
//
// যাচাই করা হয়েছে ২০২৬-১২-০৮ (সবগুলো HTTP 200, audio/mpeg):
// - মক্কা / মদিনা / মিসর: https://praytimes.org/audio/sunni/Adhan-<নাম>.mp3
//   (PrayTimes.org-এর আজান অডিও পাতা; মক্কা ৩:২১, মদিনা ১:৩৬, মিসর ৩:০৩)
// - আল-আফাসি / তুর্কি: https://cdn.aladhan.com/audio/adhans/a9.mp3 (৪:১৭)
//   ও a2.mp3 (৩:৫৮) — Aladhan.com-এর "Download Adhans" পাতার লিংক
//   (a9 = "Yet Another Adhan by Mishary Rashid Alafasy",
//   a2 = "Adhan by Hafiz Mustafa Özcan from Turkey")।
// - ডিফল্ট: https://www.islamcan.com/audio/adhan/azan1.mp3 (২:১৩)
//   ও ব্যাকআপ azan2.mp3 (৩:০৬) — আগের থেকেই ব্যবহৃত হচ্ছে।
//
// নোটিফিকেশনের আজানের শব্দ আলাদা: নোটিফিকেশনের শব্দ ফোনের ভেতরে
// (res/raw/adhan.mp3) থাকতে হয়, তাই নোটিফিকেশনে বান্ডেল করা আজানই
// বাজবে; এখানকার কণ্ঠ অ্যাপ খুলে শোনা / প্রিভিউয়ের জন্য।
//
// কারী মোহাম্মদ ওবায়দুল্লাহ (রহ.) — পরিচয় যাচাই করা:
// ১৯৪৪ সালে চট্টগ্রামের রাঙ্গুনিয়ায় জন্ম; ১৯৬২–২০০৬ ঢাকার চকবাজার
// শাহী জামে মসজিদের খতিব; বাংলাদেশ বেতার ও বিটিভির নিয়মিত কারী —
// তাঁর রেকর্ড করা আজান দশকের পর দশক ধরে বেতার/টিভিতে প্রচারিত হয়েছে
// ("ঢাকা রেডিও আজান", "আজানের পাখি"); ২০১৬ সালের ২০ ডিসেম্বর
// ইন্তেকাল করেন। অডিও যাচাই করা হয়েছে ২০২৬-১২-০৯:
// - উৎস: archive.org আইটেম best-azan-of-bangladesh-television —
//   শিরোনাম "Azan- Bangladesh Television Qari Obaidullah", নির্মাতা
//   "Bangladesh Television", বর্ণনা "Full Audio Format of Bangladesh
//   Television Azan"। সরাসরি MP3 (৭,৪৮১,৩৯৭ বাইট, ১৯২ kbps,
//   ৪৪.১ kHz, স্টেরিও) ডাউনলোড করে ffprobe দিয়ে যাচাই করা হয়েছে।
// - সময়কাল ৫:১২ (৩১১.৭ সেকেন্ড) — পুরো সংস্করণ; ব্যবহারকারীর
//   পাঠানো YouTube ভিডিও (E1T4Y1UNkac, Shotto Prokash Media,
//   ২০১৮-০৪-২৪, "বিশ্বের সেরা আজান || ক্বারী ওবায়দুল্লাহ", বিবরণে
//   "Radio Azan By Qari Obaidullah... Btv Azan Bangladesh") একই
//   বিটিভি আজানের ৩:১৪-এর ছাঁটা সংস্করণ। দুটোই একই কণ্ঠ/সুরের
//   বিখ্যাত বিটিভি আজান; archive.org সংস্করণটাই পুরো অডিও।
// - সতর্কতা: archive.org আপলোডকারী ব্যক্তিগত ব্যবহারকারী
//   (অফিসিয়াল বিটিভি আপলোড নয়); লাইসেন্স উল্লেখ নেই। ব্যবহারকারী
//   সুর শুনে ভিন্ন মনে করলে তাঁর নিজের অডিও ফাইল দিয়ে বদলে দেওয়া
//   হবে — অনুমান করে কোনো সুর বসানো হয়নি।
class AdhanVoice {
  final String id;
  final String banglaName;
  final String style;
  final String durationBn;
  final String source;
  final String url;
  final String? backupUrl;

  /// false হলে অডিও এখনো নেই — প্রিভিউ/বাছাই করা যাবে না।
  final bool available;
  final String? comingSoonNote;

  const AdhanVoice({
    required this.id,
    required this.banglaName,
    required this.style,
    required this.durationBn,
    required this.source,
    required this.url,
    this.backupUrl,
    this.available = true,
    this.comingSoonNote,
  });
}

const List<AdhanVoice> kAdhanVoices = [
  AdhanVoice(
    id: 'default',
    banglaName: 'বর্তমান আজান (ডিফল্ট)',
    style: 'আগের থেকেই অ্যাপে চলছে',
    durationBn: '২:১৩',
    source: 'islamcan.com',
    url: 'https://www.islamcan.com/audio/adhan/azan1.mp3',
    backupUrl: 'https://www.islamcan.com/audio/adhan/azan2.mp3',
  ),
  AdhanVoice(
    id: 'makkah',
    banglaName: 'মক্কা — হারাম শরিফ ধাঁচ',
    style: 'মক্কার আজানের সুর',
    durationBn: '৩:২১',
    source: 'praytimes.org',
    url: 'https://praytimes.org/audio/sunni/Adhan-Makkah.mp3',
  ),
  AdhanVoice(
    id: 'madinah',
    banglaName: 'মদিনা ধাঁচ',
    style: 'মদিনার আজানের সুর',
    durationBn: '১:৩৬',
    source: 'praytimes.org',
    url: 'https://praytimes.org/audio/sunni/Adhan-Madinah.mp3',
  ),
  AdhanVoice(
    id: 'alafasy',
    banglaName: 'মিশারি রাশিদ আল-আফাসি',
    style: 'বিশ্ববিখ্যাত কারির আজান',
    durationBn: '৪:১৭',
    source: 'aladhan.com',
    url: 'https://cdn.aladhan.com/audio/adhans/a9.mp3',
  ),
  AdhanVoice(
    id: 'egypt',
    banglaName: 'মিসরীয় ধাঁচ',
    style: 'মিসরের আজানের সুর',
    durationBn: '৩:০৩',
    source: 'praytimes.org',
    url: 'https://praytimes.org/audio/sunni/Adhan-Egypt.mp3',
  ),
  AdhanVoice(
    id: 'turkey',
    banglaName: 'তুর্কি ধাঁচ — হাফিজ মুস্তাফা ওজজান',
    style: 'তুরস্কের আজানের সুর',
    durationBn: '৩:৫৮',
    source: 'aladhan.com',
    url: 'https://cdn.aladhan.com/audio/adhans/a2.mp3',
  ),
  AdhanVoice(
    id: 'ubaidullah',
    banglaName: 'কারী মোহাম্মদ ওবায়দুল্লাহ (রহ.) — রেডিও আজান',
    style: 'ঢাকা রেডিও / বিটিভি আজান — "আজানের পাখি"',
    durationBn: '৫:১২',
    source: 'archive.org',
    url:
        'https://archive.org/download/best-azan-of-bangladesh-television/best%20azan%20of%20bangladesh%20television.mp3',
  ),
];

class AdhanVoices {
  static AdhanVoice? byId(String id) {
    for (final v in kAdhanVoices) {
      if (v.id == id) return v;
    }
    return null;
  }

  static List<AdhanVoice> get available =>
      kAdhanVoices.where((v) => v.available).toList();
}
