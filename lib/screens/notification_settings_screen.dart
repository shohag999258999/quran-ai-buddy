import 'package:material_ui/material_ui.dart';

import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'prayer_settings_screen.dart';

/// নোটিফিকেশন সেটিংস — সব নোটিফিকেশন এক জায়গায়।
///
/// আযান/রিমাইন্ডার: নামাজের সেটিংসে আছে (এখান থেকে যাওয়া যায়)।
/// দৈনিক কুইজ ও দোয়ার নোটিফিকেশন: এখানে চালু/বন্ধ ও সময় বদলানো যায়।
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  bool _quizOn = true;
  String _quizTime = '20:00';
  bool _duaOn = true;
  String _duaTime = '07:00';

  @override
  void initState() {
    super.initState();
    _quizOn = StorageService.quizNotifOn();
    _quizTime = StorageService.quizNotifTime();
    _duaOn = StorageService.duaNotifOn();
    _duaTime = StorageService.duaNotifTime();
  }

  Future<void> _reschedule() async {
    try {
      await NotificationService.instance.scheduleDailyNotifications();
    } catch (_) {
      // নোটিফিকেশন ঐচ্ছিক — ব্যর্থ হলে অ্যাপ চলতেই থাকবে।
    }
  }

  Future<void> _pickTime({
    required String current,
    required Future<void> Function(String) onPicked,
  }) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;
    final hhmm =
        '${picked.hour.toString().padLeft(2, '0')}:'
        '${picked.minute.toString().padLeft(2, '0')}';
    await onPicked(hhmm);
    await _reschedule();
    if (mounted) setState(() {});
  }

  String _timeBn(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts[0]) ?? 0;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    final period = h < 12
        ? 'সকাল'
        : h < 16
            ? 'দুপুর'
            : h < 18
                ? 'বিকেল'
                : 'রাত';
    String digits(String s) {
      const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
      const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
      var out = s;
      for (var i = 0; i < 10; i++) {
        out = out.replaceAll(en[i], bn[i]);
      }
      return out;
    }

    return '$period ${digits(hour12.toString().padLeft(2, '0'))}:'
        '${digits(m.toString().padLeft(2, '0'))}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('নোটিফিকেশন সেটিংস')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('আযান ও নামাজের রিমাইন্ডার'),
          Card(
            child: ListTile(
              leading: Icon(Icons.mosque, color: _cs.primary),
              title: const Text(
                'নামাজের সেটিংস',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'প্রতি ওয়াক্তের আযান চালু/বন্ধ, ১০ মিনিট আগের রিমাইন্ডার',
                style: TextStyle(fontSize: 16),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrayerSettingsScreen(),
                  ),
                );
              },
            ),
          ),
          const SectionTitle('দৈনিক রিমাইন্ডার'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text(
                      'দৈনিক কুইজ নোটিফিকেশন',
                      style: TextStyle(fontSize: 19),
                    ),
                    subtitle: Text(
                      'প্রতিদিন ${_timeBn(_quizTime)}-এ কুইজের নোটিফিকেশন',
                      style: const TextStyle(fontSize: 16),
                    ),
                    value: _quizOn,
                    onChanged: (v) async {
                      await StorageService.setQuizNotifOn(v);
                      setState(() => _quizOn = v);
                      await _reschedule();
                    },
                  ),
                  if (_quizOn)
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton(
                        onPressed: () => _pickTime(
                          current: _quizTime,
                          onPicked: (t) async {
                            await StorageService.setQuizNotifTime(t);
                            setState(() => _quizTime = t);
                          },
                        ),
                        child: Text('সময় বদলান — ${_timeBn(_quizTime)}'),
                      ),
                    ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text(
                      'দৈনিক দোয়া নোটিফিকেশন',
                      style: TextStyle(fontSize: 19),
                    ),
                    subtitle: Text(
                      'প্রতিদিন ${_timeBn(_duaTime)}-এ দোয়ার নোটিফিকেশন',
                      style: const TextStyle(fontSize: 16),
                    ),
                    value: _duaOn,
                    onChanged: (v) async {
                      await StorageService.setDuaNotifOn(v);
                      setState(() => _duaOn = v);
                      await _reschedule();
                    },
                  ),
                  if (_duaOn)
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton(
                        onPressed: () => _pickTime(
                          current: _duaTime,
                          onPicked: (t) async {
                            await StorageService.setDuaNotifTime(t);
                            setState(() => _duaTime = t);
                          },
                        ),
                        child: Text('সময় বদলান — ${_timeBn(_duaTime)}'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'নোটিফিকেশন দেখতে ফোনের সেটিংসে অ্যাপের নোটিফিকেশনের অনুমতি '
            'চালু থাকতে হবে।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _tc.muted),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
