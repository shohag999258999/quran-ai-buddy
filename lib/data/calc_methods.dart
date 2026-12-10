/// Aladhan-এর হিসাব পদ্ধতি (methods) — নামাজের সময়ের গণনার নিয়ম।
/// ডিফল্ট: ১ করাচি + হানাফি আসর (বাংলাদেশের জন্য যাচাইকৃত)।
/// Aladhan ডক: api.aladhan.com/v1/methods (ফ্রি, চাবি লাগে না)।
class CalcMethod {
  final int id;
  final String nameBn;
  final String detailBn;

  const CalcMethod({
    required this.id,
    required this.nameBn,
    required this.detailBn,
  });
}

const List<CalcMethod> kCalcMethods = [
  CalcMethod(
    id: 1,
    nameBn: 'করাচি (ডিফল্ট)',
    detailBn: 'ইউনিভার্সিটি অব ইসলামিক সায়েন্সেস, করাচি — ফজর/এশা ১৮°',
  ),
  CalcMethod(
    id: 3,
    nameBn: 'মুসলিম ওয়ার্ল্ড লিগ',
    detailBn: 'ফজর ১৮°, এশা ১৭°',
  ),
  CalcMethod(
    id: 2,
    nameBn: 'ISNA (উত্তর আমেরিকা)',
    detailBn: 'ফজর/এশা ১৫°',
  ),
  CalcMethod(
    id: 5,
    nameBn: 'মিশরীয় সাধারণ কর্তৃপক্ষ',
    detailBn: 'ফজর ১৯.৫°, এশা ১৭.৫°',
  ),
  CalcMethod(
    id: 4,
    nameBn: 'উম্মুল কুরা (মক্কা)',
    detailBn: 'ফজর ১৮.৫°, এশা মাগরিবের ৯০ মিনিট পর',
  ),
  CalcMethod(
    id: 17,
    nameBn: 'মালয়েশিয়া (JAKIM)',
    detailBn: 'ফজর ২০°, এশা ১৮°',
  ),
  CalcMethod(
    id: 11,
    nameBn: 'সিঙ্গাপুর',
    detailBn: 'ফজর ২০°, এশা ১৮°',
  ),
  CalcMethod(
    id: 13,
    nameBn: 'তুরস্ক',
    detailBn: 'ফজর ১৮°, এশা ১৭°',
  ),
  CalcMethod(
    id: 7,
    nameBn: 'তেহরান বিশ্ববিদ্যালয়',
    detailBn: 'ফজর ১৭.৭°, এশা ১৪°',
  ),
  CalcMethod(
    id: 8,
    nameBn: 'উপসাগরীয় অঞ্চল',
    detailBn: 'ফজর ১৯.৫°, এশা মাগরিবের ৯০ মিনিট পর',
  ),
  CalcMethod(
    id: 9,
    nameBn: 'কুয়েত',
    detailBn: 'ফজর ১৮°, এশা ১৭.৫°',
  ),
  CalcMethod(
    id: 10,
    nameBn: 'কাতার',
    detailBn: 'ফজর ১৮°, এশা মাগরিবের ৯০ মিনিট পর',
  ),
  CalcMethod(
    id: 12,
    nameBn: 'ফ্রান্স ইউনিয়ন',
    detailBn: 'ফজর/এশা ১২°',
  ),
  CalcMethod(
    id: 14,
    nameBn: 'রাশিয়া',
    detailBn: 'ফজর ১৬°, এশা ১৫°',
  ),
  CalcMethod(
    id: 15,
    nameBn: 'মুনসাইটিং কমিটি',
    detailBn: 'ফজর/এশা ১৮°',
  ),
  CalcMethod(
    id: 16,
    nameBn: 'দুবাই',
    detailBn: 'ফজর ১৮.৫°, এশা মাগরিবের ৯০ মিনিট পর',
  ),
  CalcMethod(
    id: 18,
    nameBn: 'তিউনিসিয়া',
    detailBn: 'ফজর/এশা ১৮°',
  ),
  CalcMethod(
    id: 19,
    nameBn: 'আলজেরিয়া',
    detailBn: 'ফজর ১৮°, এশা ১৭°',
  ),
  CalcMethod(
    id: 20,
    nameBn: 'ইন্দোনেশিয়া',
    detailBn: 'ফজর ২০°, এশা ১৮°',
  ),
  CalcMethod(
    id: 21,
    nameBn: 'মরক্কো',
    detailBn: 'ফজর ১৯°, এশা ১৭°',
  ),
  CalcMethod(
    id: 23,
    nameBn: 'জর্ডান',
    detailBn: 'ফজর/এশা ১৮°',
  ),
];

CalcMethod calcMethodById(int id) => kCalcMethods.firstWhere(
      (m) => m.id == id,
      orElse: () => kCalcMethods.first,
    );

/// আসরের মাযহাব: ১ হানাফি (ডিফল্ট, বাংলাদেশ), ০ শাফেয়ী।
const Map<int, String> kAsrSchools = {
  1: 'হানাফি (ডিফল্ট)',
  0: 'শাফেয়ী',
};
