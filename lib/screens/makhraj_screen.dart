// মাখরাজ মডিউল — হোম + এলাকা (গ্রুপ) স্ক্রিন।
//
// ডিজাইন: ব্যবহারকারীর পাঠানো ছবি অনুসারে —
// - হোম: মাসকট হোম ছবি (1000053229, ছেলেটা কুরআন পড়ছে, হলোগ্রাফিক
//   প্যানেল, লাইব্রেরি-মসজিদ পটভূমি) + শিরোনাম "হরফের উচ্চারণ স্থান
//   (Makharij Al-Huruf)" + অগ্রগতি + ৫টি এলাকার কার্ড।
// - এলাকা: হালক গ্রুপ ছবি (1000053230) অনুসারে — শিরোনাম "মাখরাজ:
//   হালক (Throat)", গলার অ্যানাটমি, "বিশেষ তথ্য", "উচ্চারণের ধাপ"।
//
// হালক গ্রুপে ৬টি হরফ: ء، ه، ع، ح، غ، خ (ছবিতে ৪টি ছিল — ء ও ه যোগ)।
// শিরোনামের বানান: "হালক থেকে উচ্চারিত হরফ"।

import 'package:material_ui/material_ui.dart';

import '../data/makhraj_data.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'makhraj_detail_screen.dart';
import '../widgets/reader_decoration.dart';

/// মাখরাজ মডিউলের হোম — ৫টি এলাকা + অগ্রগতি।
class MakhrajScreen extends StatefulWidget {
  const MakhrajScreen({super.key});

  @override
  State<MakhrajScreen> createState() => _MakhrajScreenState();
}

class _MakhrajScreenState extends State<MakhrajScreen> {
  Set<String> _listened = {};
  Set<String> _practiced = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final listened = await StorageService.makhrajListened();
    final practiced = await StorageService.makhrajPracticed();
    if (mounted) {
      setState(() {
        _listened = listened;
        _practiced = practiced;
      });
    }
  }

  /// থিমের রং — প্যালেট বদলালে এই গেটারগুলোর মান বদলায়।
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;

  @override
  Widget build(BuildContext context) {
    final total = kMakhrajLetters.length; // ২৯টি হরফ
    final progress = total == 0 ? 0.0 : (_listened.length / total);
    return Scaffold(
      appBar: AppBar(
        title: const Text('মাখরাজ শিখি'),
        backgroundColor: _cs.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // মাসকট হিরো — ব্যবহারকারীর হোম ডিজাইন ছবি।
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/makhraj/makhraj_mascot_home.jpg',
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(
                height: 220,
                color: _cs.onPrimaryContainer,
                alignment: Alignment.center,
                child: const Text(
                  'কুরআন শিখি — সঠিক উচ্চারণ, সুন্দর জীবন',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'হরফের উচ্চারণ স্থান',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: _cs.primary,
            ),
          ),
          Text(
            'Makharij Al-Huruf • কুরআন শিখি — সঠিক উচ্চারণ, সুন্দর জীবন',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: _tc.muted),
          ),
          const SizedBox(height: 12),
          // অগ্রগতি
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'আমার অগ্রগতি',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'শুনেছি $_listened.length/$total • অনুশীলন $_practiced.length/$total',
                      style: TextStyle(
                        fontSize: 13,
                        color: _tc.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: _cs.primaryContainer,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _cs.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'মোট $totalটি হরফ — প্রতিটা হরফের নিজের পাতা আছে।',
                  style: TextStyle(fontSize: 13, color: _tc.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // ৫টি এলাকার কার্ড
          ...kMakhrajZones.map((zone) {
            final letters = makhrajLettersOfZone(zone.id);
            final zoneDone = letters
                .where((l) => _listened.contains(l.arabic))
                .length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ZoneCard(
                zone: zone,
                letters: letters,
                doneCount: zoneDone,
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MakhrajZoneScreen(zone: zone),
                    ),
                  );
                  await _load();
                },
              ),
            );
          }),
          // নিচের বার্তা (ছবি ২-এর নিচের বার অনুসারে)
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_cs.primary, _cs.onPrimaryContainer],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cs.secondary, width: 1.5),
            ),
            child: const Text(
              'সঠিক উচ্চারণ সঠিক ইসলাম | কুরআন শিখি সহজে ও সুন্দরভাবে | শুদ্ধতায় হোক আমাদের লক্ষ্য',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'মাখরাজ যাচাই করা হয়েছে মানসম্মত হাফস তাজউইদ অনুযায়ী।\n'
            'শিক্ষক (সোহাগ শেখ) যাচাই করবেন — তার কথাই চূড়ান্ত।',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: _tc.muted),
          ),
        ],
      ),
    );
  }
}

class _ZoneCard extends StatelessWidget {
  final MakhrajZone zone;
  final List<MakhrajLetter> letters;
  final int doneCount;
  final VoidCallback onTap;

  const _ZoneCard({
    required this.zone,
    required this.letters,
    required this.doneCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলগুলোর মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: GlassPanel(
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: zone.color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: zone.color, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                zone.arabicName,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'AmiriQuran',
                  color: zone.color,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    zone.banglaName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${zone.englishName} • ${letters.length}টি হরফ',
                    style: TextStyle(
                      fontSize: 13,
                      color: tc.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    letters.map((l) => l.arabic).join('  '),
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontSize: 20,
                      fontFamily: 'AmiriQuran',
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text(
                  '$doneCount/${letters.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: tc.muted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// একটা এলাকার (গ্রুপের) পাতা — হালক গ্রুপের ছবির লেআউট অনুসারে।
class MakhrajZoneScreen extends StatelessWidget {
  final MakhrajZone zone;

  const MakhrajZoneScreen({super.key, required this.zone});

  @override
  Widget build(BuildContext context) {
    // থিমের রং — প্যালেট বদলালে এই ভেরিয়েবলগুলোর মান বদলায়।
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    final letters = makhrajLettersOfZone(zone.id);
    return Scaffold(
      appBar: AppBar(
        title: Text('মাখরাজ: ${zone.banglaName}'),
        backgroundColor: cs.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SurahHeaderCard(
            arabicName: zone.arabicName,
            titleLine: 'মাখরাজ: ${zone.banglaName}',
            subtitleLine:
                '${zone.banglaName} থেকে উচ্চারিত হরফ • ${zone.englishName}',
            arabicFontSize: 34,
            titleFontSize: 20,
          ),
          if (zone.imageAsset != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                zone.imageAsset!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            zone.description,
            style: const TextStyle(fontSize: 16, height: 1.7),
          ),
          const SizedBox(height: 14),
          // হরফের গ্রিড — প্রতিটা হরফের নিজের পাতা
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.82,
            ),
            itemCount: letters.length,
            itemBuilder: (context, i) {
              final letter = letters[i];
              return InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MakhrajDetailScreen(letter: letter),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: zone.color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: zone.color, width: 1.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        letter.arabic,
                        style: const TextStyle(
                          fontSize: 40,
                          fontFamily: 'AmiriQuran',
                          height: 1.3,
                        ),
                      ),
                      Text(
                        letter.banglaName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          letter.makhrajBn,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: tc.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          // "বিশেষ তথ্য" প্যানেল
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb, color: cs.tertiary, size: 20),
                    SizedBox(width: 6),
                    Text(
                      'বিশেষ তথ্য',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(zone.specialInfo, style: const TextStyle(fontSize: 15, height: 1.6)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // "উচ্চারণের ধাপ"
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.format_list_numbered, color: cs.tertiary, size: 20),
                    SizedBox(width: 6),
                    Text(
                      'উচ্চারণের ধাপ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...zone.steps.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GoldNumberBadge(
                          text: '${e.key + 1}',
                          size: 26,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            e.value,
                            style: const TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
