import 'dart:async';
import 'dart:math' as math;

import 'package:avatar_lipsync/avatar_lipsync.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

// কল স্ক্রিনের অ্যানিমেটেড রোবট বন্ধু — ব্যবহারকারীর বেছে নেওয়া
// রেফারেন্স ছবি (1000053219_0_tw1p.png) হুবহু: গোলগাল সাদা-সবুজ
// রোবট, সোনালি ফুলের সাদা টুপি, সবুজ-সোনালি হেডফোন, বুকে সবুজ
// কুরআন শরিফ, রাতের আকাশ-তারা-লণ্ঠন-মসজিদের পেছন-দৃশ্য,
// জ্বলজ্বলে নীল প্যানেলের রঙের ছোঁয়া।
//
// মুখ: লাইভ ভয়েস চালু থাকলে avatar_lipsync-এর LipSyncDriver
// (Gemini Live-এর PCM → JALI ভিসেম) মুখ চালায়; লাইভ বন্ধ
// থাকলে (ফলব্যাক TTS/প্রিভিউ) বলার সময় ছন্দে মুখ নড়ে।
// শোনার সময় মনোযোগী চোখ + হালকা হাসি; ফাঁকা সময়ে চোখের
// পলক + হালকা শ্বাস-প্রশ্বাসের দোলা।
class RobotAvatar extends StatefulWidget {
  const RobotAvatar({
    super.key,
    this.liveSource,
    required this.liveActive,
    required this.speaking,
    required this.listening,
  });

  /// Gemini Live-এর লিপ-সিঙ্ক সোর্স; null হলে লাইভ মুখ বন্ধ।
  final LipSyncSource? liveSource;

  /// লাইভ সেশন চালু আছে কি না (ড্রাইভার চালানোর সুইচ)।
  final bool liveActive;

  /// মডেল/কণ্ঠ এখন বলছে কি না (ফলব্যাক অ্যানিমেশনের জন্য)।
  final bool speaking;

  /// ব্যবহারকারী বলছে — মনোযোগী চোখের ভাব।
  final bool listening;

  @override
  State<RobotAvatar> createState() => _RobotAvatarState();
}

class _RobotAvatarState extends State<RobotAvatar>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  LipSyncDriver? _driver;

  double _elapsed = 0;
  double _lastTick = 0;
  double _mouth = 0;
  double _width = 0;
  double _round = 0;
  double _press = 0;

  // চোখের পলক: প্রতি ২.২–৪.৮ সেকেন্ডে একবার, ০.১৮ সেকেন্ড ধরে।
  double _nextBlink = 2.0;
  double _blinkT = -1;
  final _rand = math.Random();

  @override
  void initState() {
    super.initState();
    final src = widget.liveSource;
    if (src != null) _driver = LipSyncDriver(src);
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didUpdateWidget(covariant RobotAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.liveSource != oldWidget.liveSource) {
      unawaited(_driver?.dispose());
      _driver = null;
      final src = widget.liveSource;
      if (src != null) _driver = LipSyncDriver(src);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    unawaited(_driver?.dispose());
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final t = elapsed.inMicroseconds / 1e6;
    final dt = (t - _lastTick).clamp(0.0, 0.1);
    _lastTick = t;
    _elapsed = t;

    if (_blinkT >= 0) {
      _blinkT += dt;
      if (_blinkT > 0.18) {
        _blinkT = -1;
        _nextBlink = t + 2.2 + _rand.nextDouble() * 2.6;
      }
    } else if (t >= _nextBlink) {
      _blinkT = 0;
    }

    double targetMouth;
    double targetWidth;
    double targetRound;
    double targetPress;
    if (widget.liveActive && _driver != null) {
      final frame = _driver!.tick(dt);
      targetMouth = frame.mouthOpen;
      targetWidth = frame.width;
      targetRound = frame.round;
      targetPress = frame.press;
    } else if (widget.speaking) {
      // ফলব্যাক: ছন্দে মুখ নড়া (দুই সাইনের মিশ্রণ)।
      final s = math.sin(t * 7.0) * 0.5 + math.sin(t * 3.1 + 1.2) * 0.5;
      targetMouth = (0.34 + 0.30 * s).clamp(0.0, 1.0);
      targetWidth = 0.12 * math.sin(t * 2.2);
      targetRound = 0.25 + 0.15 * math.sin(t * 1.7 + 0.6);
      targetPress = 0;
    } else {
      targetMouth = 0;
      targetWidth = 0;
      targetRound = 0;
      targetPress = 0;
    }
    // হঠাৎ লাফ নয় — মসৃণ করে নেওয়া।
    const k = 0.55;
    _mouth += (targetMouth - _mouth) * k;
    _width += (targetWidth - _width) * k;
    _round += (targetRound - _round) * k;
    _press += (targetPress - _press) * k;
    if (mounted) setState(() {});
  }

  double _eyeOpen() {
    if (_blinkT < 0) return 1;
    final phase = _blinkT / 0.18;
    final open = phase < 0.5 ? 1 - phase * 2 : (phase - 0.5) * 2;
    return 0.08 + 0.92 * open;
  }

  double _breath() => (math.sin(_elapsed * 2 * math.pi / 3.6) + 1) / 2;

  double _tilt() =>
      0.02 * math.sin(_elapsed * 2 * math.pi / 5.0) +
      (widget.listening ? -0.03 : 0);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size =
            Size(constraints.maxWidth, constraints.maxHeight);
        return CustomPaint(
          painter: _RobotPainter(
            mouthOpen: _mouth,
            mouthWidth: _width,
            mouthRound: _round,
            mouthPress: _press,
            eyeOpen: _eyeOpen(),
            listening: widget.listening,
            breath: _breath(),
            tilt: _tilt(),
          ),
          size: size,
        );
      },
    );
  }
}

class _Star {
  const _Star(this.x, this.y, this.r, this.a);
  final double x;
  final double y;
  final double r;
  final double a;
}

/// রোবটের ছবি — সব মাপ বর্গাকার ক্যানভাসের ভগ্নাংশে, তাই যে
/// কোনো আকারের অবতারে একই দেখাবে।
class _RobotPainter extends CustomPainter {
  _RobotPainter({
    required this.mouthOpen,
    required this.mouthWidth,
    required this.mouthRound,
    required this.mouthPress,
    required this.eyeOpen,
    required this.listening,
    required this.breath,
    required this.tilt,
  }) : _stars = _makeStars();

  final double mouthOpen;
  final double mouthWidth;
  final double mouthRound;
  final double mouthPress;
  final double eyeOpen;
  final bool listening;
  final double breath;
  final double tilt;
  final List<_Star> _stars;

  static List<_Star> _makeStars() {
    final r = math.Random(7);
    return List.generate(
      16,
      (_) => _Star(
        0.05 + r.nextDouble() * 0.9,
        0.02 + r.nextDouble() * 0.5,
        0.004 + r.nextDouble() * 0.007,
        0.35 + r.nextDouble() * 0.6,
      ),
    );
  }

  static const _green = Color(0xFF1E7A4C);
  static const _greenLight = Color(0xFF2FA36B);
  static const _gold = Color(0xFFD4A017);
  static const _goldLight = Color(0xFFF2C94C);
  static const _cyan = Color(0xFF35E0FF);
  static const _nightTop = Color(0xFF0B1B4D);
  static const _nightBottom = Color(0xFF04231A);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final cx = s * 0.5;

    // রাতের আকাশের পেছন-দৃশ্য।
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_nightTop, Color(0xFF0E3A2E), _nightBottom],
      ).createShader(Rect.fromLTWH(0, 0, s, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, s, size.height), bg);
    final starPaint = Paint()..color = Colors.white;
    for (final st in _stars) {
      starPaint.color = Colors.white.withValues(alpha: st.a);
      canvas.drawCircle(Offset(st.x * s, st.y * s), st.r * s, starPaint);
    }

    // শ্বাস-প্রশ্বাসের দোলা — পুরো রোবট হালকা ওঠা-নামা করে।
    canvas.save();
    canvas.translate(0, (breath - 0.5) * s * 0.012);
    final scale = 1 + (breath - 0.5) * 0.012;
    canvas.translate(cx, s * 0.55);
    canvas.scale(scale);
    canvas.translate(-cx, -s * 0.55);

    _paintBody(canvas, s, cx);
    _paintHead(canvas, s, cx);

    canvas.restore();

    // নিচে জ্বলজ্বলে গোলকের আভা।
    final ring = Paint()
      ..color = _cyan.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.008;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, s * 1.02),
        width: s * 0.84,
        height: s * 0.2,
      ),
      math.pi * 1.15,
      math.pi * 0.7,
      false,
      ring,
    );
    final ringGold = Paint()
      ..color = _gold.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.006;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, s * 1.05),
        width: s * 0.66,
        height: s * 0.16,
      ),
      math.pi * 1.2,
      math.pi * 0.6,
      false,
      ringGold,
    );
  }

  void _paintBody(Canvas canvas, double s, double cx) {
    // দেহ — সাদা গোল।
    final body = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(cx, s * 0.86), s * 0.30, body);
    // সবুজ পেট।
    final belly = Paint()..color = _green;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, s * 0.88),
        width: s * 0.34,
        height: s * 0.28,
      ),
      belly,
    );
    // হাত — বইয়ের দিকে।
    final arm = Paint()
      ..color = Colors.white
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(s * 0.24, s * 0.80),
      Offset(s * 0.42, s * 0.84),
      arm,
    );
    canvas.drawLine(
      Offset(s * 0.76, s * 0.80),
      Offset(s * 0.58, s * 0.84),
      arm,
    );

    // বুকে সবুজ কুরআন শরিফ — হালকা হেলে আছে।
    canvas.save();
    canvas.translate(cx, s * 0.80);
    canvas.rotate(-0.10);
    final book = Rect.fromCenter(
      center: Offset.zero,
      width: s * 0.21,
      height: s * 0.26,
    );
    final bookPaint = Paint()..color = const Color(0xFF0E7A4C);
    canvas.drawRRect(
      RRect.fromRectAndRadius(book, Radius.circular(s * 0.012)),
      bookPaint,
    );
    final border = Paint()
      ..color = _goldLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.010;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        book.deflate(s * 0.012),
        Radius.circular(s * 0.008),
      ),
      border,
    );
    // সোনালি অলংকরণ — মাঝে হিরা।
    final dia = Path()
      ..moveTo(0, -s * 0.045)
      ..lineTo(s * 0.035, 0)
      ..lineTo(0, s * 0.045)
      ..lineTo(-s * 0.035, 0)
      ..close();
    final diaPaint = Paint()
      ..color = _goldLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.008;
    canvas.drawPath(dia, diaPaint);
    canvas.drawCircle(
      Offset.zero,
      s * 0.009,
      Paint()..color = _goldLight,
    );
    canvas.restore();
  }

  void _paintHead(Canvas canvas, double s, double cx) {
    canvas.save();
    canvas.translate(cx, s * 0.40);
    canvas.rotate(tilt);
    canvas.translate(-cx, -s * 0.40);

    // মাথা — সবুজ গোলের ওপরে সাদা মুখ (দুই পাশে সবুজ দেখা যায়)।
    canvas.drawCircle(
      Offset(cx, s * 0.40),
      s * 0.30,
      Paint()..color = _greenLight,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, s * 0.40),
        width: s * 0.52,
        height: s * 0.60,
      ),
      Paint()..color = Colors.white,
    );

    // সাদা টুপি — সোনালি ফুলের নকশা।
    final tupi = Path()
      ..moveTo(s * 0.24, s * 0.25)
      ..quadraticBezierTo(cx, s * 0.02, s * 0.76, s * 0.25)
      ..close();
    canvas.drawPath(tupi, Paint()..color = Colors.white);
    // টুপির সোনালি পাড়।
    final band = Paint()
      ..color = _gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.018;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, s * 0.25),
        width: s * 0.52,
        height: s * 0.46,
      ),
      math.pi,
      math.pi,
      false,
      band,
    );
    // পাঁচটি সোনালি ফুল।
    for (final f in const [
      (0.32, 0.165),
      (0.41, 0.115),
      (0.50, 0.10),
      (0.59, 0.115),
      (0.68, 0.165),
    ]) {
      _paintFlower(canvas, Offset(f.$1 * s, f.$2 * s), s * 0.011);
    }

    // হেডফোন — টুপির ওপর দিয়ে সবুজ ব্যান্ড, দুই পাশে কাপ।
    final hpBand = Paint()
      ..color = _green
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.028;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, s * 0.40),
        width: s * 0.63,
        height: s * 0.63,
      ),
      math.pi * 1.08,
      math.pi * 0.84,
      false,
      hpBand,
    );
    for (final cupX in [s * 0.185, s * 0.815]) {
      final cup = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cupX, s * 0.42),
          width: s * 0.075,
          height: s * 0.13,
        ),
        Radius.circular(s * 0.03),
      );
      canvas.drawRRect(cup, Paint()..color = _green);
      canvas.drawRRect(
        cup,
        Paint()
          ..color = _gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.008,
      );
      canvas.drawCircle(
        Offset(cupX, s * 0.42),
        s * 0.02,
        Paint()..color = Colors.white,
      );
    }

    // ভ্রু — শোনার সময় একটু ওপরে।
    final browY = listening ? s * 0.305 : s * 0.315;
    final brow = Paint()
      ..color = _green
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.010
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(s * 0.385, browY + s * 0.02),
        width: s * 0.09,
        height: s * 0.04,
      ),
      math.pi * 1.15,
      math.pi * 0.7,
      false,
      brow,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(s * 0.615, browY + s * 0.02),
        width: s * 0.09,
        height: s * 0.04,
      ),
      math.pi * 1.15,
      math.pi * 0.7,
      false,
      brow,
    );

    // চোখ — বড়, জ্বলজ্বলে, তারা/মসজিদের ঝলক।
    final eyeScale = listening ? 1.08 : 1.0;
    for (final eyeX in [s * 0.385, s * 0.615]) {
      _paintEye(canvas, Offset(eyeX, s * 0.40), s * 0.052 * eyeScale);
    }

    // গালের লালচে আভা।
    final blush = Paint()..color = const Color(0xFFFF9EBB)
        .withValues(alpha: 0.35);
    canvas.drawCircle(Offset(s * 0.30, s * 0.50), s * 0.028, blush);
    canvas.drawCircle(Offset(s * 0.70, s * 0.50), s * 0.028, blush);

    // নাক — ছোট বাঁক।
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, s * 0.475),
        width: s * 0.03,
        height: s * 0.03,
      ),
      math.pi * 0.15,
      math.pi * 0.7,
      false,
      Paint()
        ..color = const Color(0xFFD8D8D8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.008,
    );

    _paintMouth(canvas, s, cx);

    canvas.restore();
  }

  void _paintEye(Canvas canvas, Offset center, double r) {
    if (eyeOpen < 0.2) {
      // বন্ধ চোখ — হাসির বাঁক।
      canvas.drawArc(
        Rect.fromCenter(center: center, width: r * 2, height: r * 0.9),
        math.pi * 1.1,
        math.pi * 0.8,
        false,
        Paint()
          ..color = const Color(0xFF101828)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.18
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    final eyePaint = Paint()..color = const Color(0xFF101828);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: r * 2,
        height: r * 2 * eyeOpen,
      ),
      eyePaint,
    );
    // নিচে নীলচে-সবুজ আভা।
    canvas.drawArc(
      Rect.fromCenter(
        center: center,
        width: r * 2,
        height: r * 2 * eyeOpen,
      ),
      math.pi * 0.15,
      math.pi * 0.7,
      false,
      Paint()
        ..color = _cyan.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.14,
    );
    // তারার ঝলক।
    canvas.drawCircle(
      center + Offset(-r * 0.35, -r * 0.35),
      r * 0.22,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      center + Offset(r * 0.30, r * 0.25),
      r * 0.12,
      Paint()..color = _goldLight,
    );
    canvas.drawCircle(
      center + Offset(r * 0.40, -r * 0.45),
      r * 0.08,
      Paint()..color = Colors.white,
    );
  }

  void _paintMouth(Canvas canvas, double s, double cx) {
    final baseW = s * 0.075;
    final w = (baseW * (1 + mouthWidth * 0.45))
        .clamp(s * 0.05, s * 0.13);
    final h = mouthOpen * s * 0.075 + s * 0.005;
    final my = s * 0.545;

    if (mouthPress > 0.5) {
      // ঠোঁট চাপা (ম, ব, প)।
      canvas.drawLine(
        Offset(cx - w, my),
        Offset(cx + w, my),
        Paint()
          ..color = const Color(0xFF8A2A2A)
          ..strokeWidth = s * 0.012
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    if (mouthOpen < 0.08) {
      // বন্ধ মুখ — মিষ্টি হাসি।
      final smile = Path()
        ..moveTo(cx - w * 0.8, my - s * 0.005)
        ..quadraticBezierTo(cx, my + s * 0.03, cx + w * 0.8, my - s * 0.005);
      canvas.drawPath(
        smile,
        Paint()
          ..color = const Color(0xFFB03030)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.011
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    // খোলা মুখ — গোল ভাব (round) বাড়লে বৃত্তের মতো হয়।
    final rx = w * (1 - mouthRound * 0.2);
    final ry = h * (1 + mouthRound * 0.35);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, my), width: rx * 2, height: ry * 2),
      Paint()..color = const Color(0xFF7A1F1F),
    );
    // জিহ্বা।
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, my + ry * 0.35),
        width: rx * 1.1,
        height: ry * 0.9,
      ),
      Paint()..color = const Color(0xFFE87A8A),
    );
  }

  void _paintFlower(Canvas canvas, Offset center, double r) {
    final petal = Paint()..color = _gold;
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawCircle(
        center + Offset(math.cos(a) * r, math.sin(a) * r),
        r * 0.45,
        petal,
      );
    }
    canvas.drawCircle(center, r * 0.5, Paint()..color = _goldLight);
  }

  @override
  bool shouldRepaint(covariant _RobotPainter old) =>
      old.mouthOpen != mouthOpen ||
      old.mouthWidth != mouthWidth ||
      old.mouthRound != mouthRound ||
      old.mouthPress != mouthPress ||
      old.eyeOpen != eyeOpen ||
      old.listening != listening ||
      old.breath != breath ||
      old.tilt != tilt;
}
