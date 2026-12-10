import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../data/islamic_topics.dart';
import '../services/digital_voice_service.dart';
import '../theme.dart';

/// আল্লাহর ৯৯টি নাম — তিরমিজি ৩৫০৭-এর প্রচলিত তালিকার ক্রমে।
///
/// প্রতিটি কার্ডে: আরবি (পূর্ণ তাশকীলসহ) → বাংলা উচ্চারণ → বাংলা অর্থ।
/// নামের পাশের স্পিকার চাপলে উচ্চারণ ও অর্থ মুখে বলে — আসল মানুষের
/// কণ্ঠে রেকর্ড করা অডিও (Wikimedia Commons, CC BY-SA 4.0,
/// Mohammed Sadiq) থেকে; ১ নম্বর (আল্লাহ) নামের মানুষের কণ্ঠের
/// রেকর্ডিং ওই সেটে নেই বলে ওটা অনলাইন Gemini কণ্ঠে (তাশকিলসহ,
/// কারি-স্টাইলে) বলা হয়।
/// তিরমিজি ৩৫০৭-এর সতর্কতা (গরিব/দঈফ) নিচের কার্ডে আগের মতোই আছে।
///
/// উচ্চারণের স্থায়ী নিয়ম (২০২৬-১২-০৯, শিক্ষকের নির্দেশ):
/// বান্ডল করা অডিও এখন আসল মানুষের কণ্ঠের রেকর্ডিং (Wikimedia
/// Commons, CC BY-SA 4.0)। ১ নম্বর নামের রেকর্ডিং না থাকায় ওই
/// একটাই TTS ফলব্যাকে চলে — তখনো আরবি নাম সবসময় পূর্ণ তাশকিলসহ,
/// কারি-স্টাইলে (ধীরে, পরিষ্কার করে, সঠিক তাজউইদ ও মাখরাজে) বলা
/// হয় — বাছাই করা কণ্ঠে। তাশকিল ছাড়া নাম কখনো TTS-এ পাঠানো হয় না।
class NamesScreen extends StatefulWidget {
  const NamesScreen({super.key});

  @override
  State<NamesScreen> createState() => _NamesScreenState();
}

class _NamesScreenState extends State<NamesScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  final AudioPlayer _player = AudioPlayer();
  int _playingNumber = -1;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  /// নামের উচ্চারণ ও অর্থ মুখে বলা: প্রথমে বান্ডল করা অডিও,
  /// না থাকলে অনলাইন Gemini কণ্ঠ। কিছুই না পারলে বাংলায় জানানো হয়।
  Future<void> _playName(AllahName name) async {
    final asset =
        'audio/names/n${name.number.toString().padLeft(2, '0')}.mp3';
    setState(() => _playingNumber = name.number);
    try {
      await _player.stop();
      await _player.play(AssetSource(asset));
      return;
    } catch (_) {
      // asset না পাওয়া গেলে অনলাইন কণ্ঠে চেষ্টা করা হয়।
    }
    // প্রথমে পূর্ণ তাশকিল আরবি কারি-স্টাইলে (বাছাই করা কণ্ঠে),
    // তারপর বাংলা অর্থ। তাশকিল ছাড়া নাম কখনো TTS-এ যায় না।
    final okName = await DigitalVoiceService.instance.speakQari(name.arabic);
    if (!okName) {
      if (!mounted) return;
      setState(() => _playingNumber = -1);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            DigitalVoiceService.instance.lastErrorBn ??
                'আওয়াজ বাজানো যায়নি — আবার চেষ্টা করুন।',
          ),
        ),
      );
      return;
    }
    final ok = await DigitalVoiceService.instance.speak(
      'অর্থ: ${name.meaning}।',
    );
    if (!mounted) return;
    setState(() => _playingNumber = -1);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            DigitalVoiceService.instance.lastErrorBn ??
                'আওয়াজ বাজানো যায়নি — আবার চেষ্টা করুন।',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('আল্লাহর নাম')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: _cs.primaryContainer,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'আল্লাহর রয়েছে সুন্দরতম নামসমূহ, সুতরাং তোমরা তাঁকে সেসব নামে ডাকো।',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'কুরআন ৭:১৮০',
                    style: TextStyle(fontSize: 16, color: _tc.muted),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'ফজিলত: "আল্লাহর ৯৯টি নাম আছে, যে তা মুখস্থ করবে সে জান্নাতে যাবে।"',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'উৎস: সহিহ আল-বুখারি ২৭৩৬, সহিহ মুসলিম ২৬৭৭',
                    style: TextStyle(fontSize: 16, color: _tc.muted),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'উচ্চারণ: আসল মানুষের কণ্ঠে রেকর্ড করা (Wikimedia Commons, CC BY-SA 4.0)। ১ নম্বর নামের মানুষের কণ্ঠের রেকর্ডিং এখনো পাওয়া যায়নি।',
                    style: TextStyle(fontSize: 16, color: _tc.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'আল্লাহর ৯৯টি নাম',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'নামের পাশের স্পিকার চাপলে উচ্চারণ ও অর্থ মুখে শোনা যাবে।',
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 8),
          for (final name in kAllahNamesAll)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: _cs.primaryContainer,
                      radius: 26,
                      child: Text(
                        '${name.number}',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: _cs.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              name.arabic,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 26,
                                fontFamily: 'AmiriQuran',
                              ),
                            ),
                          ),
                          Text(
                            name.banglaName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            name.meaning.isNotEmpty
                                ? name.meaning
                                : 'শিক্ষক যাচাই করবেন',
                            style: const TextStyle(fontSize: 17),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _playName(name),
                      icon: Icon(
                        _playingNumber == name.number
                            ? Icons.volume_up
                            : Icons.volume_up_outlined,
                        size: 30,
                        color: _cs.primary,
                      ),
                      tooltip: 'উচ্চারণ ও অর্থ শুনুন',
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Card(
            color: _tc.accentLight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'তালিকা নিয়ে সতর্কবার্তা',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kNamesListCaution,
                    style: const TextStyle(fontSize: 17, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
