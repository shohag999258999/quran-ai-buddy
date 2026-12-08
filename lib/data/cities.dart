/// Cities for the prayer-times picker. Dhaka is the default.
/// `nameEn`/`country` are sent to Aladhan exactly as written here;
/// `timeZone` is used to schedule adhan/reminder notifications in the
/// city's local time.
class CityInfo {
  final String nameBn;
  final String nameEn;
  final String country;
  final String timeZone;

  const CityInfo({
    required this.nameBn,
    required this.nameEn,
    required this.country,
    required this.timeZone,
  });
}

const List<CityInfo> kCities = [
  // Bangladesh (11 cities)
  CityInfo(nameBn: 'ঢাকা', nameEn: 'Dhaka', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'গাজীপুর', nameEn: 'Gazipur', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'চট্টগ্রাম', nameEn: 'Chittagong', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'সিলেট', nameEn: 'Sylhet', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'খুলনা', nameEn: 'Khulna', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'রাজশাহী', nameEn: 'Rajshahi', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'বরিশাল', nameEn: 'Barisal', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'রংপুর', nameEn: 'Rangpur', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'ময়মনসিংহ', nameEn: 'Mymensingh', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'কুমিল্লা', nameEn: 'Cumilla', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  CityInfo(nameBn: 'নারায়ণগঞ্জ', nameEn: 'Narayanganj', country: 'Bangladesh', timeZone: 'Asia/Dhaka'),
  // Malaysia & Singapore
  CityInfo(nameBn: 'কুয়ালালামপুর', nameEn: 'Kuala Lumpur', country: 'Malaysia', timeZone: 'Asia/Kuala_Lumpur'),
  CityInfo(nameBn: 'সিঙ্গাপুর', nameEn: 'Singapore', country: 'Singapore', timeZone: 'Asia/Singapore'),
  // Gulf countries
  CityInfo(nameBn: 'জেদ্দা', nameEn: 'Jeddah', country: 'Saudi Arabia', timeZone: 'Asia/Riyadh'),
  CityInfo(nameBn: 'মক্কা', nameEn: 'Makkah', country: 'Saudi Arabia', timeZone: 'Asia/Riyadh'),
  CityInfo(nameBn: 'মদিনা', nameEn: 'Madinah', country: 'Saudi Arabia', timeZone: 'Asia/Riyadh'),
  CityInfo(nameBn: 'রিয়াদ', nameEn: 'Riyadh', country: 'Saudi Arabia', timeZone: 'Asia/Riyadh'),
  CityInfo(nameBn: 'দাম্মাম', nameEn: 'Dammam', country: 'Saudi Arabia', timeZone: 'Asia/Riyadh'),
  CityInfo(nameBn: 'দোহা', nameEn: 'Doha', country: 'Qatar', timeZone: 'Asia/Qatar'),
  CityInfo(nameBn: 'দুবাই', nameEn: 'Dubai', country: 'United Arab Emirates', timeZone: 'Asia/Dubai'),
  CityInfo(nameBn: 'আবুধাবি', nameEn: 'Abu Dhabi', country: 'United Arab Emirates', timeZone: 'Asia/Dubai'),
  CityInfo(nameBn: 'মাসকাট', nameEn: 'Muscat', country: 'Oman', timeZone: 'Asia/Muscat'),
  CityInfo(nameBn: 'কুয়েত সিটি', nameEn: 'Kuwait City', country: 'Kuwait', timeZone: 'Asia/Kuwait'),
];

CityInfo cityByEnglishName(String nameEn) =>
    kCities.firstWhere((c) => c.nameEn == nameEn, orElse: () => kCities.first);
