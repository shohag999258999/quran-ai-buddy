// মাখরাজ অ্যানাটমি ছবি — ফটোরিয়ালিস্টিক 3D মেডিকেল অ্যানাটমি।
//
// ব্যবহারকারীর অভিযোগের পর (2026-12-09) স্কিম্যাটিক লাইন-ড্রয়িং
// (CustomPaint) পুরোপুরি বাতিল — কোনো হরফের স্ক্রিনে আর লাইন-ড্রয়িং
// নেই। প্রতিটা মাখরাজ-বিন্দুর নিজের ছবি আছে — বেস প্লেটের এডিট
// (assets/images/makhraj/makhraj_anatomy_plate.jpg — তার পাঠানো
// ডিজাইন ছবিগুলোর স্টাইলে বানানো স্যাজিটাল কাটওয়ে), হাইলাইট শুধু
// ওই বিন্দুতে। তার ওপরে অ্যানিমেটেড সোনালি হাইলাইট ওই হরফের
// মাখরাজের জায়গায় জ্বলে ওঠে (স্থানাঙ্ক প্লেটের কম্পোজিশন মিলিয়ে
// বসানো — এডিটে কম্পোজিশন বদলায় না বলে সব বিন্দু-ছবিতে একই
// স্থানাঙ্ক চলে)। ব্যবহারকারীর নিজের ডিজাইন আছে যেসব হরফে (ت، ح،
// ص، ل), সেসব পাতায় তার ডিজাইন ছবিই হিরো হিসেবে দেখায় — এই
// উইজেট সেখানে ব্যবহৃত হয় না।
//
// হাইলাইটের স্থানাঙ্ক প্লেটের আসল অ্যানাটমি মিলিয়ে বসানো
// (ভিজ্যুয়াল গ্রাউন্ডিং দিয়ে যাচাই): মুখ বাম দিকে — নাক বামে-উপরে,
// ঠোঁট বামে, দাঁত বামে-মাঝে, জিভ মাঝখানে, গলা ডানে-নিচে।
//
// হরফের আকৃতি কখনো ছবিতে আঁকা হয় না — হরফ সবসময় AmiriQuran
// ফন্টের টেক্সট হিসেবে দেখানো হয়, যাতে আকৃতি হুবহু ঠিক থাকে।

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/makhraj_data.dart';

/// ফটোরিয়ালিস্টিক অ্যানাটমি প্লেট (বর্গাকার) — ফলব্যাক (যে বিন্দুর
/// নিজের ছবি নেই, যেমন জিভের সামনের কিনারা আর নাক)।
const String kMakhrajPlateAsset =
    'assets/images/makhraj/makhraj_anatomy_plate.jpg';

/// মাখরাজ-বিন্দু → ওই বিন্দুর নিজের ছবি (বেস প্লেটের এডিট — একই
/// কম্পোজিশন, হাইলাইট শুধু ওই বিন্দুতে)। ব্যবহারকারীর ডিজাইন আছে
/// যেসব বিন্দুতে (ت-র উপরের দাঁতের গোড়া, ح-র গলার মধ্যভাগ, ص-র
/// নিচের দাঁতের কাছে, ل-র দাঁতের মূলে) সেসব হরফের পাতায় ডিজাইন
/// ছবি দেখায়; এই ম্যাপের ছবি লাগে একই বিন্দুর অন্য হরফে (যেমন
/// د/ط-তে ت-র বিন্দুর ছবি, ز/س-তে ص-র বিন্দুর ছবি)।
const Map<MakhrajPoint, String> kMakhrajPointImages = {
  MakhrajPoint.jawf: 'assets/images/makhraj/makhraj_point_jawf.jpg',
  MakhrajPoint.throatDeep:
      'assets/images/makhraj/makhraj_point_throat_deep.jpg',
  MakhrajPoint.throatMid: 'assets/images/makhraj/makhraj_point_throat_mid.jpg',
  MakhrajPoint.throatNear:
      'assets/images/makhraj/makhraj_point_throat_near.jpg',
  MakhrajPoint.tongueBackDeep:
      'assets/images/makhraj/makhraj_point_tongue_back_deep.jpg',
  MakhrajPoint.tongueBack:
      'assets/images/makhraj/makhraj_point_tongue_back.jpg',
  MakhrajPoint.tongueMid: 'assets/images/makhraj/makhraj_point_tongue_mid.jpg',
  MakhrajPoint.tongueSide:
      'assets/images/makhraj/makhraj_point_tongue_side.jpg',
  MakhrajPoint.tongueTipGums:
      'assets/images/makhraj/makhraj_point_tongue_tip_gums.jpg',
  MakhrajPoint.tongueTip:
      'assets/images/makhraj/makhraj_point_tongue_tip.jpg',
  MakhrajPoint.tongueTipUpperRoots:
      'assets/images/makhraj/makhraj_point_tongue_tip_upper_roots.jpg',
  MakhrajPoint.tongueTipLower:
      'assets/images/makhraj/makhraj_point_tongue_tip_lower.jpg',
  MakhrajPoint.tongueTipEdge:
      'assets/images/makhraj/makhraj_point_tongue_tip_edge.jpg',
  MakhrajPoint.lipsTeeth:
      'assets/images/makhraj/makhraj_point_lips_teeth.jpg',
  MakhrajPoint.lips: 'assets/images/makhraj/makhraj_point_lips.jpg',
};

/// মাখরাজ-বিন্দু → প্লেটের ভগ্নাংশ-স্থানাঙ্ক (x, y) — 0..1।
/// প্লেটের আসল অ্যানাটমি মিলিয়ে বসানো (ভিজ্যুয়াল গ্রাউন্ডিং):
/// নাক (0.345, 0.278) • জিভের আগা (0.285, 0.575) • উপরের সামনের
/// দাঁত (0.242, 0.446) • নিচের সামনের দাঁত (0.254, 0.609) •
/// ঠোঁট (0.193, 0.558) • নরম তালু (0.558, 0.487) • জিভের মাঝখান
/// (0.418, 0.548) • জিভের গোড়া (0.538, 0.560) • গলা (0.602, 0.545)
/// • শ্বাসনালী (0.545, 0.880) • মুখগহ্বর (0.348, 0.498)।
const Map<MakhrajPoint, Offset> kMakhrajPointPositions = {
  MakhrajPoint.jawf: Offset(0.35, 0.50),
  MakhrajPoint.throatDeep: Offset(0.58, 0.72),
  MakhrajPoint.throatMid: Offset(0.60, 0.55),
  MakhrajPoint.throatNear: Offset(0.60, 0.45),
  MakhrajPoint.tongueBackDeep: Offset(0.55, 0.52),
  MakhrajPoint.tongueBack: Offset(0.50, 0.53),
  MakhrajPoint.tongueMid: Offset(0.42, 0.50),
  MakhrajPoint.tongueSide: Offset(0.44, 0.48),
  MakhrajPoint.tongueEdgeGums: Offset(0.25, 0.43),
  MakhrajPoint.tongueTipGums: Offset(0.245, 0.45),
  MakhrajPoint.tongueTip: Offset(0.30, 0.54),
  MakhrajPoint.tongueTipUpperRoots: Offset(0.24, 0.41),
  MakhrajPoint.tongueTipLower: Offset(0.28, 0.58),
  MakhrajPoint.tongueTipEdge: Offset(0.24, 0.455),
  MakhrajPoint.lipsTeeth: Offset(0.22, 0.48),
  MakhrajPoint.lips: Offset(0.19, 0.56),
  MakhrajPoint.nose: Offset(0.35, 0.28),
};

/// ফটোরিয়ালিস্টিক অ্যানাটমি ছবি + পালস অ্যানিমেশন + হাইলাইটের লেবেল চিপ।
class MakhrajDiagram extends StatefulWidget {
  final MakhrajPoint point;

  const MakhrajDiagram({super.key, required this.point});

  @override
  State<MakhrajDiagram> createState() => _MakhrajDiagramState();
}

class _MakhrajDiagramState extends State<MakhrajDiagram>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = kMakhrajPoints[widget.point]!;
    final pos = kMakhrajPointPositions[widget.point]!;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return AspectRatio(
          aspectRatio: 1,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFD4AF37),
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18.5),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // ওই বিন্দুর নিজের ছবি (না থাকলে সাধারণ প্লেট)।
                  Image.asset(
                    kMakhrajPointImages[widget.point] ?? kMakhrajPlateAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      color: const Color(0xFF0B2E4F),
                      alignment: Alignment.center,
                      child: const Text(
                        'ছবি লোড হয়নি',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  // পালসিং সোনালি হাইলাইট — ওই হরফের মাখরাজের জায়গায়।
                  Align(
                    alignment: Alignment(pos.dx * 2 - 1, pos.dy * 2 - 1),
                    child: _PulseHighlight(pulse: _controller.value),
                  ),
                  // নিচে-বামে: হাইলাইটের লেবেল
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A1F33).withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFFD54A)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 14,
                            color: Color(0xFFFFD54A),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            info.banglaName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// পালসিং সোনালি হাইলাইট — জ্বলজ্বলে আভা + বৃত্ত + মাঝের বিন্দু +
/// ক্রসহেয়ার। ছবির ওপরে বসে, মাখরাজের জায়গা দেখায়।
class _PulseHighlight extends StatelessWidget {
  final double pulse;

  const _PulseHighlight({required this.pulse});

  @override
  Widget build(BuildContext context) {
    final glowSize = 66.0 + pulse * 16;
    final ringSize = 40.0 + pulse * 8;
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // বাইরের জ্বলজ্বলে আভা
          Container(
            width: glowSize,
            height: glowSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFFD54A).withValues(alpha: 0.45),
                  const Color(0xFFFFD54A).withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          // সোনালি বৃত্ত
          Container(
            width: ringSize,
            height: ringSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFFFD54A),
                width: 3.5,
              ),
            ),
          ),
          // মাঝের বিন্দু
          Container(
            width: 13,
            height: 13,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFFD54A),
            ),
          ),
          // ক্রসহেয়ার — উপরে
          const Positioned(
            top: 6,
            child: SizedBox(
              width: 3,
              height: 12,
              child: ColoredBox(color: Color(0xFFFFD54A)),
            ),
          ),
          // ক্রসহেয়ার — নিচে
          const Positioned(
            bottom: 6,
            child: SizedBox(
              width: 3,
              height: 12,
              child: ColoredBox(color: Color(0xFFFFD54A)),
            ),
          ),
          // ক্রসহেয়ার — বামে
          const Positioned(
            left: 6,
            child: SizedBox(
              width: 12,
              height: 3,
              child: ColoredBox(color: Color(0xFFFFD54A)),
            ),
          ),
          // ক্রসহেয়ার — ডানে
          const Positioned(
            right: 6,
            child: SizedBox(
              width: 12,
              height: 3,
              child: ColoredBox(color: Color(0xFFFFD54A)),
            ),
          ),
        ],
      ),
    );
  }
}

/// সাউন্ড ওয়েভ — অডিও বাজলে অ্যানিমেট হয়, না বাজলে শান্ত থাকে।
class WaveformBars extends StatefulWidget {
  final bool playing;
  final Color color;
  final double height;

  const WaveformBars({
    super.key,
    required this.playing,
    this.color = const Color(0xFF00E5C7),
    this.height = 44,
  });

  @override
  State<WaveformBars> createState() => _WaveformBarsState();
}

class _WaveformBarsState extends State<WaveformBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  static const _bars = [
    0.4, 0.7, 0.5, 0.9, 0.6, 1.0, 0.45, 0.8, 0.55, 0.95, 0.5, 0.75, 0.4, 0.85,
    0.6, 0.9, 0.5, 0.7, 0.45, 0.8, 0.6, 0.95, 0.5, 0.75,
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    if (widget.playing) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant WaveformBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.playing && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return SizedBox(
          height: widget.height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < _bars.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 4,
                  height: widget.height *
                      _bars[i] *
                      (widget.playing
                          ? 0.6 + 0.4 * math.sin(_controller.value * 6.28 + i)
                          : 0.7),
                  decoration: BoxDecoration(
                    color: widget.color.withValues(
                      alpha: 0.55 + 0.45 * _bars[i],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
