import 'dart:math' as math;

/// বাংলাদেশের ৬৪ জেলার নাম ও অক্ষাংশ-দ্রাঘিমা।
///
/// উৎস: Bangladesh Geocode (nuhil/bangladesh-geocode, MIT লাইসেন্স) —
/// বাংলাদেশ পরিসংখ্যান ব্যুরোর (BBS) জিওকোড + জেলা প্রশাসকের কার্যালয়ের
/// স্থানাঙ্ক; যাচাই করা হয়েছে ২০২৬-১২-০৯ (৬৪টি জেলা, সবগুলোতে lat/lon আছে)।
/// অন্য কোনো অ্যাপের ডেটাবেস থেকে কপি করা হয়নি।
/// জেলার নাম Aladhan API-তে শহরের নাম হিসেবে পাঠানো হয় (timingsByCity)।
class DistrictInfo {
  final String nameBn;
  final String nameEn;
  final String divisionBn;
  final String divisionEn;
  final double latitude;
  final double longitude;

  const DistrictInfo({
    required this.nameBn,
    required this.nameEn,
    required this.divisionBn,
    required this.divisionEn,
    required this.latitude,
    required this.longitude,
  });
}

const List<DistrictInfo> kDistricts = [
  DistrictInfo(nameBn: 'কক্সবাজার', nameEn: "Cox's Bazar", divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 21.44315751, longitude: 91.97381741),
  DistrictInfo(nameBn: 'কিশোরগঞ্জ', nameEn: 'Kishoreganj', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 24.444937, longitude: 90.776575),
  DistrictInfo(nameBn: 'কুমিল্লা', nameEn: 'Cumilla', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 23.4682747, longitude: 91.1788135),
  DistrictInfo(nameBn: 'কুষ্টিয়া', nameEn: 'Kushtia', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 23.901258, longitude: 89.120482),
  DistrictInfo(nameBn: 'কুড়িগ্রাম', nameEn: 'Kurigram', divisionBn: 'রংপুর', divisionEn: 'Rangpur', latitude: 25.805445, longitude: 89.636174),
  DistrictInfo(nameBn: 'খাগড়াছড়ি', nameEn: 'Khagrachhari', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 23.119285, longitude: 91.984663),
  DistrictInfo(nameBn: 'খুলনা', nameEn: 'Khulna', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 22.815774, longitude: 89.568679),
  DistrictInfo(nameBn: 'গাইবান্ধা', nameEn: 'Gaibandha', divisionBn: 'রংপুর', divisionEn: 'Rangpur', latitude: 25.328751, longitude: 89.528088),
  DistrictInfo(nameBn: 'গাজীপুর', nameEn: 'Gazipur', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 24.0022858, longitude: 90.4264283),
  DistrictInfo(nameBn: 'গোপালগঞ্জ', nameEn: 'Gopalganj', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.0050857, longitude: 89.8266059),
  DistrictInfo(nameBn: 'চট্টগ্রাম', nameEn: 'Chattogram', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 22.335109, longitude: 91.834073),
  DistrictInfo(nameBn: 'চাঁদপুর', nameEn: 'Chandpur', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 23.2332585, longitude: 90.6712912),
  DistrictInfo(nameBn: 'চাঁপাইনবাবগঞ্জ', nameEn: 'Chapainababganj', divisionBn: 'রাজশাহী', divisionEn: 'Rajshahi', latitude: 24.5965034, longitude: 88.2775122),
  DistrictInfo(nameBn: 'চুয়াডাঙ্গা', nameEn: 'Chuadanga', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 23.6401961, longitude: 88.841841),
  DistrictInfo(nameBn: 'জামালপুর', nameEn: 'Jamalpur', divisionBn: 'ময়মনসিংহ', divisionEn: 'Mymensingh', latitude: 24.937533, longitude: 89.937775),
  DistrictInfo(nameBn: 'জয়পুরহাট', nameEn: 'Joypurhat', divisionBn: 'রাজশাহী', divisionEn: 'Rajshahi', latitude: 25.09636876, longitude: 89.04004280),
  DistrictInfo(nameBn: 'ঝালকাঠি', nameEn: 'Jhalokati', divisionBn: 'বরিশাল', divisionEn: 'Barishal', latitude: 22.6422689, longitude: 90.2003932),
  DistrictInfo(nameBn: 'ঝিনাইদহ', nameEn: 'Jhenaidah', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 23.5448176, longitude: 89.1539213),
  DistrictInfo(nameBn: 'টাঙ্গাইল', nameEn: 'Tangail', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 24.264145, longitude: 89.918029),
  DistrictInfo(nameBn: 'ঠাকুরগাঁও', nameEn: 'Thakurgaon', divisionBn: 'রংপুর', divisionEn: 'Rangpur', latitude: 26.0336945, longitude: 88.4616834),
  DistrictInfo(nameBn: 'ঢাকা', nameEn: 'Dhaka', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.7115253, longitude: 90.4111451),
  DistrictInfo(nameBn: 'দিনাজপুর', nameEn: 'Dinajpur', divisionBn: 'রংপুর', divisionEn: 'Rangpur', latitude: 25.6217061, longitude: 88.6354504),
  DistrictInfo(nameBn: 'নওগাঁ', nameEn: 'Naogaon', divisionBn: 'রাজশাহী', divisionEn: 'Rajshahi', latitude: 24.83256191, longitude: 88.92485205),
  DistrictInfo(nameBn: 'নড়াইল', nameEn: 'Narail', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 23.172534, longitude: 89.512672),
  DistrictInfo(nameBn: 'নরসিংদী', nameEn: 'Narsingdi', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.932233, longitude: 90.71541),
  DistrictInfo(nameBn: 'নাটোর', nameEn: 'Natore', divisionBn: 'রাজশাহী', divisionEn: 'Rajshahi', latitude: 24.420556, longitude: 89.000282),
  DistrictInfo(nameBn: 'নারায়ণগঞ্জ', nameEn: 'Narayanganj', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.63366, longitude: 90.496482),
  DistrictInfo(nameBn: 'নীলফামারী', nameEn: 'Nilphamari', divisionBn: 'রংপুর', divisionEn: 'Rangpur', latitude: 25.931794, longitude: 88.856006),
  DistrictInfo(nameBn: 'নেত্রকোণা', nameEn: 'Netrakona', divisionBn: 'ময়মনসিংহ', divisionEn: 'Mymensingh', latitude: 24.870955, longitude: 90.727887),
  DistrictInfo(nameBn: 'নোয়াখালী', nameEn: 'Noakhali', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 22.869563, longitude: 91.099398),
  DistrictInfo(nameBn: 'পঞ্চগড়', nameEn: 'Panchagarh', divisionBn: 'রংপুর', divisionEn: 'Rangpur', latitude: 26.3411, longitude: 88.5541606),
  DistrictInfo(nameBn: 'পটুয়াখালী', nameEn: 'Patuakhali', divisionBn: 'বরিশাল', divisionEn: 'Barishal', latitude: 22.3596316, longitude: 90.3298712),
  DistrictInfo(nameBn: 'পাবনা', nameEn: 'Pabna', divisionBn: 'রাজশাহী', divisionEn: 'Rajshahi', latitude: 23.998524, longitude: 89.233645),
  DistrictInfo(nameBn: 'পিরোজপুর', nameEn: 'Pirojpur', divisionBn: 'বরিশাল', divisionEn: 'Barishal', latitude: 22.5781398, longitude: 89.9983909),
  DistrictInfo(nameBn: 'ফরিদপুর', nameEn: 'Faridpur', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.6070822, longitude: 89.8429406),
  DistrictInfo(nameBn: 'ফেনী', nameEn: 'Feni', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 23.023231, longitude: 91.3840844),
  DistrictInfo(nameBn: 'বগুড়া', nameEn: 'Bogura', divisionBn: 'রাজশাহী', divisionEn: 'Rajshahi', latitude: 24.8465228, longitude: 89.377755),
  DistrictInfo(nameBn: 'বরগুনা', nameEn: 'Barguna', divisionBn: 'বরিশাল', divisionEn: 'Barishal', latitude: 22.159182, longitude: 90.125581),
  DistrictInfo(nameBn: 'বরিশাল', nameEn: 'Barishal', divisionBn: 'বরিশাল', divisionEn: 'Barishal', latitude: 22.7004179, longitude: 90.3731568),
  DistrictInfo(nameBn: 'বাগেরহাট', nameEn: 'Bagerhat', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 22.651568, longitude: 89.785938),
  DistrictInfo(nameBn: 'বান্দরবান', nameEn: 'Bandarban', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 22.1953275, longitude: 92.2183773),
  DistrictInfo(nameBn: 'ব্রাহ্মণবাড়িয়া', nameEn: 'Brahmanbaria', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 23.9570904, longitude: 91.1119286),
  DistrictInfo(nameBn: 'ভোলা', nameEn: 'Bhola', divisionBn: 'বরিশাল', divisionEn: 'Barishal', latitude: 22.685923, longitude: 90.648179),
  DistrictInfo(nameBn: 'মাগুরা', nameEn: 'Magura', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 23.487337, longitude: 89.419956),
  DistrictInfo(nameBn: 'মাদারীপুর', nameEn: 'Madaripur', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.164102, longitude: 90.1896805),
  DistrictInfo(nameBn: 'মানিকগঞ্জ', nameEn: 'Manikganj', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.8602262, longitude: 90.0018293),
  DistrictInfo(nameBn: 'মুন্সিগঞ্জ', nameEn: 'Munshiganj', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.5435742, longitude: 90.5354327),
  DistrictInfo(nameBn: 'মেহেরপুর', nameEn: 'Meherpur', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 23.762213, longitude: 88.631821),
  DistrictInfo(nameBn: 'মৌলভীবাজার', nameEn: 'Moulvibazar', divisionBn: 'সিলেট', divisionEn: 'Sylhet', latitude: 24.482934, longitude: 91.777417),
  DistrictInfo(nameBn: 'ময়মনসিংহ', nameEn: 'Mymensingh', divisionBn: 'ময়মনসিংহ', divisionEn: 'Mymensingh', latitude: 24.7465670, longitude: 90.4072093),
  DistrictInfo(nameBn: 'যশোর', nameEn: 'Jashore', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 23.16643, longitude: 89.2081126),
  DistrictInfo(nameBn: 'রংপুর', nameEn: 'Rangpur', divisionBn: 'রংপুর', divisionEn: 'Rangpur', latitude: 25.7558096, longitude: 89.244462),
  DistrictInfo(nameBn: 'রাঙ্গামাটি', nameEn: 'Rangamati', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 22.65561018, longitude: 92.17541121),
  DistrictInfo(nameBn: 'রাজবাড়ী', nameEn: 'Rajbari', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.7574305, longitude: 89.6444665),
  DistrictInfo(nameBn: 'রাজশাহী', nameEn: 'Rajshahi', divisionBn: 'রাজশাহী', divisionEn: 'Rajshahi', latitude: 24.37230298, longitude: 88.56307623),
  DistrictInfo(nameBn: 'লক্ষ্মীপুর', nameEn: 'Lakshmipur', divisionBn: 'চট্টগ্রাম', divisionEn: 'Chattogram', latitude: 22.942477, longitude: 90.841184),
  DistrictInfo(nameBn: 'লালমনিরহাট', nameEn: 'Lalmonirhat', divisionBn: 'রংপুর', divisionEn: 'Rangpur', latitude: 25.9165451, longitude: 89.4532409),
  DistrictInfo(nameBn: 'শরীয়তপুর', nameEn: 'Shariatpur', divisionBn: 'ঢাকা', divisionEn: 'Dhaka', latitude: 23.2060195, longitude: 90.3477725),
  DistrictInfo(nameBn: 'শেরপুর', nameEn: 'Sherpur', divisionBn: 'ময়মনসিংহ', divisionEn: 'Mymensingh', latitude: 25.0204933, longitude: 90.0152966),
  DistrictInfo(nameBn: 'সাতক্ষীরা', nameEn: 'Satkhira', divisionBn: 'খুলনা', divisionEn: 'Khulna', latitude: 22.7180905, longitude: 89.0687033),
  DistrictInfo(nameBn: 'সিরাজগঞ্জ', nameEn: 'Sirajganj', divisionBn: 'রাজশাহী', divisionEn: 'Rajshahi', latitude: 24.4533978, longitude: 89.7006815),
  DistrictInfo(nameBn: 'সিলেট', nameEn: 'Sylhet', divisionBn: 'সিলেট', divisionEn: 'Sylhet', latitude: 24.8897956, longitude: 91.8697894),
  DistrictInfo(nameBn: 'সুনামগঞ্জ', nameEn: 'Sunamganj', divisionBn: 'সিলেট', divisionEn: 'Sylhet', latitude: 25.0658042, longitude: 91.3950115),
  DistrictInfo(nameBn: 'হবিগঞ্জ', nameEn: 'Habiganj', divisionBn: 'সিলেট', divisionEn: 'Sylhet', latitude: 24.374945, longitude: 91.41553),
];

DistrictInfo? districtByEnglishName(String nameEn) {
  for (final d in kDistricts) {
    if (d.nameEn.toLowerCase() == nameEn.toLowerCase()) return d;
  }
  return null;
}

/// GPS অবস্থানের সবচেয়ে কাছের জেলা (haversine দূরত্ব)।
DistrictInfo nearestDistrict(double latitude, double longitude) {
  var best = kDistricts.first;
  var bestD = double.infinity;
  for (final d in kDistricts) {
    final dd = _haversineKm(latitude, longitude, d.latitude, d.longitude);
    if (dd < bestD) {
      bestD = dd;
      best = d;
    }
  }
  return best;
}

double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLon = (lon2 - lon1) * math.pi / 180;
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(lat1 * math.pi / 180) *
          math.cos(lat2 * math.pi / 180) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}
