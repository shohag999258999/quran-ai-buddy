// সেটিংস — Gemini চাবি (ভয়েস চ্যাটের অনলাইন উত্তর)।
//
// চাবি এখানে একবার বসানো হয়; ফোনের নিরাপদ স্টোরেজে
// (Android KeyStore) এনক্রিপ্ট করে রাখা হয়। চাবিটি পর্দায়
// কখনো দেখানো হয় না — শুধু "চাবি দেওয়া আছে" / "চাবি দেওয়া
// হয়নি" দেখানো হয়। চাবি কাউকে পাঠানো হয় না, কোডে লেখা হয়
// না, GitHub-এ যায় না।
//
// চাবি না থাকলে ভয়েস চ্যাট স্থানীয় যাচাই করা জ্ঞান থেকে
// উত্তর দেয়; চাবি থাকলে যেসব প্রশ্ন স্থানীয় জ্ঞানে নেই,
// সেগুলোর উত্তর Gemini দেয়।
import 'package:material_ui/material_ui.dart';

import '../data/adhan_voices.dart';
import '../services/audio_service.dart';
import '../services/digital_voice_service.dart';
import '../services/gemini_key_service.dart';
import '../services/offline_pack_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'offline_pack_screen.dart';
import 'voice_picker_screen.dart';

/// ওয়াক্তের চাবি → বাংলা নাম (নামাজের পাতার মতোই)।
const Map<String, String> _kAdhanPrayerNames = {
  'Fajr': 'ফজর',
  'Dhuhr': 'জোহর',
  'Asr': 'আসর',
  'Maghrib': 'মাগরিব',
  'Isha': 'এশা',
};

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _keyController = TextEditingController();
  bool _hasKey = false;
  bool _loading = true;
  bool _saving = false;
  bool _showKey = false;

  // আজানের কণ্ঠ।
  String _adhanVoiceId = 'default';
  final Map<String, String> _adhanPerPrayer = {};
  String? _previewingVoice; // কোন কণ্ঠের প্রিভিউ চলছে

  // কণ্ঠ বাছাই (Voice Picker) — বর্তমান কণ্ঠের নাম।
  String? _voiceName;
  String _voiceGender = 'male';

  // অফলাইন প্যাক (ধাপ ২ ব্যাচ ১)।
  int _offlineTextDone = 0;
  int _offlineTextSize = 0;
  int _offlineAudioSize = 0;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _keyController.dispose();
    AudioService.instance.stop();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    final has = await GeminiKeyService.instance.hasKey();
    if (!mounted) return;
    setState(() {
      _hasKey = has;
      _loading = false;
      _voiceName = StorageService.voiceName();
      _voiceGender = StorageService.voiceGender();
      _adhanVoiceId = StorageService.adhanVoiceId();
      for (final key in _kAdhanPrayerNames.keys) {
        _adhanPerPrayer[key] = StorageService.adhanVoiceForPrayer(key);
      }
      _offlineTextDone = OfflinePackService.textPackDoneCount();
      _offlineTextSize = OfflinePackService.textPackSizeBytes();
      _offlineAudioSize = OfflinePackService.offlineAudioSizeBytes();
    });
  }

  Future<void> _openOfflinePack() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OfflinePackScreen()),
    );
    if (!mounted) return;
    setState(() {
      _offlineTextDone = OfflinePackService.textPackDoneCount();
      _offlineTextSize = OfflinePackService.textPackSizeBytes();
      _offlineAudioSize = OfflinePackService.offlineAudioSizeBytes();
    });
  }

  /// অফলাইন প্যাক মোছা (টেক্সট + অডিও দুটোই) — নিশ্চিত করে।
  Future<void> _deleteOfflinePack() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('অফলাইন প্যাক মুছে ফেলবেন?'),
        content: const Text(
          'পুরো কুরআনের লেখা ও জুজ আম্মার অডিও মুছে যাবে। এরপর '
          'পড়তে ও শুনতে আবার ইন্টারনেট লাগবে।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('না, থাকুক'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('হ্যাঁ, মুছে ফেলুন'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await OfflinePackService.deleteTextPack();
    await OfflinePackService.deleteJuzAmmaAudio(StorageService.qariId());
    if (!mounted) return;
    setState(() {
      _offlineTextDone = 0;
      _offlineTextSize = 0;
      _offlineAudioSize = 0;
    });
    _snack('অফলাইন প্যাক মোছা হয়েছে।');
  }

  /// আজানের প্রিভিউ: একই কণ্ঠে আবার চাপলে থামে, অন্য কণ্ঠে চাপলে
  /// আগেরটা থামিয়ে নতুনটা বাজে।
  Future<void> _previewAdhan(String voiceId) async {
    if (_previewingVoice == voiceId) {
      await AudioService.instance.stop();
      if (mounted) setState(() => _previewingVoice = null);
      return;
    }
    await AudioService.instance.stop();
    final ok = await AudioService.instance.playAdhan(voiceId: voiceId);
    if (!mounted) return;
    if (ok) {
      setState(() => _previewingVoice = voiceId);
    } else {
      setState(() => _previewingVoice = null);
      _snack('এই আজানের অডিও এখনো যোগ করা হয়নি।');
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveKey() async {
    // পেস্ট করা লেখা থেকে সব ফাঁকা জায়গা (স্পেস, নতুন লাইন) সরানো —
    // কপি-পেস্টে অনেক সময় বাড়তি ফাঁকা জায়গা চলে আসে।
    var key = _keyController.text.replaceAll(RegExp(r'\s+'), '');
    if (key.isEmpty) {
      _snack('চাবি লেখা হয়নি — আগে চাবি বসান।');
      return;
    }
    // ঘরে পুরনো লেখা থেকে গেলে নতুন চাবি তার পেছনে বসে যায় — তাই
    // চাবির শুরু (AIza বা AQ.) যেখানে আছে, সেখান থেকেই নেওয়া হয়।
    final aiZa = key.indexOf('AIza');
    final aq = key.indexOf('AQ.');
    var start = -1;
    if (aiZa >= 0 && aq >= 0) {
      start = aiZa < aq ? aiZa : aq;
    } else if (aiZa >= 0) {
      start = aiZa;
    } else if (aq >= 0) {
      start = aq;
    }
    if (start > 0) key = key.substring(start);
    // চাবির ফরম্যাট যাচাই করা হয় না — Gemini-র চাবি AIza দিয়েও
    // শুরু হতে পারে, AQ. দিয়েও হতে পারে। শুধু খুব ছোট চাবি
    // অসম্পূর্ণ মনে হলে ফেরত দেওয়া হয়; আসল যাচাই Gemini API
    // নিজেই করবে।
    if (key.length < 20) {
      _snack(
        'চাবিটি অসম্পূর্ণ মনে হচ্ছে — AI Studio থেকে পুরো চাবিটি '
        'কপি করে বসান।',
      );
      return;
    }
    setState(() => _saving = true);
    await GeminiKeyService.instance.saveKey(key);
    if (!mounted) return;
    _keyController.clear();
    setState(() {
      _saving = false;
      _hasKey = true;
      _showKey = false;
    });
    _snack('চাবি সংরক্ষণ করা হয়েছে — আলহামদুলিল্লাহ।');
  }

  Future<void> _clearKey() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('চাবি মুছে ফেলবেন?'),
        content: const Text(
          'Gemini চাবি মুছে ফেললে ভয়েস চ্যাট আবার শুধু স্থানীয় '
          'যাচাই করা জ্ঞান থেকে উত্তর দেবে।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('না, থাকুক'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('হ্যাঁ, মুছে ফেলুন'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await GeminiKeyService.instance.clearKey();
    if (!mounted) return;
    setState(() => _hasKey = false);
    _snack('চাবি মুছে ফেলা হয়েছে।');
  }

  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('সেটিংস')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('ভয়েস চ্যাট — Gemini চাবি'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'যেসব প্রশ্নের উত্তর অ্যাপের যাচাই করা জ্ঞানে নেই, '
                    'সেগুলোর উত্তর অনলাইন AI (Gemini) দেবে — চাবি '
                    'থাকলে। চাবি না থাকলেও অ্যাপ চলবে, শুধু স্থানীয় '
                    'জ্ঞান থেকে উত্তর দেবে।',
                    style: TextStyle(fontSize: 18, height: 1.6),
                  ),
                  const SizedBox(height: 14),
                  // অবস্থা — চাবি কখনো দেখানো হয় না।
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _hasKey
                          ? _cs.primaryContainer
                          : _tc.accentLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _hasKey ? Icons.check_circle : Icons.key_off,
                          size: 30,
                          color: _hasKey
                              ? _cs.primary
                              : _cs.tertiary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _loading
                                ? 'দেখা হচ্ছে…'
                                : _hasKey
                                ? 'চাবি দেওয়া আছে'
                                : 'চাবি দেওয়া হয়নি',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _keyController,
                    obscureText: !_showKey,
                    style: const TextStyle(fontSize: 18),
                    decoration: InputDecoration(
                      hintText: 'চাবি এখানে বসান',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showKey
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        tooltip: _showKey ? 'লুকান' : 'দেখুন',
                        onPressed: () =>
                            setState(() => _showKey = !_showKey),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _saving ? null : _saveKey,
                    child: Text(
                      _saving ? 'সংরক্ষণ হচ্ছে…' : 'সংরক্ষণ করুন',
                      style: const TextStyle(fontSize: 19),
                    ),
                  ),
                  if (_hasKey) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: _clearKey,
                      child: const Text(
                        'মুছে ফেলুন',
                        style: TextStyle(fontSize: 19),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Text(
                    'চাবি কীভাবে নেবেন:\n'
                    '১. Google AI Studio খুলুন (aistudio.google.com)\n'
                    '২. Google দিয়ে সাইন ইন করুন\n'
                    '৩. "Get API key" → "Create API key" চাপুন\n'
                    '৪. চাবিটি কপি করে এখানে বসিয়ে সংরক্ষণ করুন\n\n'
                    'চাবি ফ্রি, কার্ড লাগে না। চাবি শুধু এই ফোনেই '
                    'থাকবে — কাউকে পাঠানো হয় না, স্ক্রিনে দেখানো হয় '
                    'না।',
                    style: TextStyle(fontSize: 17, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle('কণ্ঠ বাছাই'),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.record_voice_over,
                size: 32,
                color: _cs.primary,
              ),
              title: const Text(
                'কণ্ঠ বাছাই',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'বর্তমান কণ্ঠ: ${_voiceName ?? (_voiceGender == 'female' ? DigitalVoiceService.femaleVoiceName : DigitalVoiceService.maleVoiceName)}'
                '\nবাচ্চা, তরুণ ও বয়স্ক — দলে ভাগ করা ১৩টি কণ্ঠ, প্রতিটার পাশে শোনার বোতাম।',
                style: const TextStyle(fontSize: 15),
              ),
              trailing: const Icon(Icons.chevron_right, size: 30),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const VoicePickerScreen(),
                  ),
                );
                await _loadStatus();
              },
            ),
          ),
          const SectionTitle('আজানের কণ্ঠ'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'পছন্দের আজানের কণ্ঠ বেছে নিন — প্রতিটার পাশের '
                    '▶ বোতামে শুনে দেখতে পারবেন।',
                    style: TextStyle(fontSize: 18, height: 1.6),
                  ),
                  const SizedBox(height: 8),
                  ...kAdhanVoices.map((voice) {
                    final selected = _adhanVoiceId == voice.id;
                    final previewing = _previewingVoice == voice.id;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: voice.available
                                ? () async {
                                    await StorageService.setAdhanVoiceId(
                                      voice.id,
                                    );
                                    if (mounted) {
                                      setState(
                                        () => _adhanVoiceId = voice.id,
                                      );
                                    }
                                  }
                                : null,
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                selected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                size: 32,
                                color: voice.available
                                    ? (selected
                                          ? _cs.primary
                                          : _tc.muted)
                                    : Colors.grey.shade400,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  voice.banglaName,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                Text(
                                  '${voice.style} • ${voice.durationBn}'
                                  ' • উৎস: ${voice.source}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _tc.muted,
                                    height: 1.5,
                                  ),
                                ),
                                if (!voice.available &&
                                    voice.comingSoonNote != null) ...[
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _tc.accentLight,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'শীঘ্রই আসছে',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: _cs.tertiary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    voice.comingSoonNote!,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: voice.available
                                ? () => _previewAdhan(voice.id)
                                : null,
                            icon: Icon(
                              previewing ? Icons.stop : Icons.play_arrow,
                              size: 36,
                              color: previewing
                                  ? _cs.error
                                  : _cs.primary,
                            ),
                            tooltip: previewing ? 'থামান' : 'শুনে দেখুন',
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  Text(
                    'নোট: নামাজের সময়ের নোটিফিকেশনে ফোনের ভেতরের '
                    'আজানের শব্দই বাজবে — কারণ নোটিফিকেশনের শব্দ '
                    'ফোনের ভেতরে থাকতে হয়। অ্যাপ খুলে আজান শুনলে '
                    'আপনার বেছে নেওয়া কণ্ঠ বাজবে।',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: _tc.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle('প্রতি ওয়াক্তের আজান (ঐচ্ছিক)'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'চাইলে প্রতি ওয়াক্তে আলাদা আজান বেছে নিতে পারেন। '
                    'কিছু না বদলালে উপরের সাধারণ কণ্ঠই বাজবে।',
                    style: TextStyle(fontSize: 18, height: 1.6),
                  ),
                  const SizedBox(height: 8),
                  ..._kAdhanPrayerNames.entries.map((entry) {
                    final current = _adhanPerPrayer[entry.key] ?? '';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.value,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          DropdownButton<String>(
                            value: current,
                            items: [
                              const DropdownMenuItem(
                                value: '',
                                child: Text(
                                  'সাধারণ কণ্ঠ',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                              ...AdhanVoices.available.map(
                                (voice) => DropdownMenuItem(
                                  value: voice.id,
                                  child: Text(
                                    voice.banglaName,
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) async {
                              if (value == null) return;
                              await StorageService.setAdhanVoiceForPrayer(
                                entry.key,
                                value,
                              );
                              if (mounted) {
                                setState(
                                  () =>
                                      _adhanPerPrayer[entry.key] = value,
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SectionTitle('অফলাইন প্যাক'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'ইন্টারনেট ছাড়া পড়া ও শোনার জন্য পুরো কুরআনের '
                    'লেখা ও জুজ আম্মার অডিও ফোনে ডাউনলোড করে রাখা যায়।',
                    style: TextStyle(fontSize: 18, height: 1.6),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'লেখা: $_offlineTextDone / 114 সূরা '
                    '• আকার: ${OfflinePackService.formatSize(_offlineTextSize)}',
                    style: const TextStyle(fontSize: 18),
                  ),
                  Text(
                    'জুজ আম্মার অডিও: '
                    'আকার: ${OfflinePackService.formatSize(_offlineAudioSize)}',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _openOfflinePack,
                    child: const Text(
                      'অফলাইন প্যাক খুলুন',
                      style: TextStyle(fontSize: 19),
                    ),
                  ),
                  if (_offlineTextDone > 0 || _offlineAudioSize > 0) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: _deleteOfflinePack,
                      child: const Text(
                        'অফলাইন প্যাক মুছে ফেলুন',
                        style: TextStyle(fontSize: 19),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
