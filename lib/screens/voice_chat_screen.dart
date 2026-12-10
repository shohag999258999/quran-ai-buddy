// ভয়েস কল — ফোনে কথা বলার মতো করে কুরআন শেখা।
//
// ফুল-স্ক্রিন কল UI (v1.0.5, ২০২৬-১২-০৮): ব্যবহারকারীর চূড়ান্ত করা
// রেফারেন্স ডিজাইন — গাঢ় পান্না-সবুজ + সোনালি থিম, সোনালি বৃত্তের
// ফ্রেমে টুপি পরা রোবট অবতার (হেডফোনসহ কুরআন ধরে আছে), পেছনে
// মসজিদের সারি, দুই পাশে ঝুলন্ত লণ্ঠন, বড় কল টাইমার (MM:SS),
// "কথা বলুন..." পিল, লাইভ স্ট্যাটাস, সবুজ ওয়েভফর্ম, রেহালে খোলা
// কুরআন, নিচে ৪ বোতামের কন্ট্রোল বার (স্পিকার / মাইক — সবচেয়ে বড়,
// জ্বলজ্বলে সবুজ / কল শেষ — লাল / ভয়েস পরিবর্তন)। সব লেখা বড় ও
// পরিষ্কার, সব বোতাম বড় — বয়স্ক ও শিশুরাও সহজে দেখতে ও চাপতে পারে।
// টাইপ করার কিছু নেই — শুধু কথা বলা। প্রথম প্রশ্নের আগে পুরো ডিজাইন
// দেখা যায়; প্রশ্ন শুরু হলে হেডার ছোট হয়ে কথোপকথনের জায়গা বাড়ে।
// (v1.0.12, ২০২৬-১২-০৯) অবতার এখন স্থির ছবি নয় — CustomPaint-এ
// আঁকা অ্যানিমেটেড রোবট (robot_avatar.dart): লাইভ ভয়েসে
// avatar_lipsync ড্রাইভার (Gemini Live PCM → JALI ভিসেম) মুখ
// চালায়; শোনার সময় মনোযোগী চোখ, ফাঁকা সময়ে পলক + শ্বাসের দোলা;
// দুই পাশে ছবির হুবহু নীল প্যানেল, ওপরে তারা ও অর্ধচন্দ্র।
//
// ভেতরে ডিজিটাল ভয়েস (ফোনের নিজের শোনা/বলা ব্যবস্থা ব্যবহার করা
// হয় না — ব্যবহারকারীর Vivo ফোনে সেগুলো চুপচাপ ব্যর্থ হতো):
// - লাইভ (v1.0.8, ২০২৬-১২-০৯): আসল রিয়েল-টাইম ভয়েস — Gemini Live
//   (gemini-4-live, ফলব্যাক gemini-2.5-flash-native-audio-preview-09-2025)
//   WebSocket-এ কথা বলার সাথে সাথে উত্তর দেয়, মাঝখানে থামিয়ে কথা বলা
//   যায় (barge-in), প্রসঙ্গ মনে থাকে। ফ্রি চাবিতেই খোলে — বিলিং লাগে
//   না। লাইভ না খুললে নিচের পুরনো পথে চলে — কিছু ভাঙে না।
// - শোনা (পুরনো পথ): মাইকে রেকর্ড → gemini-3.5-transcribe লেখায় রূপান্তর।
// - বলা: Gemini TTS ক্লাউড কণ্ঠ (পুরুষ: Fenrir, মহিলা: Kore)।
// - চাবি সেটিংস থেকে নেওয়া হয় (GeminiKeyService) — চাবি না
//   থাকলে ভয়েসে বলা যাবে না, স্ক্রিনে বাংলায় জানানো হয়।
// - উত্তর প্রথমে স্থানীয় যাচাই করা জ্ঞান থেকে আসে; সেটিংসে ফ্রি Gemini
//   চাবি বসানো হলে অনলাইন AI-ও উত্তর দেবে — স্ট্রিমিংয়ে (টুকরো
//   আসার সাথে সাথে বাক্য ধরে ধরে বলা হয়, পুরো উত্তর অপেক্ষা নয়)।
// - দ্বিমুখী কথোপকথন: আগের ৩ পালার প্রসঙ্গ মনে রাখা হয়, উত্তর
//   শেষে মাঝে মাঝে নরম ফলো-আপ প্রশ্ন করা হয়; বলার মাঝখানে মাইকে
//   ট্যাপ করলে থেমে শোনে (barge-in)।
// - সূরা/আয়াত শুনতে চাইলে AI কণ্ঠে নয় — আসল কারির অডিও বাজে।
// - "ব্যাকগ্রাউন্ডে চালু রাখুন" চালু থাকলে অ্যাপ ছোট করলেও কথা বলা
//   চলে (ফোরগ্রাউন্ড সার্ভিস + নোটিফিকেশন), আর উত্তর শেষে আবার
//   নিজে থেকে শুনতে শুরু করে। নোটিফিকেশনের "থামান" বোতামে বন্ধ হয়।
// - কল শেষে ছোট সারাংশ দেখানো হয় — কতক্ষণ কথা হলো, কী কী শেখা হলো।
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:material_ui/material_ui.dart';

import '../data/islamic_topics.dart';
import '../data/makhraj_data.dart';
import '../data/surah_list.dart';
import '../data/voice_knowledge.dart';
import '../models/surah.dart';
import '../services/ai_chat_service.dart';
import '../services/audio_service.dart';
import '../services/digital_voice_service.dart';
import '../services/error_diary_service.dart';
import '../services/gemini_key_service.dart';
import '../services/gemini_live_service.dart';
import '../services/quran_api.dart';
import '../services/recitation_check_service.dart';
import '../services/sabaq_service.dart';
import '../services/storage_service.dart';
import '../services/voice_background_service.dart';
import '../theme.dart';
import 'reader_screen.dart';
import 'robot_avatar.dart';

class _ChatMessage {
  final bool isUser;
  final String text;

  /// এই বার্তার নিচে "সূরাটি খুলুন" বোতাম দেখাতে হবে (সূরা নম্বর)।
  final int? openSurah;

  const _ChatMessage({required this.isUser, required this.text, this.openSurah});
}

class VoiceChatScreen extends StatefulWidget {
  const VoiceChatScreen({super.key});

  @override
  State<VoiceChatScreen> createState() => _VoiceChatScreenState();
}

class _VoiceChatScreenState extends State<VoiceChatScreen> {
  final List<_ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();

  bool _listening = false;
  bool _speaking = false;
  bool _busy = false; // তিলাওয়াত আনতে ব্যস্ত
  bool _continuous = false; // ব্যাকগ্রাউন্ড + একটানা কথা
  bool _greeted = false;
  String _status = '';
  bool _statusLocked = false; // ভুলের বার্তা দেখানোর সময় স্ট্যাটাস বদলাবে না
  int _unansweredCount = 0;
  VoiceGender _gender = VoiceGender.male;
  bool _micBlocked = false; // মাইকের অনুমতি চিরতরে বন্ধ
  bool _micDenied = false; // মাইকের অনুমতি একবার না করা হয়েছে
  bool _hasKey = false; // Gemini চাবি দেওয়া আছে কি না
  String _keyNote = ''; // চাবি না থাকলে স্ক্রিনে দেখানোর খবর
  VoiceGender? _previewing; // কোন কণ্ঠের নমুনা চলছে
  bool _speakerOn = true; // স্পিকার চালু কি না (কন্ট্রোল বারের বোতাম)

  // --- Gemini Live (আসল রিয়েল-টাইম ভয়েস) ---
  // লাইভ চালু থাকলে মাইক সবসময় খোলা থাকে — ট্যাপ করলে মাইক বন্ধ/চালু
  // বা মডেলের কথা থামানো হয়; পুরনো রেকর্ড-পথ তখন চলে না।
  bool _liveMode = false; // লাইভ সেশন চালু আছে
  bool _liveStarting = false; // লাইভে যুক্ত হওয়ার চেষ্টা চলছে
  bool _liveMuted = false; // লাইভে মাইক বন্ধ রাখা হয়েছে
  String _liveUserAcc = ''; // চলমান পালায় ব্যবহারকারীর লেখা (ডেল্টা জমা)
  String _liveModelAcc = ''; // চলমান পালায় মডেলের লেখা (ডেল্টা জমা)
  int _liveUserMsgIndex = -1; // চলমান পালার ব্যবহারকারী বার্তার সূচি
  int _liveModelMsgIndex = -1; // চলমান পালার মডেল বার্তার সূচি
  final List<StreamSubscription<dynamic>> _liveSubs = [];

  /// লাইভ কলের জন্য সিস্টেম নির্দেশের বাড়তি অংশ — আসল কলে কথা
  /// হচ্ছে বলে মডেলকে জানানো, যাতে উত্তর ছোট ও মুখে বলার মতো হয়।
  static const _livePromptSuffix =
      ' তুমি এখন লাইভ কলে কথা বলছো — ব্যবহারকারী মুখে কথা বলছে, '
      'তুমি মুখে উত্তর দিচ্ছো। উত্তর ছোট রাখো — একবারে দুই-তিন বাক্যের '
      'বেশি নয়।';

  String get _liveSystemPrompt =>
      AiChatService.systemPrompt + _livePromptSuffix;

  // কল টাইমার + সারাংশ।
  Timer? _callTimer;
  int _callSeconds = 0;
  final List<String> _askedQuestions = [];

  StreamSubscription<VoiceStatus>? _statusSub;

  // একই কথা দুবার ধরা ঠেকানো: মাইক বন্ধ করলে stop() থেকে শেষ ফল
  // আসে, আবার _toggleListening-ও নিজে এগিয়ে যায় — দুটোতেই একই
  // কথা এলে দ্বিতীয়বার উপেক্ষা করা হয়।
  String _lastHandledHeard = '';
  DateTime? _lastHandledAt;

  /// একই শোনা কথা ৫ সেকেন্ডের মধ্যে আবার এলে true — দুবার উত্তর
  /// বা দুবার যাচাই ঠেকাতে।
  bool _alreadyHandled(String heard) {
    final key = heard.trim();
    if (key.isEmpty) return true;
    final at = _lastHandledAt;
    if (key == _lastHandledHeard &&
        at != null &&
        DateTime.now().difference(at).inSeconds < 5) {
      return true;
    }
    _lastHandledHeard = key;
    _lastHandledAt = DateTime.now();
    return false;
  }

  // --- তিলাওয়াত যাচাই মোড ---
  // _mode: 0 = প্রশ্ন করুন, 1 = তিলাওয়াত যাচাই।
  int _mode = 0;
  int _checkSurah = 112;
  SurahDetail? _checkDetail;
  int _checkAyahIndex = 0;
  bool _checkLoading = false;

  /// যাচাইয়ের ছোট সূরাগুলো: ফাতিহা + জুজ আম্মা (৭৮–১১৪)।
  static final List<SurahInfo> _checkSurahs = [
    kSurahs.firstWhere((s) => s.number == 1),
    ...kSurahs.where((s) => s.number >= 78),
  ];

  @override
  void initState() {
    super.initState();
    _gender = StorageService.voiceGender() == 'female'
        ? VoiceGender.female
        : VoiceGender.male;
    _speakerOn = DigitalVoiceService.instance.speakerOn;
    _unansweredCount = StorageService.unansweredQuestions().length;
    FlutterForegroundTask.addTaskDataCallback(_onTaskData);
    // পুরনো ভার্সনের অনাথ সার্ভিস থাকলে বন্ধ করা — নতুন পাতা
    // মানেই কোনো লাইভ সেশন চলছে না; মাইক-ধরনের সার্ভিস
    // অনাথ হয়ে চলতে থাকলে ব্যাটারি খরচ হয়।
    unawaited(VoiceBackgroundService.stop());
    // লাইভ স্ট্যাটাস শোনা — "শুনছি… / ভাবছি… / বলছি…" দেখানোর জন্য।
    _statusSub = DigitalVoiceService.instance.statusStream.listen((s) {
      if (!mounted || _statusLocked || _liveMode) return;
      setState(() {
        _status = _statusText(s);
        if (s == VoiceStatus.speaking) _speaking = true;
        if (s == VoiceStatus.idle) _speaking = false;
      });
    });
    // লাইভ সেশনের স্ট্যাটাস — লাইভ চললে এটাই স্ট্যাটাসের উৎস।
    _liveSubs.add(
      GeminiLiveService.instance.statusStream.listen((s) {
        if (!mounted || _statusLocked || !_liveMode) return;
        setState(() {
          _status = _liveStatusText(s);
          if (s == LiveStatus.speaking) _speaking = true;
          if (s == LiveStatus.listening) _speaking = false;
        });
      }),
    );
    // লাইভে ব্যবহারকারীর কথার লেখা — টুকরো আসার সাথে সাথে চ্যাটে জমা।
    _liveSubs.add(
      GeminiLiveService.instance.inputDeltaStream.listen((delta) {
        if (!mounted || !_liveMode) return;
        _liveUserAcc += delta;
        setState(() {
          if (_liveUserMsgIndex < 0) {
            _messages.add(_ChatMessage(isUser: true, text: _liveUserAcc));
            _liveUserMsgIndex = _messages.length - 1;
          } else {
            _messages[_liveUserMsgIndex] =
                _ChatMessage(isUser: true, text: _liveUserAcc);
          }
        });
        _scrollToBottom();
      }),
    );
    // লাইভে মডেলের কথার লেখা — টুকরো আসার সাথে সাথে চ্যাটে জমা।
    _liveSubs.add(
      GeminiLiveService.instance.outputDeltaStream.listen((delta) {
        if (!mounted || !_liveMode) return;
        _liveModelAcc += delta;
        setState(() {
          if (_liveModelMsgIndex < 0) {
            _messages.add(_ChatMessage(isUser: false, text: _liveModelAcc));
            _liveModelMsgIndex = _messages.length - 1;
          } else {
            _messages[_liveModelMsgIndex] =
                _ChatMessage(isUser: false, text: _liveModelAcc);
          }
        });
        _scrollToBottom();
      }),
    );
    GeminiLiveService.instance.onTurnComplete = _onLiveTurnComplete;
    GeminiLiveService.instance.onError = _onLiveError;
    // নীরবতা শনাক্ত করে অটো-স্টপ হলে নিজে থেকে পাঠিয়ে দেওয়া।
    DigitalVoiceService.instance.onSilenceAutoStop = () {
      if (mounted && _listening) {
        _finishListening(arabic: _mode == 1);
      }
    };
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _callSeconds++);
    });
    _initVoice();
  }

  String _statusText(VoiceStatus s) {
    switch (s) {
      case VoiceStatus.listening:
        return 'শুনছি… বলুন';
      case VoiceStatus.sending:
        return 'পাঠাচ্ছি…';
      case VoiceStatus.transcribing:
        return 'লেখায় রূপান্তর করছি…';
      case VoiceStatus.thinking:
        return 'ভাবছি…';
      case VoiceStatus.speaking:
        return 'বলছি…';
      case VoiceStatus.idle:
        return 'মাইকে ট্যাপ করে বলুন';
    }
  }

  String _liveStatusText(LiveStatus s) {
    switch (s) {
      case LiveStatus.connecting:
        return 'লাইভে যুক্ত হচ্ছি…';
      case LiveStatus.listening:
        return 'শুনছি… বলুন';
      case LiveStatus.thinking:
        return 'ভাবছি…';
      case LiveStatus.speaking:
        return 'বলছি…';
      case LiveStatus.idle:
        return 'মাইকে ট্যাপ করে বলুন';
      case LiveStatus.error:
        return 'লাইভে সমস্যা হয়েছে';
    }
  }

  String get _callTime {
    final m = _callSeconds ~/ 60;
    final s = _callSeconds % 60;
    return '${SabaqService.toBnDigits(m)}:'
        '${SabaqService.toBnDigits(s).padLeft(2, '০')}';
  }

  Future<void> _initVoice() async {
    _hasKey = await DigitalVoiceService.instance.hasKey();
    if (!mounted) return;
    setState(() {
      if (!_hasKey) {
        _keyNote =
            'ভয়েসে কথা বলতে Gemini চাবি লাগবে — সেটিংস থেকে ফ্রি চাবি '
            'বসান। চাবি না থাকলেও লিখে জিজ্ঞেস করলে উত্তর পাবেন।';
      }
    });
    await DigitalVoiceService.instance.ensureMicPermission();
    _loadCheckSurah(_checkSurah);
    if (!_greeted) {
      _greeted = true;
      const greeting =
          'আসসালামু আলাইকুম। আমি কুরআন AI Buddy। মুখে জিজ্ঞেস করুন — '
          'তাজবিদ, নামাজ, দোয়া, সূরার অর্থ, কীভাবে পড়বেন — যা জানতে '
          'চান বলুন। তিলাওয়াত যাচাই করতে চাইলে নিচে "তিলাওয়াত যাচাই" '
          'বেছে নিন।';
      if (_hasKey) {
        // প্রথমে লাইভ চেষ্টা — খুললে মডেল নিজে মুখে সালাম দেয়, তার
        // লেখা চ্যাটে আসে; না খুললে সাধারণ ভয়েসে সালাম বলা হয়।
        await _startLive();
        if (!mounted) return;
        if (_liveMode) return;
        setState(() {
          _messages.add(const _ChatMessage(isUser: false, text: greeting));
        });
        setState(() {
          _status = 'বলছি…';
          _speaking = true;
        });
        await DigitalVoiceService.instance.speak(greeting);
        if (mounted) {
          setState(() {
            _speaking = false;
            _status = 'মাইকে ট্যাপ করে বলুন';
          });
        }
      } else if (mounted) {
        setState(() {
          _messages.add(const _ChatMessage(isUser: false, text: greeting));
          _status = 'মাইকে ট্যাপ করে বলুন';
        });
      }
    }
  }

  // --- Gemini Live ---------------------------------------------------------
  /// লাইভ সেশন শুরু করা — চাবি থাকলে ও প্রশ্ন মোডে থাকলে। সফল হলে
  /// মডেল নিজে মুখে সালাম দেয়। ব্যর্থ হলে false — তখন স্ক্রিন
  /// পুরনো ভয়েস পথে চলে, কিছু ভাঙে না।
  Future<bool> _startLive() async {
    if (_mode != 0 || !_hasKey || _liveMode || _liveStarting) return false;
    if (!await _ensureMicReady()) return false;
    final key = await GeminiKeyService.instance.readKey();
    if (key == null || !mounted) return false;
    setState(() {
      _liveStarting = true;
      _status = 'লাইভে যুক্ত হচ্ছি…';
      _statusLocked = false;
    });
    final ok = await GeminiLiveService.instance.start(
      apiKey: key,
      gender: _gender,
      systemPrompt: _liveSystemPrompt,
    );
    if (!mounted) return false;
    setState(() => _liveStarting = false);
    if (!ok) {
      if (_mode == 0) setState(() => _status = 'মাইকে ট্যাপ করে বলুন');
      return false;
    }
    if (_mode != 0) {
      // এর মধ্যে মোড বদলে গেছে (তিলাওয়াত যাচাই) — লাইভ বন্ধ করা।
      await GeminiLiveService.instance.stop();
      return false;
    }
    setState(() {
      _liveMode = true;
      _status = 'শুনছি… বলুন';
      _speaking = false;
    });
    // সালাম দিয়ে শুরু — মডেল নিজে মুখে বলে, লেখা চ্যাটে আসে।
    await GeminiLiveService.instance.sendText(
      'সালাম দিয়ে নিজের পরিচয় দাও এবং জিজ্ঞেস করো আজ কী শিখতে চায়।',
    );
    return true;
  }

  /// লাইভ সেশন বন্ধ করা (মোড বদল, কল শেষ, স্ক্রিন বন্ধ)।
  Future<void> _stopLive() async {
    if (!_liveMode && !_liveStarting) return;
    await GeminiLiveService.instance.stop();
    if (!mounted) return;
    setState(() {
      _liveMode = false;
      _liveStarting = false;
      _liveMuted = false;
      _liveUserAcc = '';
      _liveModelAcc = '';
      _liveUserMsgIndex = -1;
      _liveModelMsgIndex = -1;
    });
  }

  /// লাইভে এক পালা শেষ হলে — মডেল ইতিমধ্যে মুখে উত্তর দিয়েছে।
  /// এখানে শুধু সূরা/আয়াত/অর্থের কাজ করা হয়: মডেল নিজে কুরআন
  /// পড়ে না, আসল কারির অডিও বাজানো হয়।
  Future<void> _onLiveTurnComplete(String userText, String modelText) async {
    if (!mounted) return;
    // চলমান পালার জমা শেষ — পরের পালার জন্য শূন্য করা।
    _liveUserAcc = '';
    _liveModelAcc = '';
    _liveUserMsgIndex = -1;
    _liveModelMsgIndex = -1;
    if (userText.isEmpty) return;
    // প্রসঙ্গ মনে রাখা — ফলব্যাক পথের উত্তরেও ধারাবাহিকতা থাকবে।
    AiChatService.instance.addTurn(userText, modelText);
    final answer = answerFor(userText);
    if (answer.unknown) return; // মডেলের উত্তরই যথেষ্ট।
    if (answer.meaningSurah != null) {
      await _explainMeaning(answer.meaningSurah!);
      if (mounted && _liveMode) {
        setState(() => _status = 'শুনছি… বলুন');
      }
      return;
    }
    if (answer.playSurah != null ||
        answer.playAyah != null ||
        answer.playLetter != null ||
        answer.playName != null ||
        answer.playNames != null ||
        answer.playDua != null) {
      // কারির তিলাওয়াত/উচ্চারণ চলার সময় মাইক বন্ধ — নইলে মাইক
      // তিলাওয়াত ধরে মডেলের কাছে পাঠিয়ে দেবে।
      await GeminiLiveService.instance.setMicPaused(true);
      await _playQariAudio(answer);
      if (!mounted) return;
      await GeminiLiveService.instance.setMicPaused(_liveMuted);
      setState(() {
        _status = 'শুনছি… বলুন';
        _statusLocked = false;
      });
    }
  }

  /// লাইভে ভুল হলে (সেটআপ ব্যর্থ বা কলের মাঝখানে সংযোগ ছিন্ন) —
  /// সাধারণ ভয়েস পথে চলা, চুপচাপ কিছু হয় না।
  void _onLiveError(String message) {
    if (!mounted || !_liveMode) return;
    setState(() {
      _liveMode = false;
      _liveMuted = false;
      _status = '$message — সাধারণ ভয়েসে চলছে।';
    });
    // ব্যাকগ্রাউন্ড মোডে থাকলে সাধারণ ভয়েসে নিজে থেকে শোনা শুরু করা —
    // কথা যাতে থেমে না যায়।
    if (_continuous) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && _continuous && !_listening && !_liveMode) {
          _startListening();
        }
      });
    }
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _statusSub?.cancel();
    for (final s in _liveSubs) {
      s.cancel();
    }
    GeminiLiveService.instance.onTurnComplete = null;
    GeminiLiveService.instance.onError = null;
    unawaited(GeminiLiveService.instance.stop());
    DigitalVoiceService.instance.onSilenceAutoStop = null;
    FlutterForegroundTask.removeTaskDataCallback(_onTaskData);
    DigitalVoiceService.instance.cancelRecording();
    DigitalVoiceService.instance.stopSpeaking();
    AudioService.instance.stop();
    // পাতা ছাড়লেই সার্ভিস বন্ধ — ব্যাকগ্রাউন্ডে কথা বলা
    // অ্যাপ ছোট করলে (মিনিমাইজ) চলে, কারণ তখন পাতা
    // dispose হয় না। ব্যাক চাপলে কল শেষ — সার্ভিস রেখে
    // গেলে মাইক-ধরনের সার্ভিস অনাথ হয়ে চলতেই থাকত।
    unawaited(VoiceBackgroundService.stop());
    _scrollController.dispose();
    super.dispose();
  }

  /// নোটিফিকেশনের "থামান" বোতাম থেকে আসা বার্তা।
  void _onTaskData(Object data) {
    if (data is Map && data['action'] == 'stop') {
      if (!mounted) return;
      unawaited(GeminiLiveService.instance.stop());
      setState(() {
        _continuous = false;
        _listening = false;
        _liveMode = false;
        _liveStarting = false;
        _liveMuted = false;
        _status = 'বন্ধ করা হয়েছে';
        _statusLocked = true;
      });
      DigitalVoiceService.instance.cancelRecording();
      DigitalVoiceService.instance.stopSpeaking();
      AudioService.instance.stop();
      // নোটিফিকেশনের "থামান" — সার্ভিসও এখান থেকে বন্ধ করা,
      // যাতে কোনো পথেই মাইক-ধরনের সার্ভিস চলতে না থাকে।
      unawaited(VoiceBackgroundService.stop());
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  /// লেখাটি মুখে বলা (Gemini TTS)। বলা না গেলে স্ক্রিনে বাংলায়
  /// কারণ দেখানো হয় — চুপচাপ কিছু হয় না।
  Future<void> _speak(String text) async {
    if (!mounted) return;
    setState(() {
      _status = 'বলছি…';
      _speaking = true;
      _statusLocked = false;
    });
    // লাইভ চললে মাইক বন্ধ রেখে TTS বলা হয় — নইলে মাইক নিজের
    // আওয়াজ ধরে মডেলের কাছে পাঠিয়ে দেবে।
    if (_liveMode) {
      await GeminiLiveService.instance.setMicPaused(true);
    }
    final ok = await DigitalVoiceService.instance.speak(text);
    if (_liveMode) {
      await GeminiLiveService.instance.setMicPaused(_liveMuted);
    }
    if (!mounted) return;
    setState(() {
      _speaking = false;
      if (ok) {
        _status = _liveMode ? 'শুনছি… বলুন' : 'মাইকে ট্যাপ করে বলুন';
        _statusLocked = false;
      } else {
        _status =
            DigitalVoiceService.instance.lastErrorBn ??
            'বলা যায়নি — আবার চেষ্টা করুন';
        _statusLocked = true;
      }
    });
  }

  // --- শোনা ---------------------------------------------------------------
  /// মাইক বোতাম চাপলে প্রথমে অনুমতি নিশ্চিত করা হয়। অনুমতি না
  /// থাকলে স্ক্রিনেই বাংলায় জানানো হয় (চুপচাপ কিছু হয় না)।
  Future<bool> _ensureMicReady() async {
    final perm = await DigitalVoiceService.instance.ensureMicPermission();
    if (perm == MicPermission.granted) {
      if (mounted && (_micBlocked || _micDenied)) {
        setState(() {
          _micBlocked = false;
          _micDenied = false;
        });
      }
      return true;
    }
    if (!mounted) return false;
    if (perm == MicPermission.permanentlyDenied) {
      setState(() {
        _micBlocked = true;
        _micDenied = false;
        _status = 'মাইকের অনুমতি বন্ধ আছে — সেটিংস থেকে চালু করুন।';
        _statusLocked = true;
      });
    } else {
      // সাধারণভাবে না করলেও সেটিংস খোলার বোতাম দেখানো হয় —
      // মাইকে আবার ট্যাপ করলে অনুমতি আবার চাওয়া হবে।
      setState(() {
        _micDenied = true;
        _status =
            'মাইকের অনুমতি না দিলে শুনতে পারবো না — লিখে জিজ্ঞেস করুন।';
        _statusLocked = true;
      });
    }
    return false;
  }

  /// রেকর্ড থামিয়ে লেখায় রূপান্তর করে প্রশ্ন/যাচাইয়ে পাঠানো।
  /// [arabic] true হলে আরবি তিলাওয়াত হিসেবে রূপান্তর করা হয়।
  Future<void> _finishListening({required bool arabic}) async {
    final path = await DigitalVoiceService.instance.stopRecording();
    if (!mounted) return;
    setState(() => _listening = false);
    if (path == null) {
      setState(() {
        _status =
            DigitalVoiceService.instance.lastErrorBn ??
            'কিছু শোনা যায়নি — আবার বলুন';
        _statusLocked = true;
      });
      return;
    }
    setState(() {
      _status = 'লেখায় রূপান্তর করছি…';
      _statusLocked = false;
    });
    final heard = await DigitalVoiceService.instance.transcribeFile(
      path,
      arabic: arabic,
    );
    if (!mounted) return;
    if (heard == null || heard.trim().isEmpty) {
      setState(() {
        _status =
            DigitalVoiceService.instance.lastErrorBn ??
            'কথাটা বোঝা যায়নি — আবার বলুন';
        _statusLocked = true;
      });
      return;
    }
    if (arabic) {
      _checkRecitation(heard.trim());
    } else {
      _handleQuestion(heard.trim());
    }
  }

  Future<void> _startListening() async {
    if (_listening || _busy) return;
    if (!await _ensureMicReady()) return;
    // মাঝখানে কথা বললে থামিয়ে শোনা (barge-in) — বলা থামিয়ে মাইক চালু।
    await DigitalVoiceService.instance.stopSpeaking();
    await AudioService.instance.stop();
    final ok = await DigitalVoiceService.instance.startRecording();
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _status =
            DigitalVoiceService.instance.lastErrorBn ??
            'শোনা যাচ্ছে না — লিখে জিজ্ঞেস করুন';
        _statusLocked = true;
      });
      return;
    }
    setState(() {
      _listening = true;
      _status = 'শুনছি… বলুন';
      _statusLocked = false;
      _speaking = false;
    });
  }

  Future<void> _toggleListening() async {
    if (_liveMode) {
      await _toggleLiveMic();
      return;
    }
    if (_listening) {
      await _finishListening(arabic: _mode == 1);
    } else {
      await _startListening();
    }
  }

  /// লাইভে মাইক বোতাম: মডেল বলার সময় ট্যাপ করলে থামিয়ে শোনা
  /// (barge-in); নইলে মাইক বন্ধ/চালু করা।
  Future<void> _toggleLiveMic() async {
    final live = GeminiLiveService.instance;
    if (live.status == LiveStatus.speaking) {
      await live.interrupt();
      if (!mounted) return;
      setState(() {
        _status = 'শুনছি… বলুন';
        _speaking = false;
      });
      return;
    }
    _liveMuted = !_liveMuted;
    await live.setMicPaused(_liveMuted);
    if (!mounted) return;
    setState(() {
      _status = _liveMuted
          ? 'মাইক বন্ধ আছে — চালু করতে ট্যাপ করুন'
          : 'শুনছি… বলুন';
    });
  }

  // --- তিলাওয়াত যাচাই ------------------------------------------------------
  Future<void> _loadCheckSurah(int number) async {
    setState(() {
      _checkSurah = number;
      _checkLoading = true;
      _checkAyahIndex = 0;
    });
    try {
      final detail = await QuranApi.fetchSurah(
        number,
        qariId: StorageService.qariId(),
      );
      if (!mounted) return;
      setState(() {
        _checkDetail = detail;
        _checkLoading = false;
      });
    } on QuranApiException {
      if (!mounted) return;
      setState(() => _checkLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('সূরা আনা যায়নি — ইন্টারনেট দেখুন।')),
      );
    }
  }

  void _setMode(int mode) {
    if (_mode == mode) return;
    // লাইভ শুধু প্রশ্ন মোডে চলে — তিলাওয়াত যাচাইয়ে ফাইল-ভিত্তিক
    // পুরনো পথ (রেকর্ড করা ফাইল লাগে শব্দ মেলাতে)।
    if (mode == 1) {
      unawaited(_stopLive());
    }
    DigitalVoiceService.instance.cancelRecording();
    DigitalVoiceService.instance.stopSpeaking();
    AudioService.instance.stop();
    setState(() {
      _mode = mode;
      _listening = false;
      _speaking = false;
      _status = mode == 1 ? 'আয়াতটি তিলাওয়াত করুন' : 'মাইকে ট্যাপ করে বলুন';
      _statusLocked = false;
    });
    if (mode == 1 && _checkDetail == null) {
      _loadCheckSurah(_checkSurah);
    }
    if (mode == 0 && _hasKey && !_liveMode) {
      // প্রশ্ন মোডে ফিরলে লাইভ আবার চালু করার চেষ্টা।
      unawaited(_startLive());
    }
  }

  /// শোনা তিলাওয়াতকে সঠিক আয়াতের সাথে মেলানো: প্রশংসা আগে, তারপর
  /// একটা ভুল (কোথায়, কেন, কীভাবে ঠিক করবে), তারপর সঠিক কারির অডিও।
  Future<void> _checkRecitation(String heard) async {
    if (_alreadyHandled(heard)) return;
    final detail = _checkDetail;
    if (detail == null || !mounted) return;
    final ayah = detail.ayahs[_checkAyahIndex];
    final check = checkRecitation(heard: heard, correct: ayah.arabicText);
    final feedback = recitationFeedback(check);
    // ভুলের ডায়েরি (ধাপ ২ ব্যাচ ২) — ভুল হলে ফোনে জমা হয়, যাতে পরে
    // শুধু ওই শব্দের ড্রিল করা যায়। ভয়েসের বাকি কোড ছোঁয়া হয়নি।
    unawaited(
      ErrorDiaryService.logCheck(
        correct: check.correct,
        surah: _checkSurah,
        ayah: ayah.numberInSurah,
        correctWord: check.correctWord,
        heardWord: check.heardWord,
        kind: check.kind,
      ),
    );
    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: 'তিলাওয়াত: $heard'));
      _messages.add(_ChatMessage(isUser: false, text: feedback.shown));
    });
    _scrollToBottom();
    await _speak(feedback.spoken);
    if (!mounted) return;
    try {
      await AudioService.instance.playAyah(ayah.audioUrl);
      if (mounted) {
        setState(() {
          _status = 'সঠিক তিলাওয়াত শুনুন — তারপর আবার বলুন';
          _statusLocked = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _status = 'মাইকে ট্যাপ করে বলুন';
          _statusLocked = false;
        });
      }
    }
  }

  // --- সূরার বাংলা অর্থ শেখানো ---------------------------------------------
  Future<void> _explainMeaning(int surahNumber) async {
    final info = kSurahs.firstWhere((s) => s.number == surahNumber);
    if (!mounted) return;
    setState(() {
      _status = 'অর্থ আনছি…';
      _statusLocked = true;
      _busy = true;
    });
    try {
      final detail = await QuranApi.fetchSurah(surahNumber);
      if (!mounted) return;
      final shownAyahs = detail.ayahs.take(5).toList();
      final spokenAyahs = detail.ayahs.take(3).toList();
      final shownLines = <String>[
        'সূরা ${info.banglaName} '
        '(${SabaqService.toBnDigits(info.ayahCount)} আয়াত)',
        '',
        'প্রথম আয়াতগুলোর অর্থ:',
      ];
      for (var i = 0; i < shownAyahs.length; i++) {
        shownLines.add(
          '${SabaqService.toBnDigits(i + 1)}. ${shownAyahs[i].banglaText}',
        );
      }
      shownLines.add('');
      shownLines.add('পুরো অর্থ দেখতে নিচের বোতামে ট্যাপ করুন।');
      final spoken =
          'সূরা ${info.banglaName}-এর অর্থ শেখাচ্ছি। '
          '${spokenAyahs.map((a) => a.banglaText).join(' ')} '
          'পুরো অর্থ সূরার পাতায় দেখতে পারবেন।';
      setState(() {
        _messages.add(
          _ChatMessage(
            isUser: false,
            text: shownLines.join('\n'),
            openSurah: surahNumber,
          ),
        );
        _busy = false;
      });
      _scrollToBottom();
      await _speak(spoken);
      if (!mounted) return;
      // ব্যাকগ্রাউন্ড মোডে: উত্তর শেষে আবার নিজে থেকে শুনতে শুরু করা।
      // লাইভ চললে পুরনো রেকর্ডার চালানো হয় না — লাইভ মাইকই খোলা থাকে।
      if (_continuous) {
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted && _continuous && !_listening && !_liveMode) {
          _startListening();
        }
      }
    } on QuranApiException {
      if (!mounted) return;
      setState(() => _busy = false);
      const sorry =
          'দুঃখিত, সূরার অর্থ আনা যায়নি। ইন্টারনেট সংযোগ দেখে আবার চেষ্টা '
          'করুন।';
      setState(() {
        _messages.add(const _ChatMessage(isUser: false, text: sorry));
        _status = 'মাইকে ট্যাপ করে বলুন';
        _statusLocked = false;
      });
      await _speak(sorry);
    }
  }

  // --- প্রশ্নের উত্তর -------------------------------------------------------
  Future<void> _handleQuestion(String question) async {
    if (!mounted || _alreadyHandled(question)) return;
    _askedQuestions.add(question);
    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: question));
      _status = 'ভাবছি…';
      _statusLocked = false;
      _speaking = false;
    });
    _scrollToBottom();

    // ১) আগে স্থানীয় যাচাই করা জ্ঞান — যাচাই করা উত্তর থাকলে সেটাই
    //    বলা হয়; ২) স্থানীয় জ্ঞানে উত্তর না থাকলে তবেই অনলাইন AI
    //    (স্ট্রিমিং — টুকরো আসার সাথে সাথে বাক্য ধরে ধরে বলা হয়)।
    //    এতে যাচাই করা তথ্য কখনো অনলাইনের উত্তরে বদলে যায় না।
    final answer = answerFor(question);
    if (answer.unknown) {
      final botIndex = _messages.length;
      setState(() {
        _messages.add(const _ChatMessage(isUser: false, text: '…'));
        _status = 'ভাবছি…';
      });
      _scrollToBottom();
      final stream = AiChatService.instance.answerOnlineStream(question);
      final full = await DigitalVoiceService.instance.speakLive(
        stream,
        onText: (t) {
          if (!mounted) return;
          setState(() {
            _messages[botIndex] = _ChatMessage(isUser: false, text: t);
          });
          _scrollToBottom();
        },
      );
      if (!mounted) return;
      if (full.isEmpty) {
        // অনলাইন AI পাওয়া যায়নি — স্পষ্ট জানিয়ে দেওয়া, প্রশ্ন জমা।
        final err =
            AiChatService.instance.lastErrorBn ??
            'অনলাইন AI-এর সাথে যোগাযোগ হয়নি — আবার চেষ্টা করুন।';
        await StorageService.addUnansweredQuestion(question);
        setState(() {
          _messages[botIndex] = _ChatMessage(isUser: false, text: err);
          _unansweredCount = StorageService.unansweredQuestions().length;
          _status = err;
          _statusLocked = true;
        });
        _scrollToBottom();
        await _speak(err);
      } else {
        // প্রসঙ্গ মনে রাখা — পরের উত্তরে ধারাবাহিকতা থাকবে।
        AiChatService.instance.addTurn(question, full);
        setState(() {
          _status = 'মাইকে ট্যাপ করে বলুন';
          _statusLocked = false;
        });
      }
    } else {
      // সূরার বাংলা অর্থ শেখানো — আলাদা পথে (অর্থ এনে বলা ও দেখানো)।
      if (answer.meaningSurah != null) {
        AiChatService.instance.addTurn(question, answer.text);
        await _explainMeaning(answer.meaningSurah!);
        return;
      }
      AiChatService.instance.addTurn(question, answer.text);
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(isUser: false, text: answer.text));
      });
      _scrollToBottom();

      // সূরা/আয়াত/হরফ/নাম/দোয়া শুনতে চাইলে: প্রথমে ছোট করে বলে,
      // তারপর আসল কারির অডিও বাজানো হয় — AI কণ্ঠ কখনো আরবি পড়ে না।
      if (answer.playSurah != null ||
          answer.playAyah != null ||
          answer.playLetter != null ||
          answer.playName != null ||
          answer.playNames != null ||
          answer.playDua != null) {
        await _speak(answer.text);
        if (!mounted) return;
        await _playQariAudio(answer);
        return;
      }

      await _speak(answer.text);
    }
    if (!mounted) return;
    // ব্যাকগ্রাউন্ড মোডে: উত্তর শেষে আবার নিজে থেকে শুনতে শুরু করা।
    // লাইভ চললে পুরনো রেকর্ডার চালানো হয় না — লাইভ মাইকই খোলা থাকে।
    if (_continuous) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (mounted && _continuous && !_listening && !_liveMode) {
        _startListening();
      }
    }
  }

  Future<void> _playQariAudio(VoiceAnswer answer) async {
    if (!mounted) return;
    // হরফ/নাম/দোয়া — বান্ডল করা মানুষের কণ্ঠের রেকর্ডিং; সূরা/আয়াত —
    // আসল কারির অনলাইন তিলাওয়াত। কোনোভাবেই AI কণ্ঠে আরবি পড়া হয় না।
    final isAsset =
        answer.playLetter != null ||
        answer.playName != null ||
        answer.playNames != null ||
        answer.playDua != null;
    setState(() {
      _busy = true;
      _status = isAsset ? 'কারির উচ্চারণ বাজাচ্ছি…' : 'কারির তিলাওয়াত আনছি…';
      _statusLocked = true;
    });
    Future<void> showSorry(String sorry) async {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _messages.add(_ChatMessage(isUser: false, text: sorry));
        _status = 'মাইকে ট্যাপ করে বলুন';
        _statusLocked = false;
      });
      await _speak(sorry);
    }

    var played = false;
    try {
      if (answer.playLetter != null) {
        final letter = kMakhrajLetters.firstWhere(
          (l) => l.qaidaIndex == answer.playLetter,
        );
        played = await AudioService.instance.playAsset(letter.audioAsset);
      } else if (answer.playName != null) {
        played = await AudioService.instance.playAsset(
          'audio/names/n${answer.playName!.toString().padLeft(2, '0')}.mp3',
        );
        if (!played && answer.playName == 1 && mounted) {
          // ১ নম্বর (আল্লাহ) নামের মানুষের কণ্ঠের রেকর্ডিং এখনো
          // পাওয়া যায়নি — নামের পাতার মতো এখানেও কারি-স্টাইলে
          // (তাশকিলসহ) উচ্চারণ + অর্থ বলে দেওয়া হয়।
          final name = kAllahNamesAll.firstWhere((n) => n.number == 1);
          setState(() => _busy = false);
          await DigitalVoiceService.instance.speakQari(name.arabic);
          await _speak('${name.banglaName} — ${name.meaning}।');
          return;
        }
      } else if (answer.playNames != null) {
        played = await AudioService.instance.playAssets(
          answer.playNames!
              .map((n) => 'audio/names/n${n.toString().padLeft(2, '0')}.mp3')
              .toList(),
        );
      } else if (answer.playDua != null) {
        played = await AudioService.instance.playAsset(
          'audio/duas/d${answer.playDua!.toString().padLeft(2, '0')}.mp3',
        );
        if (!played && mounted) {
          // দোয়ার মানুষের কণ্ঠের রেকর্ডিং এখনো বান্ডল করা হয়নি —
          // বাংলা উচ্চারণ (শেখানো) বলে দেওয়া হয়; আরবি AI কণ্ঠে
          // পড়া হয় না।
          final dua = kDailyDuas[answer.playDua!];
          setState(() {
            _messages.add(
              _ChatMessage(
                isUser: false,
                text:
                    '${dua.when} — দোয়াটি: ${dua.text}। অর্থ: ${dua.meaning}',
              ),
            );
            _busy = false;
            _status = 'মাইকে ট্যাপ করে বলুন';
            _statusLocked = false;
          });
          _scrollToBottom();
          await _speak(
            '${dua.when} দোয়াটি এভাবে পড়বেন: ${dua.text}। অর্থ: ${dua.meaning}।',
          );
          return;
        }
      } else if (answer.playAyah != null) {
        final (surah, ayah) = answer.playAyah!;
        final detail = await QuranApi.fetchSurah(
          surah,
          qariId: StorageService.qariId(),
        );
        final target = detail.ayahs.firstWhere(
          (a) => a.numberInSurah == ayah,
        );
        await AudioService.instance.playAyahs([target.audioUrl]);
        played = true;
      } else {
        final detail = await QuranApi.fetchSurah(
          answer.playSurah!,
          qariId: StorageService.qariId(),
        );
        await AudioService.instance.playAyahs(
          detail.ayahs.map((a) => a.audioUrl).toList(),
        );
        played = true;
      }
      if (!mounted) return;
      if (played) {
        setState(() {
          _status = isAsset
              ? 'কারির উচ্চারণ চলছে — থামাতে ■ চাপুন'
              : 'কারির তিলাওয়াত চলছে — থামাতে ■ চাপুন';
          _statusLocked = true;
          _busy = false;
        });
      } else {
        await showSorry('দুঃখিত, উচ্চারণের অডিও বাজানো যায়নি — আবার চেষ্টা করুন।');
      }
    } on QuranApiException catch (_) {
      await showSorry(
        'দুঃখিত, তিলাওয়াত আনা যায়নি। ইন্টারনেট সংযোগ দেখে আবার চেষ্টা '
        'করুন।',
      );
    } catch (_) {
      await showSorry('দুঃখিত, অডিও বাজানো যায়নি — আবার চেষ্টা করুন।');
    }
    // তিলাওয়াত শেষে একটানা মোডে আবার শোনা শুরু করা।
    // লাইভ চললে পুরনো রেকর্ডার চালানো হয় না — লাইভ মাইকই খোলা থাকে।
    if (_continuous && mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted && _continuous && !_listening && !_busy && !_liveMode) {
        _startListening();
      }
    }
  }

  // --- কণ্ঠ ও ব্যাকগ্রাউন্ড -------------------------------------------------
  Future<void> _changeGender(VoiceGender gender) async {
    if (_gender == gender) return;
    setState(() => _gender = gender);
    await DigitalVoiceService.instance.setGender(gender);
    final msg = gender == VoiceGender.female
        ? 'মহিলা কণ্ঠ বেছে নেওয়া হয়েছে।'
        : 'পুরুষ কণ্ঠ বেছে নেওয়া হয়েছে।';
    setState(() {
      _messages.add(_ChatMessage(isUser: false, text: msg));
    });
    if (_liveMode) {
      // লাইভ সেশন নতুন কণ্ঠে আবার শুরু — মডেল নিজে মুখে জানায়।
      final ok = await GeminiLiveService.instance.restartWithGender(
        gender: gender,
        systemPrompt: _liveSystemPrompt,
      );
      if (!mounted) return;
      if (!ok) {
        setState(() {
          _liveMode = false;
          _status = 'লাইভে যুক্ত হওয়া যায়নি — সাধারণ ভয়েসে চলছে।';
          _statusLocked = true;
        });
        await _speak(msg);
        return;
      }
      await GeminiLiveService.instance.sendText(msg);
      return;
    }
    await _speak(msg);
  }

  /// কণ্ঠ শুনে দেখা: পুরুষ/মহিলা কণ্ঠের নমুনা শুনিয়ে দেওয়া হয়,
  /// যাতে ব্যবহারকারী নিজে শুনে বেছে নিতে পারেন। পছন্দ বদলায় না।
  /// চাবি না থাকলে কণ্ঠ শোনানো যায় না — বাংলায় জানানো হয়।
  Future<void> _previewVoice(VoiceGender gender) async {
    if (_previewing != null) return;
    if (!await DigitalVoiceService.instance.hasKey()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('কণ্ঠ শুনতে Gemini চাবি লাগবে — সেটিংসে চাবি বসান।'),
        ),
      );
      return;
    }
    setState(() => _previewing = gender);
    // লাইভ চললে প্রিভিউয়ের সময় মাইক বন্ধ — নইলে মাইক নমুনার
    // আওয়াজ ধরে মডেলের কাছে পাঠিয়ে দেবে।
    if (_liveMode) {
      await GeminiLiveService.instance.setMicPaused(true);
    }
    final ok = await DigitalVoiceService.instance.speak(
      DigitalVoiceService.previewSample,
      gender: gender,
    );
    if (_liveMode) {
      await GeminiLiveService.instance.setMicPaused(_liveMuted);
    }
    if (!mounted) return;
    setState(() => _previewing = null);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            DigitalVoiceService.instance.lastErrorBn ??
                'কণ্ঠ শোনানো যায়নি — আবার চেষ্টা করুন।',
          ),
        ),
      );
    }
  }

  Future<void> _toggleContinuous(bool value) async {
    setState(() => _continuous = value);
    if (value) {
      await VoiceBackgroundService.requestNotificationPermission();
      await VoiceBackgroundService.start();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'ব্যাকগ্রাউন্ডে চালু আছে — অ্যাপ ছোট করলেও কথা বলা যাবে।',
            ),
          ),
        );
        if (!_listening && !_liveMode) _startListening();
      }
    } else {
      await VoiceBackgroundService.stop();
      await DigitalVoiceService.instance.cancelRecording();
      if (mounted) {
        setState(() {
          _listening = false;
          _status = 'মাইকে ট্যাপ করে বলুন';
          _statusLocked = false;
        });
      }
    }
  }

  /// কল শেষ করা — সব থামিয়ে সারাংশ দেখানো।
  Future<void> _endCall() async {
    _callTimer?.cancel();
    await GeminiLiveService.instance.stop();
    await DigitalVoiceService.instance.stopSpeaking();
    await DigitalVoiceService.instance.cancelRecording();
    await AudioService.instance.stop();
    await VoiceBackgroundService.stop();
    if (!mounted) return;
    setState(() {
      _continuous = false;
      _listening = false;
      _speaking = false;
      _liveMode = false;
      _liveStarting = false;
      _liveMuted = false;
    });
    AiChatService.instance.clearHistory();
    _showCallSummary();
  }

  /// কল চলছে কি না — লাইভ/শোনা/বলা/ব্যাকগ্রাউন্ড যেকোনো একটা
  /// চললেই ব্যাক চাপলে নিশ্চিতকরণ চাওয়া হয়।
  bool get _callActive =>
      _liveMode || _listening || _speaking || _continuous;

  /// ব্যাক চাপলে কল শেষ করার নিশ্চিতকরণ — ভুল করে ব্যাক
  /// চাপলে কল যাতে না কাটে। ব্যাকগ্রাউন্ডে কথা বলতে চাইলে
  /// অ্যাপ ছোট করতে হয় (হোম বোতাম), ব্যাক নয়।
  Future<void> _confirmEndCallAndLeave() async {
    final end = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'কল শেষ করবেন?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'ব্যাক চাপলে কল শেষ হবে আর মাইক বন্ধ হবে।\n'
            'ব্যাকগ্রাউন্ডে কথা বলতে চাইলে অ্যাপ ছোট করুন '
            '(হোম বোতাম চাপুন) — ব্যাক চাপবেন না।',
            style: TextStyle(fontSize: 19),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('থাকুন', style: TextStyle(fontSize: 20)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'কল শেষ করুন',
                style: TextStyle(fontSize: 20, color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
    if (end != true || !mounted) return;
    await _endCall();
  }

  void _resetCall() {
    setState(() {
      _callSeconds = 0;
      _askedQuestions.clear();
      _status = 'মাইকে ট্যাপ করে বলুন';
      _statusLocked = false;
    });
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _callSeconds++);
    });
  }

  /// কল শেষে সারাংশ — কতক্ষণ কথা হলো, কী কী শেখা হলো।
  void _showCallSummary() {
    final questions = List<String>.from(_askedQuestions);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'কল শেষ — আজ যা শিখলেন',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'কলের সময়: $_callTime',
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'প্রশ্ন করেছেন: ${SabaqService.toBnDigits(questions.length)}টি',
                    style: const TextStyle(fontSize: 20),
                  ),
                  // গতির প্রমাণ: লাইভে প্রথম জবাব গড়ে কত সময়ে এলো।
                  if (GeminiLiveService
                          .instance
                          .averageFirstAudioLatencyMs !=
                      null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'প্রথম জবাব গড়ে '
                      '${(GeminiLiveService.instance.averageFirstAudioLatencyMs! / 1000).toStringAsFixed(1)} '
                      'সেকেন্ডে এলো '
                      '(${SabaqService.toBnDigits(GeminiLiveService.instance.firstAudioLatenciesMs.length)} পালা)',
                      style: const TextStyle(fontSize: 20),
                    ),
                  ],
                  if (questions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'আপনার প্রশ্নগুলো:',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...questions.take(6).map(
                      (q) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '• $q',
                          style: const TextStyle(fontSize: 19),
                        ),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
                    const Text(
                      'এই কলে কোনো প্রশ্ন করা হয়নি।',
                      style: TextStyle(fontSize: 19),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    'আল্লাহ আপনার শেখা কবুল করুন। আবার কথা হবে, '
                    'ইনশাআল্লাহ।',
                    style: TextStyle(fontSize: 19),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetCall();
              },
              child: const Text(
                'আবার কল করুন',
                style: TextStyle(fontSize: 20),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('বন্ধ করুন', style: TextStyle(fontSize: 20)),
            ),
          ],
        );
      },
    );
  }

  void _showUnanswered() {
    final questions = StorageService.unansweredQuestions();
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('উত্তর না পাওয়া প্রশ্ন'),
          content: SizedBox(
            width: double.maxFinite,
            child: questions.isEmpty
                ? const Text(
                    'এখনো কোনো প্রশ্ন জমা নেই। যে প্রশ্নের উত্তর আমি জানি '
                    'না, সেটা এখানে জমা হবে — শিক্ষক পরে দেখবেন।',
                    style: TextStyle(fontSize: 19),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: questions.length,
                    itemBuilder: (context, i) {
                      return ListTile(
                        leading: const Icon(Icons.help_outline),
                        title: Text(
                          questions[i],
                          style: const TextStyle(fontSize: 19),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            if (questions.isNotEmpty)
              TextButton(
                onPressed: () async {
                  await StorageService.clearUnansweredQuestions();
                  if (context.mounted) {
                    Navigator.pop(context);
                    setState(() => _unansweredCount = 0);
                  }
                },
                child: const Text(
                  'সব মুছে ফেলুন',
                  style: TextStyle(fontSize: 19),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('বন্ধ করুন', style: TextStyle(fontSize: 19)),
            ),
          ],
        );
      },
    );
  }

  // --- তিলাওয়াত যাচাই প্যানেল ----------------------------------------------
  Widget _buildCheckPanel() {
    final detail = _checkDetail;
    final ayahCount = detail?.ayahs.length ?? 0;
    final ayah = (detail != null && _checkAyahIndex < ayahCount)
        ? detail.ayahs[_checkAyahIndex]
        : null;
    return Card(
      color: _cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButton<int>(
                    value: _checkSurah,
                    isExpanded: true,
                    items: _checkSurahs
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.number,
                            child: Text(
                              'সূরা ${s.banglaName}',
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) _loadCheckSurah(value);
                    },
                  ),
                ),
                IconButton(
                  onPressed: _checkAyahIndex > 0
                      ? () => setState(() => _checkAyahIndex--)
                      : null,
                  icon: const Icon(Icons.chevron_left, size: 36),
                  tooltip: 'আগের আয়াত',
                ),
                Text(
                  ayahCount == 0
                      ? '…'
                      : 'আয়াত ${SabaqService.toBnDigits(_checkAyahIndex + 1)}'
                          ' / ${SabaqService.toBnDigits(ayahCount)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _checkAyahIndex < ayahCount - 1
                      ? () => setState(() => _checkAyahIndex++)
                      : null,
                  icon: const Icon(Icons.chevron_right, size: 36),
                  tooltip: 'পরের আয়াত',
                ),
              ],
            ),
            if (_checkLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (ayah != null) ...[
              const SizedBox(height: 8),
              Text(
                ayah.arabicText,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 30,
                  height: 1.9,
                  fontFamily: 'AmiriQuran',
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ayah.banglaText,
                style: TextStyle(
                  fontSize: 19,
                  color: _tc.muted,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'মাইকে ট্যাপ করে এই আয়াতটি তিলাওয়াত করুন — ভুল হলে কোথায় '
                'ভুল, কেন হলো, কীভাবে ঠিক করবেন — বলে দেওয়া হবে, তারপর '
                'সঠিক তিলাওয়াত শোনানো হবে।',
                style: TextStyle(fontSize: 19),
              ),
              const SizedBox(height: 6),
              Text(
                'নোট: মদ্দের দৈর্ঘ্য বা গুন্নাহর সময় মাপা যায় না — এই '
                'যাচাই শুধু শব্দ মেলায়। চূড়ান্ত যাচাই আপনার শিক্ষক করবেন।',
                style: TextStyle(fontSize: 17, color: _tc.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// স্পিকার বোতাম: শব্দ বন্ধ/চালু করা। বন্ধ করলে চলমান বলাও থামে —
  /// লেখা তখনো স্ক্রিনে দেখা যায়।
  Future<void> _toggleSpeaker() async {
    final next = !_speakerOn;
    DigitalVoiceService.instance.speakerOn = next;
    if (!next) {
      await DigitalVoiceService.instance.stopSpeaking();
    }
    if (mounted) {
      setState(() {
        _speakerOn = next;
        if (!next) _speaking = false;
      });
    }
  }

  /// ভয়েস পরিবর্তন বোতাম: পুরুষ ↔ মহিলা কণ্ঠ বদলে নতুন কণ্ঠের নাম
  /// বলে জানানো হয়, যাতে ব্যবহারকারী শুনেই বুঝতে পারেন।
  Future<void> _cycleGender() async {
    final next = _gender == VoiceGender.male
        ? VoiceGender.female
        : VoiceGender.male;
    await _changeGender(next);
  }

  // --- UI ------------------------------------------------------------------
  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc =>
      context.themeColors;

  @override
  Widget build(BuildContext context) {
    // প্রথম প্রশ্নের আগে পুরো রেফারেন্স ডিজাইন দেখা যায়; প্রশ্ন শুরু
    // হলে হেডার ছোট হয়ে কথোপকথনের জায়গা বাড়ে।
    final compact = _askedQuestions.isNotEmpty || _mode == 1;
    final showQuran = !compact && _messages.length <= 1;
    return PopScope(
      canPop: !_callActive,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _confirmEndCallAndLeave();
      },
      child: Scaffold(
        backgroundColor: _tc.deepPrimary,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _tc.deepPrimary,
              _cs.onPrimaryContainer,
              _cs.primary,
              _tc.deepPrimary,
            ],
            stops: [0.0, 0.35, 0.75, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopRow(),
              _buildCallHeader(compact: compact),
              // শিরোনাম — "কুরআন" সাদা, "AI Buddy" সোনালি।
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: compact ? 26 : 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2,
                  ),
                  children: [
                    TextSpan(text: 'কুরআন '),
                    TextSpan(
                      text: 'AI Buddy',
                      style: TextStyle(color: _tc.goldBright),
                    ),
                  ],
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 2),
                const Text(
                  'কুরআন শিক্ষা • সঠিক উত্তর সেবা',
                  style: TextStyle(fontSize: 20, color: Colors.white70),
                ),
                const SizedBox(height: 6),
                const GoldDivider(width: 200),
              ],
              const SizedBox(height: 4),
              // কল টাইমার — বড় করে (MM:SS)।
              Text(
                _callTime,
                style: TextStyle(
                  fontSize: compact ? 40 : 46,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 6),
              _buildSpeakPill(),
              const SizedBox(height: 8),
              _buildStatusLine(),
              const SizedBox(height: 4),
              _Waveform(active: _listening || _speaking),
              if (showQuran)
                SizedBox(
                  width: 230,
                  height: 84,
                  child: CustomPaint(painter: _OpenQuranPainter(gold: _cs.secondary)),
                ),
              // মাইকের অনুমতি / চাবির খবর — থাকলে দেখানো হয়।
              if (_micBlocked) _buildMicBlockedCard(),
              if (_micDenied && !_micBlocked) _buildMicDeniedCard(),
              if (_keyNote.isNotEmpty) _buildKeyNoteCard(),
              // কথোপকথন — বড় লেখা।
              Expanded(child: _buildTranscript()),
              if (_mode == 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: _buildCheckPanel(),
                ),
              _buildModeRow(),
              const SizedBox(height: 4),
              _buildBackgroundRow(),
              const SizedBox(height: 6),
              _buildControlBar(),
            ],
          ),
        ),
      ),
      ),
    );
  }

  /// উপরের সারি: ফিরে যাওয়া + শিরোনাম + উত্তর না পাওয়া প্রশ্ন।
  Widget _buildTopRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back,
              size: 32,
              color: Colors.white,
            ),
            tooltip: 'ফিরে যান',
          ),
          const Expanded(
            child: Text(
              'কুরআন AI Buddy — কল',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: _showUnanswered,
            icon: const Icon(
              Icons.help_outline,
              color: Colors.white,
              size: 28,
            ),
            label: Text(
              'প্রশ্ন (${SabaqService.toBnDigits(_unansweredCount)})',
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  /// জ্বলজ্বলে নীল প্যানেল — রোবট ছবির প্যানেলের মতো (নীল আভা,
  /// সায়ান বর্ডার)। ভেতরের লেখা ছোট পর্দায় উপচে পড়লে ছোট হয়।
  Widget _buildGlowPanel(Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2A4A).withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF35E0FF),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF35E0FF).withValues(alpha: 0.45),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: child,
      ),
    );
  }

  /// হেডার: দুই পাশে ঝুলন্ত লণ্ঠন, মাঝে সোনালি বৃত্তের ফ্রেমে রোবট
  /// অবতার, নিচে মসজিদের সারি। ছোট মোডে শুধু ছোট অবতার।
  Widget _buildCallHeader({required bool compact}) {
    final avatarSize = compact ? 96.0 : 172.0;
    return SizedBox(
      height: compact ? 108 : 232,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          if (!compact)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 62,
              child: CustomPaint(painter: _MosqueSkylinePainter(goldBright: _tc.goldBright, gold: _cs.secondary)),
            ),
          if (!compact) ...[
            Positioned(
              left: 14,
              top: 0,
              width: 46,
              height: 96,
              child: CustomPaint(painter: _LanternPainter(gold: _cs.secondary, goldDeep: _cs.tertiary)),
            ),
            Positioned(
              right: 14,
              top: 0,
              width: 46,
              height: 96,
              child: CustomPaint(painter: _LanternPainter(gold: _cs.secondary, goldDeep: _cs.tertiary)),
            ),
            // রাতের আকাশের তারা ও অর্ধচন্দ্র (রোবট ছবির পেছন-দৃশ্য)।
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 120,
              child: CustomPaint(painter: _CallStarsPainter(goldBright: _tc.goldBright)),
            ),
            // জ্বলজ্বলে নীল প্যানেল — ছবির হুবহু লেখা।
            Positioned(
              left: 4,
              top: 108,
              width: 76,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildGlowPanel(
                    Text(
                      'القرآن الكريم',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'AmiriQuran',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: _tc.goldBright,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildGlowPanel(
                    const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Quran',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Our Light',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 4,
              top: 108,
              width: 76,
              child: _buildGlowPanel(
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Islam',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Peace •',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: Colors.white),
                    ),
                    Text(
                      'Guidance •',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: Colors.white),
                    ),
                    Text(
                      'Happiness',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
          Positioned(
            top: compact ? 6 : 18,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: avatarSize + 12,
              height: avatarSize + 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_tc.goldBright, _cs.secondary, _cs.tertiary],
                ),
                border: Border.all(
                  color: (_speaking || _listening)
                      ? Colors.white
                      : Colors.transparent,
                  width: 4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black45,
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(6),
              child: ClipOval(
                // অ্যানিমেটেড রোবট — লাইভ ভয়েসের তালে মুখ নড়ে।
                child: RobotAvatar(
                  liveSource: GeminiLiveService.instance.lipSyncSource,
                  liveActive: _liveMode,
                  speaking: _speaking,
                  listening: _listening,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "কথা বলুন..." পিল — সোনালি বর্ডার, ট্যাপ করলে মাইক চালু/বন্ধ।
  /// লাইভে: মডেল বলার সময় ট্যাপ করলে থামিয়ে শোনে, নইলে মাইক
  /// বন্ধ/চালু হয়।
  Widget _buildSpeakPill() {
    final disabled = _busy || _checkLoading;
    final inLive = _liveMode;
    final pillListening = _listening || inLive;
    return InkWell(
      onTap: disabled ? null : _toggleListening,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
        decoration: BoxDecoration(
          color: _cs.onPrimaryContainer.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: _cs.secondary, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              pillListening ? Icons.mic : Icons.phone_in_talk,
              color: _tc.goldBright,
              size: 30,
            ),
            const SizedBox(width: 10),
            Text(
              inLive
                  ? (_speaking
                        ? 'বলছে… থামাতে ট্যাপ করুন'
                        : (_liveMuted
                              ? 'মাইক বন্ধ — চালু করতে ট্যাপ করুন'
                              : 'লাইভে কথা বলুন…'))
                  : (_listening ? 'শুনছি… থামাতে ট্যাপ করুন' : 'কথা বলুন…'),
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// লাইভ স্ট্যাটাস — বড় লেখা, দুই পাশে সোনালি রেখা।
  /// লাইভ চললে "● লাইভ" চিহ্ন দেখানো হয়।
  Widget _buildStatusLine() {
    final busy = _listening || _speaking || _busy || _liveStarting;
    final text = _status.isEmpty ? 'মাইকে ট্যাপ করে বলুন' : _status;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(width: 34, height: 2, color: _cs.secondary),
          const SizedBox(width: 10),
          if (_liveMode)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: _tc.wave,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 10, color: Colors.white),
                  SizedBox(width: 5),
                  Text(
                    'লাইভ',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          if (_liveMode) const SizedBox(width: 10),
          if (busy)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: Colors.white,
              ),
            ),
          if (busy) const SizedBox(width: 10),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, color: Colors.white),
            ),
          ),
          const SizedBox(width: 10),
          Container(width: 34, height: 2, color: _cs.secondary),
        ],
      ),
    );
  }

  /// মাইকের অনুমতি চিরতরে বন্ধ থাকলে: সেটিংস খোলার বোতামসহ জানানো।
  Widget _buildMicBlockedCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Card(
        color: const Color(0xFFFDECEA),
        child: ListTile(
          leading: const Icon(Icons.mic_off, color: Colors.red, size: 34),
          title: const Text(
            'মাইকের অনুমতি বন্ধ আছে',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          subtitle: const Text(
            'ভয়েসে বলতে হলে সেটিংস থেকে মাইকের অনুমতি চালু করুন।',
            style: TextStyle(fontSize: 18),
          ),
          trailing: TextButton(
            onPressed: () =>
                DigitalVoiceService.instance.openMicSettings(),
            child: const Text('সেটিংস খুলুন', style: TextStyle(fontSize: 18)),
          ),
        ),
      ),
    );
  }

  /// মাইকের অনুমতি একবার না করা হলে: আবার ট্যাপ করলে অনুমতি চাওয়া হবে।
  Widget _buildMicDeniedCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Card(
        color: const Color(0xFFFFF4E0),
        child: ListTile(
          leading: const Icon(
            Icons.mic_off,
            color: Colors.orange,
            size: 34,
          ),
          title: const Text(
            'মাইকের অনুমতি দেওয়া হয়নি',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          subtitle: const Text(
            'মাইকে আবার ট্যাপ করলে অনুমতি চাওয়া হবে।',
            style: TextStyle(fontSize: 18),
          ),
          trailing: TextButton(
            onPressed: () =>
                DigitalVoiceService.instance.openMicSettings(),
            child: const Text('সেটিংস খুলুন', style: TextStyle(fontSize: 18)),
          ),
        ),
      ),
    );
  }

  /// Gemini চাবি না থাকলে: ভয়েসে বলা যাবে না — স্পষ্ট জানানো।
  Widget _buildKeyNoteCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Card(
        color: _tc.accentLight,
        child: ListTile(
          leading: const Icon(Icons.info_outline, size: 32),
          title: Text(_keyNote, style: const TextStyle(fontSize: 19)),
        ),
      ),
    );
  }

  /// কথোপকথন — বড় লেখার বুদবুদ।
  Widget _buildTranscript() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _messages.length,
        itemBuilder: (context, i) {
          final m = _messages[i];
          return Align(
            alignment: m.isUser
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.85,
              ),
              decoration: BoxDecoration(
                color: m.isUser
                    ? _cs.secondary
                    : Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.text,
                    style: const TextStyle(fontSize: 22, color: Colors.white),
                  ),
                  if (m.openSurah != null) ...[
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ReaderScreen(surahNumber: m.openSurah!),
                          ),
                        );
                      },
                      child: const Text(
                        'সূরাটি খুলুন',
                        style: TextStyle(fontSize: 20),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// মোড: প্রশ্ন করুন / তিলাওয়াত যাচাই + কণ্ঠ শুনে দেখুন।
  Widget _buildModeRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ChoiceChip(
            label: const Text('প্রশ্ন করুন', style: TextStyle(fontSize: 20)),
            labelPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            selected: _mode == 0,
            onSelected: (_) => _setMode(0),
          ),
          const SizedBox(width: 10),
          ChoiceChip(
            label: const Text(
              'তিলাওয়াত যাচাই',
              style: TextStyle(fontSize: 20),
            ),
            labelPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            selected: _mode == 1,
            onSelected: (_) => _setMode(1),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: _previewing != null
                ? null
                : () => _previewVoice(_gender),
            icon: Icon(
              _previewing != null ? Icons.volume_up : Icons.play_arrow,
              size: 26,
              color: Colors.white,
            ),
            label: const Text(
              'শুনে দেখুন',
              style: TextStyle(fontSize: 19, color: Colors.white),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white70),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ব্যাকগ্রাউন্ড সুইচ — অ্যাপ ছোট করলেও কথা বলা চলে।
  Widget _buildBackgroundRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Flexible(
            child: Text(
              'ব্যাকগ্রাউন্ডে চালু রাখুন',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: _continuous,
            onChanged: _toggleContinuous,
            activeThumbColor: _cs.secondary,
          ),
        ],
      ),
    );
  }

  /// নিচের কন্ট্রোল বার — ৪ বোতাম: স্পিকার / মাইক (সবচেয়ে বড়,
  /// জ্বলজ্বলে সবুজ) / কল শেষ (লাল) / ভয়েস পরিবর্তন।
  Widget _buildControlBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2E1F),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _cs.secondary, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildControlButton(
            size: 64,
            iconSize: 30,
            icon: _speakerOn ? Icons.volume_up : Icons.volume_off,
            label: 'স্পিকার',
            background: Colors.white.withValues(alpha: 0.12),
            onPressed: _toggleSpeaker,
          ),
          _buildControlButton(
            size: 96,
            iconSize: 48,
            icon: _liveMode
                ? (_liveMuted ? Icons.mic : Icons.mic_off)
                : (_listening ? Icons.mic_off : Icons.mic),
            label: 'মাইক',
            background: _liveMode
                ? (_liveMuted ? Colors.red : _tc.midPrimary)
                : (_listening ? Colors.red : _tc.midPrimary),
            glow: true,
            glowColor: _liveMode
                ? (_liveMuted ? Colors.red : _tc.wave)
                : (_listening ? Colors.red : _tc.wave),
            onPressed: (_busy || _checkLoading) ? null : _toggleListening,
          ),
          _buildControlButton(
            size: 72,
            iconSize: 36,
            icon: Icons.call_end,
            label: 'কল শেষ',
            background: _cs.error,
            onPressed: _endCall,
          ),
          _buildControlButton(
            size: 64,
            iconSize: 30,
            icon: Icons.auto_fix_high,
            label: 'ভয়েস পরিবর্তন',
            background: Colors.white.withValues(alpha: 0.12),
            onPressed: _cycleGender,
          ),
        ],
      ),
    );
  }

  /// কন্ট্রোল বারের একটা বোতাম — গোল বোতাম + নিচে বড় লেবেল।
  Widget _buildControlButton({
    required double size,
    required double iconSize,
    required IconData icon,
    required String label,
    required Color background,
    required VoidCallback? onPressed,
    bool glow = false,
    Color? glowColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              shape: const CircleBorder(),
              backgroundColor: background,
              padding: EdgeInsets.zero,
            ).copyWith(
              elevation: WidgetStateProperty.all(0),
              shadowColor: WidgetStateProperty.all(Colors.transparent),
            ),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: glow
                    ? [
                        BoxShadow(
                          color: (glowColor ?? _tc.wave)
                              .withValues(alpha: 0.55),
                          blurRadius: 22,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Icon(icon, size: iconSize, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 84,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 17, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

/// সবুজ ওয়েভফর্ম — কথা বললে/শুনলে নড়ে, নইলে ছোট ছোট দাগ থাকে।
class _Waveform extends StatefulWidget {
  final bool active;
  const _Waveform({required this.active});

  @override
  State<_Waveform> createState() => _WaveformState();
}

class _WaveformState extends State<_Waveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// থিমের রং — প্যালেট বদলালে এই গেটারের মান বদলায়।
  AppThemeColors get _tc =>
      context.themeColors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value * 2 * math.pi;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(26, (i) {
              final h = widget.active
                  ? 10 + 30 * (0.5 + 0.5 * math.sin(t + i * 0.55)).abs()
                  : 8.0 + (i % 5) * 2.0;
              return Container(
                width: 4,
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  color: _tc.wave,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

/// মসজিদের সারির ছায়া — গম্বুজ + মিনার, সোনালি জানালার আলো।
class _MosqueSkylinePainter extends CustomPainter {
  final Color goldBright;
  final Color gold;

  const _MosqueSkylinePainter({required this.goldBright, required this.gold});

  @override
  void paint(Canvas canvas, Size size) {
    final silhouette = Paint()..color = const Color(0xFF0B3D29);
    final goldPaint = Paint()..color = goldBright;
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(0, h);
    path.lineTo(0, h * 0.55);
    // বাঁয়ের মিনার।
    path.lineTo(w * 0.05, h * 0.55);
    path.lineTo(w * 0.05, h * 0.08);
    path.lineTo(w * 0.075, h * 0.02);
    path.lineTo(w * 0.10, h * 0.08);
    path.lineTo(w * 0.10, h * 0.55);
    // বাঁয়ের ছোট গম্বুজ।
    path.arcToPoint(
      Offset(w * 0.24, h * 0.55),
      radius: Radius.circular(w * 0.07),
      clockwise: false,
    );
    // মাঝের বড় গম্বুজ।
    path.arcToPoint(
      Offset(w * 0.40, h * 0.55),
      radius: Radius.circular(w * 0.08),
      clockwise: false,
    );
    path.lineTo(w * 0.60, h * 0.55);
    path.arcToPoint(
      Offset(w * 0.76, h * 0.55),
      radius: Radius.circular(w * 0.08),
      clockwise: false,
    );
    // ডানের ছোট গম্বুজ।
    path.arcToPoint(
      Offset(w * 0.90, h * 0.55),
      radius: Radius.circular(w * 0.07),
      clockwise: false,
    );
    // ডানের মিনার।
    path.lineTo(w * 0.90, h * 0.08);
    path.lineTo(w * 0.925, h * 0.02);
    path.lineTo(w * 0.95, h * 0.08);
    path.lineTo(w * 0.95, h * 0.55);
    path.lineTo(w, h * 0.55);
    path.lineTo(w, h);
    path.close();
    canvas.drawPath(path, silhouette);

    // সোনালি জানালার আলো।
    for (final dx in [0.17, 0.31, 0.5, 0.69, 0.83]) {
      canvas.drawCircle(Offset(w * dx, h * 0.78), 2.2, goldPaint);
    }
    canvas.drawCircle(Offset(w * 0.075, h * 0.30), 2.0, goldPaint);
    canvas.drawCircle(Offset(w * 0.925, h * 0.30), 2.0, goldPaint);
    // ভূমির সোনালি রেখা।
    canvas.drawLine(
      Offset(0, h - 1),
      Offset(w, h - 1),
      Paint()
        ..color = gold.withValues(alpha: 0.5)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _MosqueSkylinePainter oldDelegate) =>
      oldDelegate.goldBright != goldBright || oldDelegate.gold != gold;
}

/// রেহালে খোলা কুরআন — দুই পাতা + সোনালি রেহাল।
class _OpenQuranPainter extends CustomPainter {
  final Color gold;

  const _OpenQuranPainter({required this.gold});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final page = Paint()..color = const Color(0xFFFFF8E7);
    final pageEdge = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final line = Paint()
      ..color = const Color(0xFF8A9A90)
      ..strokeWidth = 1.6;
    final rehal = Paint()
      ..color = const Color(0xFF7A5A2E)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    // রেহালের X পা।
    canvas.drawLine(Offset(w * 0.16, h * 0.98), Offset(w * 0.84, h * 0.42), rehal);
    canvas.drawLine(Offset(w * 0.84, h * 0.98), Offset(w * 0.16, h * 0.42), rehal);

    // বাঁ পাতা।
    final left = Path()
      ..moveTo(w * 0.06, h * 0.30)
      ..lineTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.50, h * 0.62)
      ..lineTo(w * 0.06, h * 0.78)
      ..close();
    canvas.drawPath(left, page);
    canvas.drawPath(left, pageEdge);
    // ডান পাতা।
    final right = Path()
      ..moveTo(w * 0.94, h * 0.30)
      ..lineTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.50, h * 0.62)
      ..lineTo(w * 0.94, h * 0.78)
      ..close();
    canvas.drawPath(right, page);
    canvas.drawPath(right, pageEdge);
    // পাতার লেখার দাগ।
    for (var i = 0; i < 3; i++) {
      final y = h * (0.30 + i * 0.12);
      canvas.drawLine(Offset(w * 0.12, y), Offset(w * 0.44, y - h * 0.06), line);
      canvas.drawLine(Offset(w * 0.56, y - h * 0.06), Offset(w * 0.88, y), line);
    }
  }

  @override
  bool shouldRepaint(covariant _OpenQuranPainter oldDelegate) =>
      oldDelegate.gold != gold;
}

/// ঝুলন্ত সোনালি লণ্ঠন।
class _LanternPainter extends CustomPainter {
  final Color gold;
  final Color goldDeep;

  const _LanternPainter({required this.gold, required this.goldDeep});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cx = w / 2;
    final goldStroke = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final goldFill = Paint()..color = gold;
    final glow = Paint()
      ..color = const Color(0xFFFFC95C)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // ঝোলানোর দড়ি।
    canvas.drawLine(
      Offset(cx, 0),
      Offset(cx, 16),
      Paint()
        ..color = gold
        ..strokeWidth = 2,
    );
    // উপরের ঢাকনা।
    final cap = Path()
      ..moveTo(cx - 9, 16)
      ..lineTo(cx + 9, 16)
      ..lineTo(cx + 5, 24)
      ..lineTo(cx - 5, 24)
      ..close();
    canvas.drawPath(cap, goldFill);
    // আলোর আভা।
    canvas.drawCircle(Offset(cx, 48), 14, glow);
    // লণ্ঠনের শরীর।
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 15, 24, 30, 44),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      body,
      Paint()..color = const Color(0xFFFFE9A8),
    );
    canvas.drawRRect(body, goldStroke);
    // ভেতরের খাঁজ।
    canvas.drawLine(
      Offset(cx - 6, 28),
      Offset(cx - 6, 64),
      Paint()
        ..color = goldDeep
        ..strokeWidth = 1.5,
    );
    canvas.drawLine(
      Offset(cx + 6, 28),
      Offset(cx + 6, 64),
      Paint()
        ..color = goldDeep
        ..strokeWidth = 1.5,
    );
    // নিচের সূঁচালো অংশ।
    final tip = Path()
      ..moveTo(cx - 7, 68)
      ..lineTo(cx + 7, 68)
      ..lineTo(cx, 82)
      ..close();
    canvas.drawPath(tip, goldFill);
    canvas.drawCircle(Offset(cx, 88), 2.5, goldFill);
  }

  @override
  bool shouldRepaint(covariant _LanternPainter oldDelegate) =>
      oldDelegate.gold != gold || oldDelegate.goldDeep != goldDeep;
}

/// হেডারের রাতের আকাশ — ছোট ছোট তারা ও সোনালি অর্ধচন্দ্র
/// (রোবট ছবির পেছন-দৃশ্যের মতো)।
class _CallStarsPainter extends CustomPainter {
  final Color goldBright;

  const _CallStarsPainter({required this.goldBright});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rand = math.Random(11);
    final star = Paint()..color = Colors.white;
    for (var i = 0; i < 14; i++) {
      final x = 8 + rand.nextDouble() * (w - 16);
      final y = 4 + rand.nextDouble() * (h - 20);
      star.color =
          Colors.white.withValues(alpha: 0.4 + rand.nextDouble() * 0.6);
      canvas.drawCircle(Offset(x, y), 1.2 + rand.nextDouble() * 1.4, star);
    }
    // অর্ধচন্দ্র — ডানদিকে ওপরে (দুই বৃত্তের ছেদ, even-odd)।
    final moon = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(
        Rect.fromCircle(center: Offset(w * 0.84, 16), radius: 15),
      )
      ..addOval(
        Rect.fromCircle(center: Offset(w * 0.84 + 7, 12), radius: 13),
      );
    canvas.drawPath(
      moon,
      Paint()
        ..color = goldBright
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
    );
  }

  @override
  bool shouldRepaint(covariant _CallStarsPainter oldDelegate) =>
      oldDelegate.goldBright != goldBright;
}
