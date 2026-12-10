// Gemini-র যাচাইকৃত কণ্ঠ — দলে ভাগ করে Voice Picker-এ দেখানো হয়।
//
// যাচাই: ২০২৬-১২-০৯, Gemini API থেকে যাচাই করা নামগুলোই আছে —
// কোনো কণ্ঠের নাম বানানো হয়নি। মোট ১৩টি কণ্ঠ:
// পুরুষ — Fenrir, Charon, Puck, Orus, Achird, Algenib, Algieba, Alnilam
// নারী — Kore, Aoede, Sulafat, Leda, Achernar
//
// সতর্কতা (ব্যবহারকারীকে জানানো হয়েছে): Gemini-তে আলাদা করে
// "বাচ্চার কণ্ঠ" নেই — সবই প্রাপ্তবয়স্কদের কণ্ঠ। বাচ্চাদের দলে
// নরম ও উঁচু স্বরের কণ্ঠগুলো (Achernar, Aoede, Leda, Kore) রাখা
// হয়েছে; বয়স্কদের দলে গভীর ও গম্ভীর কণ্ঠগুলো (Algenib, Algieba,
// Alnilam)। বয়স্ক নারীর দলে এখনো যাচাইকৃত কণ্ঠ নেই — তাই ওই দলে
// "শীঘ্রই আসছে" লেখা থাকে, কণ্ঠ বানানো হয় না।
//
// বান্ডল করা mp3 (নাম/কায়দা) ডিফল্ট Fenrir-এই থাকে — ৯৯ নাম ×
// অনেক কণ্ঠ আগে থেকে বানালে ফ্রি কোটা শেষ হয়ে যাবে, তাই সব
// কণ্ঠের সব নাম আগে থেকে বানানো হয় না।

import '../services/digital_voice_service.dart';

/// কণ্ঠের দল।
class VoiceGroup {
  final String id;
  final String banglaName;
  final String description;

  const VoiceGroup({
    required this.id,
    required this.banglaName,
    required this.description,
  });
}

const List<VoiceGroup> kVoiceGroups = [
  VoiceGroup(
    id: 'children',
    banglaName: 'বাচ্চাদের জন্য নরম',
    description: 'নরম ও উঁচু স্বরের কণ্ঠ — ছোটদের শেখার জন্য',
  ),
  VoiceGroup(
    id: 'youngMen',
    banglaName: 'তরুণ পুরুষ',
    description: 'তরুণ পুরুষের কণ্ঠ',
  ),
  VoiceGroup(
    id: 'youngWomen',
    banglaName: 'তরুণ নারী',
    description: 'তরুণ নারীর কণ্ঠ',
  ),
  VoiceGroup(
    id: 'olderMen',
    banglaName: 'বয়স্ক পুরুষ',
    description: 'গভীর ও গম্ভীর কণ্ঠ — বয়স্কদের জন্য',
  ),
  VoiceGroup(
    id: 'olderWomen',
    banglaName: 'বয়স্ক নারী',
    description: 'গভীর ও গম্ভীর কণ্ঠ — বয়স্কদের জন্য',
  ),
];

/// Gemini-র একটা যাচাইকৃত কণ্ঠ।
class GeminiVoice {
  /// Gemini-র কণ্ঠের নাম, যেমন 'Fenrir'।
  final String name;

  final VoiceGender gender;

  /// কোন দলে ('children', 'youngMen', ...)।
  final String groupId;

  /// বাংলা পরিচয় — দলের ভাষায়, বাড়িয়ে কিছু লেখা হয় না।
  final String description;

  const GeminiVoice({
    required this.name,
    required this.gender,
    required this.groupId,
    required this.description,
  });
}

const List<GeminiVoice> kGeminiVoices = [
  // বাচ্চাদের জন্য নরম — নরম ও উঁচু স্বরের কণ্ঠ।
  GeminiVoice(
    name: 'Achernar',
    gender: VoiceGender.female,
    groupId: 'children',
    description: 'নরম ও উঁচু স্বর — বাচ্চাদের জন্য',
  ),
  GeminiVoice(
    name: 'Aoede',
    gender: VoiceGender.female,
    groupId: 'children',
    description: 'নরম ও মিষ্টি স্বর — বাচ্চাদের জন্য',
  ),
  GeminiVoice(
    name: 'Leda',
    gender: VoiceGender.female,
    groupId: 'children',
    description: 'নরম ও উঁচু স্বর — বাচ্চাদের জন্য',
  ),
  GeminiVoice(
    name: 'Kore',
    gender: VoiceGender.female,
    groupId: 'children',
    description: 'নরম ও মিষ্টি স্বর — বর্তমান নারী কণ্ঠ',
  ),
  // তরুণ পুরুষ।
  GeminiVoice(
    name: 'Fenrir',
    gender: VoiceGender.male,
    groupId: 'youngMen',
    description: 'তরুণ পুরুষের কণ্ঠ — বর্তমান পুরুষ কণ্ঠ',
  ),
  GeminiVoice(
    name: 'Charon',
    gender: VoiceGender.male,
    groupId: 'youngMen',
    description: 'তরুণ পুরুষের কণ্ঠ',
  ),
  GeminiVoice(
    name: 'Puck',
    gender: VoiceGender.male,
    groupId: 'youngMen',
    description: 'তরুণ পুরুষের কণ্ঠ',
  ),
  GeminiVoice(
    name: 'Orus',
    gender: VoiceGender.male,
    groupId: 'youngMen',
    description: 'তরুণ পুরুষের কণ্ঠ',
  ),
  GeminiVoice(
    name: 'Achird',
    gender: VoiceGender.male,
    groupId: 'youngMen',
    description: 'তরুণ পুরুষের কণ্ঠ',
  ),
  // তরুণ নারী।
  GeminiVoice(
    name: 'Sulafat',
    gender: VoiceGender.female,
    groupId: 'youngWomen',
    description: 'তরুণ নারীর কণ্ঠ',
  ),
  // বয়স্ক পুরুষ — গভীর ও গম্ভীর কণ্ঠ।
  GeminiVoice(
    name: 'Algenib',
    gender: VoiceGender.male,
    groupId: 'olderMen',
    description: 'গভীর ও গম্ভীর স্বর — বয়স্কদের জন্য',
  ),
  GeminiVoice(
    name: 'Algieba',
    gender: VoiceGender.male,
    groupId: 'olderMen',
    description: 'গভীর ও গম্ভীর স্বর — বয়স্কদের জন্য',
  ),
  GeminiVoice(
    name: 'Alnilam',
    gender: VoiceGender.male,
    groupId: 'olderMen',
    description: 'গভীর ও গম্ভীর স্বর — বয়স্কদের জন্য',
  ),
];

/// নাম দিয়ে কণ্ঠ খোঁজা।
GeminiVoice? geminiVoiceByName(String name) {
  for (final v in kGeminiVoices) {
    if (v.name == name) return v;
  }
  return null;
}

/// একটা দলের সব কণ্ঠ।
List<GeminiVoice> geminiVoicesOfGroup(String groupId) =>
    kGeminiVoices.where((v) => v.groupId == groupId).toList();

/// বর্তমানে বাছাই করা কণ্ঠের নাম (না থাকলে লিঙ্গের ডিফল্ট:
/// পুরুষ Fenrir, নারী Kore)।
String geminiVoiceNameFor(VoiceGender gender, String? savedName) {
  if (savedName != null && savedName.isNotEmpty) {
    final voice = geminiVoiceByName(savedName);
    if (voice != null && voice.gender == gender) return voice.name;
  }
  return gender == VoiceGender.female
      ? DigitalVoiceService.femaleVoiceName
      : DigitalVoiceService.maleVoiceName;
}
