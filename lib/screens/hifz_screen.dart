import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../data/mutashabihat.dart';
import '../data/surah_list.dart';
import '../data/waqf_guide.dart';
import '../models/surah.dart';
import '../services/audio_service.dart';
import '../services/quran_api.dart';
import '../services/revision_service.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'error_diary_screen.dart';
import 'reader_screen.dart';

/// Hifz (memorisation) mode — better than the reference apps in one place:
/// ayah-by-ayah repeat loop with real qari audio, hide-and-recall test,
/// the traditional Sabaq / Sabqi / Manzil tracker, waqf guide and
/// mutashabihat notes.
///
/// The AI never recites — every audio URL is a real qari recording
/// from AlQuran Cloud.
class HifzScreen extends StatefulWidget {
  const HifzScreen({super.key});

  @override
  State<HifzScreen> createState() => _HifzScreenState();
}

const Map<String, String> _kCategoryNames = {
  'sabaq': 'সবক — আজকের নতুন পড়া',
  'sabqi': 'সবকি — গত ৭ দিনের পড়া',
  'manzil': 'মঞ্জিল — পুরনো পড়া',
};

class _HifzScreenState extends State<HifzScreen> {
  // --- Repeat loop --------------------------------------------------------
  int _surah = 36;
  final TextEditingController _fromCtrl = TextEditingController(text: '1');
  final TextEditingController _toCtrl = TextEditingController(text: '10');
  int _fromAyah = 1;
  int _toAyah = 10;
  int _repeat = 3;
  double _speed = 1.0;
  SurahDetail? _detail;
  bool _loading = true;
  String? _error;
  bool _playing = false;
  int _playIndex = 0;
  int _repeatDone = 0;
  StreamSubscription<PlayerState>? _stateSub;
  String _qariId = 'ar.alafasy';

  // --- Hide & recall ------------------------------------------------------
  final Set<int> _hidden = {};
  int _recallOk = 0;
  int _recallMiss = 0;

  // --- Sabaq / Sabqi / Manzil tracker ------------------------------------
  String _addCat = 'sabaq';
  int _addSurah = 36;
  final TextEditingController _addFromCtrl =
      TextEditingController(text: '1');
  final TextEditingController _addToCtrl = TextEditingController(text: '10');
  final Map<String, List<String>> _items = {
    'sabaq': [],
    'sabqi': [],
    'manzil': [],
  };
  final Map<String, Set<String>> _done = {
    'sabaq': {},
    'sabqi': {},
    'manzil': {},
  };

  @override
  void initState() {
    super.initState();
    _qariId = StorageService.qariId();
    _loadTracker();
    unawaited(StorageService.recordActiveDay());
    _stateSub = AudioService.instance.stateStream.listen((state) {
      if (!mounted) return;
      if (state == PlayerState.completed && _playing) _onAyahCompleted();
    });
    unawaited(_loadSurah());
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _fromCtrl.dispose();
    _toCtrl.dispose();
    _addFromCtrl.dispose();
    _addToCtrl.dispose();
    unawaited(AudioService.instance.stop());
    super.dispose();
  }

  // --- Surah loading ------------------------------------------------------
  List<Ayah> get _rangeAyahs {
    final detail = _detail;
    if (detail == null) return [];
    return detail.ayahs
        .where((a) => a.numberInSurah >= _fromAyah && a.numberInSurah <= _toAyah)
        .toList();
  }

  Future<void> _loadSurah() async {
    final from = int.tryParse(_fromCtrl.text.trim()) ?? 1;
    final to = int.tryParse(_toCtrl.text.trim()) ?? 10;
    setState(() {
      _loading = true;
      _error = null;
      _playing = false;
    });
    await AudioService.instance.stop();
    try {
      final detail = await QuranApi.fetchSurah(_surah, qariId: _qariId);
      if (!mounted) return;
      final count = detail.info.ayahCount;
      final clampedFrom = from.clamp(1, count);
      final clampedTo = to.clamp(clampedFrom, count);
      setState(() {
        _detail = detail;
        _fromAyah = clampedFrom;
        _toAyah = clampedTo;
        _fromCtrl.text = '$clampedFrom';
        _toCtrl.text = '$clampedTo';
        _loading = false;
        _hidden.clear();
      });
    } on QuranApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  // --- Repeat loop playback -----------------------------------------------
  Future<void> _playCurrent() async {
    final range = _rangeAyahs;
    if (range.isEmpty || _playIndex >= range.length) return;
    final ayah = range[_playIndex];
    try {
      await AudioService.instance.playAyah(
        ayah.audioUrl,
        speed: _speed,
        repeat: 1,
      );
      if (mounted) setState(() {});
    } catch (_) {
      if (!mounted) return;
      setState(() => _playing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('অডিও চালানো যায়নি। ইন্টারনেট দেখুন।')),
      );
    }
  }

  void _onAyahCompleted() {
    final range = _rangeAyahs;
    if (range.isEmpty) return;
    if (_repeatDone < _repeat - 1) {
      _repeatDone++;
      unawaited(_playCurrent());
      return;
    }
    if (_playIndex < range.length - 1) {
      _playIndex++;
      _repeatDone = 0;
      setState(() {});
      unawaited(_playCurrent());
      return;
    }
    setState(() => _playing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('মাশাআল্লাহ! এই অংশটুকু শেষ হয়েছে।')),
    );
  }

  void _startLoop() {
    if (_rangeAyahs.isEmpty) return;
    setState(() {
      _playing = true;
      _playIndex = 0;
      _repeatDone = 0;
    });
    unawaited(_playCurrent());
  }

  Future<void> _stopLoop() async {
    await AudioService.instance.stop();
    if (mounted) setState(() => _playing = false);
  }

  // --- Tracker ------------------------------------------------------------
  void _loadTracker() {
    for (final cat in _items.keys) {
      _items[cat] = StorageService.hifzItems(cat);
      _done[cat] = StorageService.hifzDoneToday(cat);
    }
  }

  Future<void> _addItem() async {
    final from = int.tryParse(_addFromCtrl.text.trim()) ?? 1;
    final to = int.tryParse(_addToCtrl.text.trim()) ?? from;
    final info = kSurahs.firstWhere((s) => s.number == _addSurah);
    final clampedFrom = from.clamp(1, info.ayahCount);
    final clampedTo = to.clamp(clampedFrom, info.ayahCount);
    await StorageService.addHifzItem(
      _addCat,
      _addSurah,
      clampedFrom,
      clampedTo,
    );
    setState(_loadTracker);
  }

  Future<void> _toggleDone(String cat, String key, bool value) async {
    await StorageService.setHifzItemDone(cat, key, value);
    setState(_loadTracker);
  }

  Future<void> _removeItem(String cat, String key) async {
    await StorageService.removeHifzItem(cat, key);
    setState(_loadTracker);
  }

  String _itemLabel(String key) {
    final parts = key.split(':');
    final surah = parts.length == 3 ? int.tryParse(parts[0]) : null;
    final from = parts.length == 3 ? int.tryParse(parts[1]) : null;
    final to = parts.length == 3 ? int.tryParse(parts[2]) : null;
    if (surah == null || from == null || to == null) return 'ভুল আইটেম';
    if (from == to) {
      return 'সূরা ${surahBanglaName(surah)} — আয়াত ${SabaqService.toBnDigits(from)}';
    }
    return 'সূরা ${surahBanglaName(surah)} — আয়াত '
        '${SabaqService.toBnDigits(from)}–${SabaqService.toBnDigits(to)}';
  }

  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc =>
      context.themeColors;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('হিফজ — মুখস্থ করুন')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('বারবার শুনে মুখস্থ করুন'),
            _buildLoopCard(),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: LoadingView(message: 'সূরা লোড হচ্ছে…'),
              )
            else if (_error != null)
              ErrorView(message: _error!, onRetry: _loadSurah)
            else ...[
              _buildPlayerList(),
              const SectionTitle('লুকিয়ে মনে করুন'),
              _buildRecallSection(),
            ],
            const SectionTitle('সবক • সবকি • মঞ্জিল'),
            _buildTrackerAddCard(),
            ...['sabaq', 'sabqi', 'manzil'].map(_buildTrackerCard),
            // স্পেসড রিভিশন (ধাপ ২ ব্যাচ ২) — আজ কী রিভিশন দরকার।
            const SectionTitle('আজকের রিভিশন'),
            _buildRevisionCard(),
            const SectionTitle('আমার বারবার ভুল'),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.history_edu,
                  size: 34,
                  color: _cs.primary,
                ),
                title: const Text(
                  'ভুলের ডায়েরি ও ড্রিল',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'তিলাওয়াত যাচাইয়ে যে শব্দগুলো ভুল হয়েছে, সেগুলোর '
                  'তালিকা ও শুধু ওই শব্দের ড্রিল।',
                  style: TextStyle(fontSize: 16),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ErrorDiaryScreen(),
                    ),
                  );
                },
              ),
            ),
            const SectionTitle('থামার চিহ্ন (ওয়াকফ)'),
            _buildWaqfCard(),
            const SectionTitle('মুতাশাবিহাত — মিলিয়ে ফেলবেন না'),
            ...kMutashabihat.map(_buildMutashabihatCard),
            const SizedBox(height: 8),
            Text(
              'মুতাশাবিহাতের তালিকাটা শুরু মাত্র — শিক্ষক যাচাই করে আরও যোগ করবেন, ইনশাআল্লাহ।',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: _tc.muted),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildLoopCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _surah,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'সূরা বেছে নিন'),
              items: kSurahs
                  .map(
                    (s) => DropdownMenuItem<int>(
                      value: s.number,
                      child: Text(
                        'সূরা ${s.banglaName} (${SabaqService.toBnDigits(s.ayahCount)} আয়াত)',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() => _surah = v);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fromCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'শুরু আয়াত'),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _toCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'শেষ আয়াত'),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _loadSurah,
                  child: const Text('লোড করুন'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('রিপিট: ', style: TextStyle(fontSize: 18)),
                Expanded(
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 1, label: Text('১')),
                      ButtonSegment(value: 3, label: Text('৩')),
                      ButtonSegment(value: 5, label: Text('৫')),
                      ButtonSegment(value: 10, label: Text('১০')),
                    ],
                    selected: {_repeat},
                    onSelectionChanged: (v) =>
                        setState(() => _repeat = v.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('গতি: ', style: TextStyle(fontSize: 18)),
                Expanded(
                  child: SegmentedButton<double>(
                    segments: const [
                      ButtonSegment(value: 0.5, label: Text('০.৫x')),
                      ButtonSegment(value: 0.75, label: Text('০.৭৫x')),
                      ButtonSegment(value: 1.0, label: Text('১x')),
                    ],
                    selected: {_speed},
                    onSelectionChanged: (v) async {
                      setState(() => _speed = v.first);
                      await AudioService.instance.setSpeed(v.first);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _playing ? _stopLoop : _startLoop,
              icon: Icon(_playing ? Icons.stop : Icons.play_arrow),
              label: Text(
                _playing
                    ? 'থামান'
                    : 'শোনা শুরু করুন — প্রতিটি আয়াত ${SabaqService.toBnDigits(_repeat)} বার',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'আসল কারির তিলাওয়াত শুনুন — AI কখনো কুরআন পড়ে না।',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: _tc.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerList() {
    final range = _rangeAyahs;
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < range.length; i++)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: _playing && _playIndex == i
                    ? _cs.secondary
                    : _cs.primaryContainer,
                child: Text(
                  SabaqService.toBnDigits(range[i].numberInSurah),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _playing && _playIndex == i
                        ? Colors.white
                        : _cs.primary,
                  ),
                ),
              ),
              title: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  range[i].arabicText,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 22, height: 1.8),
                ),
              ),
              trailing: _playing && _playIndex == i
                  ? Icon(Icons.volume_up, color: _cs.secondary)
                  : null,
              onTap: () {
                setState(() {
                  _playing = true;
                  _playIndex = i;
                  _repeatDone = 0;
                });
                unawaited(_playCurrent());
              },
            ),
        ],
      ),
    );
  }

  Widget _buildRecallSection() {
    final range = _rangeAyahs;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'মনে আছে: ${SabaqService.toBnDigits(_recallOk)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _cs.primary,
                  ),
                ),
                Text(
                  'মনে নেই: ${SabaqService.toBnDigits(_recallMiss)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _cs.error,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _recallOk = 0;
                    _recallMiss = 0;
                    _hidden.clear();
                  }),
                  child: const Text('আবার শুরু'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'চোখের বোতামে আয়াত লুকান, মনে মনে পড়ুন, তারপর দেখে মিলিয়ে নিন।',
              style: TextStyle(fontSize: 17, color: _tc.muted),
            ),
            const SizedBox(height: 12),
            for (final ayah in range) ...[
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: _cs.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'আয়াত ${SabaqService.toBnDigits(ayah.numberInSurah)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() {
                            if (_hidden.contains(ayah.numberInSurah)) {
                              _hidden.remove(ayah.numberInSurah);
                            } else {
                              _hidden.add(ayah.numberInSurah);
                            }
                          }),
                          icon: Icon(
                            _hidden.contains(ayah.numberInSurah)
                                ? Icons.visibility_off
                                : Icons.visibility,
                            size: 28,
                          ),
                          tooltip: 'লুকান / দেখান',
                        ),
                      ],
                    ),
                    if (_hidden.contains(ayah.numberInSurah))
                      Text(
                        '؟؟؟ — মনে করে বলুন, তারপর চোখের বোতামে দেখুন',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, color: _tc.muted),
                      )
                    else
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          ayah.arabicText,
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 24, height: 1.8),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      'ইঙ্গিত: ${ayah.banglaText}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() {
                              _recallOk++;
                              _hidden.remove(ayah.numberInSurah);
                            }),
                            child: const Text('মনে আছে ✓'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() {
                              _recallMiss++;
                              _hidden.remove(ayah.numberInSurah);
                            }),
                            child: const Text('মনে নেই ✗'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTrackerAddCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'আজকের পড়া যোগ করুন',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'sabaq', label: Text('সবক')),
                ButtonSegment(value: 'sabqi', label: Text('সবকি')),
                ButtonSegment(value: 'manzil', label: Text('মঞ্জিল')),
              ],
              selected: {_addCat},
              onSelectionChanged: (v) => setState(() => _addCat = v.first),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _addSurah,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'সূরা'),
              items: kSurahs
                  .map(
                    (s) => DropdownMenuItem<int>(
                      value: s.number,
                      child: Text(
                        'সূরা ${s.banglaName}',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() => _addSurah = v);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _addFromCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'শুরু আয়াত'),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _addToCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'শেষ আয়াত'),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _addItem,
                  child: const Text('যোগ করুন'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackerCard(String cat) {
    final items = _items[cat] ?? [];
    final done = _done[cat] ?? {};
    final doneCount = items.where(done.contains).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _kCategoryNames[cat]!,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${SabaqService.toBnDigits(doneCount)} / ${SabaqService.toBnDigits(items.length)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _cs.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: items.isEmpty ? 0 : doneCount / items.length,
              minHeight: 10,
              backgroundColor: _tc.accentLight,
              color: _cs.secondary,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text(
                'এখনো কিছু যোগ করা হয়নি — উপরে থেকে যোগ করুন।',
                style: TextStyle(fontSize: 17, color: _tc.muted),
              )
            else
              for (final key in items)
                CheckboxListTile(
                  value: done.contains(key),
                  title: Text(
                    _itemLabel(key),
                    style: const TextStyle(fontSize: 18),
                  ),
                  secondary: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _removeItem(cat, key),
                    tooltip: 'মুছে ফেলুন',
                  ),
                  onChanged: (v) => _toggleDone(cat, key, v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
          ],
        ),
      ),
    );
  }

  // --- স্পেসড রিভিশন (ধাপ ২ ব্যাচ ২) ------------------------------------
  Widget _buildRevisionCard() {
    final due = RevisionService.dueToday();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'যোগ করার দিন, ১ দিন পর, ৩ দিন পর ও ৭ দিন পর — এই নিয়মে '
              'পুরনো পড়া মনে করানো হয়। রিভিশন শেষ হলে টিক দিন।',
              style: TextStyle(fontSize: 17, color: _tc.muted),
            ),
            const SizedBox(height: 10),
            if (due.isEmpty)
              const Text(
                'আজ কোনো রিভিশন দরকার নেই, আলহামদুলিল্লাহ।',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              )
            else
              for (final item in due)
                CheckboxListTile(
                  value: false,
                  title: Text(
                    _itemLabel(item.key),
                    style: const TextStyle(fontSize: 18),
                  ),
                  subtitle: Text(
                    item.overdue
                        ? 'দেরি হয়ে গেছে — ${SabaqService.toBnDigits(item.daysSinceAdded)} দিন আগে যোগ করা'
                        : item.daysSinceAdded == 0
                            ? 'আজই যোগ করা — আজই একবার মনে করুন'
                            : '${SabaqService.toBnDigits(item.daysSinceAdded)} দিন আগে যোগ করা',
                    style: const TextStyle(fontSize: 16),
                  ),
                  secondary: IconButton(
                    icon: const Icon(Icons.menu_book),
                    tooltip: 'পড়ে দেখুন',
                    onPressed: () {
                      final parts = item.key.split(':');
                      final s = parts.length == 2
                          ? int.tryParse(parts[0])
                          : null;
                      final a = parts.length == 2
                          ? int.tryParse(parts[1])
                          : null;
                      if (s == null || a == null) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReaderScreen(
                            surahNumber: s,
                            initialAyah: a,
                          ),
                        ),
                      );
                    },
                  ),
                  onChanged: (v) async {
                    if (v == true) {
                      await RevisionService.markRevised(item.key);
                      if (mounted) setState(() {});
                    }
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaqfCard() {
    return Card(
      child: ExpansionTile(
        title: const Text(
          'থামার চিহ্নগুলো শিখুন',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        subtitle: const Text(
          'মুসহাফে এই চিহ্নগুলো বলে দেয় কোথায় থামবেন',
          style: TextStyle(fontSize: 17),
        ),
        children: [
          for (final sign in kWaqfSigns)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: _cs.primaryContainer,
                child: Text(
                  sign.sign,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _cs.primary,
                  ),
                ),
              ),
              title: Text(
                sign.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                sign.meaning,
                style: const TextStyle(fontSize: 17),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMutashabihatCard(MutashabihatPair pair) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'সূরা ${surahBanglaName(pair.surahA)} আয়াত ${SabaqService.toBnDigits(pair.ayahA)}'
              '  ↔  '
              'সূরা ${surahBanglaName(pair.surahB)} আয়াত ${SabaqService.toBnDigits(pair.ayahB)}',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'মিল: ${pair.sharedWords}',
              style: const TextStyle(fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              pair.warning,
              style: TextStyle(fontSize: 17, color: _cs.tertiary),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReaderScreen(
                      surahNumber: pair.surahA,
                      initialAyah: pair.ayahA,
                    ),
                  ),
                );
              },
              child: const Text('পড়ে দেখুন'),
            ),
          ],
        ),
      ),
    );
  }
}
