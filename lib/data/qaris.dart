/// The 8 reciters offered in the qari picker.
/// `id` is the exact AlQuran Cloud audio edition identifier.
/// Verified live on 2026-12-08 against
/// https://api.alquran.cloud/v1/edition/format/audio (190 audio editions):
/// all 8 identifiers below exist in that list.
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
];

Qari qariById(String id) =>
    kQaris.firstWhere((q) => q.id == id, orElse: () => kQaris.first);
