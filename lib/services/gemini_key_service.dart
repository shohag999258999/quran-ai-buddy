// Gemini চাবি — শুধু এই ফোনে, নিরাপদ জায়গায় (Android KeyStore)।
//
// চাবি অ্যাপের সেটিংস থেকে একবার বসানো হয়
// (lib/screens/settings_screen.dart) — কোডে কখনো লেখা হয় না,
// GitHub-এ কখনো যায় না। পর্দায় চাবিটি কখনো দেখানো হয় না —
// শুধু "চাবি দেওয়া আছে" / "চাবি দেওয়া হয়নি" দেখানো হয়।
//
// চাবি না থাকলে [AiChatService.answerOnline] null ফেরায়, আর ভয়েস
// চ্যাট স্থানীয় যাচাই করা জ্ঞানভাণ্ডার (lib/data/voice_knowledge.dart)
// থেকে উত্তর দেয়।
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class GeminiKeyService {
  GeminiKeyService._();

  static final GeminiKeyService instance = GeminiKeyService._();

  static const _storage = FlutterSecureStorage();
  static const _keyName = 'gemini_api_key';

  /// সংরক্ষিত চাবি থাকলে তা ফেরায়, না থাকলে null।
  Future<String?> readKey() async {
    try {
      final key = await _storage.read(key: _keyName);
      if (key == null || key.trim().isEmpty) return null;
      return key.trim();
    } catch (_) {
      return null;
    }
  }

  /// চাবি দেওয়া আছে কি না (চাবিটি না দেখিয়ে)।
  Future<bool> hasKey() async => await readKey() != null;

  /// চাবি সংরক্ষণ করা (ফোনের নিরাপদ স্টোরেজে, এনক্রিপ্ট করে)।
  Future<void> saveKey(String key) async {
    await _storage.write(key: _keyName, value: key.trim());
  }

  /// সংরক্ষিত চাবি মুছে ফেলা।
  Future<void> clearKey() async {
    await _storage.delete(key: _keyName);
  }
}
