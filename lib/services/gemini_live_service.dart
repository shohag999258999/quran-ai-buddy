// Gemini Live — আসল রিয়েল-টাইম ভয়েস (WebSocket, দ্বিমুখী অডিও)।
//
// just_audio-র StreamAudioSource-কে প্যাকেজটি experimental হিসেবে
// চিহ্নিত করেছে — এটাই লাইভ PCM স্ট্রিম বাজানোর অফিসিয়াল পথ
// (just_audio 0.10.6-এ পিন করা), তাই নিচের ignore ইচ্ছাকৃত।
// ignore_for_file: experimental_member_use
//
// ## যাচাই করা সত্য (২০২৬-১২-০৯, ব্যবহারকারীর ফ্রি চাবি দিয়ে)
// - `gemini-4-live` (প্রধান) ও `gemini-2.5-flash-native-audio-preview-09-2025`
//   (ফলব্যাক) — দুটোই ফ্রি টিয়ারে খোলে; বিলিং/কার্ড কিছু লাগে না।
//   অফিসিয়াল প্রাইসিং পাতায় দুটোরই Free Tier: input/output "Free of charge"।
// - WebSocket: wss://generativelanguage.googleapis.com/ws/google.ai.
//   generativelanguage.v1beta.GenerativeService.BidiGenerateContent
// - চাবি `x-goog-api-key` হেডারে দিতে হয় — URL-এর `?key=`-এ নয়
//   (কোয়েরি-প্যারামে চাবি একবারের বেশি চলে না — যাচাই করা)।
// - প্রথম অডিও: gemini-4-live ~০.৭ সেকেন্ড, ফলব্যাক মডেল ~২.০ সেকেন্ড।
// - সার্ভার নিজে barge-in করে — ব্যবহারকারী মডেলের কথা থামিয়ে বললে
//   সার্ভার `interrupted` পাঠিয়ে মডেলকে থামিয়ে দেয় (যাচাই করা)।
// - `activityEnd` পাঠানো যাবে না — automatic activity detection চালু
//   থাকলে সংযোগ 1007 দিয়ে বন্ধ হয়ে যায় (যাচাই করা)।
// - মডেলের অডিও: 24 kHz mono 16-bit PCM। মাইক: 16 kHz mono PCM।
//
// ## ফুল-ডুপ্লেক্স (ChatGPT ভয়েসের মতো, v1.0.16)
// - মডেল বলার সময়ও মাইক খোলা থাকে — ব্যবহারকারী মাঝখানে বললেই
//   সার্ভারের VAD ধরে `interrupted` পাঠায়, বাজতে থাকা মডেল-অডিও
//   সাথে সাথে ফেলে দেওয়া হয়, তারপর দ্রুত জবাব আসে। মাইক বন্ধ করে
//   দেওয়া সমাধান নয় — স্পিকারের আওয়াজ মাইকে ফিরে আসা (echo)
//   ঠেকানো হয় ডিভাইসের echo cancellation (record: echoCancel) +
//   সেটআপের `realtimeInputConfig` (শুরু HIGH, শেষ LOW, নীরবতা
//   500ms) দিয়ে। মাইক বন্ধ হয় শুধু স্পষ্ট নির্দেশে — কারির অডিও
//   বা TTS বাজার সময় স্ক্রিন setMicPaused(true) ডাকে।
// - সংযোগ ছিন্ন হলে একবার নিজে থেকে আবার যুক্ত হওয়ার চেষ্টা করা হয়;
//   সেশন বন্ধের সতর্কবার্তা (goAway) এলে ৪৫ সেকেন্ড পর নতুন সেশন।
// - প্রতিটা পালায় প্রথম অডিও আসার সময় মাপা হয় (debugPrint +
//   [averageFirstAudioLatencyMs]) — গতির প্রমাণ ফোনেই দেখা যায়।
//
// ## নিয়ম
// - AI কণ্ঠ কখনো কুরআন পড়ে না — সূরা/আয়াত চাইলে স্ক্রিন আসল কারির
//   অডিও বাজায় (turnComplete-এর পর [onTurnComplete] দেখে)।
// - লাইভ না খুললে স্ক্রিন পুরনো পথে (রেকর্ড → ট্রান্সক্রাইব → স্ট্রিমিং
//   চ্যাট → TTS) চলে — কিছু ভাঙে না।
// - চাবি কখনো এই ফাইলে লেখা হয় না — স্ক্রিন নিরাপদ স্টোরেজ থেকে
//   পড়ে [start]-এ দেয়।
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:web_socket_channel/io.dart';

import '../data/gemini_voices.dart';
import 'digital_voice_service.dart';
import 'live_lipsync_source.dart';
import 'storage_service.dart';

/// লাইভ সেশনের অবস্থা।
enum LiveStatus {
  idle,
  connecting,
  listening,
  thinking,
  speaking,
  error,
}

class GeminiLiveService {
  GeminiLiveService._();

  static final GeminiLiveService instance = GeminiLiveService._();

  static const _wsUrl =
      'wss://generativelanguage.googleapis.com/ws/'
      'google.ai.generativelanguage.v1beta.GenerativeService.'
      'BidiGenerateContent';

  /// প্রধান মডেল — যাচাই করা: ব্যবহারকারীর ফ্রি চাবিতে খোলে,
  /// প্রথম অডিও ~০.৭ সেকেন্ডে আসে (২০২৬-১২-০৯)।
  static const String primaryModel = 'gemini-4-live';

  /// ফলব্যাক মডেল — প্রথম অডিও ~২.০ সেকেন্ড (একই দিন যাচাই)।
  static const String fallbackModel =
      'gemini-2.5-flash-native-audio-preview-09-2025';

  /// মডেলের অডিও: 24 kHz mono 16-bit PCM।
  static const int modelSampleRate = 24000;

  /// মাইকের অডিও: 16 kHz mono 16-bit PCM।
  static const int micSampleRate = 16000;

  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _wsSub;
  Completer<bool>? _setupCompleter;

  final AudioRecorder _mic = AudioRecorder();
  StreamSubscription<Uint8List>? _micSub;

  AudioPlayer? _player;
  _LiveWavSource? _audioSource;
  StreamController<Uint8List>? _audioSink;

  Timer? _thinkingTimer;
  Timer? _goAwayTimer;

  bool _setupDone = false;
  bool _starting = false;
  bool _stopping = false; // stop() চলছে — তখন সকেট বন্ধের ভুল জানানো হয় না
  bool _modelSpeaking = false;
  bool _micMuted = false; // ব্যবহারকারী/স্ক্রিন মাইক বন্ধ রেখেছে
  // মডেল বলার সময় মাইক আর বন্ধ করা হয় না (full-duplex) — আগের
  // `_micGated` তুলে দেওয়া হয়েছে, কারণ ওটাই মাঝখানে কথা বলা আটকে
  // দিত। মাইক বন্ধ হয় শুধু স্পষ্ট নির্দেশে (কারির অডিও/TTS বাজার
  // সময় স্ক্রিন setMicPaused(true) ডাকে)।
  bool _reconnecting = false; // মাঝখানে সংযোগ ছিন্ন হলে আবার যুক্ত হচ্ছি
  int _reconnectAttempts = 0;

  // --- গতির মাপ (প্রমাণসহ) ---
  DateTime? _setupSentAt; // সেটআপ পাঠানোর সময় (সেশন-শুরুর প্রথম অডিও)
  DateTime? _lastInputDeltaAt; // ব্যবহারকারীর শেষ কথা-টুকরো আসার সময়
  DateTime? _turnFirstAudioAt; // এই পালায় মডেলের প্রথম অডিও আসার সময়
  int? _sessionFirstAudioMs; // সেটআপ → প্রথম অডিও (মিলিসেকেন্ড)
  final List<int> _firstAudioLatenciesMs = []; // প্রতি পালার প্রথম-অডিও সময়
  int _interruptCount = 0; // সার্ভার কতবার মডেলকে থামিয়েছে (barge-in)
  String _inText = '';
  String _outText = '';
  String? _apiKey;
  VoiceGender _gender = VoiceGender.male;
  String _systemPrompt = '';

  LiveStatus _status = LiveStatus.idle;
  LiveStatus get status => _status;

  final _statusController = StreamController<LiveStatus>.broadcast();
  Stream<LiveStatus> get statusStream => _statusController.stream;

  final _inputController = StreamController<String>.broadcast();

  /// লাইভ মডেল-অডিওর লিপ-সিঙ্ক সোর্স — কল স্ক্রিনের রোবট
  /// অবতার avatar_lipsync ড্রাইভার দিয়ে এই সোর্স থেকে মুখের
  /// ভিসেম পায়। সিঙ্গেলটন সার্ভিসের সাথে একটাই থাকে।
  final LiveLipSyncSource lipSyncSource = LiveLipSyncSource();

  /// ব্যবহারকারীর কথার লেখা — টুকরো টুকরো আসে।
  Stream<String> get inputDeltaStream => _inputController.stream;

  final _outputController = StreamController<String>.broadcast();

  /// মডেলের কথার লেখা — টুকরো টুকরো আসে।
  Stream<String> get outputDeltaStream => _outputController.stream;

  /// এক পালা শেষ হলে — (ব্যবহারকারীর লেখা, মডেলের লেখা)।
  void Function(String userText, String modelText)? onTurnComplete;

  /// সেটআপে ব্যর্থ হলে বা কলের মাঝখানে সংযোগ ছিন্ন হলে।
  void Function(String banglaMessage)? onError;

  String? lastErrorBn;

  bool get isLive => _channel != null && _setupDone;

  bool get _micShouldPause => _micMuted;

  /// সেশন শুরুর প্রথম অডিও আসতে কত সময় লেগেছিল (মিলিসেকেন্ড)।
  int? get sessionFirstAudioMs => _sessionFirstAudioMs;

  /// শেষ পালায় প্রথম অডিও আসতে কত সময় লেগেছিল (মিলিসেকেন্ড)।
  int? get lastTurnFirstAudioMs =>
      _firstAudioLatenciesMs.isEmpty ? null : _firstAudioLatenciesMs.last;

  /// সব পালার প্রথম-অডিও সময়ের গড় (মিলিসেকেন্ড)।
  double? get averageFirstAudioLatencyMs => _firstAudioLatenciesMs.isEmpty
      ? null
      : _firstAudioLatenciesMs.reduce((a, b) => a + b) /
            _firstAudioLatenciesMs.length;

  /// এই কলের সব পালার প্রথম-অডিও সময় (মিলিসেকেন্ড)।
  List<int> get firstAudioLatenciesMs =>
      List.unmodifiable(_firstAudioLatenciesMs);

  /// মাঝখানে কথা বলে মডেলকে কতবার থামানো হয়েছে।
  int get interruptCount => _interruptCount;

  void _setStatus(LiveStatus s) {
    if (_status == s) return;
    _status = s;
    if (!_statusController.isClosed) _statusController.add(s);
  }

  /// লাইভ সেশন শুরু করা। সফল হলে true — মাইক চালু, মডেল শুনছে।
  /// ব্যর্থ হলে false — তখন স্ক্রিন পুরনো ভয়েস পথে চলবে।
  Future<bool> start({
    required String apiKey,
    required VoiceGender gender,
    required String systemPrompt,
  }) async {
    if (_starting) return false;
    if (isLive) return true;
    _starting = true;
    _apiKey = apiKey;
    _gender = gender;
    _systemPrompt = systemPrompt;
    lastErrorBn = null;
    _firstAudioLatenciesMs.clear();
    _sessionFirstAudioMs = null;
    _interruptCount = 0;
    _reconnectAttempts = 0;
    _setStatus(LiveStatus.connecting);
    // দ্রুত শুরুর চেষ্টা: প্রধান মডেল → ফলব্যাক মডেল → ২ সেকেন্ড
    // অপেক্ষা করে প্রধান মডেলে আবার (429/503 ক্ষণিকের হলে এতেই খুলে
    // যায়)। শেষ চেষ্টায় VAD কনফিগ ছাড়া সাদাসিধে সেটআপ — যাতে
    // কনফিগ-জনিত সমস্যা থাকলেও লাইভ খোলে।
    bool ok = false;
    try {
      ok = await _connect(model: primaryModel);
      if (!ok) ok = await _connect(model: fallbackModel);
      if (!ok) {
        await Future.delayed(const Duration(seconds: 2));
        if (!_stopping) {
          ok = await _connect(model: primaryModel, withVad: false);
        }
      }
    } catch (_) {
      ok = false;
    }
    _starting = false;
    if (!ok) {
      lastErrorBn ??= 'লাইভে যুক্ত হওয়া যায়নি — ইন্টারনেট দেখুন।';
      _setStatus(LiveStatus.error);
      onError?.call(lastErrorBn!);
      await _cleanup();
      return false;
    }
    return true;
  }

  /// কণ্ঠ বদলে (পুরুষ/মহিলা) সেশন আবার শুরু করা।
  Future<bool> restartWithGender({
    required VoiceGender gender,
    required String systemPrompt,
  }) async {
    final key = _apiKey;
    if (key == null) return false;
    await stop();
    return start(apiKey: key, gender: gender, systemPrompt: systemPrompt);
  }

  /// লাইভে লেখা পাঠানো — মডেল মুখে উত্তর দেয় (সালাম, প্রিভিউ নয় —
  /// প্রিভিউয়ের জন্য স্ক্রিন TTS ব্যবহার করে)।
  Future<void> sendText(String text) async {
    if (!isLive || text.trim().isEmpty) return;
    _sendJson({
      'realtimeInput': {'text': text.trim()},
    });
  }

  /// মডেল বলার সময় মাইক ট্যাপ করলে থামিয়ে শোনা (barge-in)।
  /// বাজতে থাকা পুরনো অডিও ফেলে দিয়ে মাইক চালু করা হয়।
  Future<void> interrupt() async {
    if (!isLive) return;
    _thinkingTimer?.cancel();
    lipSyncSource.stop();
    await _resetAudioSource();
    // আংশিক পালা ইতিহাসে যায় না — ব্যবহারকারী এখন নতুন করে বলবে।
    _finishTurn(notifyTurn: false);
    _setStatus(LiveStatus.listening);
  }

  /// মাইক বন্ধ/চালু রাখা — কারির অডিও বা TTS বাজানোর সময় স্ক্রিন
  /// বন্ধ রাখে, যাতে মাইক নিজের আওয়াজ ধরে মডেলের কাছে না পাঠায়।
  Future<void> setMicPaused(bool paused) async {
    _micMuted = paused;
    await _applyMicGate();
  }

  /// সেশন পুরো বন্ধ করা — মাইক, প্লেয়ার, সকেট সব।
  Future<void> stop() async {
    _stopping = true;
    _thinkingTimer?.cancel();
    await _cleanup();
    _stopping = false;
    _setStatus(LiveStatus.idle);
  }

  // --- ভেতরের কাজ ----------------------------------------------------------

  Future<bool> _connect({
    required String model,
    bool withVad = true,
    Duration setupTimeout = const Duration(seconds: 12),
  }) async {
    await _cleanupSocket();
    _setupDone = false;
    final completer = Completer<bool>();
    _setupCompleter = completer;
    try {
      _channel = IOWebSocketChannel.connect(
        Uri.parse(_wsUrl),
        headers: {'x-goog-api-key': _apiKey!},
      );
    } catch (_) {
      _setupCompleter = null;
      return false;
    }
    _wsSub = _channel!.stream.listen(
      _onWsMessage,
      onError: (_) {
        if (!completer.isCompleted) completer.complete(false);
        _onSocketClosed();
      },
      onDone: () {
        if (!completer.isCompleted) completer.complete(false);
        _onSocketClosed();
      },
      cancelOnError: true,
    );
    _sendJson({
      'setup': {
        'model': 'models/$model',
        'generationConfig': {
          'responseModalities': ['AUDIO'],
          'speechConfig': {
            'voiceConfig': {
              // Voice Picker-এ বাছাই করা কণ্ঠ (লিঙ্গ মিললে); না থাকলে
              // লিঙ্গের ডিফল্ট (পুরুষ Fenrir, নারী Kore)।
              'prebuiltVoiceConfig': {
                'voiceName': geminiVoiceNameFor(
                  _gender,
                  StorageService.voiceName(),
                ),
              },
            },
          },
        },
        'systemInstruction': {
          'parts': [
            {'text': _systemPrompt},
          ],
        },
        'inputAudioTranscription': {},
        'outputAudioTranscription': {},
        // VAD কনফিগ (ফুল-ডুপ্লেক্সের জন্য): ব্যবহারকারীর কথা শুরু
        // সহজে ধরা হয় (HIGH), আর থামার সিদ্ধান্ত একটু দেরিতে নেওয়া
        // হয় (LOW) — যাতে কথার মাঝখানে বিরতিতে পালা শেষ না হয়।
        // silenceDurationMs 500ms — ব্যবহারকারী থামার আধ সেকেন্ড
        // পরেই জবাব শুরু হয়। activityHandling: ব্যবহারকারীর কথা
        // শুরু হলেই মডেল থামে।
        if (withVad)
          'realtimeInputConfig': {
            'automaticActivityDetection': {
              'disabled': false,
              'startOfSpeechSensitivity': 'START_SENSITIVITY_HIGH',
              'endOfSpeechSensitivity': 'END_SENSITIVITY_LOW',
              'prefixPaddingMs': 300,
              'silenceDurationMs': 500,
            },
            'activityHandling': 'START_OF_ACTIVITY_INTERRUPTS',
            'turnCoverage': 'TURN_INCLUDES_ALL_INPUT',
          },
      },
    });
    _setupSentAt = DateTime.now();
    bool ok;
    try {
      ok = await completer.future.timeout(setupTimeout);
    } on TimeoutException {
      ok = false;
    }
    _setupCompleter = null;
    if (!ok) {
      await _cleanupSocket();
      return false;
    }
    try {
      // আবার যুক্ত হওয়ার সময় মাইক/প্লেয়ার আগেই চলছে থাকতে পারে —
      // তখন নতুন করে চালু করা হয় না।
      if (_micSub == null) await _startMic();
      if (_player == null) await _startPlayer();
    } catch (_) {
      // মাইক/প্লেয়ার চালু না হলে লাইভ নয় — স্ক্রিন ফলব্যাকে যাবে।
      await _cleanupSocket();
      return false;
    }
    _reconnectAttempts = 0;
    await _applyMicGate();
    _setStatus(LiveStatus.listening);
    return true;
  }

  void _onWsMessage(dynamic raw) {
    Map<String, dynamic>? msg;
    try {
      msg = jsonDecode(raw as String) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (msg.containsKey('setupComplete')) {
      _setupDone = true;
      // টাইমআউটের পর setupComplete এলে completer আগেই শেষ — গার্ড
      // না থাকলে StateError ছুড়বে।
      if (_setupCompleter != null && !_setupCompleter!.isCompleted) {
        _setupCompleter!.complete(true);
      }
      return;
    }

    // সার্ভার সেশন বন্ধের আগে জানায় (goAway) — ৪৫ সেকেন্ড পর নিজে
    // থেকে নতুন সেশনে যুক্ত হওয়া হয়, যাতে কথা মাঝখানে থেমে না যায়।
    if (msg.containsKey('goAway')) {
      _goAwayTimer?.cancel();
      _goAwayTimer = Timer(const Duration(seconds: 45), () {
        if (isLive && !_stopping && !_reconnecting) {
          _reconnecting = true;
          unawaited(_reconnect());
        }
      });
      return;
    }
    final server = msg['serverContent'];
    if (server is! Map<String, dynamic>) return;
    // মডেলের অডিও।
    final modelTurn = server['modelTurn'];
    if (modelTurn is Map<String, dynamic>) {
      final parts = modelTurn['parts'];
      if (parts is List) {
        for (final part in parts) {
          if (part is Map<String, dynamic>) {
            final inline = part['inlineData'];
            if (inline is Map<String, dynamic>) {
              final data = inline['data'];
              if (data is String && data.isNotEmpty) {
                _onModelAudio(base64Decode(data));
              }
            }
          }
        }
      }
    }
    // ব্যবহারকারীর কথার লেখা।
    final inTr = server['inputTranscription'];
    if (inTr is Map<String, dynamic> && inTr['text'] is String) {
      final t = inTr['text'] as String;
      if (t.isNotEmpty) {
        _inText += t;
        // গতির মাপ: ব্যবহারকারীর শেষ কথা-টুকরো আসার সময় ধরে রাখা
        // হয় — প্রথম মডেল-অডিও এলে পার্থক্যটাই জবাবের দেরি।
        _lastInputDeltaAt = DateTime.now();
        if (!_inputController.isClosed) _inputController.add(t);
        _onUserSpeaking();
      }
    }
    // মডেলের কথার লেখা।
    final outTr = server['outputTranscription'];
    if (outTr is Map<String, dynamic> && outTr['text'] is String) {
      final t = outTr['text'] as String;
      if (t.isNotEmpty) {
        _outText += t;
        if (!_outputController.isClosed) _outputController.add(t);
      }
    }
    // মাঝখানে থামানো (barge-in — সার্ভার ব্যবহারকারীর কথা ধরে
    // মডেলকে থামিয়েছে)। বাজতে থাকা মডেল-অডিও সাথে সাথে ফেলে দেওয়া
    // হয় — নইলে বাফারের আওয়াজ চলতেই থাকত।
    if (server['interrupted'] == true) {
      _interruptCount++;
      lipSyncSource.stop();
      unawaited(_resetAudioSource());
      _finishTurn(notifyTurn: false);
      _setStatus(LiveStatus.listening);
      return;
    }
    // পালা শেষ।
    if (server['turnComplete'] == true) {
      _finishTurn();
    }
  }

  void _onUserSpeaking() {
    _thinkingTimer?.cancel();
    if (!_modelSpeaking) _setStatus(LiveStatus.listening);
    // ব্যবহারকারী থামার ০.৬ সেকেন্ড পরেও মডেল না বললে "ভাবছি…"।
    _thinkingTimer = Timer(const Duration(milliseconds: 600), () {
      if (!_modelSpeaking && isLive) _setStatus(LiveStatus.thinking);
    });
  }

  void _onModelAudio(Uint8List pcm) {
    if (!_modelSpeaking) {
      _modelSpeaking = true;
      _thinkingTimer?.cancel();
      // মাইক খোলাই থাকে (full-duplex) — ব্যবহারকারী মাঝখানে বললে
      // সার্ভারের VAD ধরে `interrupted` পাঠায়, মডেল সাথে সাথে থামে।
      _recordFirstAudioLatency();
      _setStatus(LiveStatus.speaking);
    }
    _audioSink?.add(pcm);
    // লিপ-সিঙ্ক: বাজার আগেই চাংক ড্রাইভারকে দেওয়া হয়।
    lipSyncSource.feedPcm(pcm);
  }

  /// প্রথম অডিও আসার সময় মাপা — সেশন-শুরুরটা একবার, প্রতি পালারটা
  /// প্রতিবার (ব্যবহারকারীর শেষ কথা-টুকরো → প্রথম মডেল-অডিও)।
  void _recordFirstAudioLatency() {
    final now = DateTime.now();
    if (_sessionFirstAudioMs == null && _setupSentAt != null) {
      _sessionFirstAudioMs = now.difference(_setupSentAt!).inMilliseconds;
      debugPrint('Live session first audio: ${_sessionFirstAudioMs}ms');
    }
    final lastIn = _lastInputDeltaAt;
    if (lastIn != null && _turnFirstAudioAt == null) {
      final ms = now.difference(lastIn).inMilliseconds;
      _turnFirstAudioAt = now;
      _firstAudioLatenciesMs.add(ms);
      debugPrint('Live turn first-audio latency: ${ms}ms');
    }
  }

  void _finishTurn({bool notifyTurn = true}) {
    _thinkingTimer?.cancel();
    final user = _inText.trim();
    final model = _outText.trim();
    final spoke = _modelSpeaking;
    _inText = '';
    _outText = '';
    _modelSpeaking = false;
    _turnFirstAudioAt = null;
    _lastInputDeltaAt = null;
    if (notifyTurn && (user.isNotEmpty || model.isNotEmpty || spoke)) {
      onTurnComplete?.call(user, model);
    }
    if (isLive) {
      // মাইক কখনো বন্ধ হয়নি (full-duplex) — আবার চালু করার কিছু নেই।
      _setStatus(LiveStatus.listening);
    }
  }

  void _onSocketClosed() {
    if (_stopping || !_setupDone) {
      return; // ইচ্ছা করে বন্ধ করা হয়েছে, বা সেটআপের সময় বন্ধ —
      // সেটআপ ব্যর্থতা _connect-ই জানায়।
    }
    // কলের মাঝখানে সংযোগ ছিন্ন হলে একবার নিজে থেকে আবার যুক্ত হওয়ার
    // চেষ্টা করা হয় — সফল হলে কথা চলতেই থাকে (ফলব্যাক পথে নামতে
    // হয় না)। ব্যর্থ হলেই তখন স্ক্রিনকে জানানো হয়।
    if (_reconnectAttempts < 1 && !_reconnecting) {
      _reconnectAttempts++;
      _reconnecting = true;
      _setStatus(LiveStatus.connecting);
      unawaited(_reconnect());
      return;
    }
    lastErrorBn = 'লাইভ সংযোগ ছিন্ন হয়েছে — সাধারণ ভয়েসে চলছে।';
    _setStatus(LiveStatus.error);
    onError?.call(lastErrorBn!);
    unawaited(_cleanup());
  }

  /// ছিন্ন সংযোগ আবার যুক্ত করা — সফল হলে লাইভ চলতেই থাকে।
  Future<void> _reconnect() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (_stopping) {
      _reconnecting = false;
      return;
    }
    bool ok = false;
    try {
      ok = await _connect(model: primaryModel);
      if (!ok) ok = await _connect(model: fallbackModel);
    } catch (_) {
      ok = false;
    }
    _reconnecting = false;
    if (!ok) {
      lastErrorBn = 'লাইভ সংযোগ ছিন্ন হয়েছে — সাধারণ ভয়েসে চলছে।';
      _setStatus(LiveStatus.error);
      onError?.call(lastErrorBn!);
      unawaited(_cleanup());
      return;
    }
    _setStatus(LiveStatus.listening);
  }

  Future<void> _startMic() async {
    final stream = await _mic.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: micSampleRate,
        numChannels: 1,
        echoCancel: true,
        noiseSuppress: true,
      ),
    );
    _micSub = stream.listen(
      (chunk) {
        if (_micShouldPause) return;
        if (chunk.isEmpty) return;
        _sendJson({
          'realtimeInput': {
            'audio': {
              'mimeType': 'audio/pcm;rate=$micSampleRate',
              'data': base64Encode(chunk),
            },
          },
        });
      },
      onError: (_) {
        lastErrorBn = 'মাইক চালু করা যায়নি — লিখে জিজ্ঞেস করুন।';
        _setStatus(LiveStatus.error);
        onError?.call(lastErrorBn!);
        unawaited(stop());
      },
    );
  }

  Future<void> _applyMicGate() async {
    if (_micSub == null) return;
    try {
      if (_micShouldPause) {
        await _mic.pause();
      } else {
        await _mic.resume();
      }
    } catch (_) {
      // pause/resume না চললে চাঙ্ক-ফিল্টারই ভরসা — ওপরে _micShouldPause
      // দেখে চাঙ্ক ফেলে দেওয়া হয়।
    }
  }

  Future<void> _startPlayer() async {
    _player = AudioPlayer();
    await _player!.setVolume(1.0);
    _audioSource = _LiveWavSource();
    _audioSink = _audioSource!.controller;
    await _player!.setAudioSource(_audioSource!);
    await _player!.play();
  }

  /// বাজতে থাকা পুরনো অডিও ফেলে নতুন সোর্স — interrupt-এর সময়।
  Future<void> _resetAudioSource() async {
    final player = _player;
    if (player == null) return;
    try {
      await player.stop();
    } catch (_) {}
    final old = _audioSource;
    _audioSource = _LiveWavSource();
    _audioSink = _audioSource!.controller;
    try {
      await player.setAudioSource(_audioSource!);
      await player.play();
    } catch (_) {}
    old?.disposeSource();
  }

  void _sendJson(Map<String, dynamic> json) {
    try {
      _channel?.sink.add(jsonEncode(json));
    } catch (_) {}
  }

  Future<void> _cleanupSocket() async {
    await _wsSub?.cancel();
    _wsSub = null;
    try {
      await _channel?.sink.close();
    } catch (_) {}
    _channel = null;
  }

  Future<void> _cleanup() async {
    await _micSub?.cancel();
    _micSub = null;
    try {
      await _mic.stop();
    } catch (_) {}
    await _cleanupSocket();
    lipSyncSource.reset();
    try {
      await _player?.stop();
    } catch (_) {}
    await _player?.dispose();
    _player = null;
    _audioSource?.disposeSource();
    _audioSource = null;
    _audioSink = null;
    _goAwayTimer?.cancel();
    _goAwayTimer = null;
    _reconnecting = false;
    _turnFirstAudioAt = null;
    _lastInputDeltaAt = null;
    _setupDone = false;
    _modelSpeaking = false;
    _inText = '';
    _outText = '';
    _micMuted = false;
    // গতির মাপ (প্রতি পালার সময়ের তালিকা) এখানে মোছা হয় না —
    // কলের সারাংশ স্ক্রিন সেটা stop()-এর পরেও পড়ে।
  }
}

/// লাইভ PCM অডিওর WAV স্ট্রিম সোর্স — মডেলের অডিও আসার সাথে সাথে
/// বাজে। WAV হেডারে ডেটার আকার প্রায় অসীম লেখা থাকে, কারণ স্ট্রিম
/// কত লম্বা হবে তা আগে জানা যায় না।
class _LiveWavSource extends StreamAudioSource {
  final StreamController<Uint8List> controller =
      StreamController<Uint8List>.broadcast();

  bool _requested = false;

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final first = !_requested;
    _requested = true;
    return StreamAudioResponse(
      sourceLength: null,
      contentLength: null,
      offset: start ?? 0,
      stream: first ? _wavStream() : controller.stream,
      contentType: 'audio/wav',
    );
  }

  Stream<Uint8List> _wavStream() async* {
    yield _wavHeader();
    yield* controller.stream;
  }

  void disposeSource() {
    try {
      controller.close();
    } catch (_) {}
  }

  static Uint8List _wavHeader() {
    const sampleRate = GeminiLiveService.modelSampleRate;
    const channels = 1;
    const bitsPerSample = 16;
    const byteRate = sampleRate * channels * bitsPerSample ~/ 8;
    const blockAlign = channels * bitsPerSample ~/ 8;
    const dataSize = 0x7FFFFF00; // প্রায় অসীম — লাইভ স্ট্রিম
    final b = ByteData(44);
    // "RIFF"
    b.setUint8(0, 0x52);
    b.setUint8(1, 0x49);
    b.setUint8(2, 0x46);
    b.setUint8(3, 0x46);
    b.setUint32(4, 36 + dataSize, Endian.little);
    // "WAVE"
    b.setUint8(8, 0x57);
    b.setUint8(9, 0x41);
    b.setUint8(10, 0x56);
    b.setUint8(11, 0x45);
    // "fmt "
    b.setUint8(12, 0x66);
    b.setUint8(13, 0x6D);
    b.setUint8(14, 0x74);
    b.setUint8(15, 0x20);
    b.setUint32(16, 16, Endian.little);
    b.setUint16(20, 1, Endian.little); // PCM
    b.setUint16(22, channels, Endian.little);
    b.setUint32(24, sampleRate, Endian.little);
    b.setUint32(28, byteRate, Endian.little);
    b.setUint16(32, blockAlign, Endian.little);
    b.setUint16(34, bitsPerSample, Endian.little);
    // "data"
    b.setUint8(36, 0x64);
    b.setUint8(37, 0x61);
    b.setUint8(38, 0x74);
    b.setUint8(39, 0x61);
    b.setUint32(40, dataSize, Endian.little);
    return b.buffer.asUint8List();
  }
}
