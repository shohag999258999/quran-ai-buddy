import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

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
      } else {
        _currentUrl = null;
      }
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

  /// Stream of player states so screens can show play/stop correctly.
  Stream<PlayerState> get stateStream => _player.onPlayerStateChanged;

  /// Play one ayah's audio. [speed] 0.5 / 0.75 / 1.0. [repeat] replays
  /// the same ayah 1, 3, 5 or 10 times (for memorisation).
  Future<void> playAyah(
    String url, {
    double speed = 1.0,
    int repeat = 1,
  }) async {
    await _player.stop();
    await _player.setPlaybackRate(speed);
    _currentUrl = url;
    _repeatLeft = repeat - 1;
    await _player.play(UrlSource(url));
  }

  /// Play the adhan. Falls back to the backup MP3 if the primary fails.
  Future<void> playAdhan() async {
    await _player.stop();
    await _player.setPlaybackRate(1.0);
    _currentUrl = null;
    _repeatLeft = 0;
    try {
      await _player.play(UrlSource(adhanUrl));
    } catch (_) {
      await _player.play(UrlSource(adhanBackupUrl));
    }
  }

  Future<void> stop() async {
    _repeatLeft = 0;
    _currentUrl = null;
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
