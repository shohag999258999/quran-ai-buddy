import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import '../data/adhan_voices.dart';
import 'storage_service.dart';

/// Single audio player for the whole app (ayah audio + adhan).
/// Only real qari recordings are ever played — the app has no AI voice
/// and never recites Quran by itself.
///
/// Adhan audio — verified live on 2026-12-08:
/// - Primary: https://www.islamcan.com/audio/adhan/azan1.mp3
///   (HTTP 200, audio/mpeg, real MP3, 133 seconds)
/// - Backup:  https://www.islamcan.com/audio/adhan/azan2.mp3
///   (HTTP 200, audio/mpeg, real MP3, 186 seconds)
class AudioService {
  AudioService._() {
    // ব্যাকগ্রাউন্ডে তিলাওয়াত (ধাপ ২ ব্যাচ ১): stayAwake=true হলে
    // Android MediaPlayer PARTIAL_WAKE_LOCK ধরে (audioplayers_android
    // MediaPlayerWrapper.kt যাচাই) — স্ক্রিন বন্ধ হলেও অডিও চলতে
    // থাকে। WAKE_LOCK অনুমতি ম্যানিফেস্টে যোগ করা হয়েছে।
    unawaited(
      _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            stayAwake: true,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
        ),
      ),
    );
    _player.onPlayerComplete.listen((_) async {
      if (_disposed) return;
      if (_repeatLeft > 0 && _currentUrl != null) {
        _repeatLeft--;
        try {
          await _player.play(UrlSource(_currentUrl!));
        } catch (_) {
          // Playback error mid-repeat: stop quietly, UI shows the state.
          _repeatLeft = 0;
          _currentUrl = null;
        }
        return;
      }
      // Whole-surah queue (voice chat): advance to the next ayah.
      if (_queue != null && _queueIndex < _queue!.length - 1) {
        _queueIndex++;
        _currentUrl = _queue![_queueIndex];
        try {
          await _player.play(UrlSource(_currentUrl!));
        } catch (_) {
          _currentUrl = null;
          _queue = null;
        }
        return;
      }
      // বান্ডল করা asset-এর সারি (হরফ/নাম/দোয়া) — পরেরটা বাজানো।
      if (_assetQueue != null && _assetQueueIndex < _assetQueue!.length - 1) {
        final next = _assetQueueIndex + 1;
        try {
          await _player.play(AssetSource(_assetQueue![next]));
          _assetQueueIndex = next;
        } catch (_) {
          // পরের ফাইল না থাকলে সারির তার পরেরটা চেষ্টা করা হয়।
          unawaited(_playAssetAt(next + 1, skipMissing: true));
        }
        return;
      }
      _currentUrl = null;
      _queue = null;
      _assetQueue = null;
    });
  }

  static final AudioService instance = AudioService._();

  static const String adhanUrl =
      'https://www.islamcan.com/audio/adhan/azan1.mp3';
  static const String adhanBackupUrl =
      'https://www.islamcan.com/audio/adhan/azan2.mp3';

  final AudioPlayer _player = AudioPlayer();
  String? _currentUrl;
  int _repeatLeft = 0;
  bool _disposed = false;

  /// Queue for playing a whole surah ayah by ayah (voice chat).
  List<String>? _queue;
  int _queueIndex = 0;

  /// বান্ডল করা অডিও asset-এর সারি (হরফ/নাম/দোয়ার মানুষের কণ্ঠের
  /// রেকর্ডিং)। সূরা/আয়াতের URL-সারি থেকে আলাদা — কারণ এগুলো ফাইল,
  /// URL নয়।
  List<String>? _assetQueue;
  int _assetQueueIndex = 0;

  /// একটা বান্ডল করা অডিও asset বাজানো। asset না থাকলে false —
  /// কলার তখন বাংলা ব্যাখ্যা বলে বা দুঃখ প্রকাশ করে।
  Future<bool> playAsset(String assetPath) async {
    _assetQueue = [assetPath];
    _assetQueueIndex = 0;
    return _playAssetAt(0, skipMissing: false);
  }

  /// একাধিক বান্ডল করা অডিও asset একে একে বাজানো (যেমন ৯৯ নাম)।
  /// মাঝে কোনো ফাইল না থাকলে সেটা বাদ দিয়ে পরেরটা বাজে।
  Future<bool> playAssets(List<String> assetPaths) async {
    if (assetPaths.isEmpty) return false;
    _assetQueue = assetPaths;
    _assetQueueIndex = 0;
    return _playAssetAt(0, skipMissing: true);
  }

  Future<bool> _playAssetAt(int index, {required bool skipMissing}) async {
    final queue = _assetQueue;
    if (queue == null) return false;
    for (var i = index; i < queue.length; i++) {
      _assetQueueIndex = i;
      try {
        await _player.stop();
        await _player.setPlaybackRate(1.0);
        _queue = null;
        _queueIndex = 0;
        _currentUrl = null;
        _repeatLeft = 0;
        await _player.play(AssetSource(queue[i]));
        return true;
      } catch (_) {
        if (!skipMissing) {
          _assetQueue = null;
          return false;
        }
        // পরের ফাইলটা চেষ্টা করা হয়।
      }
    }
    _assetQueue = null;
    return false;
  }

  /// Stream of player states so screens can show play/stop correctly.
  Stream<PlayerState> get stateStream => _player.onPlayerStateChanged;

  /// Play one ayah's audio. [speed] 0.5 / 0.75 / 1.0. [repeat] replays
  /// the same ayah 1, 3, 5 or 10 times (for memorisation).
  /// [localPath] is set when the ayah was downloaded in the offline
  /// pack — the file plays instead of the URL (no internet needed).
  Future<void> playAyah(
    String url, {
    double speed = 1.0,
    int repeat = 1,
    String? localPath,
  }) async {
    await _player.stop();
    await _player.setPlaybackRate(speed);
    _queue = null;
    _queueIndex = 0;
    _assetQueue = null;
    _currentUrl = url;
    _repeatLeft = repeat - 1;
    if (localPath != null) {
      await _player.play(DeviceFileSource(localPath));
    } else {
      await _player.play(UrlSource(url));
    }
  }

  /// Play a whole surah (or any list of ayah audio URLs) one ayah after
  /// another, using the same real qari recordings. Used by voice chat
  /// when the user asks to hear a surah.
  Future<void> playAyahs(List<String> urls, {double speed = 1.0}) async {
    if (urls.isEmpty) return;
    await _player.stop();
    await _player.setPlaybackRate(speed);
    _queue = urls;
    _queueIndex = 0;
    _assetQueue = null;
    _repeatLeft = 0;
    _currentUrl = urls.first;
    await _player.play(UrlSource(urls.first));
  }

  /// Play the adhan in the chosen voice.
  ///
  /// Resolution order: [voiceId] → this prayer's own voice
  /// ([prayerKey]) → the global voice from Settings → the bundled
  /// default. Returns false when the resolved voice has no audio yet
  /// (e.g. Qari Ubaidullah — the recording still has to be provided),
  /// so the caller can say so in Bangla instead of failing silently.
  /// A stream that fails falls back to the voice's backup URL, then
  /// to the default adhan.
  Future<bool> playAdhan({String? voiceId, String? prayerKey}) async {
    String id = voiceId ?? '';
    if (id.isEmpty && prayerKey != null) {
      id = StorageService.adhanVoiceForPrayer(prayerKey);
    }
    if (id.isEmpty) id = StorageService.adhanVoiceId();
    final voice = AdhanVoices.byId(id) ?? AdhanVoices.byId('default')!;
    if (!voice.available) return false;
    await _player.stop();
    await _player.setPlaybackRate(1.0);
    _queue = null;
    _queueIndex = 0;
    _assetQueue = null;
    _currentUrl = null;
    _repeatLeft = 0;
    final urls = <String>[voice.url];
    if (voice.backupUrl != null) urls.add(voice.backupUrl!);
    final fallback = AdhanVoices.byId('default')!;
    if (fallback.url != voice.url) urls.add(fallback.url);
    for (final url in urls) {
      try {
        await _player.play(UrlSource(url));
        return true;
      } catch (_) {
        // পরের URL-টি চেষ্টা করা হয়।
      }
    }
    return false;
  }

  Future<void> stop() async {
    _repeatLeft = 0;
    _currentUrl = null;
    _queue = null;
    _queueIndex = 0;
    _assetQueue = null;
    await _player.stop();
  }

  Future<void> setSpeed(double speed) async {
    await _player.setPlaybackRate(speed);
  }

  Future<void> dispose() async {
    _disposed = true;
    await _player.dispose();
  }
}
