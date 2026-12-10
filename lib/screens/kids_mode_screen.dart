import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'qaida_screen.dart';
import 'reader_screen.dart';
import 'seerah_screen.dart';
import 'tasbih_screen.dart';

/// বাচ্চাদের মোড — সহজ শব্দ, বড় বাটন, শুধু শুনে শেখা।
///
/// এই অ্যাপে কোনো কেনাকাটা নেই — বাবা-মায়ের অনুমতি ছাড়া কিছু কেনা
/// যাবে না, কারণ কেনার মতো কিছুই নেই। সেটা স্ক্রিনেই লেখা আছে।
class KidsModeScreen extends StatelessWidget {
  const KidsModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('বাচ্চাদের মোড')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Text(
                  'আসসালামু আলাইকুম!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'শুনে শুনে শিখি — সহজ ও মজার!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _bigButton(
            context,
            icon: Icons.school,
            label: 'হরফ শিখি',
            desc: 'আলিফ-বা শুনে শিখি',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QaidaScreen()),
            ),
          ),
          _bigButton(
            context,
            icon: Icons.auto_stories,
            label: 'নবীজির গল্প',
            desc: 'সত্য গল্প শুনি',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SeerahScreen()),
            ),
          ),
          _bigButton(
            context,
            icon: Icons.menu_book,
            label: 'ছোট সূরা পড়ি',
            desc: 'সূরা ইখলাস, ফালাক, নাস',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ReaderScreen(surahNumber: 112),
              ),
            ),
          ),
          _bigButton(
            context,
            icon: Icons.fingerprint,
            label: 'তাসবিহ গুনি',
            desc: 'সুবহানাল্লাহ বলি',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TasbihScreen()),
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'বাবা-মায়ের জন্য: এই অ্যাপে কোনো কেনাকাটা নেই — তাই '
                'বাচ্চা ভুলেও কিছু কিনতে পারবে না। শিশুদের কোনো তথ্য '
                'সংগ্রহ করা হয় না।',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  static Widget _bigButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String desc,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    final tc = context.themeColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: tc.accentLight,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, size: 48, color: cs.primary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        desc,
                        style: TextStyle(
                          fontSize: 19,
                          color: tc.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 36,
                  color: cs.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
