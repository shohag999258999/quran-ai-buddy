import 'dart:async';
import 'dart:typed_data';

import 'package:avatar_lipsync/avatar_lipsync.dart';

// লাইভ মডেল-অডিওর LipSyncSource — avatar_lipsync প্যাকেজের
// LipSyncDriver-কে খাওয়ানো হয়, যাতে কল স্ক্রিনের রোবটের মুখ
// মডেলের কথার তালে নড়ে (JALI ভিসেম: স্বরধ্বনির আকৃতি, ঠোঁট বন্ধ,
// চোয়াল — শুধু জোরে-আস্তে নয়)।
//
// ঘড়ি: প্যাকেজের clock_speech_source-এর মতো Stopwatch ঘড়ি —
// just_audio-র StreamAudioSource-এর position interrupt-এ নতুন
// সোর্সে শূন্যে ফিরে যায়, তাই সেটা একটানা ঘড়ি হিসেবে চলে না।
// মডেলের অডিও সার্ভার থেকে রিয়েল-টাইমে আসে আর প্লেয়ার প্রায়
// সাথে সাথেই বাজায়, তাই দেয়াল-ঘড়ি থেকে ~০.১২ সেকেন্ড
// (আউটপুট ল্যাটেন্সির অনুমান) বাদ দিয়ে audibleTime ধরা হয়।
// সৎ সীমা: লাইভ ভয়েস শুধু অডিও পাঠায়, ঠোঁটের তথ্য নয় — তাই
// আগে থেকে বানানো ভিডিওর মতো শতভাগ নিখুঁত হবে না; তাল মিলবে।
class LiveLipSyncSource implements LipSyncSource {
  final _chunks = StreamController<SpeechChunk>.broadcast();
  final _flushes = StreamController<double>.broadcast();
  final _clock = Stopwatch();
  bool _playing = false;

  @override
  Stream<SpeechChunk> get chunks => _chunks.stream;

  @override
  Stream<double> get flushes => _flushes.stream;

  @override
  double? get audibleTime {
    if (!_playing) return null;
    final t = _clock.elapsedMicroseconds / 1e6 - _outputLatency;
    return t < 0 ? 0 : t;
  }

  /// আউটপুট ল্যাটেন্সির অনুমান (সেকেন্ড) — just_audio স্ট্রিম
  /// বাফারের জন্য।
  static const double _outputLatency = 0.12;

  /// মডেলের PCM16 চাংক (24 kHz, mono) — WebSocket থেকে আসার
  /// সাথে সাথেই দিতে হবে, বাজার আগে।
  void feedPcm(Uint8List pcm) {
    if (pcm.isEmpty || _chunks.isClosed) return;
    if (!_clock.isRunning) _clock.start();
    _playing = true;
    final now = audibleTime ?? 0;
    _chunks.add(
      SpeechChunk(
        samples: pcm16ToSamples(pcm),
        startTime: now + 0.05,
        sampleRate: 24000,
      ),
    );
  }

  /// বাজানো কাটা হয়েছে (barge-in / থামানো) — এই সময়ের পরের
  /// অডিও আর শোনা যাবে না, মুখও থেমে যাবে।
  void stop() {
    if (_flushes.isClosed) return;
    _flushes.add(audibleTime ?? 0);
    _playing = false;
  }

  /// সেশন শেষ — ঘড়ি শূন্যে, পরের কলে নতুন করে শুরু।
  void reset() {
    _clock
      ..stop()
      ..reset();
    _playing = false;
  }

  void dispose() {
    _chunks.close();
    _flushes.close();
  }
}
