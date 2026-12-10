import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// নামাজ শিক্ষা — পূর্ণাঙ্গ স্ক্রিন (ওযু + নামাজের ধাপ)।
///
/// সব তথ্য যাচাই করা (উৎস: `islamic-topics/VERIFIED-CONTENT.md` §১):
/// - ওযু: কুরআন ৫:৬, সহিহ মুসলিম ২২৬ক, সহিহ আল-বুখারি ১৮৫ ও ৬০।
/// - নামাজের ধাপ: সহিহ আল-বুখারি ৬৩১ ও ৭৯৩।
/// - ফরজ রাকাত ২-৪-৪-৩-৪ (মোট ১৭) — কুরআন ৪:১০৩।
///
/// মতভেদের বিষয়ে (হাত তোলা, আমিন জোরে/আস্তে, হাত বাঁধার জায়গা
/// ইত্যাদি) এক পক্ষ নেওয়া হয়নি — মসজিদের ইমামকে জিজ্ঞেস করতে
/// বলা হয়েছে। ছবিসহ ধাপ: ছবি নেই — নম্বর ধরে ধাপ লেখা হয়েছে।
class PrayerLearningScreen extends StatelessWidget {
  const PrayerLearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = context.themeColors;
    return Scaffold(
      appBar: AppBar(title: const Text('নামাজ শিক্ষা')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('ওযু — তাহারাত'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'আল্লাহ বলেন: "হে মুমিনগণ! যখন তোমরা নামাজের জন্য উঠবে, '
                'তখন তোমাদের মুখমণ্ডল ধৌত করো, কনুই পর্যন্ত তোমাদের হাত '
                'ধৌত করো, তোমাদের মাথা মাসেহ করো এবং গোড়ালি পর্যন্ত '
                'তোমাদের পা ধৌত করো।" (কুরআন ৫:৬)\n\n'
                'পানি না পেলে বা অসুস্থ হলে তায়াম্মুম করা যায় (একই আয়াতে '
                'আছে)।',
                style: TextStyle(fontSize: 18, height: 1.7),
              ),
            ),
          ),
          ..._steps(
            context,
            'ওযুর ধাপ (উসমান রা.-এর বর্ণনা অনুযায়ী)',
            [
              'নিয়ত করুন (মনে মনে)।',
              'দুই হাত কবজি পর্যন্ত ৩ বার ধুয়ে নিন।',
              '৩ বার কুলি করুন ও নাকে পানি দিন।',
              'মুখ ৩ বার ধুয়ে নিন।',
              'ডান হাত, তারপর বাম হাত — কনুই পর্যন্ত ৩ বার ধুয়ে নিন।',
              'মাথা মাসেহ করুন — সামনে থেকে পেছনে, আবার সামনে (বুখারি ১৮৫)।',
              'দুই পা গোড়ালি পর্যন্ত ৩ বার ভালোভাবে ধুয়ে নিন।',
            ],
          ),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'সতর্কতা: পা ভালোভাবে না ধুলে সতর্কবাণী এসেছে (সহিহ '
                'আল-বুখারি ৬০)।\n\n'
                'উৎস: সহিহ মুসলিম ২২৬ক (উসমান রা.-এর ওযুর বর্ণনা), সহিহ '
                'আল-বুখারি ১৮৫, ৬০।',
                style: TextStyle(fontSize: 17, height: 1.6),
              ),
            ),
          ),
          const SectionTitle('নামাজের ধাপ'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'নবীজি ﷺ বলেছেন: "তোমরা সেভাবে নামাজ পড়ো যেভাবে আমাকে '
                'পড়তে দেখেছো।" (সহিহ আল-বুখারি ৬৩১)\n\n'
                'এক ব্যক্তিকে তিনি ধাপে ধাপে শিখিয়েছিলেন — তাকবির, '
                'কুরআন তিলাওয়াত, ধীরস্থিরভাবে রুকু, সোজা হয়ে দাঁড়ানো, '
                'ধীরস্থিরভাবে সিজদা, বসা, আবার সিজদা। (সহিহ আল-বুখারি '
                '৭৯৩)',
                style: TextStyle(fontSize: 18, height: 1.7),
              ),
            ),
          ),
          ..._steps(
            context,
            'নামাজের ধাপ (সংক্ষেপে)',
            [
              'কিবলার দিকে মুখ করে নিয়ত করুন।',
              '"আল্লাহু আকবার" বলে তাকবির দিন।',
              'সানা পড়ুন, তারপর সূরা ফাতিহা ও অন্য সূরা পড়ুন।',
              'ধীরস্থিরভাবে রুকু করুন — পিঠ সোজা রেখে।',
              'রুকু থেকে সোজা হয়ে দাঁড়ান।',
              'ধীরস্থিরভাবে সিজদা করুন।',
              'দুই সিজদার মাঝখানে বসুন, তারপর আবার সিজদা করুন।',
              'এভাবে রাকাত শেষ করুন; শেষ রাকাতে তাশাহহুদ, দরুদ ও সালাম।',
            ],
          ),
          const SectionTitle('পাঁচ ওয়াক্তের ফরজ রাকাত'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _rakatRow(context, 'ফজর', '২ রাকাত'),
                  _rakatRow(context, 'যোহর', '৪ রাকাত'),
                  _rakatRow(context, 'আসর', '৪ রাকাত'),
                  _rakatRow(context, 'মাগরিব', '৩ রাকাত'),
                  _rakatRow(context, 'এশা', '৪ রাকাত'),
                  Divider(),
                  Text(
                    'মোট: ১৭ রাকাত ফরজ।\n'
                    'ভিত্তি: কুরআন ৪:১০৩ — "নামাজ মুমিনদের ওপর নির্দিষ্ট '
                    'সময়ে ফরজ।"\n\n'
                    'মনে রাখবেন: পাঁচটি সংখ্যা একসাথে কোনো এক হাদিসে নেই '
                    '— এটা নবীজি ﷺ-এর প্রতিদিনের আমল থেকে সাহাবিদের '
                    'মাধ্যমে চলে আসা সর্বসম্মত বিষয়।',
                    style: TextStyle(fontSize: 17, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: tc.accentLight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'মতভেদের বিষয়ে: রাফউল ইয়াদাইন (হাত তোলা), আমিন জোরে না '
                'আস্তে, হাত বাঁধার জায়গা, ইমামের পেছনে সূরা ফাতিহা, '
                'ফজরে কুনুত, বিতর — এসব বিষয়ে আলেমদের মধ্যে মতভেদ আছে। '
                'এই অ্যাপ এক পক্ষ নেয় না। আপনার মসজিদের ইমাম বা '
                'শিক্ষককে জিজ্ঞেস করুন।',
                style: TextStyle(fontSize: 17, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  static List<Widget> _steps(
    BuildContext context,
    String title,
    List<String> steps,
  ) {
    final cs = Theme.of(context).colorScheme;
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: cs.primaryContainer,
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          steps[i],
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ];
  }

  static Widget _rakatRow(BuildContext context, String name, String rakats) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          Text(
            rakats,
            style: TextStyle(fontSize: 19, color: cs.primary),
          ),
        ],
      ),
    );
  }
}
