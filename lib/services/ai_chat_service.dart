// অনলাইন AI — ফ্রি Gemini চাবি দিয়ে ভয়েস কলের উত্তর।
//
// চাবি অ্যাপের সেটিংস থেকে বসানো হয় (lib/screens/settings_screen.dart),
// ফোনের নিরাপদ স্টোরেজে থাকে (lib/services/gemini_key_service.dart) —
// কোডে কখনো লেখা হয় না, GitHub-এ কখনো যায় না।
//
// চাবি না থাকলে [answerOnline]/[answerOnlineStream] null/খালি ফেরায়,
// আর ভয়েস কল স্থানীয় যাচাই করা জ্ঞানভাণ্ডার
// (lib/data/voice_knowledge.dart) থেকে উত্তর দেয়।
//
// মডেল (২০২৬-১২-০৮-এ যাচাই — gemini-2.0-flash আর gemini-2.5-flash
// এখন আর চলে না, 404 আসে):
// - চ্যাট: gemini-3.5-flash-lite → gemini-3.5-flash → gemini-flash-lite-latest
//   (একটা না পেলে পরেরটা; 429/503-তে exponential backoff-সহ রিট্রাই)।
// - আসল লাইভ (WebSocket, Gemini Live) v1.0.8 থেকে চলে —
//   gemini-4-live এই চাবিতে খোলে (২০২৬-১২-০৯-এ যাচাই)। লাইভ না
//   খুললে তবেই নিচের স্ট্রিমিং পাইপলাইন (SSE) চলে।
// - চাবি URL-এ নয়, x-goog-api-key হেডারে পাঠানো হয় — যাতে চাবি
//   লগে/URL-এ না থাকে।
//
// দ্বিমুখী কথোপকথন:
// - আগের ৩টি পালা (প্রশ্ন+উত্তর) প্রসঙ্গ হিসেবে পাঠানো হয় —
//   ধারাবাহিক উত্তর দেওয়া যায়।
// - সিস্টেম নির্দেশে ফলো-আপ প্রশ্ন আছে — প্রতি দুই-তিনটি উত্তরের
//   পর একবার নরমভাবে জিজ্ঞেস করা হয়, যাতে কথা চলতে থাকে।
// - কোনো ধাপ ব্যর্থ হলে [lastErrorBn]-এ বাংলায় কারণ থাকে —
//   চুপচাপ ব্যর্থ হওয়া নেই।
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'gemini_key_service.dart';

/// অনলাইন AI ব্যর্থতার কারণ (বাংলা বার্তাসহ)।
class _OnlineError implements Exception {
  final String messageBn;
  final bool retryable;
  const _OnlineError(this.messageBn, {this.retryable = true});
}

class AiChatService {
  AiChatService._();

  static final AiChatService instance = AiChatService._();

  /// চ্যাট মডেলের ফলব্যাক ক্রম — প্রথমটা না পেলে পরেরটা।
  /// (২০২৬-১২-০৮-এ মাপা গতি: 3.5-flash ~৫.৭ সেকেন্ড, 3.5-flash-lite
  /// ~৬.৭ সেকেন্ড; 3.6-flash ~২০ সেকেন্ড — তাই তালিকায় নেই।)
  static const List<String> chatModels = [
    'gemini-3.5-flash-lite',
    'gemini-3.5-flash',
    'gemini-flash-lite-latest',
  ];

  /// কথোপকথনের প্রসঙ্গ — শেষ ৩টি পালা (প্রশ্ন + উত্তর)।
  final List<Map<String, String>> _history = [];

  /// শেষ ব্যর্থতার কারণ (বাংলায়) — স্ক্রিনে দেখানোর জন্য।
  String? _lastErrorBn;
  String? get lastErrorBn => _lastErrorBn;

  /// কথোপকথনে এক পালা যোগ করা (প্রসঙ্গ মনে রাখার জন্য)।
  void addTurn(String user, String model) {
    _history.add({'role': 'user', 'text': user});
    _history.add({'role': 'model', 'text': model});
    while (_history.length > 6) {
      _history.removeAt(0);
    }
  }

  /// কল শেষে প্রসঙ্গ মোছা।
  void clearHistory() => _history.clear();

  /// সিস্টেম নির্দেশ — লাইভ ভয়েসও একই নির্দেশ ব্যবহার করে, যাতে
  /// দুই পথে একই আচরণ থাকে (দেখুন gemini_live_service.dart)।
  static const String systemPrompt =
      'তুমি কুরআন AI Buddy, কুরআন শেখার বন্ধু। বাংলায় উত্তর দাও। '
      'সবসময় সালাম দিয়ে শুরু করো, "আপনি" বলে সম্মানের সাথে কথা বলো, '
      'নম্র ও সুন্দর ভাষা ব্যবহার করো। সংক্ষেপে উত্তর দাও (সর্বোচ্চ '
      '৩-৪ বাক্য)। আগের কথার প্রসঙ্গ মনে রেখে ধারাবাহিকভাবে উত্তর দাও। '
      'প্রতি দুই-তিনটি উত্তরের পর একবার নরমভাবে ছোট একটা ফলো-আপ প্রশ্ন '
      'করো — যেমন "আর কী শিখতে চান?" বা বিষয় অনুযায়ী; তবে ব্যবহারকারী '
      'বিদায় নিতে চাইলে বা "আর না" বললে আর প্রশ্ন করো না। কুরআনের আয়াত '
      'কখনো নিজে পড়ে শোনাবে না — আয়াত শুনতে চাইলে বলবে আসল কারির '
      'তিলাওয়াত শোনানো হবে। হরফ, আল্লাহর নাম বা দোয়ার আরবি উচ্চারণও নিজে পড়বে '
      'না — বলবে আসল কারির কণ্ঠে শোনানো হবে। কখনো ফতোয়া দেবে না, নিজেকে আলেম দাবি করবে '
      'না। মতভেদের বিষয়ে পক্ষ নেবে না। না জানলে বানিয়ে বলবে না — বলবে '
      'শিক্ষককে জিজ্ঞেস করতে।';

  List<Map<String, dynamic>> _buildContents(String question) {
    final contents = <Map<String, dynamic>>[];
    for (final turn in _history) {
      contents.add({
        'role': turn['role'],
        'parts': [
          {'text': turn['text']},
        ],
      });
    }
    contents.add({
      'role': 'user',
      'parts': [
        {'text': question},
      ],
    });
    return contents;
  }

  Map<String, dynamic> _requestBody(String question) => {
    'system_instruction': {
      'parts': [
        {'text': systemPrompt},
      ],
    },
    'contents': _buildContents(question),
  };

  static String _errorBnFor(int status) {
    switch (status) {
      case 429:
        return 'ফ্রি কোটা শেষ হয়ে গেছে মনে হচ্ছে — কিছুক্ষণ পরে আবার '
            'চেষ্টা করুন।';
      case 503:
        return 'অনলাইন AI সার্ভার এখন ব্যস্ত (কোড ৫০৩) — একটু পরে আবার '
            'চেষ্টা করুন।';
      case 404:
        return 'এই মডেলটি এখন পাওয়া যাচ্ছে না — অন্য মডেলে চেষ্টা করা '
            'হচ্ছে।';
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

  static bool _isRetryable(int status) =>
      status == 429 || status == 500 || status == 502 || status == 503 ||
      status == 504 || status == 404;

  /// স্ট্রিমিং উত্তর — লেখার টুকরো (delta) একে একে আসে।
  /// কোনো টুকরো না এলে (সব মডেল ব্যর্থ) স্ট্রিম খালি শেষ হয় আর
  /// [lastErrorBn]-এ বাংলায় কারণ থাকে। আংশিক টুকরো এলে সেটাই
  /// ফেরানো হয় — আংশিক উত্তরও চুপচাপ ফেলে দেওয়া হয় না।
  Stream<String> answerOnlineStream(String question) async* {
    _lastErrorBn = null;
    final key = await GeminiKeyService.instance.readKey();
    if (key == null || key.isEmpty) {
      _lastErrorBn = 'Gemini চাবি দেওয়া নেই — সেটিংসে চাবি বসান (ফ্রি)।';
      return;
    }
    const backoffs = [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ];
    var attempt = 0;
    for (final model in chatModels) {
      var gotAny = false;
      try {
        await for (final delta in _streamModel(model, key, question)) {
          gotAny = true;
          yield delta;
        }
        if (gotAny) return;
      } on _OnlineError catch (e) {
        if (gotAny) return; // আংশিক উত্তর পাওয়া গেছে — সেটাই থাক।
        _lastErrorBn = e.messageBn;
        debugPrint('Gemini stream $model failed: ${e.messageBn}');
        if (!e.retryable) return;
      } catch (e) {
        debugPrint('Gemini stream $model error: $e');
        _lastErrorBn =
            'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না — নেট দেখে আবার চেষ্টা '
            'করুন।';
      }
      if (attempt < backoffs.length) {
        await Future.delayed(backoffs[attempt]);
      }
      attempt++;
    }
  }

  /// এক মডেলে SSE স্ট্রিম পড়া — টুকরো টুকরো লেখা yield করে।
  Stream<String> _streamModel(
    String model,
    String key,
    String question,
  ) async* {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '$model:streamGenerateContent?alt=sse',
    );
    final client = http.Client();
    try {
      final request = http.Request('POST', uri)
        ..headers.addAll({
          'Content-Type': 'application/json',
          'x-goog-api-key': key,
        })
        ..body = jsonEncode(_requestBody(question));
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        // শরীর পড়ে সংযোগ ছেড়ে দেওয়া।
        await response.stream.bytesToString().catchError((_) => '');
        throw _OnlineError(
          _errorBnFor(response.statusCode),
          retryable: _isRetryable(response.statusCode),
        );
      }
      await for (final line in response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload.isEmpty) continue;
        Map<String, dynamic> data;
        try {
          data = jsonDecode(payload) as Map<String, dynamic>;
        } catch (_) {
          continue;
        }
        final text = _extractText(data);
        if (text.isNotEmpty) yield text;
      }
    } on _OnlineError {
      rethrow;
    } on TimeoutException {
      throw const _OnlineError(
        'অনলাইন AI উত্তর দিতে দেরি করছে — আবার চেষ্টা করুন।',
      );
    } catch (e) {
      if (e is _OnlineError) rethrow;
      throw _OnlineError(
        'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না — নেট দেখে আবার চেষ্টা করুন।',
      );
    } finally {
      client.close();
    }
  }

  static String _extractText(Map<String, dynamic> data) {
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) return '';
    final content =
        (candidates.first as Map<String, dynamic>)['content']
            as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null) return '';
    return parts
        .where((p) => (p as Map)['text'] != null)
        .map((p) => (p as Map)['text'] as String)
        .join();
  }

  /// স্ট্রিমিং ছাড়া একবারে উত্তর (ফলব্যাক পথ — যেমন স্ট্রিম বন্ধ
  /// থাকলে)। চাবি না থাকলে null। ব্যর্থ হলে null আর [lastErrorBn]-এ
  /// বাংলায় কারণ।
  Future<String?> answerOnline(String question) async {
    _lastErrorBn = null;
    final key = await GeminiKeyService.instance.readKey();
    if (key == null || key.isEmpty) return null;
    const backoffs = [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ];
    var attempt = 0;
    for (final model in chatModels) {
      try {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/'
          '$model:generateContent',
        );
        final response = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': key,
              },
              body: jsonEncode(_requestBody(question)),
            )
            .timeout(const Duration(seconds: 30));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final text = _extractText(data).trim();
          if (text.isNotEmpty) return text;
          _lastErrorBn = 'অনলাইন AI খালি উত্তর দিয়েছে — আবার চেষ্টা করুন।';
          return null;
        }
        _lastErrorBn = _errorBnFor(response.statusCode);
        debugPrint('Gemini $model error: ${response.statusCode}');
        if (!_isRetryable(response.statusCode)) return null;
      } catch (e) {
        debugPrint('Gemini $model failed (attempt $attempt): $e');
        _lastErrorBn =
            'অনলাইন AI-এর সাথে যোগাযোগ হয়নি — ইন্টারনেট দেখে আবার '
            'চেষ্টা করুন।';
      }
      if (attempt < backoffs.length) {
        await Future.delayed(backoffs[attempt]);
      }
      attempt++;
    }
    return null;
  }
}
