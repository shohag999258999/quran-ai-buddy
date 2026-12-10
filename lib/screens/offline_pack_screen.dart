// অফলাইন প্যাক (পরিকল্পনা §৩(ক)-১) — ডাউনলোডের অগ্রগতি, আকার,
// মোছার বোতাম।
//
// ১. পুরো কুরআনের লেখা (আরবি + বাংলা অর্থ) — ডাউনলোড শেষ হলে
//    রিডারে "অফলাইনে পড়া যাবে"।
// ২. জুজ আম্মার অডিও (৩৭ সূরা, বর্তমান কারির কণ্ঠে) — শেষ হলে
//    জুজ আম্মা ইন্টারনেট ছাড়াই শোনা যায়।
// ৩. পুরো অডিও প্যাক এই ব্যাচে নয় (প্রায় ১.৫–২ GB — আলাদা ধাপে)।
import 'package:material_ui/material_ui.dart';

import '../data/qaris.dart';
import '../services/app_language.dart';
import '../services/offline_pack_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class OfflinePackScreen extends StatefulWidget {
  const OfflinePackScreen({super.key});

  @override
  State<OfflinePackScreen> createState() => _OfflinePackScreenState();
}

class _OfflinePackScreenState extends State<OfflinePackScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  bool _textDownloading = false;
  bool _audioDownloading = false;
  int _textDone = 0;
  int _textTotal = OfflinePackService.totalSurahs;
  int _audioDone = 0;
  int _audioTotal = OfflinePackService.juzAmmaAyahCount;
  int _textSize = 0;
  int _audioSize = 0;
  String _audioQariId = '';
  bool _textComplete = false;
  bool _audioComplete = false;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    final (done, total) = await OfflinePackService.juzAmmaAudioProgress(
      StorageService.qariId(),
    );
    if (!mounted) return;
    setState(() {
      _textDone = OfflinePackService.textPackDoneCount();
      _textSize = OfflinePackService.textPackSizeBytes();
      _textComplete = OfflinePackService.isTextPackComplete();
      _audioDone = done;
      _audioTotal = total;
      _audioSize = OfflinePackService.offlineAudioSizeBytes();
      _audioQariId = StorageService.offlineAudioQari();
      _audioComplete = StorageService.offlineAudioDone();
    });
  }

  Future<void> _downloadText() async {
    if (_textDownloading) return;
    setState(() => _textDownloading = true);
    final failed = await OfflinePackService.downloadTextPack(
      (done, total, surah) {
        if (!mounted) return;
        setState(() {
          _textDone = done;
          _textTotal = total;
        });
      },
    );
    await _refreshStatus();
    if (!mounted) return;
    setState(() => _textDownloading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failed.isEmpty
              ? AppText.t('offline_ready')
              : '${AppText.t('download_failed')} '
                    '(${AppLanguageService.digits(failed.length)})',
        ),
      ),
    );
  }

  Future<void> _downloadAudio() async {
    if (_audioDownloading) return;
    setState(() => _audioDownloading = true);
    final qariId = StorageService.qariId();
    final failed = await OfflinePackService.downloadJuzAmmaAudio(
      qariId,
      (done, total) {
        if (!mounted) return;
        setState(() {
          _audioDone = done;
          _audioTotal = total;
        });
      },
    );
    await _refreshStatus();
    if (!mounted) return;
    setState(() => _audioDownloading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failed == 0
              ? AppText.t('offline_ready')
              : '${AppText.t('download_failed')} '
                    '(${AppLanguageService.digits(failed)})',
        ),
      ),
    );
  }

  Future<void> _deleteText() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppText.t('delete_confirm')),
        content: Text(AppText.t('delete_text_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppText.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppText.t('delete')),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await OfflinePackService.deleteTextPack();
    await _refreshStatus();
  }

  Future<void> _deleteAudio() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppText.t('delete_confirm')),
        content: Text(AppText.t('delete_audio_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppText.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppText.t('delete')),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await OfflinePackService.deleteJuzAmmaAudio(StorageService.qariId());
    await _refreshStatus();
  }

  @override
  Widget build(BuildContext context) {
    final qariName = _audioQariId.isEmpty
        ? qariById(StorageService.qariId()).nameBn
        : qariById(_audioQariId).nameBn;
    return Scaffold(
      appBar: AppBar(title: Text(AppText.t('menu_offline'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ১. পুরো কুরআনের লেখা
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppText.t('offline_text_title'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppText.t('offline_text_desc'),
                    style: const TextStyle(fontSize: 18, height: 1.6),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: _textTotal == 0
                        ? 0
                        : _textDone / _textTotal,
                    minHeight: 10,
                    backgroundColor: _tc.accentLight,
                    color: _cs.secondary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${AppLanguageService.digits(_textDone)} / '
                    '${AppLanguageService.digits(_textTotal)} '
                    '${AppLanguageService.isEnglish ? 'surahs' : 'সূরা'}'
                    ' • ${AppText.t('size')}: '
                    '${OfflinePackService.formatSize(_textSize)}',
                    style: const TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 12),
                  if (_textComplete)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _cs.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '✓ ${AppText.t('offline_ready')}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _cs.onPrimaryContainer,
                        ),
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed:
                          _textDownloading ? null : _downloadText,
                      child: Text(
                        _textDownloading
                            ? AppText.t('downloading')
                            : AppText.t('download'),
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  if (_textDownloading) ...[
                    const SizedBox(height: 8),
                    Text(
                      AppText.t('download_may_take_time'),
                      style: TextStyle(
                        fontSize: 16,
                        color: _tc.muted,
                      ),
                    ),
                  ],
                  if (_textDone > 0) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: _deleteText,
                      child: Text(
                        AppText.t('delete'),
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // ২. জুজ আম্মার অডিও
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppText.t('offline_audio_title'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppText.t('offline_audio_desc'),
                    style: const TextStyle(fontSize: 18, height: 1.6),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${AppText.t('qari_label')}: $qariName',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: _audioTotal == 0
                        ? 0
                        : _audioDone / _audioTotal,
                    minHeight: 10,
                    backgroundColor: _tc.accentLight,
                    color: _cs.secondary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${AppLanguageService.digits(_audioDone)} / '
                    '${AppLanguageService.digits(_audioTotal)} '
                    '${AppLanguageService.isEnglish ? 'ayahs' : 'আয়াত'}'
                    ' • ${AppText.t('size')}: '
                    '${OfflinePackService.formatSize(_audioSize)}',
                    style: const TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 12),
                  if (_audioComplete)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _cs.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '✓ ${AppText.t('offline_ready')}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _cs.onPrimaryContainer,
                        ),
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed:
                          _audioDownloading ? null : _downloadAudio,
                      child: Text(
                        _audioDownloading
                            ? AppText.t('downloading')
                            : AppText.t('download'),
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  if (_audioDownloading) ...[
                    const SizedBox(height: 8),
                    Text(
                      AppText.t('download_may_take_time'),
                      style: TextStyle(
                        fontSize: 16,
                        color: _tc.muted,
                      ),
                    ),
                  ],
                  if (_audioDone > 0) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: _deleteAudio,
                      child: Text(
                        AppText.t('delete'),
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppText.t('full_audio_note'),
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: _tc.muted,
            ),
          ),
        ],
      ),
    );
  }
}
