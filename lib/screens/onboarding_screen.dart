import 'package:material_ui/material_ui.dart';

import '../services/storage_service.dart';
import '../theme.dart';

/// Learning paths shown after the 3 onboarding questions.
const Map<String, (String, String)> kLearnPaths = {
  'qaida': (
    'কায়দা',
    'আলিফ-বা থেকে শুরু করে ধাপে ধাপে কুরআন পড়া শিখুন।',
  ),
  'short': (
    'ছোট সূরা',
    'জুজ আম্মার ছোট সূরা দিয়ে পড়া শুরু করুন — সাথে বাংলা অর্থ।',
  ),
  'hifz': (
    'হিফজ',
    'মুখস্থ করা শুরু করুন — সবক, সবকি ও মঞ্জিল দিয়ে।',
  ),
};

/// First-launch onboarding: 3 simple questions, then a personal path.
/// Shown only once; the user can change the path later from the home card.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  int _step = 0;
  String? _read;
  String? _goal;
  String? _age;

  String get _path {
    if (_read == 'no') return 'qaida';
    if (_goal == 'hifz') return 'hifz';
    if (_goal == 'both' && _read == 'yes') return 'hifz';
    return 'short';
  }

  Future<void> _finish() async {
    await StorageService.setOnboardingAnswers([
      'read:${_read ?? ''}',
      'goal:${_goal ?? ''}',
      'age:${_age ?? ''}',
    ]);
    await StorageService.setLearnPath(_path);
    await StorageService.setOnboardingDone(true);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('আপনার শেখার পথ'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (_step + 1) / 4,
              minHeight: 10,
              backgroundColor: _tc.accentLight,
              color: _cs.secondary,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 24),
            if (_step == 0) ...[
              Text(
                'প্রশ্ন ১ / ৩',
                style: TextStyle(fontSize: 17, color: _tc.muted),
              ),
              const SizedBox(height: 8),
              const Text(
                'আপনি কুরআন পড়তে পারেন?',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _OptionButton(
                label: 'না, শিখতে চাই',
                onTap: () => setState(() {
                  _read = 'no';
                  _step = 1;
                }),
              ),
              _OptionButton(
                label: 'হ্যাঁ, একটু একটু পারি',
                onTap: () => setState(() {
                  _read = 'some';
                  _step = 1;
                }),
              ),
              _OptionButton(
                label: 'হ্যাঁ, ভালো পারি',
                onTap: () => setState(() {
                  _read = 'yes';
                  _step = 1;
                }),
              ),
            ] else if (_step == 1) ...[
              Text(
                'প্রশ্ন ২ / ৩',
                style: TextStyle(fontSize: 17, color: _tc.muted),
              ),
              const SizedBox(height: 8),
              const Text(
                'আপনি কী করতে চান?',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _OptionButton(
                label: 'পড়া শিখতে চাই',
                onTap: () => setState(() {
                  _goal = 'read';
                  _step = 2;
                }),
              ),
              _OptionButton(
                label: 'মুখস্থ করতে চাই',
                onTap: () => setState(() {
                  _goal = 'hifz';
                  _step = 2;
                }),
              ),
              _OptionButton(
                label: 'দুটোই করতে চাই',
                onTap: () => setState(() {
                  _goal = 'both';
                  _step = 2;
                }),
              ),
            ] else if (_step == 2) ...[
              Text(
                'প্রশ্ন ৩ / ৩',
                style: TextStyle(fontSize: 17, color: _tc.muted),
              ),
              const SizedBox(height: 8),
              const Text(
                'আপনার বয়স কত?',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _OptionButton(
                label: '১২ বছরের কম',
                onTap: () => setState(() {
                  _age = 'child';
                  _step = 3;
                }),
              ),
              _OptionButton(
                label: '১২ – ১৭ বছর',
                onTap: () => setState(() {
                  _age = 'teen';
                  _step = 3;
                }),
              ),
              _OptionButton(
                label: '১৮ – ৫০ বছর',
                onTap: () => setState(() {
                  _age = 'adult';
                  _step = 3;
                }),
              ),
              _OptionButton(
                label: '৫০ বছরের বেশি',
                onTap: () => setState(() {
                  _age = 'elder';
                  _step = 3;
                }),
              ),
            ] else ...[
              const Text(
                'আপনার পথ তৈরি!',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Card(
                color: _cs.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kLearnPaths[_path]?.$1 ?? 'কায়দা',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _cs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        kLearnPaths[_path]?.$2 ?? '',
                        style: const TextStyle(fontSize: 19, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _finish,
                  child: const Text('শুরু করুন'),
                ),
              ),
            ],
            const Spacer(),
            if (_step < 3)
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('পরে করবো', style: TextStyle(fontSize: 18)),
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _OptionButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onTap,
          child: Text(label, style: const TextStyle(fontSize: 21)),
        ),
      ),
    );
  }
}
