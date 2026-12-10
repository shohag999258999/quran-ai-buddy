// কণ্ঠ বাছাই (Voice Picker) — সেটিংস থেকে খোলে।
//
// Gemini-র যাচাইকৃত ১৩টি কণ্ঠ, দলে ভাগ করা:
// - বাচ্চাদের জন্য নরম: Achernar, Aoede, Leda, Kore
// - তরুণ পুরুষ: Fenrir, Charon, Puck, Orus, Achird
// - তরুণ নারী: Sulafat
// - বয়স্ক পুরুষ: Algenib, Algieba, Alnilam
// - বয়স্ক নারী: এখনো যাচাইকৃত কণ্ঠ নেই ("শীঘ্রই আসছে")।
//
// প্রতিটা কণ্ঠের পাশে শোনার (প্রিভিউ) বোতাম — প্রিভিউ অনলাইনে
// চলে, অ্যাপের নিজের Gemini চাবি দিয়ে। বাছাই সাথে সাথে লাইভ
// ভয়েস (পরের সেশন থেকে) ও শেখানোর TTS-এ কাজ করে। বান্ডল করা
// mp3 (নাম/কায়দা) ডিফল্ট Fenrir-এই থাকে — সব কণ্ঠের সব নাম
// আগে থেকে বানানো হয় না (ফ্রি কোটা শেষ হয়ে যাবে)।
//
// সতর্কতা: Gemini-তে আলাদা করে "বাচ্চার কণ্ঠ" নেই — সবই
// প্রাপ্তবয়স্কদের কণ্ঠ; বাচ্চাদের দলে নরম ও উঁচু স্বরের কণ্ঠগুলো
// রাখা হয়েছে।

import 'package:material_ui/material_ui.dart';

import '../data/gemini_voices.dart';
import '../services/digital_voice_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class VoicePickerScreen extends StatefulWidget {
  const VoicePickerScreen({super.key});

  @override
  State<VoicePickerScreen> createState() => _VoicePickerScreenState();
}

class _VoicePickerScreenState extends State<VoicePickerScreen> {
  String? _selectedName;
  VoiceGender _gender = VoiceGender.male;
  String? _previewingName;
  bool _previewBusy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _selectedName = StorageService.voiceName();
    _gender = StorageService.voiceGender() == 'female'
        ? VoiceGender.female
        : VoiceGender.male;
  }

  Future<void> _select(GeminiVoice voice) async {
    await DigitalVoiceService.instance.setVoice(voice.name, voice.gender);
    if (!mounted) return;
    setState(() {
      _selectedName = voice.name;
      _gender = voice.gender;
      _message = '${voice.name} কণ্ঠ বেছে নেওয়া হয়েছে — পরের কল থেকে '
          'নতুন কণ্ঠ শোনা যাবে।';
    });
  }

  Future<void> _preview(GeminiVoice voice) async {
    final service = DigitalVoiceService.instance;
    if (_previewingName == voice.name) {
      await service.stopSpeaking();
      if (mounted) setState(() => _previewingName = null);
      return;
    }
    if (_previewBusy) return;
    setState(() {
      _previewBusy = true;
      _message = null;
    });
    if (!await service.hasKey()) {
      if (mounted) {
        setState(() {
          _previewBusy = false;
          _message = 'কণ্ঠ শুনতে Gemini চাবি লাগবে — সেটিংসে চাবি বসান।';
        });
      }
      return;
    }
    final wav = await service.synthesizeWithVoice(
      DigitalVoiceService.previewSample,
      voice.name,
    );
    if (!mounted) {
      setState(() => _previewBusy = false);
      return;
    }
    if (wav == null) {
      setState(() {
        _previewBusy = false;
        _message = service.lastErrorBn ?? 'কণ্ঠ শোনানো যায়নি — আবার চেষ্টা করুন।';
      });
      return;
    }
    setState(() {
      _previewBusy = false;
      _previewingName = voice.name;
    });
    final ok = await service.playWavBytes(wav);
    if (mounted) {
      setState(() => _previewingName = null);
      if (!ok) {
        _message = service.lastErrorBn ?? 'কণ্ঠ শোনানো যায়নি — আবার চেষ্টা করুন।';
      }
    }
  }

  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc =>
      context.themeColors;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('কণ্ঠ বাছাই'),
        backgroundColor: _cs.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // বর্তমান কণ্ঠ
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_cs.primary, _cs.onPrimaryContainer],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _cs.secondary, width: 2),
            ),
            child: Row(
              children: [
                Icon(Icons.record_voice_over, color: _tc.accentLight, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'বর্তমান কণ্ঠ',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      Text(
                        _selectedName ??
                            (_gender == VoiceGender.female ? 'Kore' : 'Fenrir'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _selectedName == null
                            ? 'ডিফল্ট কণ্ঠ — সেটিংস থেকে বদলাতে পারেন'
                            : 'আপনার বাছাই করা কণ্ঠ',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // সতর্কতা: বাচ্চার কণ্ঠ নেই
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _tc.accentLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _cs.secondary),
            ),
            child: const Text(
              'জেনে রাখুন: Gemini-তে আলাদা করে বাচ্চার কণ্ঠ নেই — সবই '
              'প্রাপ্তবয়স্কদের কণ্ঠ। বাচ্চাদের দলে নরম ও উঁচু স্বরের '
              'কণ্ঠগুলো রাখা হয়েছে।\n\n'
              'প্রিভিউ শুনতে ইন্টারনেট ও Gemini চাবি লাগবে। বান্ডল করা '
              'অডিও (৯৯ নাম, কায়দা) ডিফল্ট কণ্ঠেই থাকবে।\n\n'
              'সৎ কথা: AI কণ্ঠ মানুষের কণ্ঠের হুবহু নকল নয় — প্রতিটা '
              'কণ্ঠের নিজের সুর থাকবে; তবে উচ্চারণ, তাশকিল ও ধীরতা '
              'সব কণ্ঠে একই থাকবে।',
              style: TextStyle(fontSize: 14, height: 1.6),
            ),
          ),
          if (_message != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _cs.primaryContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _cs.primary),
              ),
              child: Text(_message!, style: const TextStyle(fontSize: 15)),
            ),
          ],
          const SizedBox(height: 8),
          // দল অনুযায়ী কণ্ঠ
          for (final group in kVoiceGroups) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.banglaName,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: _cs.primary,
                    ),
                  ),
                  Text(
                    group.description,
                    style: TextStyle(fontSize: 13, color: _tc.muted),
                  ),
                ],
              ),
            ),
            ...geminiVoicesOfGroup(group.id).map(
              (voice) => _VoiceRow(
                voice: voice,
                selected: _selectedName == voice.name ||
                    (_selectedName == null &&
                        voice.name ==
                            (_gender == VoiceGender.female
                                ? DigitalVoiceService.femaleVoiceName
                                : DigitalVoiceService.maleVoiceName)),
                previewing: _previewingName == voice.name,
                previewBusy: _previewBusy,
                onSelect: () => _select(voice),
                onPreview: () => _preview(voice),
              ),
            ),
            if (geminiVoicesOfGroup(group.id).isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _cs.secondary),
                ),
                child: Text(
                  'এই দলে এখনো যাচাইকৃত কণ্ঠ নেই — শীঘ্রই আসছে, ইনশাআল্লাহ।',
                  style: TextStyle(fontSize: 15, color: _tc.muted),
                ),
              ),
          ],
          const SizedBox(height: 16),
          Text(
            'মোট ১৩টি কণ্ঠ — সবগুলো Gemini API থেকে যাচাই করা।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _tc.muted),
          ),
        ],
      ),
    );
  }
}

class _VoiceRow extends StatelessWidget {
  final GeminiVoice voice;
  final bool selected;
  final bool previewing;
  final bool previewBusy;
  final VoidCallback onSelect;
  final VoidCallback onPreview;

  const _VoiceRow({
    required this.voice,
    required this.selected,
    required this.previewing,
    required this.previewBusy,
    required this.onSelect,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলগুলোর মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? cs.secondary : cs.primary,
          width: selected ? 2.5 : 1.5,
        ),
      ),
      color: selected ? tc.accentLight : null,
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? cs.tertiary : cs.primary,
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          voice.name,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            voice.gender == VoiceGender.female
                                ? 'নারী'
                                : 'পুরুষ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: cs.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      voice.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: tc.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: previewBusy && !previewing ? null : onPreview,
                icon: Icon(
                  previewing ? Icons.stop_circle : Icons.play_circle_filled,
                  size: 36,
                  color: previewing ? cs.error : cs.primary,
                ),
                tooltip: 'শুনে দেখুন',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
