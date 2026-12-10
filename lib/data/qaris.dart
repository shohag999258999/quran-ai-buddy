/// The 20 reciters offered in the qari picker.
/// `id` is the exact AlQuran Cloud audio edition identifier.
/// Verified live on 2026-12-08/09 against
/// https://api.alquran.cloud/v1/edition/format/audio (190 audio editions)
/// and /v1/surah/112/{id} for each one below:
/// - all 20 have per-ayah audio (the app plays ayah by ayah);
/// - the first ayah MP3 of each returns HTTP 200 audio/mpeg
///   (cdn.islamic.network — bitrates vary: 48/64/128/192 kbps,
///   the app always uses the API-provided exact URL).
/// - 148 other Arabic editions were checked too: they only have
///   whole-surah audio (audio-surah/…), so they CANNOT be used for
///   ayah-by-ayah playback and are NOT in this list (e.g.
///   ar.abdulbasitmujawwad, ar.abdullahawadaljuhani, ar.adilkalbani).
/// - Saad Al-Ghamdi and Bandar Balila are NOT in AlQuran Cloud at all.
/// Order: most-listened first (user's rule).
/// Names are the API's englishName, with Bangla spellings by the
/// translator (teacher to confirm spellings on the phone).
class Qari {
  final String id;
  final String nameBn;
  final String nameEn;

  const Qari({required this.id, required this.nameBn, required this.nameEn});
}

const List<Qari> kQaris = [
  Qari(id: 'ar.alafasy', nameBn: 'মিশারি রশিদ আল-আফাসি', nameEn: 'Mishary Rashid Alafasy'),
  Qari(id: 'ar.abdulbasitmurattal', nameBn: 'আব্দুল বাসিত (মুরাত্তাল)', nameEn: 'Abdul Basit'),
  Qari(id: 'ar.husary', nameBn: 'মাহমুদ খলিল আল-হুসারি', nameEn: 'Mahmoud Khalil Al-Husary'),
  Qari(id: 'ar.minshawi', nameBn: 'মুহাম্মদ সিদ্দিক আল-মিনশাওয়ি', nameEn: 'Mohamed Siddiq El-Minshawi'),
  Qari(id: 'ar.mahermuaiqly', nameBn: 'মাহের আল-মুআইকলি', nameEn: 'Maher Al Muaiqly'),
  Qari(id: 'ar.hudhaify', nameBn: 'আলি আল-হুযাইফি', nameEn: 'Ali Al-Hudhaify'),
  Qari(id: 'ar.saoodshuraym', nameBn: 'সাউদ আশ-শুরাইম', nameEn: 'Saood ash-Shuraym'),
  Qari(id: 'ar.abdullahbasfar', nameBn: 'আব্দুল্লাহ বাসফার', nameEn: 'Abdullah Basfar'),
  // --- ২০২৬-১২-০৯: আরও ১২ জন (ধাপ ২ ব্যাচ ১) — সব যাচাই করা ---
  Qari(id: 'ar.abdurrahmaansudais', nameBn: 'আব্দুর রহমান আস-সুদাইস', nameEn: 'Abdurrahmaan As-Sudais'),
  Qari(id: 'ar.minshawimujawwad', nameBn: 'মুহাম্মদ সিদ্দিক আল-মিনশাওয়ি (মুজাওওয়াদ)', nameEn: 'Mohamed Siddiq El-Minshawi (Mujawwad)'),
  Qari(id: 'ar.husarymujawwad', nameBn: 'মাহমুদ খলিল আল-হুসারি (মুজাওওয়াদ)', nameEn: 'Mahmoud Khalil Al-Husary (Mujawwad)'),
  Qari(id: 'ar.ahmedajamy', nameBn: 'আহমদ ইবনে আলি আল-আজামি', nameEn: 'Ahmed ibn Ali al-Ajamy'),
  Qari(id: 'ar.shaatree', nameBn: 'আবু বকর আশ-শাত্রি', nameEn: 'Abu Bakr Ash-Shaatree'),
  Qari(id: 'ar.hanirifai', nameBn: 'হানি আর-রিফায়ি', nameEn: 'Hani Rifai'),
  Qari(id: 'ar.muhammadayyoub', nameBn: 'মুহাম্মদ আইয়ুব', nameEn: 'Muhammad Ayyoub'),
  Qari(id: 'ar.muhammadjibreel', nameBn: 'মুহাম্মদ জিবরিল', nameEn: 'Muhammad Jibreel'),
  Qari(id: 'ar.ibrahimakhbar', nameBn: 'ইবরাহিম আল-আখদার', nameEn: 'Ibrahim Akhdar'),
  Qari(id: 'ar.aymanswoaid', nameBn: 'আয়মান সোয়াইদ', nameEn: 'Ayman Sowaid'),
  Qari(id: 'ar.abdulsamad', nameBn: 'আব্দুল বাসিত আব্দুস-সামাদ', nameEn: 'Abdul Samad'),
  Qari(id: 'ar.parhizgar', nameBn: 'শাহরিয়ার পারহিজগার', nameEn: 'Shahriar Parhizgar'),
];

Qari qariById(String id) =>
    kQaris.firstWhere((q) => q.id == id, orElse: () => kQaris.first);
