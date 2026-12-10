// মাখরাজ — একটা হরফের পূর্ণ পাতা।
//
// প্রতিটা হরফের একই মান: 3D মেডিকেল অ্যানাটমি ছবি (হাইলাইটসহ),
// ৩ মোড — শুনুন (আসল কারির উচ্চারণ অডিও) / দেখুন (3D মাখরাজ
// অ্যানিমেশন) / অনুশীলন (নিজে বলে যাচাই + নিজের মূল্যায়ন),
// সাউন্ড ওয়েভ, উচ্চারণের ধাপ, "বিশেষ তথ্য" প্যানেল।
//
// সততা: অনুশীলনে কোনো বানানো AI স্কোর দেখানো হয় না —
// ব্যবহারকারী নিজে নিজের উচ্চারণের মূল্যায়ন করেন (৩টি সৎ বিকল্প)।
// অডিও: কায়দার পাঠ ১-এর বান্ডল করা হরফের অডিও (আসল কারির
// উচ্চারণ) — AI ভয়েস কখনো কুরআন পড়ে না।

import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../data/makhraj_data.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/makhraj_diagram.dart';
import '../widgets/reader_decoration.dart';

enum _MakhrajMode { listen, watch, practice }

class MakhrajDetailScreen extends StatefulWidget {
  final MakhrajLetter letter;

  const MakhrajDetailScreen({super.key, required this.letter});

  @override
  State<MakhrajDetailScreen> createState() => _MakhrajDetailScreenState();
}

class _MakhrajDetailScreenState extends State<MakhrajDetailScreen> {
  _MakhrajMode _mode = _MakhrajMode.listen;
  final _player = AudioPlayer();
  final _recorder = AudioRecorder();
  final _recordPlayer = AudioPlayer();

  bool _playingQari = false;
  bool _isRecording = false;
  bool _isPlayingRecording = false;
  String? _recordingPath;
  String? _selfRating;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingQari = false);
    });
    _recordPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlayingRecording = false);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _recordPlayer.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _playQari() async {
    try {
      setState(() {
        _error = null;
        _playingQari = true;
      });
      await _player.stop();
      await _player.play(AssetSource(widget.letter.audioAsset));
      await StorageService.setMakhrajListened(widget.letter.arabic);
    } catch (e) {
      if (mounted) {
        setState(() {
          _playingQari = false;
          _error = 'অডিও চালু করা যায়নি — আবার চেষ্টা করুন।';
        });
      }
    }
  }

  Future<void> _toggleRecord() async {
    if (_isRecording) {
      final path = await _recorder.stop();
      setState(() {
        _isRecording = false;
        _recordingPath = path;
        _selfRating = null;
      });
      return;
    }
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      setState(() => _error = 'মাইকের অনুমতি দিন — অনুশীলনের জন্য দরকার।');
      return;
    }
    try {
      final dir = Directory.systemTemp;
      final path =
          '${dir.path}/makhraj_${widget.letter.qaidaIndex}.wav';
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );
      setState(() {
        _isRecording = true;
        _error = null;
        _recordingPath = null;
        _selfRating = null;
      });
    } catch (e) {
      setState(() => _error = 'রেকর্ড চালু করা যায়নি — আবার চেষ্টা করুন।');
    }
  }

  Future<void> _playRecording() async {
    if (_recordingPath == null) return;
    try {
      setState(() => _isPlayingRecording = true);
      await _recordPlayer.stop();
      await _recordPlayer.play(DeviceFileSource(_recordingPath!));
    } catch (e) {
      setState(() {
        _isPlayingRecording = false;
        _error = 'রেকর্ডিং চালানো যায়নি।';
      });
    }
  }

  Future<void> _rate(String rating) async {
    setState(() => _selfRating = rating);
    await StorageService.setMakhrajPracticed(widget.letter.arabic);
  }

  void _goTo(MakhrajLetter letter) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MakhrajDetailScreen(letter: letter)),
    );
  }

  // --- UI ------------------------------------------------------------------
  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc =>
      context.themeColors;

  @override
  Widget build(BuildContext context) {
    final letter = widget.letter;
    final zone = makhrajZoneById(letter.zoneId);
    final pointInfo = kMakhrajPoints[letter.point]!;
    final index = kMakhrajLetters.indexOf(letter);
    final prev = index > 0 ? kMakhrajLetters[index - 1] : null;
    final next = index < kMakhrajLetters.length - 1
        ? kMakhrajLetters[index + 1]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text('${letter.banglaName} (${letter.arabic})'),
        backgroundColor: _cs.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // হরফের কার্ড — হরফ সবসময় AmiriQuran ফন্টের টেক্সট,
          // যাতে আকৃতি হুবহু ঠিক থাকে (কখনো আঁকা হয় না)।
          MushafFrame(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
              child: Column(
                children: [
                  Text(
                    letter.arabic,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontSize: 84,
                      fontFamily: 'AmiriQuran',
                      height: 1.4,
                      color: _cs.primary,
                    ),
                  ),
                  Text(
                    letter.banglaName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    letter.makhrajArabic,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'AmiriQuran',
                      color: _cs.tertiary,
                      height: 1.6,
                    ),
                  ),
                  Text(
                    letter.makhrajBn,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: _cs.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${zone.banglaName} • ${zone.englishName}',
                    style: TextStyle(fontSize: 13, color: _tc.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // ৩ মোডের বোতাম (ছবির মতো)
          Row(
            children: [
              _ModeButton(
                icon: Icons.headphones,
                label: 'শুনুন',
                selected: _mode == _MakhrajMode.listen,
                onTap: () => setState(() => _mode = _MakhrajMode.listen),
              ),
              const SizedBox(width: 8),
              _ModeButton(
                icon: Icons.play_circle_filled,
                label: 'দেখুন',
                selected: _mode == _MakhrajMode.watch,
                onTap: () => setState(() => _mode = _MakhrajMode.watch),
              ),
              const SizedBox(width: 8),
              _ModeButton(
                icon: Icons.mic,
                label: 'অনুশীলন',
                selected: _mode == _MakhrajMode.practice,
                onTap: () => setState(() => _mode = _MakhrajMode.practice),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _cs.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _cs.error),
              ),
              child: Text(_error!, style: TextStyle(color: _cs.error)),
            ),
            const SizedBox(height: 12),
          ],
          if (_mode == _MakhrajMode.listen) _buildListenMode(),
          if (_mode == _MakhrajMode.watch) _buildWatchMode(pointInfo),
          if (_mode == _MakhrajMode.practice) _buildPracticeMode(),
          const SizedBox(height: 14),
          // "বিশেষ তথ্য" প্যানেল
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb, color: _cs.tertiary, size: 20),
                    SizedBox(width: 6),
                    Text(
                      'বিশেষ তথ্য',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(letter.description, style: const TextStyle(fontSize: 15, height: 1.7)),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle, color: _cs.primary, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'টিপস: ${letter.tip}',
                        style: const TextStyle(fontSize: 14, height: 1.6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber, color: _cs.error, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'সাধারণ ভুল: ${letter.commonMistake}',
                        style: const TextStyle(fontSize: 14, height: 1.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // আগের / পরের হরফ
          Row(
            children: [
              Expanded(
                child: prev == null
                    ? const SizedBox.shrink()
                    : OutlinedButton.icon(
                        onPressed: () => _goTo(prev),
                        icon: const Icon(Icons.arrow_back),
                        label: Text('${prev.arabic} ${prev.banglaName}'),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: next == null
                    ? const SizedBox.shrink()
                    : FilledButton.icon(
                        onPressed: () => _goTo(next),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text('${next.arabic} ${next.banglaName}'),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'মোট ২৯টি হরফ — ${index + 1} নম্বর হরফ দেখছেন।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _tc.muted),
          ),
        ],
      ),
    );
  }

  /// শুনুন মোড — আসল কারির উচ্চারণ + ওয়েভফর্ম।
  Widget _buildListenMode() {
    return GlassPanel(
      child: Column(
        children: [
          const Text(
            'আসল কারির উচ্চারণ শুনুন',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          WaveformBars(playing: _playingQari),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _playQari,
              icon: Icon(_playingQari ? Icons.stop : Icons.volume_up, size: 26),
              label: Text(
                _playingQari ? 'বন্ধ করুন' : 'উচ্চারণ করুন  •  Listen & Repeat',
                style: const TextStyle(fontSize: 17),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: _cs.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'শুনে শুনে নিজে বলুন — তারপর অনুশীলন মোডে যাচাই করুন।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _tc.muted),
          ),
        ],
      ),
    );
  }

  /// দেখুন মোড — ডিজাইন ছবি (থাকলে) / বিন্দুর নিজের ছবি + ধাপ।
  ///
  /// ব্যবহারকারীর নিজের ডিজাইন আছে যেসব হরফে (ت، ح، ص، ل), সেসব
  /// পাতায় তার ডিজাইন ছবিই হিরো — হুবহু তার ছবি, সোনালি ফ্রেমে।
  /// ح-র দুটো ডিজাইনই দেখায়। অন্য হরফে ওই মাখরাজ-বিন্দুর নিজের
  /// ছবি (MakhrajDiagram) + পালসিং হাইলাইট।
  Widget _buildWatchMode(MakhrajPointInfo pointInfo) {
    return Column(
      children: [
        if (widget.letter.imageAssets.isNotEmpty) ...[
          for (final asset in widget.letter.imageAssets)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _cs.secondary, width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.5),
                  child: Image.asset(
                    asset,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          Text(
            'ডিজাইন রেফারেন্স ছবি — সঠিক মাখরাজ উপরের কার্ডে দেখুন।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: _tc.muted),
          ),
        ] else
          MakhrajDiagram(point: widget.letter.point),
        const SizedBox(height: 10),
        GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.format_list_numbered, color: _cs.tertiary, size: 20),
                  SizedBox(width: 6),
                  Text(
                    'উচ্চারণের ধাপ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...pointInfo.steps.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GoldNumberBadge(text: '${e.key + 1}', size: 26),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.value,
                          style: const TextStyle(fontSize: 15, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// অনুশীলন মোড — নিজে বলে রেকর্ড, শুনে নিজে মূল্যায়ন।
  Widget _buildPracticeMode() {
    return GlassPanel(
      child: Column(
        children: [
          const Text(
            'নিজে বলে যাচাই করুন',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'মাইক চেপে হরফটি বলুন, তারপর নিজের রেকর্ডিং শুনে মূল্যায়ন করুন।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _tc.muted),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _toggleRecord,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: _isRecording
                      ? [_cs.error, const Color(0xFFB71C1C)]
                      : [_cs.primary, _cs.onPrimaryContainer],
                ),
                border: Border.all(color: _cs.secondary, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: _cs.secondary.withValues(alpha: 0.4),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                _isRecording ? Icons.stop : Icons.mic,
                size: 44,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _isRecording ? 'রেকর্ড হচ্ছে... আবার চাপুন বন্ধ করতে' : 'রেকর্ড করতে চাপুন',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (_recordingPath != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _playRecording,
                icon: Icon(_isPlayingRecording ? Icons.stop : Icons.play_arrow),
                label: Text(_isPlayingRecording ? 'বন্ধ করুন' : 'নিজের রেকর্ডিং শুনুন'),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'নিজের মূল্যায়ন (সৎভাবে বেছে নিন):',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _RatingChip(
                  label: 'খুব ভালো হয়েছে',
                  selected: _selfRating == 'খুব ভালো হয়েছে',
                  onTap: () => _rate('খুব ভালো হয়েছে'),
                ),
                _RatingChip(
                  label: 'ভালো হয়েছে',
                  selected: _selfRating == 'ভালো হয়েছে',
                  onTap: () => _rate('ভালো হয়েছে'),
                ),
                _RatingChip(
                  label: 'আবার চেষ্টা করি',
                  selected: _selfRating == 'আবার চেষ্টা করি',
                  onTap: () => _rate('আবার চেষ্টা করি'),
                ),
              ],
            ),
            if (_selfRating != null) ...[
              const SizedBox(height: 10),
              Text(
                _selfRating == 'আবার চেষ্টা করি'
                    ? 'ইনশাআল্লাহ পরের বার আরও ভালো হবে — শুনুন মোডে আবার শুনে নিন।'
                    : 'মাশাআল্লাহ! পরের হরফে এগিয়ে যান।',
                textAlign: TextAlign.center,
                style: TextStyle(color: _cs.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলের মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(
                    colors: [cs.primary, cs.onPrimaryContainer],
                  )
                : null,
            color: selected ? null : cs.primaryContainer,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? cs.secondary : cs.primary,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : cs.primary,
                size: 26,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: selected ? Colors.white : cs.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RatingChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলগুলোর মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: cs.secondary,
      labelStyle: TextStyle(
        color: selected ? Colors.white : cs.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
