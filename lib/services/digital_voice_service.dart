// ডিজিটাল ভয়েস — ফোনের নিজের শোনা/বলা ব্যবস্থার উপর নির্ভর করে না।
//
// সমস্যা ছিল: ভয়েস চ্যাট আর কায়দার স্পিকার ফোনের speech_to_text /
// flutter_tts ব্যবহার করত — ব্যবহারকারীর Vivo ফোনে সেগুলো চুপচাপ
// ব্যর্থ হয় (বাংলা শোনা/কণ্ঠ নেই), তাই মাইক বোতামে কিছুই হতো না।
//
// নতুন পথ (সবটাই ক্লাউড, Gemini চাবি দিয়ে — চাবি সেটিংস থেকে নেওয়া
// হয়, কোডে কখনো লেখা হয় না):
// - শোনা: মাইকে রেকর্ড (record প্যাকেজ — শুধু অডিও ধরে, ফোনের
//   শোনার ব্যবস্থা লাগে না) → gemini-3.5-transcribe দিয়ে লেখায়
//   রূপান্তর (বাংলা/ইংরেজি/আরবি যেকোনো ভাষা)।
// - বলা: Gemini TTS দিয়ে ক্লাউড কণ্ঠে অডিও বানানো — Voice Picker-এ
//   বাছাই করা নামের কণ্ঠে (ডিফল্ট পুরুষ: Fenrir, নারী: Kore) →
//   audioplayers দিয়ে বাজানো।
// - চাবি না থাকলে ভয়েসে বলা যাবে না — স্ক্রিনে বাংলায় জানানো হয়,
//   কখনো চুপচাপ কিছু হয় না।
//
// v1.0.5 (২০২৬-১২-০৮) — দ্রুত ও নির্ভরযোগ্য ভয়েস/কল:
// - 429/503/নেটওয়ার্ক ব্যর্থতায় exponential backoff-সহ অটো-রিট্রাই
//   (সর্বোচ্চ ৩ বার: ১, ২, ৪ সেকেন্ড) + মডেল ফলব্যাক (চ্যাট ও TTS)।
// - স্ট্রিমিং উত্তর: [speakLive] লেখার টুকরো আসার সাথে সাথে বাক্য
//   শেষ হলেই সেটা বলে — পুরো উত্তর অপেক্ষা করতে হয় না। (Gemini Live /
//   native-audio মডেল এই চাবিতে নেই — 404 — তাই WebSocket লাইভ সম্ভব
//   নয়; এটাই চাবি দিয়ে করা যায় এমন দ্রুততম পথ।)
// - রেকর্ডিংয়ের শুরু-শেষের নীরবতা ছাঁটা হয় (ছোট ফাইল, দ্রুত পাঠানো);
//   ১.৫ সেকেন্ড নীরবতা পেলে নিজে থেকে থামে (অটো-স্টপ), কম শব্দেও
//   শোনে (সংবেদনশীলতা -৪৫ dB); সর্বোচ্চ ৬০ সেকেন্ড।
// - লাইভ স্ট্যাটাস ([statusStream]): শুনছি / পাঠাচ্ছি / লেখায়
//   রূপান্তর / ভাবছি / বলছি — স্ক্রিন সবসময় দেখায়।
// - কোনো ধাপ ব্যর্থ হলে [lastErrorBn]-এ বাংলায় কারণ থাকে — স্ক্রিন
//   সেটা দেখায়; চুপচাপ ব্যর্থ হওয়া নেই।
//
// কঠোর নিয়ম:
// - AI কণ্ঠ কখনো কুরআন তিলাওয়াত করে না — তিলাওয়াত শুধু আসল কারির
//   রেকর্ডিংয়ে (AudioService)। এই সার্ভিস শুধু বাংলা ব্যাখ্যা বলে।
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import 'gemini_key_service.dart';
import 'storage_service.dart';

/// পুরুষ কণ্ঠ / মহিলা কণ্ঠ — ব্যবহারকারীর পছন্দ, ফোনে মনে থাকে।
enum VoiceGender { male, female }

/// মাইকের অনুমতির ফল।
enum MicPermission { granted, denied, permanentlyDenied }

/// ভয়েস পাইপলাইনের বর্তমান ধাপ — স্ক্রিনে লাইভ দেখানোর জন্য।
enum VoiceStatus { idle, listening, sending, transcribing, thinking, speaking }

class DigitalVoiceService {
  DigitalVoiceService._();

  static final DigitalVoiceService instance = DigitalVoiceService._();

  /// TTS মডেলের ফলব্যাক ক্রম — প্রথমটা না পেলে পরেরটা।
  /// (২০২৬-১২-০৮-এ যাচাই: 2.5-flash-preview-tts চলে; 3.8-flash-lite-tts
  /// কোটা শেষ ছিল — 429; তাই একটায় আটকে না থেকে ক্রমে চেষ্টা করা হয়।)
  static const List<String> _ttsModels = [
    'gemini-2.5-flash-preview-tts',
    'gemini-3.8-flash-lite-tts',
    'gemini-3.1-flash-tts-preview',
    'gemini-3.8-flash-tts',
  ];

  /// চ্যাট মডেলের ফলব্যাক ক্রম (ট্রান্সক্রাইব ফলব্যাকের জন্য)।
  static const List<String> _chatModels = [
    'gemini-3.5-flash-lite',
    'gemini-3.5-flash',
    'gemini-flash-lite-latest',
  ];

  static const String _transcribeModel = 'gemini-3.5-transcribe';

  /// পুরুষ কণ্ঠের নাম (Gemini TTS) / মহিলা কণ্ঠের নাম।
  static const String maleVoiceName = 'Fenrir';
  static const String femaleVoiceName = 'Kore';

  /// কণ্ঠ শুনে দেখার নমুনা বাক্য।
  static const String previewSample =
      'আসসালামু আলাইকুম। আমি কুরআন AI Buddy। ধীরে ধীরে, মিষ্টি করে '
      'শেখাবো, ইনশাআল্লাহ।';

  /// রিট্রাইয়ের অপেক্ষা — exponential backoff (সেকেন্ড)।
  static const List<int> _retryDelaysSec = [1, 2, 4];

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  VoiceGender _gender =
      StorageService.voiceGender() == 'female'
          ? VoiceGender.female
          : VoiceGender.male;

  VoiceGender get gender => _gender;
  bool get isRecording => _isRecording;
  bool _isRecording = false;
  bool _speaking = false;
  bool get isSpeaking => _speaking;

  /// স্পিকার চালু/বন্ধ — কল স্ক্রিনের স্পিকার বোতাম। বন্ধ থাকলে কণ্ঠের
  /// অডিও বাজবে না, শুধু লেখা দেখাবে (চুপচাপ জায়গায় কাজে লাগে)।
  bool speakerOn = true;

  /// শেষ ব্যর্থতার কারণ (বাংলায়) — স্ক্রিনে দেখানোর জন্য।
  String? _lastErrorBn;
  String? get lastErrorBn => _lastErrorBn;

  // --- লাইভ স্ট্যাটাস ------------------------------------------------------
  final _statusController = StreamController<VoiceStatus>.broadcast();
  VoiceStatus _status = VoiceStatus.idle;

  /// স্ক্রিন এই স্ট্রিম শুনে "শুনছি… / ভাবছি… / বলছি…" দেখায়।
  Stream<VoiceStatus> get statusStream => _statusController.stream;
  VoiceStatus get currentStatus => _status;

  void _setStatus(VoiceStatus status) {
    if (_status == status) return;
    _status = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  // --- নীরবতা শনাক্ত করে অটো-স্টপ ------------------------------------------
  StreamSubscription<Amplitude>? _ampSub;
  DateTime? _recordStartedAt;
  DateTime? _lastSpeechAt;
  bool _heardSpeech = false;

  /// ১.৫ সেকেন্ড নীরবতা (বা ১০ সেকেন্ডে কিছু না বলা, বা ৬০ সেকেন্ড
  /// পূর্ণ) হলে স্ক্রিনকে জানানো হয় — স্ক্রিন তখন রেকর্ড থামিয়ে
  /// পাঠিয়ে দেয়। ব্যবহারকারীকে আবার ট্যাপ করে থামাতে হয় না।
  VoidCallback? onSilenceAutoStop;

  void _onAmplitude(Amplitude amp) {
    if (!_isRecording) return;
    final now = DateTime.now();
    final started = _recordStartedAt;
    if (started != null && now.difference(started).inSeconds >= 60) {
      _autoStopRecording();
      return;
    }
    if (amp.current > -45) {
      // কথা শোনা যাচ্ছে — সংবেদনশীলতা বেশি রাখা হয়েছে, কম শব্দেও ধরে।
      _lastSpeechAt = now;
      _heardSpeech = true;
      return;
    }
    if (!_heardSpeech) {
      // এখনো কিছু বলা হয়নি — ১০ সেকেন্ড চুপ থাকলে নিজে থেকে থামে।
      if (started != null && now.difference(started).inSeconds >= 10) {
        _autoStopRecording();
      }
      return;
    }
    if (_lastSpeechAt != null &&
        now.difference(_lastSpeechAt!).inMilliseconds >= 1500) {
      _autoStopRecording();
    }
  }

  void _autoStopRecording() {
    if (!_isRecording) return;
    _ampSub?.cancel();
    _ampSub = null;
    onSilenceAutoStop?.call();
  }

  Future<void> _stopAmplitudeWatch() async {
    await _ampSub?.cancel();
    _ampSub = null;
  }

  // --- কণ্ঠ বাছাই ----------------------------------------------------------
  /// বর্তমানে বাছাই করা কণ্ঠের নাম (Voice Picker) — না থাকলে লিঙ্গের
  /// ডিফল্ট (পুরুষ Fenrir, নারী Kore)।
  String get voiceName =>
      StorageService.voiceName() ??
      (_gender == VoiceGender.female ? femaleVoiceName : maleVoiceName);

  /// নাম ধরে কণ্ঠ বাছাই (Voice Picker) — লিঙ্গও সাথে বদলায়।
  /// বাছাই সাথে সাথে লাইভ ভয়েস (পরের সেশন) ও শেখানোর TTS-এ কাজ করে।
  Future<void> setVoice(String name, VoiceGender gender) async {
    _gender = gender;
    await StorageService.setVoiceGender(
      gender == VoiceGender.female ? 'female' : 'male',
    );
    await StorageService.setVoiceName(name);
    await stopSpeaking();
  }

  Future<void> setGender(VoiceGender gender) async {
    final saved = StorageService.voiceName();
    if (_gender == gender && saved == null) return;
    _gender = gender;
    await StorageService.setVoiceGender(
      gender == VoiceGender.female ? 'female' : 'male',
    );
    // লিঙ্গ বদলালে নামের বাছাই মুছে যায় — লিঙ্গের ডিফল্ট কণ্ঠ বাজবে।
    await StorageService.setVoiceName(null);
    await stopSpeaking();
  }

  // --- মাইকের অনুমতি ------------------------------------------------------
  Future<MicPermission> ensureMicPermission() async {
    try {
      var status = await Permission.microphone.status;
      if (status.isGranted || status.isLimited) {
        return MicPermission.granted;
      }
      if (status.isPermanentlyDenied) {
        return MicPermission.permanentlyDenied;
      }
      status = await Permission.microphone.request();
      if (status.isGranted || status.isLimited) {
        return MicPermission.granted;
      }
      if (status.isPermanentlyDenied) {
        return MicPermission.permanentlyDenied;
      }
      return MicPermission.denied;
    } catch (e) {
      debugPrint('Mic permission check failed: $e');
      return MicPermission.denied;
    }
  }

  Future<void> openMicSettings() async {
    try {
      await openAppSettings();
    } catch (_) {}
  }

  Future<bool> hasKey() async => await GeminiKeyService.instance.hasKey();

  // --- রেকর্ড করা ----------------------------------------------------------
  String get _recordPath =>
      '${Directory.systemTemp.path}/quran_buddy_voice.wav';

  /// মাইকে রেকর্ড শুরু। চাবি না থাকলে false (শোনা যাবে না — চাবি
  /// লাগে, কারণ লেখায় রূপান্তর ক্লাউডে হয়)।
  Future<bool> startRecording() async {
    _lastErrorBn = null;
    if (!await hasKey()) {
      _lastErrorBn =
          'ভয়েসে বলতে Gemini চাবি লাগবে — সেটিংসে চাবি বসান (ফ্রি)। '
          'লিখে জিজ্ঞেস করতে পারেন।';
      return false;
    }
    if (_isRecording) return true;
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        _lastErrorBn = 'মাইকের অনুমতি দেওয়া হয়নি — অনুমতি দিয়ে আবার চেষ্টা করুন।';
        return false;
      }
      await _player.stop();
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: _recordPath,
      );
      _isRecording = true;
      _heardSpeech = false;
      _lastSpeechAt = null;
      _recordStartedAt = DateTime.now();
      _setStatus(VoiceStatus.listening);
      await _stopAmplitudeWatch();
      _ampSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 200))
          .listen(_onAmplitude, onError: (_) {});
      return true;
    } catch (e) {
      debugPrint('Record start failed: $e');
      _isRecording = false;
      _setStatus(VoiceStatus.idle);
      _lastErrorBn = 'রেকর্ড শুরু করা যায়নি — আবার চেষ্টা করুন।';
      return false;
    }
  }

  /// রেকর্ড থামিয়ে ফাইলের পথ ফেরায় (না পারলে null)।
  /// ফেরানোর আগে শুরু-শেষের নীরবতা ছাঁটা হয় — ফাইল ছোট হয়,
  /// আপলোড দ্রুত হয়।
  Future<String?> stopRecording() async {
    if (!_isRecording) return null;
    await _stopAmplitudeWatch();
    try {
      final path = await _recorder.stop();
      _isRecording = false;
      _setStatus(VoiceStatus.sending);
      if (path == null) return null;
      final file = File(path);
      if (!await file.exists() || await file.length() < 500) {
        _lastErrorBn = 'কিছু শোনা যায়নি — আবার বলুন।';
        _setStatus(VoiceStatus.idle);
        return null;
      }
      final trimmed = await _trimSilence(path);
      if (trimmed == null) {
        _lastErrorBn = 'কিছু শোনা যায়নি — আবার বলুন।';
        _setStatus(VoiceStatus.idle);
        return null;
      }
      return trimmed;
    } catch (e) {
      debugPrint('Record stop failed: $e');
      _isRecording = false;
      _setStatus(VoiceStatus.idle);
      _lastErrorBn = 'রেকর্ড থামানো যায়নি — আবার চেষ্টা করুন।';
      return null;
    }
  }

  Future<void> cancelRecording() async {
    await _stopAmplitudeWatch();
    try {
      await _recorder.cancel();
    } catch (_) {}
    _isRecording = false;
    _setStatus(VoiceStatus.idle);
  }

  /// WAV (16kHz, mono, 16-bit) ফাইলের শুরু-শেষের নীরবতা ছাঁটা।
  /// নীরব ফাইল হলে null ফেরায়।
  Future<String?> _trimSilence(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      const headerSize = 44;
      if (bytes.length < headerSize + 3200) return path;
      final sampleCount = (bytes.length - headerSize) ~/ 2;
      final data = ByteData.sublistView(bytes, headerSize);
      const threshold = 500; // 32767-এর মধ্যে — কম শব্দও ধরা পড়ে
      var first = -1;
      var last = -1;
      for (var i = 0; i < sampleCount; i++) {
        if (data.getInt16(i * 2, Endian.little).abs() > threshold) {
          if (first < 0) first = i;
          last = i;
        }
      }
      if (first < 0) return null; // পুরোটাই নীরব
      const pad = 1600; // ১০০ মিলিসেকেন্ড করে দুই পাশে রাখা
      first = (first - pad).clamp(0, sampleCount);
      last = (last + pad).clamp(0, sampleCount - 1);
      final trimmedBytes = (last - first + 1) * 2;
      final out = BytesBuilder();
      final header = ByteData(headerSize);
      header.buffer.asUint8List().setAll(0, bytes.sublist(0, headerSize));
      header.setUint32(4, 36 + trimmedBytes, Endian.little);
      header.setUint32(40, trimmedBytes, Endian.little);
      out.add(header.buffer.asUint8List());
      out.add(
        bytes.sublist(headerSize + first * 2, headerSize + (last + 1) * 2),
      );
      final trimmedPath =
          '${Directory.systemTemp.path}/quran_buddy_voice_trim.wav';
      await File(trimmedPath).writeAsBytes(out.toBytes(), flush: true);
      return trimmedPath;
    } catch (e) {
      debugPrint('Trim failed: $e');
      return path;
    }
  }

  // --- Gemini API ----------------------------------------------------------
  Map<String, String> _headers(String key) => {
    'Content-Type': 'application/json',
    'x-goog-api-key': key,
  };

  static bool _isRetryableStatus(int status) =>
      status == 429 || status == 500 || status == 502 || status == 503 ||
      status == 504;

  static String _errorBnFor(int status) {
    switch (status) {
      case 429:
        return 'ফ্রি কোটা শেষ হয়ে গেছে মনে হচ্ছে — কিছুক্ষণ পরে আবার '
            'চেষ্টা করুন।';
      case 503:
        return 'অনলাইন AI সার্ভার এখন ব্যস্ত (কোড ৫০৩) — একটু পরে আবার '
            'চেষ্টা করুন।';
      case 404:
        return 'এই মডেলটি এখন পাওয়া যাচ্ছে না।';
      case 400:
      case 401:
      case 403:
        return 'Gemini চাবিতে সমস্যা আছে মনে হচ্ছে — সেটিংসে চাবি দেখে '
            'নিন।';
      default:
        return 'অনলাইন AI-এর সাথে যোগাযোগ হয়নি (কোড $status) — '
            'ইন্টারনেট দেখে আবার চেষ্টা করুন।';
    }
  }

  /// একবার POST করে; 429/503/5xx/নেটওয়ার্ক ব্যর্থতায় exponential
  /// backoff-সহ (১, ২, ৪ সেকেন্ড) সর্বোচ্চ [maxAttempts] বার চেষ্টা
  /// করে। ব্যর্থ হলে null আর [lastErrorBn]-এ বাংলায় কারণ।
  Future<Map<String, dynamic>?> _postJson(
    String model,
    Map<String, dynamic> body, {
    int timeoutSeconds = 30,
    int maxAttempts = 3,
  }) async {
    final key = await GeminiKeyService.instance.readKey();
    if (key == null || key.isEmpty) {
      _lastErrorBn = 'Gemini চাবি দেওয়া নেই — সেটিংসে চাবি বসান (ফ্রি)।';
      return null;
    }
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '$model:generateContent',
    );
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final response = await http
            .post(uri, headers: _headers(key), body: jsonEncode(body))
            .timeout(Duration(seconds: timeoutSeconds));
        if (response.statusCode == 200) {
          return jsonDecode(response.body) as Map<String, dynamic>;
        }
        debugPrint('Gemini $model error: ${response.statusCode}');
        _lastErrorBn = _errorBnFor(response.statusCode);
        if (!_isRetryableStatus(response.statusCode)) return null;
        // 404 রিট্রাই করে লাভ নেই — মডেল ফলব্যাকে যাবে।
        if (response.statusCode == 404) return null;
      } catch (e) {
        debugPrint('Gemini $model failed (attempt $attempt): $e');
        _lastErrorBn =
            'অনলাইন AI-এর সাথে যোগাযোগ হয়নি — ইন্টারনেট দেখে আবার '
            'চেষ্টা করুন।';
      }
      if (attempt < maxAttempts - 1) {
        final delaySec = attempt < _retryDelaysSec.length
            ? _retryDelaysSec[attempt]
            : 4;
        await Future.delayed(Duration(seconds: delaySec));
      }
    }
    return null;
  }

  /// মডেলের তালিকা ক্রমে চেষ্টা করা — প্রথমটা না পারলে পরেরটা।
  Future<Map<String, dynamic>?> _postJsonWithFallback(
    List<String> models,
    Map<String, dynamic> body, {
    int timeoutSeconds = 30,
  }) async {
    for (final model in models) {
      final data = await _postJson(
        model,
        body,
        timeoutSeconds: timeoutSeconds,
        maxAttempts: 2,
      );
      if (data != null) return data;
    }
    return null;
  }

  static List<dynamic> _responseParts(Map<String, dynamic> data) {
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) return const [];
    final content =
        (candidates.first as Map<String, dynamic>)['content']
            as Map<String, dynamic>?;
    return (content?['parts'] as List<dynamic>?) ?? const [];
  }

  // --- শোনা কথা লেখায় রূপান্তর --------------------------------------------
  /// রেকর্ড করা অডিও ফাইলকে লেখায় রূপান্তর করে।
  /// [arabic] true হলে আরবি তিলাওয়াত হুবহু আরবিতে লেখা হয়
  /// (তিলাওয়াত যাচাইয়ের জন্য)।
  Future<String?> transcribeFile(String path, {bool arabic = false}) async {
    _lastErrorBn = null;
    _setStatus(VoiceStatus.transcribing);
    try {
      final bytes = await File(path).readAsBytes();
      final b64 = base64Encode(bytes);
      final data = await _postJson(
        _transcribeModel,
        {
          'contents': [
            {
              'parts': [
                {
                  'inlineData': {'mimeType': 'audio/wav', 'data': b64},
                },
              ],
            },
          ],
        },
        timeoutSeconds: 45,
      );
      if (data != null) {
        final text = _responseParts(
          data,
        ).where((p) => (p as Map)['text'] != null).map((p) => (p as Map)['text'] as String).join(' ').trim();
        if (text.isNotEmpty) return text;
      }
      // ট্রান্সক্রাইব মডেল না পারলে সাধারণ মডেল দিয়ে চেষ্টা।
      final fallback = await _postJsonWithFallback(
        _chatModels,
        {
          'contents': [
            {
              'parts': [
                {
                  'inlineData': {'mimeType': 'audio/wav', 'data': b64},
                },
                {
                  'text': arabic
                      ? 'এই অডিওতে যে আরবি তিলাওয়াত আছে, হুবহু আরবিতে লিখে দাও। শুধু আরবি লেখাটাই দাও, আর কিছু নয়।'
                      : 'এই অডিওতে যা বলা হয়েছে, হুবহু সেই ভাষায় লিখে দাও। শুধু কথাটাই লেখো, আর কিছু নয়।',
                },
              ],
            },
          ],
        },
        timeoutSeconds: 45,
      );
      if (fallback == null) return null;
      final text = _responseParts(fallback)
          .where((p) => (p as Map)['text'] != null)
          .map((p) => (p as Map)['text'] as String)
          .join(' ')
          .trim();
      if (text.isEmpty) {
        _lastErrorBn = 'কথাটা বোঝা যায়নি — পরিষ্কার করে আবার বলুন।';
        return null;
      }
      return text;
    } catch (e) {
      debugPrint('Transcribe failed: $e');
      _lastErrorBn = 'কথাটা লেখায় রূপান্তর করা যায়নি — আবার চেষ্টা করুন।';
      return null;
    } finally {
      _setStatus(VoiceStatus.idle);
    }
  }

  // --- বলা (Gemini TTS) ----------------------------------------------------
  /// লেখাকে কণ্ঠের অডিওতে রূপান্তর করে (WAV বাইট)। না পারলে null।
  /// TTS মডেলের ক্রমে চেষ্টা করা হয় — একটা ব্যর্থ হলেই চুপচাপ থেমে
  /// যাওয়া হয় না।
  Future<Uint8List?> synthesize(String text, VoiceGender gender) async {
    _lastErrorBn = null;
    final clean = text.trim();
    if (clean.isEmpty) return null;
    // বাছাই করা কণ্ঠের নাম (লিঙ্গ মিললে); না মিললে লিঙ্গের ডিফল্ট।
    final name = gender == _gender
        ? voiceName
        : (gender == VoiceGender.female ? femaleVoiceName : maleVoiceName);
    for (final model in _ttsModels) {
      final wav = await _synthesizeWithModel(clean, name, model);
      if (wav != null) return wav;
    }
    _lastErrorBn ??= 'কণ্ঠের অডিও বানানো যায়নি — আবার চেষ্টা করুন।';
    return null;
  }

  /// কারি-স্টাইলের TTS নির্দেশ — ৯৯ নামের উচ্চারণে সব কণ্ঠে একই
  /// লেখা + একই নির্দেশ যায় (শুধু কণ্ঠের নাম বদলায়), যাতে সব
  /// কণ্ঠে উচ্চারণ একই থাকে। Gemini TTS-এ স্টাইল নির্দেশ লেখার
  /// শুরুতেই দিতে হয় (ডকুমেন্টেড প্যাটার্ন)।
  static String qariRecitationPrompt(String arabicTashkeel) =>
      'Recite slowly and clearly, like a professional Quran reciter, '
      'with correct Tajweed and Makhraj: $arabicTashkeel';

  /// পূর্ণ তাশকিল আরবি কারির মতো করে বলা — বাছাই করা কণ্ঠে
  /// (বা দেওয়া কণ্ঠে)। তাশকিল ছাড়া লেখা কখনো এখানে পাঠানো হয় না।
  /// সৎ সীমা: AI কণ্ঠ মানুষের কণ্ঠের হুবহু নকল নয় — তবে উচ্চারণ
  /// (মাখরাজ, তাশকিল, ধীরতা) হুবহু মিলবে।
  Future<bool> speakQari(String arabicTashkeel, {String? voiceName}) async {
    final name = voiceName ?? this.voiceName;
    _lastErrorBn = null;
    await stopSpeaking();
    if (!speakerOn) return true;
    _speaking = true;
    _setStatus(VoiceStatus.speaking);
    try {
      final wav = await synthesizeWithVoice(
        qariRecitationPrompt(arabicTashkeel),
        name,
      );
      if (wav == null) {
        _speaking = false;
        _setStatus(VoiceStatus.idle);
        return false;
      }
      final ok = await playWavBytes(wav);
      _speaking = false;
      _setStatus(VoiceStatus.idle);
      return ok;
    } catch (e) {
      debugPrint('SpeakQari failed: $e');
      _speaking = false;
      _setStatus(VoiceStatus.idle);
      _lastErrorBn ??= 'বলা যায়নি — আবার চেষ্টা করুন।';
      return false;
    }
  }

  /// নাম ধরে কণ্ঠে অডিও বানানো — Voice Picker-এর প্রিভিউয়ের জন্য।
  Future<Uint8List?> synthesizeWithVoice(
    String text,
    String voiceName,
  ) async {
    _lastErrorBn = null;
    final clean = text.trim();
    if (clean.isEmpty) return null;
    for (final model in _ttsModels) {
      final wav = await _synthesizeWithModel(clean, voiceName, model);
      if (wav != null) return wav;
    }
    _lastErrorBn ??= 'কণ্ঠের অডিও বানানো যায়নি — আবার চেষ্টা করুন।';
    return null;
  }

  Future<Uint8List?> _synthesizeWithModel(
    String text,
    String voiceName,
    String model,
  ) async {
    final data = await _postJson(
      model,
      {
        'contents': [
          {
            'parts': [
              {'text': text},
            ],
          },
        ],
        'generationConfig': {
          'responseModalities': ['AUDIO'],
          'speechConfig': {
            'voiceConfig': {
              'prebuiltVoiceConfig': {'voiceName': voiceName},
            },
          },
        },
      },
      timeoutSeconds: 45,
      maxAttempts: 2,
    );
    if (data == null) return null;
    for (final part in _responseParts(data)) {
      final inline = (part as Map<String, dynamic>)['inlineData']
          as Map<String, dynamic>?;
      final b64 = inline?['data'] as String?;
      if (b64 != null && b64.isNotEmpty) {
        final pcm = base64Decode(b64);
        return _pcmToWav(pcm, sampleRate: 24000);
      }
    }
    return null;
  }

  /// 16-bit mono PCM-কে WAV বাইটে রূপান্তর (হেডার যোগ করে)।
  Uint8List _pcmToWav(Uint8List pcm, {required int sampleRate}) {
    const headerSize = 44;
    final total = headerSize + pcm.length;
    final out = BytesBuilder();
    final header = ByteData(headerSize);
    void writeString(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        header.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeString(0, 'RIFF');
    header.setUint32(4, total - 8, Endian.little);
    writeString(8, 'WAVE');
    writeString(12, 'fmt ');
    header.setUint32(16, 16, Endian.little); // fmt chunk size
    header.setUint16(20, 1, Endian.little); // PCM
    header.setUint16(22, 1, Endian.little); // mono
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * 2, Endian.little); // byte rate
    header.setUint16(32, 2, Endian.little); // block align
    header.setUint16(34, 16, Endian.little); // bits per sample
    writeString(36, 'data');
    header.setUint32(40, pcm.length, Endian.little);
    out.add(header.buffer.asUint8List());
    out.add(pcm);
    return out.toBytes();
  }

  /// WAV বাইট বাজিয়ে শেষ হওয়া পর্যন্ত অপেক্ষা করে। বাজাতে
  /// পারলে true; না পারলে false (আর [lastErrorBn]-এ কারণ)।
  Future<bool> playWavBytes(Uint8List wav) async {
    try {
      await _player.stop();
      final done = Completer<void>();
      late StreamSubscription<void> sub;
      sub = _player.onPlayerComplete.listen((_) {
        if (!done.isCompleted) done.complete();
      });
      await _player.play(BytesSource(wav));
      await done.future.timeout(
        const Duration(seconds: 180),
        onTimeout: () {},
      );
      await sub.cancel();
      return true;
    } catch (e) {
      debugPrint('Play WAV failed: $e');
      _lastErrorBn = 'অডিও বাজানো যায়নি — আবার চেষ্টা করুন।';
      return false;
    }
  }

  /// লেখাটি মুখে বলে (Gemini TTS)। লম্বা লেখা বাক্যে ভেঙে একে
  /// একে বলা হয়। বলা গেলে true; না গেলে false।
  /// স্পিকার বন্ধ থাকলে অডিও বাজানো হয় না — শুধু লেখা দেখায়।
  Future<bool> speak(String text, {VoiceGender? gender}) async {
    final g = gender ?? _gender;
    _lastErrorBn = null;
    await stopSpeaking();
    if (!speakerOn) return true;
    _speaking = true;
    _setStatus(VoiceStatus.speaking);
    try {
      final chunks = _splitForSpeech(text);
      for (final chunk in chunks) {
        if (!_speaking) return false;
        final wav = await synthesize(chunk, g);
        if (wav == null) {
          _speaking = false;
          _setStatus(VoiceStatus.idle);
          return false;
        }
        final ok = await playWavBytes(wav);
        if (!ok || !_speaking) {
          _speaking = false;
          _setStatus(VoiceStatus.idle);
          return false;
        }
      }
      _speaking = false;
      _setStatus(VoiceStatus.idle);
      return true;
    } catch (e) {
      debugPrint('Speak failed: $e');
      _speaking = false;
      _setStatus(VoiceStatus.idle);
      _lastErrorBn ??= 'বলা যায়নি — আবার চেষ্টা করুন।';
      return false;
    }
  }

  /// স্ট্রিমিং উত্তর মুখে বলা — লেখার টুকরো ([deltas]) আসার সাথে
  /// সাথে বাক্য শেষ হলেই সেটা বলে, পুরো উত্তর অপেক্ষা করে না।
  /// এতে ব্যবহারকারী থামার পর প্রথম কথাটা অনেক তাড়াতাড়ি শোনা যায়।
  /// পুরো লেখাটি ফেরায় (খালি হলে অনলাইন উত্তর আসেনি)।
  /// [onText] দিয়ে পর্দায় লেখাটি সাথে সাথে দেখানো যায়।
  Future<String> speakLive(
    Stream<String> deltas, {
    VoiceGender? gender,
    void Function(String fullText)? onText,
  }) async {
    final g = gender ?? _gender;
    _lastErrorBn = null;
    await stopSpeaking();
    _speaking = true;
    _setStatus(VoiceStatus.thinking);
    final pending = <String>[];
    final fullText = StringBuffer();
    var leftover = StringBuffer();
    var streamDone = false;

    void pushSentences(String chunk, {bool flush = false}) {
      leftover.write(chunk);
      final text = leftover.toString();
      final parts = text.split(RegExp(r'(?<=[।!?\n])\s+'));
      final complete = flush
          ? parts
          : parts.sublist(0, parts.length - 1);
      for (final p in complete) {
        final s = p.trim();
        if (s.isNotEmpty) pending.add(s);
      }
      leftover = StringBuffer(
        flush ? '' : (parts.isEmpty ? '' : parts.last),
      );
    }

    final sub = deltas.listen(
      (d) {
        fullText.write(d);
        onText?.call(fullText.toString());
        pushSentences(d);
      },
      onError: (_) {
        streamDone = true;
      },
      onDone: () {
        pushSentences('', flush: true);
        streamDone = true;
      },
    );
    try {
      while (!streamDone || pending.isNotEmpty) {
        if (!_speaking) break;
        // স্পিকার বন্ধ: অডিও বাজানো হয় না — লেখা জমতে থাকে, পর্দায় দেখায়।
        if (!speakerOn) {
          pending.clear();
          if (!streamDone) {
            await Future.delayed(const Duration(milliseconds: 60));
            continue;
          }
          break;
        }
        if (pending.isEmpty) {
          await Future.delayed(const Duration(milliseconds: 60));
          continue;
        }
        final sentence = pending.removeAt(0);
        final wav = await synthesize(sentence, g);
        if (wav == null) continue; // এই বাক্যটা বলা গেল না — পরেরটা বলা হবে
        if (!_speaking) break;
        _setStatus(VoiceStatus.speaking);
        final ok = await playWavBytes(wav);
        if (!ok || !_speaking) break;
      }
    } finally {
      await sub.cancel();
      _speaking = false;
      _setStatus(VoiceStatus.idle);
    }
    return fullText.toString().trim();
  }

  /// বলা থামানো।
  Future<void> stopSpeaking() async {
    _speaking = false;
    _setStatus(VoiceStatus.idle);
    try {
      await _player.stop();
    } catch (_) {}
  }

  /// লম্বা লেখা বাক্যে ভেঙে দেওয়া — একবারে বেশি বড় লেখা TTS-এ
  /// না পাঠিয়ে ছোট ছোট অংশে বলা হয়।
  List<String> _splitForSpeech(String text) {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return const [];
    if (clean.length <= 700) return [clean];
    final parts = clean.split(RegExp(r'(?<=[।!?])\s+'));
    final chunks = <String>[];
    var current = StringBuffer();
    for (final part in parts) {
      if (current.length + part.length + 1 > 700 && current.isNotEmpty) {
        chunks.add(current.toString().trim());
        current = StringBuffer();
      }
      if (current.isNotEmpty) current.write(' ');
      current.write(part);
    }
    if (current.isNotEmpty) chunks.add(current.toString().trim());
    return chunks;
  }

  Future<void> dispose() async {
    _speaking = false;
    await _stopAmplitudeWatch();
    try {
      await _recorder.dispose();
    } catch (_) {}
    try {
      await _player.dispose();
    } catch (_) {}
    await _statusController.close();
  }
}
